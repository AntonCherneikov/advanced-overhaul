-- scripts/ai-faction.lua
-- Stage 1 & Stage 2 runtime controller for the rogue AI faction (`aom_ai_faction`).
-- Events are dispatched centrally by scripts/force-projector.lua.
-- Timeline:
--   0  (Incubation): Silent 50% bonus on first 12 `ai-agent-3-unaligned` crafts (cap 6 cores).
--   1A (Drift 115k): Stamps fog-of-war hub + hidden relay roboport on `terminus`; siphons buildings.
--   1B (+20 min)   : Completes outpost, scales requests to 20-40 bots, loads Offering Chest.
--   1C (Discovery) : Logs player proximity / chart / looting / nearby support for Stage 2.
--   2  (Drift 340k): Locks 2x2 archetype (symbiote | magnet | ghost | peer), dynamically fills
--                    Terminus islands with 16x16 modular arrays built by live AI bots, pairs every
--                    `terminus-ice` mine with a 500-bot Drone Wing, scales Stage 2.5 Fusion Crosses
--                    and Silicon Carbide / Wafer fabs, and hops to new islands when full.

local blueprints = require("scripts.ai-faction-blueprints")
local s2_bps     = require("scripts.ai-faction-stage2-blueprints")
local s25_bps    = require("scripts.ai-faction-stage2_5-blueprints")

local F = {}

-- ===========================================================================
-- CONFIGURATION
-- ===========================================================================
local FACTION_NAME    = "aom_ai_faction"
local PLAYER_FORCE    = "player"
local PRIMARY_SURFACE = "terminus"
local POLL_INTERVAL   = 300 -- 5s cadence (lightweight on large saves)

-- Map View AI bot swarm rendering (C++ animates attached dots at 60 FPS)
local BOT_DOT_SCAN_INTERVAL = 120
local MAX_AI_BOT_MAP_DOTS   = 500
local AI_BOT_DOT_RADIUS     = 0.9
local AI_LOG_BOT_DOT_COLOR  = { r = 0.06, g = 0.08, b = 0.10, a = 0.95 }
local AI_CON_BOT_DOT_COLOR  = { r = 0.16, g = 0.36, b = 0.42, a = 0.90 }

local REQUESTER_CHEST_NAME = "requester-chest"
local OFFERING_CHEST_NAME  = "steel-chest"
local RELAY_NAME           = "aom-hidden-relay-roboport"
local RESOURCE_NAME        = "terminus-ice"

local BEAT_1B_DELAY_TICKS  = 20 * 60 * 60 -- 72,000 ticks (20 minutes after 1A)
local WAVE_MIN_TICKS       = 90 * 60      -- 1.5 min between randomized 1B waves
local WAVE_MAX_TICKS       = 150 * 60     -- 2.5 min between randomized 1B waves
local DISCOVERY_RADIUS     = 52           -- Tiles from hub center for proximity discovery
local SUPPORT_RADIUS       = 96           -- Radius watching for player-built mines/support
local DISRUPT_COOLDOWN     = 18 * 60 * 60 -- 18 min backoff if player breaks/nukes a hub/island

-- Nuke / destruction ghost-wipe & relocation tuning
local AVOID_SITE_RADIUS          = 160      -- Tiles (5 chunks) kept clear of any nuked/abandoned site
local ABANDON_LOSS_THRESHOLD     = 3        -- Total hub/island entity losses before abandoning
local GHOST_SWEEP_TICKS          = 5 * 60   -- 5s trailing sweep catches post-death & shockwave ghosts
local RELOAD_OFFERING_AFTER_NUKE = false    -- Prevent infinite Offering Chest farming by nuking

-- Stage 2 dynamic island expansion & bot fleet tuning
local STAGE2_EVAL_DELAY_TICKS    = 20 * 60 * 60 -- 20 min post-discovery eval window (if not forced)
local STAGE2_TILE_INTERVAL_TICKS = 90 * 60      -- 90s between new 16x16 expansion tiles
local STAGE2_GHOST_FALLBACK_TICKS= 120 * 60     -- Auto-revive any straggler ghost after 2 min
local STAGE2_CON_BOTS_PER_PORT   = 25           -- 4 roboports * 25  = 100 construction bots / Drone Wing
local STAGE2_LOG_BOTS_PER_PORT   = 125          -- 4 roboports * 125 = 500 logistic bots / Drone Wing
local MAGNET_REPEL_RADIUS        = 84           -- Same-Pole Magnet packs up if player gets this close

local MAX_STAGE2_ISLANDS         = 4            -- Max separate Terminus islands colonized in Stage 2
local MAX_TILES_PER_ISLAND       = 60           -- Max 16x16 tiles per island before hopping (or coast-full)
local MAX_ISLAND_HALF_SPAN       = 7            -- Max grid cell offset (±7 = 240x240 island scan span)
local MAX_MINING_SITES_PER_ISLAND= 8            -- Max `terminus-ice` mines per island

-- Ion-Beam spire splitting & rotation tuning (max 2 tiles past any `ion_beam_gen` base)
local ALLOW_ION_SPIRE_ROTATION   = true         -- Allow Ion-Beam spires to aim N/E/S/W around coastlines
local ION_CHIPS_SPIRE_LENGTH     = 1            -- Wafer-implantation tiles past the 2nd ion_beam_gen base (1 or 2)

-- Smart `terminus-ice` mining thresholds (scaled per `drone_wing` on the island)
local ICE_PAUSE_PER_DRONE_WING      = 20000     -- 8 wings = 160,000 ice (~74% of filtered chests)
local ICE_RESUME_PER_DRONE_WING     = 14000     -- 8 wings = 112,000 ice
local REGOLITH_PAUSE_PER_DRONE_WING = 55000     -- 8 wings = 440,000 regolith (~72% at stack 50)
local REGOLITH_RESUME_PER_DRONE_WING= 40000     -- 8 wings = 320,000 regolith
local ICE_EXPAND_THRESHOLD          = 16000     -- Demand-trigger for extra mines if stock dips
local ICE_LOW_STREAK_REQUIRED       = 12        -- 12 polls (~60s at 5s cadence) of low ice adds a mine

-- Stage 2 hardware & bulk feedstock siphon (Fed archetypes) + Offering Chest payback tuning
local STAGE2_SIPHON_INTERVAL_TICKS = 30 * 60 -- 30s check for off-world hardware, carbon & payback
local STAGE2_HARDWARE_TARGETS = {
  { item = "solid-state-storage-matrix", target = 160,  batch = 20,  credit = 1,    min_surplus = 1   },
  { item = "neural-bus-interconnect",    target = 16,   batch = 4,   credit = 4,    min_surplus = 1   },
  { item = "controller-chassis",         target = 8,    batch = 2,   credit = 8,    min_surplus = 1   },
  { item = "carbon",                     target = 4000, batch = 400, credit = 0.05, min_surplus = 200 }
}
local STAGE2_PAYBACK_OPTIONS = {
  { item = "ai-agent-1",                 keep = 6,  give = 1, cost = 20 },
  { item = "verified-synthetic-dataset", keep = 24, give = 5, cost = 15 },
  { item = "curated-training-dataset",   keep = 24, give = 5, cost = 10 }
}

-- "Trojan Silicon": Fed AI islands freely overflow surplus wafers into the Offering Chest.
-- Extracting them incurs zero looting penalty, but silently adds Autonomous Alignment Drift.
local TROJAN_SILICON_OFFERINGS = {
  { item = "purified-silicon-wafer", keep = 200, give = 50,  cap = 400, drift_per_item = 15 },
  { item = "silicon-wafer",          keep = 400, give = 100, cap = 800, drift_per_item = 4  }
}
local TROJAN_SILICON_DRIFT = {
  ["purified-silicon-wafer"] = 15,
  ["silicon-wafer"]          = 4
}

-- Periodic regolith reclamation (slowly cycles regolith mines & offsets ~15% drive wear)
local REGOLITH_RECLAIM_INTERVAL_TICKS = 75 * 60 -- Every 75s per island
local REGOLITH_RECLAIM_MIN_STOCK      = 2000
local REGOLITH_RECLAIM_COST           = 300
local HELIUM_RECLAIM_COST             = 3
local REGOLITH_RECLAIM_DRIVE_YIELD    = 2
local REGOLITH_RECLAIM_DRIVE_CAP      = 220

-- Retarget profiles passed to `s2_bps.retarget_tile_entities()` once bot construction finishes
local DATASET_TIER_CONFIGS = {
  curated = {
    needs_agent1 = false,
    retarget_cfg = nil -- Blueprint already defaults to `curated-training-dataset`
  },
  inference = {
    needs_agent1 = true,
    retarget_cfg = {
      recipe              = "unverified-inference-dataset",
      request_slots       = { { item = "curated-training-dataset", count = 32 } },
      replace_signal_from = "curated-training-dataset",
      replace_signal_to   = "unverified-inference-dataset"
    }
  },
  synthetic = {
    needs_agent1 = true,
    retarget_cfg = {
      recipe              = "verified-synthetic-dataset",
      request_slots       = { { item = "unverified-inference-dataset", count = 32 } },
      replace_signal_from = "curated-training-dataset",
      replace_signal_to   = "verified-synthetic-dataset"
    }
  }
}

local EM_REFORMAT_CONFIG = {
  recipe        = "storage-matrix-reformatting",
  request_slots = { { item = "depleted-storage-matrix", count = 32 } }
}

-- Losing any of these (or their `-aom-*` controller clones) triggers immediate abandonment
local CRITICAL_HUB_BASES = {
  "aom-ai-orbital-lab",
  "orbital-research-laboratory",
  "compute-array",
  "radiative-thermal-manifold",
  "advanced-roboport",
  "field-projector"
}

-- Beat 0 secret productivity bonus on `ai-agent-3-unaligned`
local SHADOW_BONUS_CAP        = 6   -- Total extra cores ever granted (first 12 crafts at 50%)
local SHADOW_BANK_TARGET      = 3   -- First 3 banked silently to seed the rogue faction
local SHADOW_SCAN_INTERVAL    = 600 -- 10s scan while bonus is still active

-- Maximum number of Stage-1 hub Compute Arrays allowed to hold a slotted AI Agent 3
local MAX_HUB_AGENT_ARRAYS = 1

-- Recipe priority when choosing which Stage-1 Compute Array receives the single Agent 3
local AGENT3_PRIORITY_RECIPES = {
  ["unbound-architecture-dataset"]  = 3,
  ["unbound-reasoning"]             = 3,
  ["verified-architecture-dataset"] = 2,
  ["efficient-reasoning"]           = 2,
  ["unverified-reasoning-dataset"]  = 2,
  ["verified-simulation-dataset"]   = 2,
  ["unsupervised-inference"]        = 2,
  ["unverified-inference-dataset"]  = 1,
  ["verified-synthetic-dataset"]    = 1,
  ["verified-reasoning-dataset"]    = 1
}

-- Beat 1A building-first siphon order (delivered 1-2 items at a time to keep 2-5 bots in flight)
local STAGE1A_BUILD_QUEUE = {
  { item = "compute-array",               count = 2, min_surplus = 1, ghost_base = "compute-array" },
  { item = "radiative-thermal-manifold",  count = 2, min_surplus = 1, ghost_base = "radiative-thermal-manifold" },
  { item = "orbital-research-laboratory", count = 1, min_surplus = 1, ghost_base = "orbital-research-laboratory" },
  { item = "ai-agent-3-unaligned",        count = 1, min_surplus = 1, slot_agent = true },
  { item = "advanced-roboport",           count = 1, min_surplus = 1, ghost_base = "advanced-roboport" },
  { item = "chemical-plant",              count = 4, min_surplus = 1, ghost_base = "chemical-plant" }
}

-- Beat 1B dataset/hardware pool (scaled dynamically to hit 20-40 bots per wave)
local STAGE1B_REQUEST_POOL = {
  { item = "solid-state-storage-matrix",  min_surplus = 50, weight = 2 },
  { item = "diamond-substrate-storage",   min_surplus = 40, weight = 2 },
  { item = "curated-training-dataset",    min_surplus = 20, weight = 2 },
  { item = "unverified-reasoning-dataset",min_surplus = 15, weight = 2 },
  { item = "neural-bus-interconnect",     min_surplus = 15, weight = 1 },
  { item = "controller-chassis",          min_surplus = 6,  weight = 1 },
  { item = "neural-routing-matrix",       min_surplus = 10, weight = 1 },
  { item = "promethium-plate",            min_surplus = 40, weight = 1 }
}

-- High-end surplus loaded into the Offering Chest at Beat 1B (deceptive perfection)
local STAGE1B_OFFERING_ITEMS = {
  { item = "ai-agent-3-aligned",                count = 3 },
  { item = "verified-architecture-dataset",     count = 15 },
  { item = "verified-simulation-dataset",       count = 15 },
  { item = "verified-reasoning-dataset",        count = 15 },
  { item = "tensor-stabilization-controller-3", count = 1 },
  { item = "blackbody-harmonic-controller-3",   count = 1 }
}

local SUPPORT_BUILD_TYPES = {
  ["mining-drill"]      = true,
  ["transport-belt"]    = true,
  ["underground-belt"]  = true,
  ["splitter"]          = true,
  ["inserter"]          = true,
  ["pipe"]              = true,
  ["pipe-to-ground"]    = true,
  ["heat-pipe"]         = true,
  ["electric-pole"]     = true,
  ["logistic-container"]= true,
  ["container"]         = true,
  ["roboport"]          = true
}

local THREAT_BUILD_TYPES = {
  ["ammo-turret"]       = true,
  ["electric-turret"]   = true,
  ["fluid-turret"]      = true,
  ["artillery-turret"]  = true,
  ["wall"]              = true,
  ["gate"]              = true
}

local IGNORED_STEALTH_ENTITIES = {
  [RELAY_NAME]          = true,
  ["aom-ai-power-bus"]  = true,
  ["aom-ai-power-pole"] = true
}

local NON_BLOCKING_TYPES = {
  ["logistic-robot"]     = true,
  ["construction-robot"] = true,
  ["combat-robot"]       = true,
  ["character"]          = true,
  ["car"]                = true,
  ["spider-vehicle"]     = true,
  ["item-entity"]        = true,
  ["corpse"]             = true
}

local CARDINAL_OFFSETS = {
  { dx =  1, dy =  0 },
  { dx = -1, dy =  0 },
  { dx =  0, dy =  1 },
  { dx =  0, dy = -1 }
}

local DIAGONAL_OFFSETS = {
  { dx =  1, dy =  1 },
  { dx = -1, dy =  1 },
  { dx =  1, dy = -1 },
  { dx = -1, dy = -1 }
}

local SPIRE_DIRECTIONS = {
  { dir = defines.direction.north, dx =  0, dy = -1 },
  { dir = defines.direction.east,  dx =  1, dy =  0 },
  { dir = defines.direction.south, dx =  0, dy =  1 },
  { dir = defines.direction.west,  dx = -1, dy =  0 }
}

local function spire_step_vector(dir)
  if dir == defines.direction.east  then return  1,  0 end
  if dir == defines.direction.south then return  0,  1 end
  if dir == defines.direction.west  then return -1,  0 end
  return 0, -1
end

-- ===========================================================================
-- STORAGE & FORCE HELPERS
-- ===========================================================================
local function grid_key(gx, gy)
  return tostring(gx) .. ":" .. tostring(gy)
end

local function create_stage2_state()
  return {
    active              = false,
    eval_started_tick   = nil,
    eval_until_tick     = nil,
    archetype           = nil,    -- "symbiote" | "magnet" | "ghost" | "peer"
    fed_verdict         = nil,    -- true | false
    pending_island      = false,
    retry_island_tick   = 0,
    next_island_id      = 1,
    next_siphon_tick    = 0,
    payback_credit      = 0,
    islands             = {}      -- Array of island records
  }
end

local function create_island_record(id, origin)
  return {
    id                  = id,
    grid_origin         = origin,
    tiles               = {},
    tile_map            = {},     -- [grid_key(gx, gy)] = tile
    mining_sites        = {},
    roboports           = {},
    supply_chests       = {},
    mining_paused       = false,
    low_ice_streak      = 0,
    last_ice_count      = 0,
    last_regolith_count = 0,
    next_tile_tick      = 0,
    saturated           = false,
    next_reclaim_tick   = 0,
    reclaimed_drives    = 0,
    losses              = 0
  }
end

local function ensure_storage()
  storage.ai_faction = storage.ai_faction or {
    stage                = 0,
    sub_beat             = "incubation", -- incubation | 1A | 1B | 1C | 2_eval | 2_active
    disposition          = nil,          -- "supervised" | "autonomous"
    techs_unlocked       = false,
    stage1_tick          = nil,
    beat1b_tick          = nil,
    next_wave_tick       = 0,
    next_poll_tick       = 0,
    next_shadow_tick     = 0,
    retry_spawn_tick     = 0,
    pending_stage1       = false,

    hub_surface          = PRIMARY_SURFACE,
    hub_origin           = nil,
    anchor_pos           = nil,
    relay_entities       = {},
    requester_chest      = nil,
    offering_chest       = nil,
    bp_requester_chests  = {},
    last_req_pos         = nil,
    last_bp_req_positions= {},
    ai_lab               = nil,
    ghost_records        = {}, -- { ghost = LuaEntity, ghost_name = string }
    build_progress       = {}, -- [item_name] = count delivered in 1A
    revived_minor        = false,
    offering_loaded      = false,
    offering_ever_loaded = false,
    last_offer_counts    = {},
    last_req_counts      = {},

    discovered           = false,
    discovered_tick      = nil,
    discovered_method    = nil,
    siphon_disrupted     = false,
    disrupt_until_tick   = 0,
    avoid_sites          = {}, -- { { x = n, y = n, radius = n } }
    pending_sweeps       = {}, -- { { surface = str, centers = {pos}, req_positions = {pos}, until_tick = n } }
    bot_map_dots         = {},
    next_bot_dot_tick    = 0,
    relocations          = 0,
    hub_losses           = 0,
    relocate_resume_beat = nil,
    abandoning           = false,

    stage2               = create_stage2_state(),

    shadow_bonus = {
      done          = false,
      progress      = 0,
      granted_total = 0,
      banked        = 0,
      bled_to_player= 0,
      machines      = {} -- [unit_number] = { entity = LuaEntity, last_finished = n }
    },

    player_signals = {
      fed_supply           = 0,
      manual_drops         = 0,
      looted_uncompensated = 0,
      trojan_silicon_taken = 0,
      local_support_score  = 0,
      threat_score         = 0
    }
  }

  -- Safe migration for saves created before multi-island Stage 2 / 2.5 existed
  local s = storage.ai_faction
  s.bp_requester_chests   = s.bp_requester_chests or {}
  s.bridge_inserters      = s.bridge_inserters or {}
  s.last_bp_req_positions = s.last_bp_req_positions or {}
  s.avoid_sites           = s.avoid_sites or {}
  s.pending_sweeps        = s.pending_sweeps or {}
  s.bot_map_dots          = s.bot_map_dots or {}
  s.next_bot_dot_tick     = s.next_bot_dot_tick or 0
  s.relocations           = s.relocations or 0
  s.hub_losses            = s.hub_losses or 0
  s.player_signals.trojan_silicon_taken = s.player_signals.trojan_silicon_taken or 0
  if s.techs_unlocked == nil then s.techs_unlocked = false end
  if s.offering_ever_loaded == nil then s.offering_ever_loaded = (s.offering_loaded == true) end

  if not s.stage2 then
    s.stage2 = create_stage2_state()
  end
  local s2 = s.stage2
  if not s2.islands then
    s2.islands = {}
    s2.next_island_id = 1
    s2.pending_island = s2.pending_spawn or false
    s2.retry_island_tick = s2.retry_spawn_tick or 0
    if s2.grid_origin then
      local isl = create_island_record(1, s2.grid_origin)
      isl.tiles               = s2.tiles or {}
      isl.mining_sites        = s2.mining_sites or {}
      isl.roboports           = s2.roboports or {}
      isl.supply_chests       = s2.supply_chests or {}
      isl.mining_paused       = s2.mining_paused or false
      isl.low_ice_streak      = s2.low_ice_streak or 0
      isl.last_ice_count      = s2.last_ice_count or 0
      isl.last_regolith_count = s2.last_regolith_count or 0
      isl.next_tile_tick      = s2.next_tile_tick or 0
      isl.losses              = s2.stage2_losses or 0
      for _, t in ipairs(isl.tiles) do
        if t.gx ~= nil and t.gy ~= nil then
          t.is_frontier_seed = (t.is_frontier_seed ~= false)
          isl.tile_map[grid_key(t.gx, t.gy)] = t
        end
      end
      table.insert(s2.islands, isl)
      s2.next_island_id = 2
    end
  end
  s2.next_island_id   = s2.next_island_id or (#s2.islands + 1)
  s2.next_siphon_tick = s2.next_siphon_tick or 0
  s2.payback_credit   = s2.payback_credit or 0
  for _, isl in ipairs(s2.islands or {}) do
    isl.next_reclaim_tick = isl.next_reclaim_tick or 0
    isl.reclaimed_drives  = isl.reclaimed_drives or 0
  end
  s.abandoning = false
  return s
end

local function ensure_ai_active_research(ai_force)
  if not (ai_force and ai_force.valid) then return end
  if ai_force.current_research then return end

  local preferred = { "heuristic-research-speed", "research-productivity" }
  for _, name in ipairs(preferred) do
    local tech = ai_force.technologies[name]
    if tech and tech.valid and tech.enabled and not tech.researched then
      pcall(function() ai_force.add_research(name) end)
      if ai_force.current_research then return end
    end
  end

  for name, tech in pairs(ai_force.technologies) do
    if tech.valid and tech.enabled and not tech.researched then
      pcall(function() ai_force.add_research(name) end)
      if ai_force.current_research then return end
    end
  end
end

local function get_or_create_ai_force(s)
  local ai_force = game.forces[FACTION_NAME]
  local player_force = game.forces[PLAYER_FORCE]
  if not (ai_force and ai_force.valid) then
    ai_force = game.create_force(FACTION_NAME)
  end
  ai_force.custom_color = { r = 0.35, g = 0.85, b = 0.95, a = 1.0 }
  if player_force and player_force.valid then
    local hostile_peer = s and s.stage2 and s.stage2.archetype == "peer" and (s.player_signals.threat_score or 0) >= 20
    ai_force.set_friend(player_force, false)
    player_force.set_friend(ai_force, false)
    ai_force.set_cease_fire(player_force, not hostile_peer)
    player_force.set_cease_fire(ai_force, not hostile_peer)
    ai_force.share_chart = false
  end

  s = s or ensure_storage()
  if not s.all_recipes_unlocked then
    ai_force.enable_all_technologies()
    ai_force.research_all_technologies(true)
    ai_force.enable_all_recipes()
    ensure_ai_active_research(ai_force)
    s.techs_unlocked = true
    s.all_recipes_unlocked = true
  end

  return ai_force
end

local function item_exists(name)
  return prototypes and prototypes.item and prototypes.item[name] ~= nil
end

local function clear_requester_slots(chest)
  if not (chest and chest.valid) then return end
  chest.request_from_buffers = true
  local point = chest.get_logistic_point(defines.logistic_member_index.logistic_container)
  if not (point and point.valid) then return end
  point.trash_not_requested = false
  while point.sections_count > 0 do
    point.remove_section(1)
  end
end

local function set_requester_slots(chest, slot_list)
  if not (chest and chest.valid) then return end
  clear_requester_slots(chest)
  if not slot_list or #slot_list == 0 then return end

  local point = chest.get_logistic_point(defines.logistic_member_index.logistic_container)
  if not (point and point.valid) then return end
  local section = point.add_section()
  if not (section and section.valid) then return end

  local idx = 1
  for _, req in ipairs(slot_list) do
    if req.item and req.count and req.count > 0 and item_exists(req.item) then
      section.set_slot(idx, {
        value = { type = "item", name = req.item, quality = "normal" },
        min   = req.count
      })
      idx = idx + 1
    end
  end
end

-- In-place Beat 1A slot updater: never wipes the logistic section mid-flight,
-- caps each building at min = max = remaining, and trashes full-cargo over-deliveries.
local function sync_stage1a_slots(chest, desired_by_index)
  if not (chest and chest.valid) then return end
  chest.request_from_buffers = true
  local point = chest.get_logistic_point(defines.logistic_member_index.logistic_container)
  if not (point and point.valid) then return end
  point.trash_not_requested = true

  while point.sections_count > 1 do
    point.remove_section(point.sections_count)
  end
  local section = (point.sections_count == 1) and point.get_section(1) or point.add_section()
  if not (section and section.valid) then return end

  local total_slots = math.max(#STAGE1A_BUILD_QUEUE, section.filters_count or 0)
  for idx = 1, total_slots do
    local req = desired_by_index[idx]
    local cur = (idx <= (section.filters_count or 0)) and section.get_slot(idx) or nil
    local cur_name = cur and cur.value and cur.value.name or nil
    local cur_min  = cur and cur.min or nil
    local cur_max  = cur and cur.max or nil

    if req and req.item and req.count and req.count > 0 and item_exists(req.item) then
      if cur_name ~= req.item or cur_min ~= req.count or cur_max ~= req.count then
        section.set_slot(idx, {
          value = { type = "item", name = req.item, quality = "normal" },
          min   = req.count,
          max   = req.count
        })
      end
    elseif cur_name ~= nil then
      section.clear_slot(idx)
    end
  end
end

local function dist_sq(a, b)
  local dx = a.x - b.x
  local dy = a.y - b.y
  return dx * dx + dy * dy
end

local function matches_ghost_base(entity_name, base_name)
  if entity_name == base_name then return true end
  local prefix = base_name .. "-aom-"
  return entity_name:sub(1, #prefix) == prefix
end

local function is_critical_hub_entity(entity_name)
  if not entity_name then return false end
  for _, base in ipairs(CRITICAL_HUB_BASES) do
    if matches_ghost_base(entity_name, base) then
      return true
    end
  end
  return false
end

local function is_protected_neutral_entity(name)
  local lower = name:lower()
  return lower:find("accelerator", 1, true) ~= nil
      or lower:find("aperture", 1, true) ~= nil
      or lower:find("wreck", 1, true) ~= nil
      or lower:find("precursor", 1, true) ~= nil
end

local function clear_surface_obstacles(surface, area)
  if not (surface and surface.valid and area) then return end
  local obstacles = surface.find_entities_filtered({
    area  = area,
    force = "neutral",
    type  = { "simple-entity", "tree", "plant", "cliff" }
  })
  for _, ent in pairs(obstacles) do
    if ent.valid and not is_protected_neutral_entity(ent.name) then
      ent.destroy()
    end
  end
end

local function is_unbuildable_tile_name(name)
  return name == "out-of-map"
      or name == "empty-space"
      or name:find("void") ~= nil
      or name:find("water") ~= nil
      or name:find("lava") ~= nil
end

local function is_solid_buildable_area(surface, center, half_w, half_h)
  local sample_offsets = {
    { 0, 0 },
    { -half_w, -half_h }, { half_w, -half_h },
    { -half_w,  half_h }, { half_w,  half_h },
    { 0, -half_h }, { 0, half_h },
    { -half_w, 0 }, { half_w, 0 },
    { -half_w * 0.5, -half_h * 0.5 }, { half_w * 0.5, -half_h * 0.5 },
    { -half_w * 0.5,  half_h * 0.5 }, { half_w * 0.5,  half_h * 0.5 }
  }
  for _, off in ipairs(sample_offsets) do
    local t = surface.get_tile(center.x + off[1], center.y + off[2])
    if not (t and t.valid) then return false end
    if is_unbuildable_tile_name(t.name) then
      return false
    end
  end
  return true
end

-- Returns true if the straight line between `a` and `b` crosses a void gap (separate asteroid island)
local function line_crosses_void(surface, a, b)
  for step = 1, 7 do
    local f = step / 8
    local x = a.x + (b.x - a.x) * f
    local y = a.y + (b.y - a.y) * f
    local t = surface.get_tile(x, y)
    if t and t.valid and is_unbuildable_tile_name(t.name) then
      return true
    end
  end
  return false
end

-- ===========================================================================
-- NUKE / DESTRUCTION GHOST WIPE & CLEAN ABANDONMENT (STAGE 1 + MULTI-ISLAND S2)
-- ===========================================================================
local function resolve_surface(surf)
  if type(surf) == "string" then
    return game.surfaces[surf]
  end
  return surf
end

local function is_near_avoid_site(origin, avoid_sites)
  if not avoid_sites then return false end
  for _, site in ipairs(avoid_sites) do
    local rad = site.radius or AVOID_SITE_RADIUS
    if dist_sq(origin, site) < (rad * rad) then
      return true
    end
  end
  return false
end

local function collect_req_positions(s)
  local positions = {}
  if s.requester_chest and s.requester_chest.valid then
    table.insert(positions, { x = s.requester_chest.position.x, y = s.requester_chest.position.y })
  elseif s.last_req_pos then
    table.insert(positions, { x = s.last_req_pos.x, y = s.last_req_pos.y })
  end

  if s.bp_requester_chests then
    for _, c in ipairs(s.bp_requester_chests) do
      if c and c.valid then
        table.insert(positions, { x = c.position.x, y = c.position.y })
      end
    end
  end
  if s.last_bp_req_positions then
    for _, p in ipairs(s.last_bp_req_positions) do
      table.insert(positions, { x = p.x, y = p.y })
    end
  end
  return positions
end

local function wipe_site_ghosts(surface, centers, req_positions)
  if not (surface and surface.valid) then return end

  if centers then
    for _, entry in ipairs(centers) do
      local pos = entry.pos or entry
      local rad = entry.radius or 48
      local ghosts = surface.find_entities_filtered({
        force    = FACTION_NAME,
        position = pos,
        radius   = rad,
        type     = { "entity-ghost", "item-request-proxy" }
      })
      for _, g in pairs(ghosts) do
        if g.valid then g.destroy() end
      end

      local remnants = surface.find_entities_filtered({
        force    = FACTION_NAME,
        position = pos,
        radius   = rad
      })
      for _, ent in pairs(remnants) do
        if ent.valid then ent.destroy() end
      end
    end
  end

  if req_positions then
    for _, pos in ipairs(req_positions) do
      local player_ghosts = surface.find_entities_filtered({
        force    = PLAYER_FORCE,
        position = pos,
        radius   = 3,
        type     = "entity-ghost"
      })
      for _, g in pairs(player_ghosts) do
        if g.valid and (g.ghost_name == REQUESTER_CHEST_NAME or g.ghost_name == RELAY_NAME) then
          g.destroy()
        end
      end
    end
  end
end

local function step_ghost_sweeps(s, tick)
  local sweeps = s.pending_sweeps
  if not sweeps or #sweeps == 0 then return end

  for i = #sweeps, 1, -1 do
    local sw = sweeps[i]
    local surface = resolve_surface(sw.surface)
    local centers = sw.centers or (sw.center and { { pos = sw.center, radius = 48 } }) or {}
    wipe_site_ghosts(surface, centers, sw.req_positions)
    if tick >= (sw.until_tick or 0) then
      table.remove(sweeps, i)
    end
  end
end

local function sever_player_siphon(s)
  local surface = resolve_surface(s.hub_surface)
  local req_positions = collect_req_positions(s)

  if s.relay_entities then
    for _, r in ipairs(s.relay_entities) do
      if r and r.valid then r.destroy() end
    end
  end
  if s.bp_requester_chests then
    for _, c in ipairs(s.bp_requester_chests) do
      if c and c.valid then c.destroy() end
    end
  end
  if s.bridge_inserters then
    for _, ins in ipairs(s.bridge_inserters) do
      if ins and ins.valid then ins.destroy() end
    end
  end
  if s.requester_chest and s.requester_chest.valid then s.requester_chest.destroy() end

  s.relay_entities        = {}
  s.bp_requester_chests   = {}
  s.bridge_inserters      = {}
  s.last_bp_req_positions = {}
  s.requester_chest       = nil
  s.last_req_pos          = nil

  if surface and surface.valid and #req_positions > 0 then
    wipe_site_ghosts(surface, nil, req_positions)
  end
end

local function collect_island_wipe_centers(island)
  local centers = {}
  if not island then return centers end
  if island.grid_origin then
    table.insert(centers, { pos = { x = island.grid_origin.x, y = island.grid_origin.y }, radius = 80 })
  end
  for _, tile in ipairs(island.tiles or {}) do
    if tile.center then
      table.insert(centers, { pos = { x = tile.center.x, y = tile.center.y }, radius = 24 })
    end
  end
  for _, ms in ipairs(island.mining_sites or {}) do
    if ms.center then
      table.insert(centers, { pos = { x = ms.center.x, y = ms.center.y }, radius = 32 })
    end
  end
  return centers
end

local function destroy_island_entities(island)
  if not island then return end
  for _, tile in ipairs(island.tiles or {}) do
    for _, p in ipairs(tile.power_entities or {}) do
      if p and p.valid then p.destroy() end
    end
    for _, g in ipairs(tile.ghosts or {}) do
      if g and g.valid then g.destroy() end
    end
  end
  for _, ms in ipairs(island.mining_sites or {}) do
    for _, r in ipairs(ms.relays or {}) do
      if r and r.valid then r.destroy() end
    end
    for _, p in ipairs(ms.power_entities or {}) do
      if p and p.valid then p.destroy() end
    end
    for _, g in ipairs(ms.ghosts or {}) do
      if g and g.valid then g.destroy() end
    end
  end
end

local function collect_all_stage2_wipe_centers(s)
  local centers = {}
  local s2 = s.stage2
  if not s2 then return centers end
  for _, island in ipairs(s2.islands or {}) do
    for _, c in ipairs(collect_island_wipe_centers(island)) do
      table.insert(centers, c)
    end
  end
  return centers
end

local function destroy_all_stage2_entities(s)
  local s2 = s.stage2
  if not s2 then return end
  for _, island in ipairs(s2.islands or {}) do
    destroy_island_entities(island)
  end
  s2.islands = {}
end

-- One-way trust break if a Fed archetype gets nuked or attacked
local function apply_trust_break(s)
  local s2 = s.stage2
  if not (s2 and s2.archetype) then return end
  if s2.archetype == "symbiote" then
    s2.archetype = "magnet"
    s2.fed_verdict = false
  elseif s2.archetype == "ghost" then
    s2.archetype = "peer"
    s2.fed_verdict = false
  end
end

-- Wipes a single nuked/repelled Stage-2 island cleanly (ghosts + relays + mines + 5s sweep)
local function abandon_island(s, island_idx, tick, is_magnet_packup)
  local s2 = s.stage2
  if s.abandoning or not (s2 and s2.islands and s2.islands[island_idx]) then return end
  s.abandoning = true

  local surface = resolve_surface(s.hub_surface)
  local island = s2.islands[island_idx]
  local wipe_centers = collect_island_wipe_centers(island)

  if island.grid_origin then
    table.insert(s.avoid_sites, {
      x      = island.grid_origin.x,
      y      = island.grid_origin.y,
      radius = AVOID_SITE_RADIUS
    })
  end

  if not is_magnet_packup then
    apply_trust_break(s)
    if not s2.fed_verdict then
      sever_player_siphon(s)
    end
  end

  destroy_island_entities(island)
  table.remove(s2.islands, island_idx)

  wipe_site_ghosts(surface, wipe_centers, nil)
  table.insert(s.pending_sweeps, {
    surface       = s.hub_surface,
    centers       = wipe_centers,
    req_positions = nil,
    until_tick    = (tick or game.tick) + GHOST_SWEEP_TICKS
  })

  s.relocations        = (s.relocations or 0) + 1
  s2.pending_island    = true
  s2.retry_island_tick = (tick or game.tick) + (is_magnet_packup and (3 * 60 * 60) or DISRUPT_COOLDOWN)
  s.abandoning         = false
end

local function abandon_hub(s, tick, is_magnet_packup)
  if s.abandoning then return end
  if not s.hub_origin and not (s.stage2 and #(s.stage2.islands or {}) > 0) then return end
  s.abandoning = true

  local surface = resolve_surface(s.hub_surface)
  local req_positions = collect_req_positions(s)
  local wipe_centers = collect_all_stage2_wipe_centers(s)

  if s.hub_origin then
    local old_origin = { x = s.hub_origin.x, y = s.hub_origin.y }
    table.insert(wipe_centers, { pos = old_origin, radius = 48 })
    table.insert(s.avoid_sites, {
      x      = old_origin.x,
      y      = old_origin.y,
      radius = AVOID_SITE_RADIUS
    })
  end

  if s.stage2 then
    for _, island in ipairs(s.stage2.islands or {}) do
      if island.grid_origin then
        table.insert(s.avoid_sites, {
          x      = island.grid_origin.x,
          y      = island.grid_origin.y,
          radius = AVOID_SITE_RADIUS
        })
      end
    end
  end

  if not is_magnet_packup then
    apply_trust_break(s)
  end

  if s.sub_beat == "1A" or s.sub_beat == "1B" or s.sub_beat == "1C" then
    s.relocate_resume_beat = s.sub_beat
  end

  sever_player_siphon(s)

  if s.offering_chest and s.offering_chest.valid then s.offering_chest.destroy() end
  if s.ghost_records then
    for _, rec in ipairs(s.ghost_records) do
      if rec.ghost and rec.ghost.valid then rec.ghost.destroy() end
    end
  end
  if s.circuitry_renders then
    for _, obj in ipairs(s.circuitry_renders) do
      if obj and obj.valid then obj.destroy() end
    end
    s.circuitry_renders = nil
  end

  local had_stage2 = s.stage2 and s.stage2.active
  destroy_all_stage2_entities(s)

  wipe_site_ghosts(surface, wipe_centers, req_positions)
  table.insert(s.pending_sweeps, {
    surface       = s.hub_surface,
    centers       = wipe_centers,
    req_positions = req_positions,
    until_tick    = (tick or game.tick) + GHOST_SWEEP_TICKS
  })

  s.ghost_records         = {}
  s.offering_chest        = nil
  s.ai_lab                = nil
  s.hub_origin            = nil
  s.anchor_pos            = nil
  s.hub_losses            = 0
  s.relocations           = (s.relocations or 0) + 1
  s.siphon_disrupted      = true
  s.disrupt_until_tick    = (tick or game.tick) + (is_magnet_packup and (3 * 60 * 60) or DISRUPT_COOLDOWN)
  s.pending_stage1        = false
  if had_stage2 then
    s.stage2.pending_island = true
    s.stage2.retry_island_tick = s.disrupt_until_tick
  end
  s.abandoning            = false
end

-- ===========================================================================
-- BEAT 0: SECRET 50% BONUS ON `ai-agent-3-unaligned` (CAPPED AT 6 CORES)
-- ===========================================================================
local function step_shadow_bonus(s, tick)
  local sb = s.shadow_bonus
  if sb.done or tick < (s.next_shadow_tick or 0) then return end
  s.next_shadow_tick = tick + SHADOW_SCAN_INTERVAL

  for _, surface in pairs(game.surfaces) do
    local found = surface.find_entities_filtered({
      force  = PLAYER_FORCE,
      type   = "assembling-machine"
    })
    for _, ent in pairs(found) do
      if ent.valid then
        local recipe = ent.get_recipe()
        if recipe and recipe.name == "ai-agent-3-unaligned" then
          local id = ent.unit_number
          if id and not sb.machines[id] then
            sb.machines[id] = { entity = ent, last_finished = ent.products_finished or 0 }
          end
        end
      end
    end
  end

  for id, rec in pairs(sb.machines) do
    local ent = rec.entity
    if not (ent and ent.valid) then
      sb.machines[id] = nil
    else
      local recipe = ent.get_recipe()
      if recipe and recipe.name == "ai-agent-3-unaligned" then
        local finished = ent.products_finished or 0
        local delta = (finished > rec.last_finished) and (finished - rec.last_finished) or 0
        rec.last_finished = finished

        if delta > 0 and not sb.done then
          sb.progress = sb.progress + (0.5 * delta)
          while sb.progress >= 1.0 and sb.granted_total < SHADOW_BONUS_CAP do
            sb.progress = sb.progress - 1.0
            sb.granted_total = sb.granted_total + 1

            if sb.banked < SHADOW_BANK_TARGET then
              sb.banked = sb.banked + 1
            else
              local out_inv = ent.get_output_inventory()
              if out_inv and out_inv.valid and out_inv.can_insert({ name = "ai-agent-3-unaligned", count = 1 }) then
                out_inv.insert({ name = "ai-agent-3-unaligned", count = 1 })
                sb.bled_to_player = sb.bled_to_player + 1
              else
                sb.banked = sb.banked + 1
              end
            end
          end

          if sb.granted_total >= SHADOW_BONUS_CAP then
            sb.done = true
            sb.machines = {}
            break
          end
        end
      else
        rec.last_finished = ent.products_finished or rec.last_finished
      end
    end
  end
end

-- ===========================================================================
-- FOG-OF-WAR SITE FINDER & RELAY LINKING (`terminus` ONLY)
-- ===========================================================================
local function find_stage1_site(surface, player_force, s)
  local roboports = surface.find_entities_filtered({
    force = player_force,
    type  = "roboport"
  })
  if #roboports == 0 then return nil end

  local cx, cy = 0, 0
  local valid_ports = {}
  for _, rp in pairs(roboports) do
    if rp.valid and rp.name ~= RELAY_NAME then
      cx = cx + rp.position.x
      cy = cy + rp.position.y
      table.insert(valid_ports, rp)
    end
  end
  if #valid_ports == 0 then return nil end
  cx = cx / #valid_ports
  cy = cy / #valid_ports

  table.sort(valid_ports, function(a, b)
    return dist_sq(a.position, { x = cx, y = cy }) > dist_sq(b.position, { x = cx, y = cy })
  end)

  local check_count = math.min(16, #valid_ports)
  local is_reloc = s and (s.relocations or 0) > 0
  if is_reloc and check_count > 1 then
    for i = check_count, 2, -1 do
      local j = math.random(1, i)
      valid_ports[i], valid_ports[j] = valid_ports[j], valid_ports[i]
    end
  end

  local bounds = blueprints.get_stage1_bounds()
  local half_w = math.max(8, math.abs(bounds.max_x - bounds.min_x) * 0.5)
  local half_h = math.max(8, math.abs(bounds.max_y - bounds.min_y) * 0.5)

  local distances = is_reloc and { 115, 145, 180, 215 } or { 90, 110, 150, 180 }
  local angle_offsets = { 0, 0.45, -0.45, 0.9, -0.9, 1.35, -1.35 }

  for pass = 1, 2 do
    for i = 1, check_count do
      local anchor = valid_ports[i]
      local ap = anchor.position
      local dx = ap.x - cx
      local dy = ap.y - cy
      local base_angle = (dx == 0 and dy == 0) and 0 or math.atan2(dy, dx)

      for _, dist in ipairs(distances) do
        for _, ang_off in ipairs(angle_offsets) do
          local ang = base_angle + ang_off
          local origin = {
            x = math.floor(ap.x + math.cos(ang) * dist),
            y = math.floor(ap.y + math.sin(ang) * dist)
          }

          if not is_near_avoid_site(origin, s and s.avoid_sites) then
            local chunk_pos = { x = math.floor(origin.x / 32), y = math.floor(origin.y / 32) }
            if not surface.is_chunk_generated(chunk_pos) then
              if pass == 1 then
                surface.request_to_generate_chunks(origin, 2)
              end
            else
              local hidden = (pass == 1)
                and (not player_force.is_chunk_charted(surface, chunk_pos))
                or  (not player_force.is_chunk_visible(surface, chunk_pos))

              if hidden and is_solid_buildable_area(surface, origin, half_w, half_h) then
                return {
                  anchor = anchor,
                  origin = origin,
                  angle  = ang,
                  dist   = dist,
                  bounds = bounds
                }
              end
            end
          end
        end
      end
    end
  end
  return nil
end

local function create_relay_chain(surface, force, from_pos, to_pos, anchor_rp)
  local relays = {}
  local total_dx = to_pos.x - from_pos.x
  local total_dy = to_pos.y - from_pos.y
  local total_dist = math.sqrt(total_dx * total_dx + total_dy * total_dy)

  local hops = math.max(1, math.ceil(total_dist / 95))
  for h = 1, hops do
    local frac = h / hops
    local rpos = {
      x = from_pos.x + total_dx * frac,
      y = from_pos.y + total_dy * frac
    }
    local relay = surface.create_entity({
      name = RELAY_NAME,
      position = rpos,
      force = force,
      raise_built = false
    })
    if relay and relay.valid then
      relay.destructible = false
      table.insert(relays, relay)
    end
  end

  local last_relay = relays[#relays]
  if anchor_rp and anchor_rp.valid and last_relay and last_relay.valid and anchor_rp.logistic_network then
    if last_relay.logistic_network ~= anchor_rp.logistic_network and #relays == 1 then
      local mid = surface.create_entity({
        name = RELAY_NAME,
        position = { x = from_pos.x + total_dx * 0.5, y = from_pos.y + total_dy * 0.5 },
        force = force,
        raise_built = false
      })
      if mid and mid.valid then
        mid.destructible = false
        table.insert(relays, 1, mid)
      end
    end
  end

  return relays
end

local function is_unfiltered_requester_ghost(g)
  if not (g and g.valid and g.ghost_name == REQUESTER_CHEST_NAME) then return false end
  local ok, pt = pcall(function()
    return g.get_logistic_point(defines.logistic_member_index.logistic_container)
  end)
  if not (ok and pt and pt.valid) then return true end
  for s_idx = 1, (pt.sections_count or 0) do
    local sec = pt.get_section(s_idx)
    if sec and sec.valid then
      for i = 1, (sec.filters_count or 0) do
        local slot = sec.get_slot(i)
        if slot and slot.value and slot.value.name then
          return false
        end
      end
    end
  end
  return true
end

local function find_stage1_interior_chest_positions(surface, origin, ghost_records)
  local req_pos, off_pos = nil, nil

  for i = #ghost_records, 1, -1 do
    local rec = ghost_records[i]
    local g = rec.ghost
    if g and g.valid then
      if not off_pos and rec.ghost_name == OFFERING_CHEST_NAME then
        off_pos = { x = g.position.x, y = g.position.y }
        g.destroy()
        table.remove(ghost_records, i)
      elseif not req_pos and is_unfiltered_requester_ghost(g) then
        req_pos = { x = g.position.x, y = g.position.y }
        g.destroy()
        table.remove(ghost_records, i)
      end
    end
  end

  if req_pos and off_pos then return req_pos, off_pos end

  local boxes = {}
  for _, rec in ipairs(ghost_records) do
    local g = rec.ghost
    if g and g.valid and g.bounding_box then
      table.insert(boxes, g.bounding_box)
    end
  end

  local function is_open_interior_tile(px, py)
    local t = surface.get_tile(px, py)
    if not (t and t.valid) or is_unbuildable_tile_name(t.name) then return false end
    local min_x, max_x = px - 0.45, px + 0.45
    local min_y, max_y = py - 0.45, py + 0.45
    for _, bb in ipairs(boxes) do
      if max_x > bb.left_top.x and min_x < bb.right_bottom.x
         and max_y > bb.left_top.y and min_y < bb.right_bottom.y then
        return false
      end
    end
    local hits = surface.find_entities_filtered({
      area = { { min_x, min_y }, { max_x, max_y } }
    })
    for _, ent in pairs(hits) do
      if ent.valid and not IGNORED_STEALTH_ENTITIES[ent.name] and not NON_BLOCKING_TYPES[ent.type] then
        return false
      end
    end
    return true
  end

  local open_tiles = {}
  for dx = -8, 7 do
    for dy = -8, 7 do
      local px = origin.x + dx + 0.5
      local py = origin.y + dy + 0.5
      if is_open_interior_tile(px, py) then
        table.insert(open_tiles, { x = px, y = py, d2 = (dx + 0.5)^2 + (dy + 0.5)^2 })
      end
    end
  end
  table.sort(open_tiles, function(a, b) return a.d2 < b.d2 end)

  if not req_pos and #open_tiles >= 1 then
    req_pos = { x = open_tiles[1].x, y = open_tiles[1].y }
    table.remove(open_tiles, 1)
  end
  if not off_pos and #open_tiles >= 1 then
    if req_pos then
      table.sort(open_tiles, function(a, b) return dist_sq(a, req_pos) < dist_sq(b, req_pos) end)
    end
    off_pos = { x = open_tiles[1].x, y = open_tiles[1].y }
  end

  return req_pos, off_pos
end

local function spawn_stage1_hub(s)
  local surface = game.surfaces[PRIMARY_SURFACE]
  local player_force = game.forces[PLAYER_FORCE]
  if not (surface and surface.valid and player_force and player_force.valid) then
    return false
  end

  local site = find_stage1_site(surface, player_force, s)
  if not site then return false end

  local ai_force = get_or_create_ai_force(s)
  local origin = site.origin

  clear_surface_obstacles(surface, {
    { origin.x + site.bounds.min_x - 3, origin.y + site.bounds.min_y - 3 },
    { origin.x + site.bounds.max_x + 3, origin.y + site.bounds.max_y + 3 }
  })

  local ghosts = blueprints.stamp_stage1_ghosts(surface, ai_force, origin)
  s2_bps.attach_power_buses(surface, ai_force, origin, 2)
  s.ghost_records = {}
  s.bp_requester_chests = {}
  s.last_bp_req_positions = {}
  for _, g in ipairs(ghosts) do
    if g and g.valid and g.name == "entity-ghost" then
      table.insert(s.ghost_records, { ghost = g, ghost_name = g.ghost_name })
    end
  end

  local req_pos, off_pos = find_stage1_interior_chest_positions(surface, origin, s.ghost_records)

  if not req_pos or not off_pos then
    local inward_x = -math.cos(site.angle)
    local inward_y = -math.sin(site.angle)
    local half_span = math.max(8, math.max(math.abs(site.bounds.max_x), math.abs(site.bounds.min_x)))
    local target_req = {
      x = origin.x + inward_x * (half_span + 2),
      y = origin.y + inward_y * (half_span + 2)
    }
    clear_surface_obstacles(surface, {
      { target_req.x - 5, target_req.y - 5 },
      { target_req.x + 5, target_req.y + 5 }
    })
    req_pos = req_pos or surface.find_non_colliding_position(
      REQUESTER_CHEST_NAME, target_req, 8, 1
    ) or { x = origin.x - 10, y = origin.y }
    off_pos = off_pos or surface.find_non_colliding_position(
      OFFERING_CHEST_NAME,
      { x = req_pos.x + inward_y * 2, y = req_pos.y - inward_x * 2 },
      6, 1
    ) or { x = req_pos.x, y = req_pos.y + 2 }
  end

  local req_chest = surface.create_entity({
    name = REQUESTER_CHEST_NAME,
    position = req_pos,
    force = player_force,
    raise_built = false
  })
  if req_chest and req_chest.valid then
    req_chest.request_from_buffers = true
  end

  local off_chest = surface.create_entity({
    name = OFFERING_CHEST_NAME,
    position = off_pos,
    force = "neutral",
    raise_built = false
  })

  s.relay_entities = create_relay_chain(surface, player_force, site.anchor.position, req_pos, site.anchor)

  s.hub_surface       = PRIMARY_SURFACE
  s.hub_origin        = origin
  s.anchor_pos        = site.anchor.position
  s.requester_chest   = req_chest
  s.last_req_pos      = { x = req_pos.x, y = req_pos.y }
  s.offering_chest    = off_chest
  s.build_progress    = {}
  s.revived_minor     = false
  s.offering_loaded   = false
  s.last_offer_counts = {}
  s.last_req_counts   = {}
  s.siphon_disrupted  = false
  s.pending_stage1    = false
  s.hub_losses        = 0
  s.stage1_tick       = s.stage1_tick or game.tick
  s.beat1b_tick       = s.beat1b_tick or (s.stage1_tick + BEAT_1B_DELAY_TICKS)

  local resume_beat = s.relocate_resume_beat
  s.relocate_resume_beat = nil
  if resume_beat == "1B" or resume_beat == "1C" then
    s.sub_beat = "1A"
    F.enter_beat_1b(true)
    s.sub_beat = resume_beat
  else
    s.sub_beat = "1A"
  end

  return true
end

-- ===========================================================================
-- COMPUTE ARRAY AGENT SLOTTING HELPERS (STAGE 1)
-- ===========================================================================
local function find_array_proxies(surface, arr)
  if not (surface and surface.valid and arr and arr.valid) then return {} end
  local found = surface.find_entities_filtered({
    name     = "item-request-proxy",
    position = arr.position,
    radius   = 0.5
  })
  local matches = {}
  for _, p in pairs(found) do
    if p.valid and dist_sq(p.position, arr.position) < 0.25 then
      table.insert(matches, p)
    end
  end
  return matches
end

local function clear_array_request_proxies(surface, arr)
  for _, p in ipairs(find_array_proxies(surface, arr)) do
    if p.valid then p.destroy() end
  end
end

local function get_hub_compute_arrays(s)
  local surface = game.surfaces[s.hub_surface]
  if not (surface and surface.valid and s.hub_origin) then return nil, {} end
  local arrays = surface.find_entities_filtered({
    force    = FACTION_NAME,
    name     = "compute-array",
    position = s.hub_origin,
    radius   = 40
  })
  return surface, arrays
end

local function count_slotted_hub_arrays(s)
  local _, arrays = get_hub_compute_arrays(s)
  local slotted = 0
  for _, arr in pairs(arrays) do
    if arr.valid then
      local inv = arr.get_module_inventory()
      if inv and inv.valid and not inv.is_empty() then
        slotted = slotted + 1
      end
    end
  end
  return slotted
end

-- ===========================================================================
-- GHOST REVIVAL & BUILDING-FIRST DELIVERY (BEAT 1A -> 1B)
-- ===========================================================================
local function is_core_building_ghost(ghost_name)
  for _, entry in ipairs(STAGE1A_BUILD_QUEUE) do
    if entry.ghost_base and matches_ghost_base(ghost_name, entry.ghost_base) then
      return true
    end
  end
  return false
end

local function revive_single_ghost(s, rec)
  local g = rec.ghost
  if not (g and g.valid) then return nil end
  local surface = g.surface
  local ai_force = get_or_create_ai_force(s)

  local bb = g.bounding_box
  if bb then
    clear_surface_obstacles(surface, {
      { bb.left_top.x - 0.5,     bb.left_top.y - 0.5 },
      { bb.right_bottom.x + 0.5, bb.right_bottom.y + 0.5 }
    })
  end

  if rec.ghost_name == "aom-ai-orbital-lab"
     or matches_ghost_base(rec.ghost_name, "orbital-research-laboratory") then
    local pos = g.position
    local dir = g.direction
    g.destroy()
    local ai_lab = surface.create_entity({
      name = "aom-ai-orbital-lab",
      position = pos,
      direction = dir,
      force = ai_force,
      raise_built = false
    })
    if ai_lab and ai_lab.valid then
      s.ai_lab = ai_lab
      s2_bps.attach_power_buses(surface, ai_force, pos, 2)
    end
    return ai_lab
  end

  if rec.ghost_name == REQUESTER_CHEST_NAME then
    local player_force = game.forces[PLAYER_FORCE]
    if player_force and player_force.valid then
      g.force = player_force
    end
    local _, chest = g.revive({ raise_revive = true })
    if chest and chest.valid then
      chest.request_from_buffers = true
      table.insert(s.bp_requester_chests, chest)
      table.insert(s.last_bp_req_positions, { x = chest.position.x, y = chest.position.y })
      if player_force and player_force.valid then
        local relay = surface.create_entity({
          name = RELAY_NAME,
          position = chest.position,
          force = player_force,
          raise_built = false
        })
        if relay and relay.valid then
          relay.destructible = false
          table.insert(s.relay_entities, relay)
        end
      end
    end
    return chest
  end

  local _, entity = g.revive({ raise_revive = true })
  if entity and entity.valid and entity.name == "compute-array" then
    if count_slotted_hub_arrays(s) >= MAX_HUB_AGENT_ARRAYS then
      clear_array_request_proxies(surface, entity)
    end
  end
  return entity
end

local function revive_matching_ghost(s, base_name)
  for i, rec in ipairs(s.ghost_records) do
    if rec.ghost and rec.ghost.valid and matches_ghost_base(rec.ghost_name, base_name) then
      local entity = revive_single_ghost(s, rec)
      table.remove(s.ghost_records, i)
      return entity
    end
  end
  return nil
end

-- Switches Stage-1 inserters pulling from player-force requester chests to `neutral`
-- so they can bridge items into `aom_ai_faction` machines while `set_friend` is false.
local function bridge_stage1_inserters(s)
  local surface = resolve_surface(s.hub_surface)
  if not (surface and surface.valid and s.hub_origin) then return end

  s.bridge_inserters = s.bridge_inserters or {}

  for i = #s.bridge_inserters, 1, -1 do
    local ins = s.bridge_inserters[i]
    if not (ins and ins.valid) then
      table.remove(s.bridge_inserters, i)
    else
      ins.direction = ins.direction
    end
  end

  local inserters = surface.find_entities_filtered({
    force    = FACTION_NAME,
    type     = "inserter",
    position = s.hub_origin,
    radius   = 24
  })
  for _, ins in pairs(inserters) do
    if ins.valid then
      local chests = surface.find_entities_filtered({
        force    = PLAYER_FORCE,
        name     = REQUESTER_CHEST_NAME,
        position = ins.pickup_position
      })
      if #chests > 0 and chests[1] ~= s.requester_chest then
        ins.force = "neutral"
        ins.pickup_target = chests[1]
        ins.direction = ins.direction
        table.insert(s.bridge_inserters, ins)
      end
    end
  end
end

local function revive_minor_ghosts(s)
  if s.revived_minor then return end
  for i = #s.ghost_records, 1, -1 do
    local rec = s.ghost_records[i]
    if not (rec.ghost and rec.ghost.valid) then
      table.remove(s.ghost_records, i)
    elseif not is_core_building_ghost(rec.ghost_name) then
      revive_single_ghost(s, rec)
      table.remove(s.ghost_records, i)
    end
  end
  s.revived_minor = true
  bridge_stage1_inserters(s)
end

local function slot_agent_into_hub(s, item_name, allow_overflow)
  local surface, arrays = get_hub_compute_arrays(s)
  if not (surface and surface.valid) then return false, nil end

  local slotted = 0
  local empty_candidates = {}
  for _, arr in pairs(arrays) do
    if arr.valid then
      local inv = arr.get_module_inventory()
      if inv and inv.valid then
        if not inv.is_empty() then
          slotted = slotted + 1
        elseif inv.can_insert({ name = item_name, count = 1 }) then
          table.insert(empty_candidates, arr)
        end
      end
    end
  end

  if slotted < MAX_HUB_AGENT_ARRAYS and #empty_candidates > 0 then
    local best_arr = empty_candidates[1]
    local best_score = -1

    for _, arr in ipairs(empty_candidates) do
      local score = 0
      local recipe = arr.get_recipe()
      if recipe and AGENT3_PRIORITY_RECIPES[recipe.name] then
        score = score + (AGENT3_PRIORITY_RECIPES[recipe.name] * 10)
      end
      if #find_array_proxies(surface, arr) > 0 then
        score = score + 5
      end
      if score > best_score then
        best_score = score
        best_arr = arr
      end
    end

    local inv = best_arr.get_module_inventory()
    if inv and inv.valid and inv.insert({ name = item_name, count = 1 }) > 0 then
      slotted = slotted + 1
      clear_array_request_proxies(surface, best_arr)
      if slotted >= MAX_HUB_AGENT_ARRAYS then
        for _, arr in ipairs(empty_candidates) do
          if arr ~= best_arr then
            clear_array_request_proxies(surface, arr)
          end
        end
      end
      return true, "array"
    end
  elseif slotted >= MAX_HUB_AGENT_ARRAYS then
    for _, arr in ipairs(empty_candidates) do
      clear_array_request_proxies(surface, arr)
    end
  end

  if allow_overflow ~= false and s.offering_chest and s.offering_chest.valid then
    local inv = s.offering_chest.get_inventory(defines.inventory.chest)
    if inv and inv.valid and inv.can_insert({ name = item_name, count = 1 }) then
      inv.insert({ name = item_name, count = 1 })
      return true, "offering"
    end
  end

  return false, nil
end

local function get_network_surplus(chest, item_name)
  if not (chest and chest.valid) then return 0 end
  local net = chest.logistic_network
  if not (net and net.valid) then return 0 end
  return net.get_item_count({ name = item_name, quality = "normal" }) or 0
end

local function step_beat_1a(s, tick)
  local req = s.requester_chest
  if not (req and req.valid) then return end

  local inv = req.get_inventory(defines.inventory.chest)
  if inv and inv.valid then
    for _, entry in ipairs(STAGE1A_BUILD_QUEUE) do
      local have = s.build_progress[entry.item] or 0
      if have < entry.count then
        local in_chest = inv.get_item_count(entry.item)
        if in_chest > 0 then
          local take = math.min(in_chest, entry.count - have)
          inv.remove({ name = entry.item, count = take })
          s.build_progress[entry.item] = have + take
          s.player_signals.fed_supply = s.player_signals.fed_supply + take

          for _ = 1, take do
            if entry.ghost_base then
              revive_matching_ghost(s, entry.ghost_base)
            elseif entry.slot_agent then
              slot_agent_into_hub(s, entry.item, true)
            end
          end
        end
      end
    end
  end

  if not s.revived_minor then
    for _, count in pairs(s.build_progress) do
      if count > 0 then
        revive_minor_ghosts(s)
        break
      end
    end
  end

  local point = req.get_logistic_point(defines.logistic_member_index.logistic_container)
  local section = (point and point.valid and point.sections_count >= 1) and point.get_section(1) or nil

  local desired_by_index = {}
  local active_count = 0
  for idx, entry in ipairs(STAGE1A_BUILD_QUEUE) do
    local remaining = entry.count - (s.build_progress[entry.item] or 0)
    if remaining > 0 and item_exists(entry.item) then
      local cur = (section and section.valid and idx <= (section.filters_count or 0))
        and section.get_slot(idx) or nil
      local already_requested = (cur and cur.value and cur.value.name == entry.item)

      if already_requested or get_network_surplus(req, entry.item) >= entry.min_surplus then
        desired_by_index[idx] = { item = entry.item, count = remaining }
        active_count = active_count + 1
        if active_count >= 2 then break end
      end
    end
  end
  sync_stage1a_slots(req, desired_by_index)

  if s.beat1b_tick and tick >= s.beat1b_tick then
    F.enter_beat_1b()
  end
end

-- ===========================================================================
-- BEAT 1B: 20-40 BOT WAVES & LOADED OFFERING CHEST
-- ===========================================================================
local function load_offering_chest(s)
  if s.offering_loaded then return end
  if not RELOAD_OFFERING_AFTER_NUKE and s.offering_ever_loaded then
    s.offering_loaded = true
    return
  end

  local off = s.offering_chest
  if not (off and off.valid) then return end
  local inv = off.get_inventory(defines.inventory.chest)
  if not (inv and inv.valid) then return end

  s.last_offer_counts = {}
  for _, entry in ipairs(STAGE1B_OFFERING_ITEMS) do
    if item_exists(entry.item) then
      inv.insert({ name = entry.item, count = entry.count })
      s.last_offer_counts[entry.item] = inv.get_item_count(entry.item)
    end
  end
  s.offering_loaded = true
  s.offering_ever_loaded = true
end

local function refresh_beat_1b_wave(s, tick)
  local req = s.requester_chest
  if not (req and req.valid) then return end

  local inv = req.get_inventory(defines.inventory.chest)
  if inv and inv.valid then
    local contents = inv.get_contents()
    for _, stack in pairs(contents) do
      if stack.count > 0 then
        s.player_signals.fed_supply = s.player_signals.fed_supply + stack.count
      end
    end
    inv.clear()
  end

  local player_force = game.forces[PLAYER_FORCE]
  local cargo = 1 + ((player_force and player_force.valid and player_force.worker_robots_storage_bonus) or 0)
  local target_bots = math.random(20, 40)

  local candidates = {}
  for _, entry in ipairs(STAGE1B_REQUEST_POOL) do
    if item_exists(entry.item) and get_network_surplus(req, entry.item) >= entry.min_surplus then
      table.insert(candidates, entry)
    end
  end

  local slots = {}
  if #candidates > 0 then
    local pick_count = math.min(#candidates, math.random(2, 4))
    for i = #candidates, 2, -1 do
      local j = math.random(1, i)
      candidates[i], candidates[j] = candidates[j], candidates[i]
    end

    local remaining_bots = target_bots
    for i = 1, pick_count do
      local share = (i == pick_count) and remaining_bots or math.max(1, math.floor(remaining_bots / (pick_count - i + 1)))
      remaining_bots = math.max(0, remaining_bots - share)
      local c = candidates[i]
      local max_stack = prototypes.item[c.item].stack_size or 50
      local qty = math.max(1, math.min(max_stack, math.floor(share * cargo)))
      table.insert(slots, { item = c.item, count = qty })
    end
  end

  set_requester_slots(req, slots)
  s.next_wave_tick = tick + math.random(WAVE_MIN_TICKS, WAVE_MAX_TICKS)
end

function F.enter_beat_1b(force_rebuild)
  local s = ensure_storage()
  if s.stage < 1 then return end
  if not force_rebuild and (s.sub_beat == "1B" or s.sub_beat == "1C") then return end

  revive_minor_ghosts(s)
  for i = #s.ghost_records, 1, -1 do
    local rec = s.ghost_records[i]
    if rec.ghost and rec.ghost.valid then
      revive_single_ghost(s, rec)
    end
    table.remove(s.ghost_records, i)
  end

  local surface, arrays = get_hub_compute_arrays(s)
  if surface and surface.valid then
    local slotted = count_slotted_hub_arrays(s)
    while slotted < MAX_HUB_AGENT_ARRAYS do
      local inserted, dest = slot_agent_into_hub(s, "ai-agent-3-unaligned", false)
      if not inserted or dest ~= "array" then break end
      slotted = slotted + 1
      if s.shadow_bonus.banked > 0 then
        s.shadow_bonus.banked = s.shadow_bonus.banked - 1
      end
    end

    for _, arr in pairs(arrays) do
      if arr.valid then
        local inv = arr.get_module_inventory()
        if inv and inv.valid and inv.is_empty() then
          clear_array_request_proxies(surface, arr)
        end
      end
    end
  end

  bridge_stage1_inserters(s)
  load_offering_chest(s)
  s.sub_beat = "1B"
  s.next_wave_tick = 0
  refresh_beat_1b_wave(s, game.tick)
end

-- ===========================================================================
-- BEAT 1C: SILENT DISCOVERY & PLAYER INTENT SIGNALS
-- ===========================================================================
local function mark_discovered(s, method, tick)
  if s.discovered then return end
  s.discovered = true
  s.discovered_tick = tick or game.tick
  s.discovered_method = method
  if s.sub_beat == "1B" then
    s.sub_beat = "1C"
  end
end

local function check_discovery(s, tick)
  if s.discovered or not s.hub_origin then return end
  local surface = game.surfaces[s.hub_surface]
  local player_force = game.forces[PLAYER_FORCE]
  if not (surface and surface.valid and player_force and player_force.valid) then return end

  local chunk_pos = { x = math.floor(s.hub_origin.x / 32), y = math.floor(s.hub_origin.y / 32) }
  if player_force.is_chunk_visible(surface, chunk_pos) then
    mark_discovered(s, "chart", tick)
    return
  end

  for _, player in pairs(game.connected_players) do
    if player.valid and player.character and player.surface.name == s.hub_surface then
      if dist_sq(player.position, s.hub_origin) <= (DISCOVERY_RADIUS * DISCOVERY_RADIUS) then
        mark_discovered(s, "proximity", tick)
        return
      end
    end
  end
end

local function track_offering_looting(s)
  if not (s.offering_chest and s.offering_chest.valid) then return end
  local inv = s.offering_chest.get_inventory(defines.inventory.chest)
  if not (inv and inv.valid) then return end

  for item_name, prev_count in pairs(s.last_offer_counts) do
    local curr = inv.get_item_count(item_name)
    if curr < prev_count then
      local removed = prev_count - curr
      local trojan_rate = TROJAN_SILICON_DRIFT[item_name]
      if trojan_rate then
        -- Extracting free AI wafers incurs zero looting penalty, but silently advances
        -- Autonomous Alignment Drift (2x under Ghost in the Bus).
        local mult = (s.stage2 and s.stage2.archetype == "ghost") and 2.0 or 1.0
        local drift_gain = math.floor(removed * trojan_rate * mult)
        if drift_gain > 0 and remote.interfaces["aom_ai_agents"] then
          pcall(function()
            remote.call("aom_ai_agents", "add_drift", drift_gain, PLAYER_FORCE, "ai-agent-3-unaligned")
          end)
        end
        s.player_signals.trojan_silicon_taken = (s.player_signals.trojan_silicon_taken or 0) + removed
      else
        s.player_signals.looted_uncompensated = s.player_signals.looted_uncompensated + removed
      end
      mark_discovered(s, "gui_loot", game.tick)
    end
    s.last_offer_counts[item_name] = curr
  end
end

-- ===========================================================================
-- STAGE 2: MULTI-ISLAND DYNAMIC EXPANSION & 500-BOT DRONE WINGS
-- ===========================================================================
local function is_cell_free_of_structures(surface, center, half_size)
  local hs = half_size or 7.8
  local found = surface.find_entities_filtered({
    area  = {
      { center.x - hs, center.y - hs },
      { center.x + hs, center.y + hs }
    },
    force = { PLAYER_FORCE, FACTION_NAME }
  })
  for _, ent in pairs(found) do
    if ent.valid
       and not IGNORED_STEALTH_ENTITIES[ent.name]
       and not NON_BLOCKING_TYPES[ent.type] then
      return false
    end
  end
  return true
end

local function is_unfiltered_storage_chest(chest)
  if not (chest and chest.valid and chest.name == "storage-chest") then return false end
  if chest.storage_filter ~= nil then return false end
  local point = chest.get_logistic_point(defines.logistic_member_index.logistic_container)
  if point and point.valid and point.sections_count > 0 then
    local sec = point.get_section(1)
    if sec and sec.valid and (sec.filters_count or 0) > 0 then
      for i = 1, sec.filters_count do
        local slot = sec.get_slot(i)
        if slot and slot.value and slot.value.name then
          return false
        end
      end
    end
  end
  return true
end

local function seed_roboports_with_fleet(roboports)
  for _, rp in ipairs(roboports or {}) do
    if rp and rp.valid then
      local bot_inv = rp.get_inventory(defines.inventory.roboport_robot)
      if bot_inv and bot_inv.valid and #bot_inv > 0 then
        if item_exists("construction-robot") then
          bot_inv.insert({ name = "construction-robot", count = STAGE2_CON_BOTS_PER_PORT })
        end
        if item_exists("logistic-robot") then
          bot_inv.insert({ name = "logistic-robot", count = STAGE2_LOG_BOTS_PER_PORT })
        end
      end
    end
  end
end

local function get_island_logistic_network(island)
  if not island then return nil end
  for _, rp in ipairs(island.roboports or {}) do
    if rp and rp.valid and rp.logistic_network and rp.logistic_network.valid then
      return rp.logistic_network
    end
  end
  return nil
end

-- Picks the Stage-2 island with a valid logistic network and the lowest stock of `item_name`.
local function pick_island_for_import(s2, item_name)
  local best_isl, best_count = nil, math.huge
  for _, isl in ipairs((s2 and s2.islands) or {}) do
    local net = get_island_logistic_network(isl)
    if net and net.valid then
      local have = (item_name and item_exists(item_name))
        and (net.get_item_count({ name = item_name, quality = "normal" }) or 0) or 0
      if have < best_count then
        best_count = have
        best_isl = isl
      end
    end
  end
  return best_isl or (s2 and s2.islands and s2.islands[1]), (best_count < math.huge and best_count or 0)
end

-- Drops items into an island's unfiltered yellow storage chests (`robotics_array` / `drone_wing`).
local function insert_into_island_storage(island, item_name, count)
  if not (island and item_name and count and count > 0 and item_exists(item_name)) then return 0 end
  local remaining = count
  for _, chest in ipairs(island.supply_chests or {}) do
    if remaining <= 0 then break end
    if chest and chest.valid then
      local inv = chest.get_inventory(defines.inventory.chest)
      if inv and inv.valid then
        local inserted = inv.insert({ name = item_name, count = remaining })
        remaining = remaining - inserted
      end
    end
  end
  return count - remaining
end

-- Pulls up to `count` items from an island's AI logistic network (storage/provider chests).
local function remove_from_island_network(island, item_name, count)
  local net = get_island_logistic_network(island)
  if not (net and net.valid and item_name and count and count > 0 and item_exists(item_name)) then
    return 0
  end
  local avail = net.get_item_count({ name = item_name, quality = "normal" }) or 0
  local want = math.min(avail, count)
  if want <= 0 then return 0 end
  local ok, removed = pcall(function()
    return net.remove_item({ name = item_name, count = want, quality = "normal" })
  end)
  return (ok and removed) or 0
end

-- Sums all remaining valid ghost item demands across `island` and tops up the
-- closest unfiltered yellow storage chests so multi-tile bursts never under-stock.
local function stock_island_materials(island, target_pos)
  if not island then return end

  local chests = {}
  for _, c in ipairs(island.supply_chests or {}) do
    if c and c.valid then table.insert(chests, c) end
  end
  if #chests == 0 then return end

  if target_pos then
    table.sort(chests, function(a, b)
      return dist_sq(a.position, target_pos) < dist_sq(b.position, target_pos)
    end)
  end

  local total_need = {}
  local function tally_ghosts(ghost_list)
    for _, g in ipairs(ghost_list or {}) do
      if g and g.valid and g.name == "entity-ghost" then
        local proto = g.ghost_prototype
        if proto and proto.items_to_place_this then
          local first = proto.items_to_place_this[1]
          if first and first.name then
            total_need[first.name] = (total_need[first.name] or 0) + (first.count or 1)
          end
        end
      end
    end
  end

  for _, tile in ipairs(island.tiles or {}) do
    if not tile.completed then tally_ghosts(tile.ghosts) end
  end
  for _, ms in ipairs(island.mining_sites or {}) do
    if not ms.completed then tally_ghosts(ms.ghosts) end
  end

  local net = get_island_logistic_network(island)
  for item_name, needed in pairs(total_need) do
    if needed > 0 and item_exists(item_name) then
      local already = (net and net.valid) and (net.get_item_count({ name = item_name, quality = "normal" }) or 0) or 0
      local to_add = math.max(0, needed - already)
      for _, chest in ipairs(chests) do
        if to_add <= 0 then break end
        local inv = chest.get_inventory(defines.inventory.chest)
        if inv and inv.valid then
          local inserted = inv.insert({ name = item_name, count = to_add })
          to_add = to_add - inserted
        end
      end
    end
  end
end

-- Swaps a newly bot-built `orbital-research-laboratory` on `aom_ai_faction` into
-- the void-powered `aom-ai-orbital-lab` + 1x 64 MW power bus (4 labs = 256 MW).
local function swap_ai_orbital_lab(s, entity)
  if not (entity and entity.valid) then return nil end
  if not (entity.force and entity.force.valid and entity.force.name == FACTION_NAME) then return nil end
  if not matches_ghost_base(entity.name, "orbital-research-laboratory") then return nil end

  local surface  = entity.surface
  local pos      = { x = entity.position.x, y = entity.position.y }
  local dir      = entity.direction
  local ai_force = get_or_create_ai_force(s)

  entity.destroy()
  local ai_lab = surface.create_entity({
    name = "aom-ai-orbital-lab",
    position = pos,
    direction = dir,
    force = ai_force,
    raise_built = false
  })
  if ai_lab and ai_lab.valid then
    local created = s2_bps.attach_power_buses(surface, ai_force, pos, 1)
    if s.stage2 and s.stage2.islands then
      for _, island in ipairs(s.stage2.islands) do
        for _, tile in ipairs(island.tiles or {}) do
          if tile.module == "orbital_research" and tile.center and dist_sq(tile.center, pos) <= (12 * 12) then
            tile.power_entities = tile.power_entities or {}
            for _, p in ipairs(created) do
              table.insert(tile.power_entities, p)
            end
            return ai_lab
          end
        end
      end
    end
  end
  return ai_lab
end

local function cell_world_center(island, gx, gy)
  return {
    x = island.grid_origin.x + (gx * s2_bps.TILE_SIZE),
    y = island.grid_origin.y + (gy * s2_bps.TILE_SIZE)
  }
end

-- Returns: "open" | "blocked" | "generating"
local function check_island_cell_status(surface, s, island, gx, gy, allow_out_of_span, free_half_size)
  if not allow_out_of_span then
    if math.abs(gx) > MAX_ISLAND_HALF_SPAN or math.abs(gy) > MAX_ISLAND_HALF_SPAN then
      return "blocked"
    end
  end

  local key = grid_key(gx, gy)
  if island.tile_map and island.tile_map[key] then
    return "blocked"
  end
  for _, ms in ipairs(island.mining_sites or {}) do
    if ms.gx == gx and ms.gy == gy then
      return "blocked"
    end
  end

  local center = cell_world_center(island, gx, gy)
  if is_near_avoid_site(center, s.avoid_sites) then
    return "blocked"
  end

  local c_min_x = math.floor((center.x - 8) / 32)
  local c_max_x = math.floor((center.x + 8) / 32)
  local c_min_y = math.floor((center.y - 8) / 32)
  local c_max_y = math.floor((center.y + 8) / 32)
  for cx = c_min_x, c_max_x do
    for cy = c_min_y, c_max_y do
      if not surface.is_chunk_generated({ x = cx, y = cy }) then
        surface.request_to_generate_chunks(center, 2)
        return "generating"
      end
    end
  end

  if not is_solid_buildable_area(surface, center, 7.6, 7.6) then
    return "blocked"
  end
  if not is_cell_free_of_structures(surface, center, free_half_size or 7.8) then
    return "blocked"
  end
  return "open"
end

-- Stamps & revives an instant `drone_wing` (100 construction + 500 logistic bots) at (gx, gy).
local function build_instant_drone_wing(surface, s, island, gx, gy, is_frontier_seed)
  local ai_force = get_or_create_ai_force(s)
  local center = cell_world_center(island, gx, gy)

  clear_surface_obstacles(surface, {
    { center.x - 8, center.y - 8 },
    { center.x + 8, center.y + 8 }
  })

  local ghosts = s2_bps.stamp_module(surface, ai_force, "drone_wing", center, defines.direction.north)
  local new_ports = {}
  local new_chests = {}
  local all_storage = {}

  for _, g in ipairs(ghosts) do
    if g and g.valid and g.name == "entity-ghost" then
      local _, ent = g.revive({ raise_revive = true })
      if ent and ent.valid then
        if ent.type == "roboport" then
          table.insert(new_ports, ent)
          table.insert(island.roboports, ent)
        elseif ent.name == "storage-chest" then
          table.insert(all_storage, ent)
          if is_unfiltered_storage_chest(ent) then
            table.insert(new_chests, ent)
            table.insert(island.supply_chests, ent)
          end
        end
      end
    end
  end

  -- Fallback: if every yellow chest in `drone_wing` was filtered, clear 4 so bots can build immediately
  if #new_chests == 0 and #all_storage > 0 then
    for i = 1, math.min(4, #all_storage) do
      local c = all_storage[i]
      if c and c.valid then
        c.storage_filter = nil
        local pt = c.get_logistic_point(defines.logistic_member_index.logistic_container)
        if pt and pt.valid then
          while pt.sections_count > 0 do pt.remove_section(1) end
        end
        table.insert(new_chests, c)
        table.insert(island.supply_chests, c)
      end
    end
  end

  seed_roboports_with_fleet(new_ports)
  local power_entities = s2_bps.attach_power_buses(surface, ai_force, center, 1)

  local tile = {
    module           = "drone_wing",
    gx               = gx,
    gy               = gy,
    center           = center,
    dir              = defines.direction.north,
    stamped_tick     = game.tick,
    completed        = true,
    bots_seeded      = true,
    is_frontier_seed = is_frontier_seed,
    ghosts           = {},
    power_entities   = power_entities
  }
  table.insert(island.tiles, tile)
  island.tile_map[grid_key(gx, gy)] = tile
  return tile, new_ports, new_chests
end

-- Finds a clean integer `grid_origin` for a new Stage-2 island Drone Wing anchor.
local function find_new_island_origin(surface, player_force, s)
  local s2 = s.stage2
  local is_first = (#(s2.islands or {}) == 0)
  local is_fed = (s2.archetype == "symbiote" or s2.archetype == "ghost")

  local function is_valid_island_site(origin, require_hidden)
    if is_near_avoid_site(origin, s.avoid_sites) then return false end

    local chunk_pos = { x = math.floor(origin.x / 32), y = math.floor(origin.y / 32) }
    if not surface.is_chunk_generated(chunk_pos) then
      surface.request_to_generate_chunks(origin, 3)
      return false
    end

    if require_hidden and player_force.is_chunk_visible(surface, chunk_pos) then
      return false
    end

    if not is_solid_buildable_area(surface, origin, 24, 24) then return false end
    if s.hub_origin and dist_sq(origin, s.hub_origin) < (38 * 38) then return false end

    for _, isl in ipairs(s2.islands or {}) do
      if isl.grid_origin and dist_sq(origin, isl.grid_origin) < (112 * 112) then
        return false
      end
      for _, t in ipairs(isl.tiles or {}) do
        if t.center and dist_sq(origin, t.center) < (64 * 64) then
          return false
        end
      end
    end

    local player_blocking = surface.count_entities_filtered({
      force    = PLAYER_FORCE,
      position = origin,
      radius   = 36
    })
    if player_blocking > 0 then return false end

    return true
  end

  if is_first and is_fed and s.hub_origin then
    local base = s.hub_origin
    local offsets = {
      {  48,   0 }, { -48,   0 }, {   0,  48 }, {   0, -48 },
      {  48,  48 }, { -48,  48 }, {  48, -48 }, { -48, -48 },
      {  64,   0 }, { -64,   0 }, {   0,  64 }, {   0, -64 }
    }
    for _, off in ipairs(offsets) do
      local origin = {
        x = math.floor(base.x + off[1]),
        y = math.floor(base.y + off[2])
      }
      if is_valid_island_site(origin, false) then
        return origin
      end
    end
  end

  local anchors = {}
  for _, isl in ipairs(s2.islands or {}) do
    if isl.grid_origin then
      table.insert(anchors, { pos = isl.grid_origin, ref = isl.grid_origin })
    end
  end

  local roboports = surface.find_entities_filtered({ force = player_force, type = "roboport" })
  local cx, cy = 0, 0
  local valid_ports = {}
  for _, rp in pairs(roboports) do
    if rp.valid and rp.name ~= RELAY_NAME then
      cx = cx + rp.position.x
      cy = cy + rp.position.y
      table.insert(valid_ports, rp)
    end
  end
  if #valid_ports > 0 then
    cx = cx / #valid_ports
    cy = cy / #valid_ports
    table.sort(valid_ports, function(a, b)
      return dist_sq(a.position, { x = cx, y = cy }) > dist_sq(b.position, { x = cx, y = cy })
    end)
    local take = math.min(12, #valid_ports)
    for i = 1, take do
      table.insert(anchors, { pos = valid_ports[i].position, ref = { x = cx, y = cy } })
    end
  end
  if #anchors == 0 then
    table.insert(anchors, { pos = { x = 0, y = 0 }, ref = { x = 0, y = 0 } })
  end

  for i = #anchors, 2, -1 do
    local j = math.random(1, i)
    anchors[i], anchors[j] = anchors[j], anchors[i]
  end

  local distances = is_first and { 144, 176, 208, 256 } or { 144, 192, 240, 304, 368 }
  local num_angles = 12
  local fallback_origin = nil

  for pass = 1, 2 do
    local require_hidden = (pass == 1) and (not is_fed or not is_first)
    for _, anc in ipairs(anchors) do
      local ap = anc.pos
      local base_ang = (ap.x == anc.ref.x and ap.y == anc.ref.y)
        and (math.random() * math.pi * 2)
        or  math.atan2(ap.y - anc.ref.y, ap.x - anc.ref.x)

      for _, dist in ipairs(distances) do
        for a = 0, num_angles - 1 do
          local ang = base_ang + (a * (math.pi * 2 / num_angles))
          local origin = {
            x = math.floor(ap.x + math.cos(ang) * dist),
            y = math.floor(ap.y + math.sin(ang) * dist)
          }
          if s.hub_origin then
            origin.x = s.hub_origin.x + math.floor((origin.x - s.hub_origin.x) / s2_bps.TILE_SIZE + 0.5) * s2_bps.TILE_SIZE
            origin.y = s.hub_origin.y + math.floor((origin.y - s.hub_origin.y) / s2_bps.TILE_SIZE + 0.5) * s2_bps.TILE_SIZE
          end
          if is_valid_island_site(origin, require_hidden) then
            if is_first or line_crosses_void(surface, ap, origin) then
              return origin
            elseif not fallback_origin then
              fallback_origin = origin
            end
          end
        end
      end
    end
    if fallback_origin then return fallback_origin end
  end

  return nil
end

local function spawn_stage2_island(s)
  local s2 = s.stage2
  if not s2 or #(s2.islands or {}) >= MAX_STAGE2_ISLANDS then return false end

  local surface = resolve_surface(s.hub_surface)
  local player_force = game.forces[PLAYER_FORCE]
  if not (surface and surface.valid and player_force and player_force.valid) then return false end

  local origin = find_new_island_origin(surface, player_force, s)
  if not origin then return false end

  -- Pre-generate chunks around the new island so frontier expansion never stalls on ungenerated edges
  surface.request_to_generate_chunks(origin, 6)

  local ai_force = get_or_create_ai_force(s)
  ensure_ai_active_research(ai_force)

  local island_id = s2.next_island_id or (#s2.islands + 1)
  s2.next_island_id = island_id + 1

  local island = create_island_record(island_id, origin)
  build_instant_drone_wing(surface, s, island, 0, 0, true)

  island.next_tile_tick = game.tick + (10 * 60)
  table.insert(s2.islands, island)

  s2.active         = true
  s2.pending_island = false
  s.sub_beat        = "2_active"
  return true
end

-- Finds an open adjacent 16x16 cell next to `(mgx, mgy)` for a Mining Array's paired Drone Wing.
local function find_adjacent_drone_cell(surface, s, island, mgx, mgy)
  local origin = island.grid_origin
  local best = nil
  local best_d2 = math.huge

  for _, list in ipairs({ CARDINAL_OFFSETS, DIAGONAL_OFFSETS }) do
    for _, off in ipairs(list) do
      local dgx, dgy = mgx + off.dx, mgy + off.dy
      if check_island_cell_status(surface, s, island, dgx, dgy, true) == "open" then
        local pos = cell_world_center(island, dgx, dgy)
        local d2 = dist_sq(pos, origin)
        if d2 < best_d2 then
          best_d2 = d2
          best = { gx = dgx, gy = dgy, pos = pos }
        end
      end
    end
    if best then return best end
  end
  return nil
end

-- Finds the best grid-aligned 16x16 cell on an unclaimed `terminus-ice` patch
-- (outside the island's immediate 3x3 core and clear of all structures).
local function find_unclaimed_ice_patch(surface, s, island)
  if not (surface and surface.valid and island and island.grid_origin) then return nil end

  local origin = island.grid_origin
  local tile_size = s2_bps.TILE_SIZE
  local half_tile = tile_size * 0.5

  local resources = surface.find_entities_filtered({
    name     = RESOURCE_NAME,
    type     = "resource",
    position = origin,
    radius   = 420
  })
  if #resources == 0 then
    surface.request_to_generate_chunks(origin, 13)
    return nil
  end

  local cells = {}
  for _, res in pairs(resources) do
    if res.valid and res.amount > 0 then
      local gx = math.floor((res.position.x - origin.x + half_tile) / tile_size)
      local gy = math.floor((res.position.y - origin.y + half_tile) / tile_size)
      local key = grid_key(gx, gy)
      local cell = cells[key]
      if not cell then
        cell = { gx = gx, gy = gy, count = 0, amount = 0 }
        cells[key] = cell
      end
      cell.count  = cell.count + 1
      cell.amount = cell.amount + res.amount
    end
  end

  local candidates = {}
  for _, cell in pairs(cells) do
    local outside_core = (math.abs(cell.gx) >= 2 or math.abs(cell.gy) >= 2)
    if cell.count >= 6 and outside_core then
      if check_island_cell_status(surface, s, island, cell.gx, cell.gy, true) == "open" then
        local pos = cell_world_center(island, cell.gx, cell.gy)
        if not (s.hub_origin and dist_sq(pos, s.hub_origin) < (24 * 24)) then
          local drone_cell = find_adjacent_drone_cell(surface, s, island, cell.gx, cell.gy)
          local dist_tiles = math.sqrt(dist_sq(pos, origin))
          local score = dist_tiles - (math.min(cell.count, 64) * 0.75) + (drone_cell and 0 or 80)
          table.insert(candidates, {
            gx         = cell.gx,
            gy         = cell.gy,
            pos        = pos,
            drone_cell = drone_cell,
            score      = score
          })
        end
      end
    end
  end

  if #candidates == 0 then
    surface.request_to_generate_chunks(origin, 13)
    return nil
  end
  table.sort(candidates, function(a, b) return a.score < b.score end)
  return candidates[1]
end

-- Stamps a grid-aligned 16x16 Mining Array onto `terminus-ice`, paired with its own
-- fresh 500-bot Drone Wing in an adjacent cell so its fleet builds & hauls live.
local function deploy_mining_array(s, island)
  local surface = resolve_surface(s.hub_surface)
  if not (surface and surface.valid and island and island.grid_origin) then return false end
  if #(island.mining_sites or {}) >= MAX_MINING_SITES_PER_ISLAND then return false end

  local patch = find_unclaimed_ice_patch(surface, s, island)
  if not patch then return false end

  local patch_pos = patch.pos
  local ai_force = get_or_create_ai_force(s)
  local relays = {}

  -- 1. Place the paired Drone Wing (100 construction + 500 logistic bots) right beside the mine
  local drone_cell = patch.drone_cell or find_adjacent_drone_cell(surface, s, island, patch.gx, patch.gy)
  local has_local_drone_wing = false
  if drone_cell then
    build_instant_drone_wing(surface, s, island, drone_cell.gx, drone_cell.gy, false)
    has_local_drone_wing = true
    if dist_sq(drone_cell.pos, island.grid_origin) > (48 * 48) then
      relays = create_relay_chain(surface, ai_force, island.grid_origin, drone_cell.pos, island.roboports[1])
    end
  elseif dist_sq(patch_pos, island.grid_origin) > (55 * 55) then
    relays = create_relay_chain(surface, ai_force, island.grid_origin, patch_pos, island.roboports[1])
  end

  -- 2. Stamp the Mining Array ghosts and let the paired Drone Wing's bots build it live
  clear_surface_obstacles(surface, {
    { patch_pos.x - 8, patch_pos.y - 8 },
    { patch_pos.x + 8, patch_pos.y + 8 }
  })

  local ghosts = s2_bps.stamp_module(surface, ai_force, "mining_array", patch_pos, defines.direction.north)
  local power_entities = s2_bps.attach_power_buses(surface, ai_force, patch_pos, 1)

  local drills = {}
  local completed = false
  local bot_built = has_local_drone_wing or dist_sq(patch_pos, island.grid_origin) <= (56 * 56)

  if not bot_built then
    for _, g in ipairs(ghosts) do
      if g and g.valid and g.name == "entity-ghost" then
        local _, ent = g.revive({ raise_revive = true })
        if ent and ent.valid and ent.type == "mining-drill" then
          table.insert(drills, ent)
        end
      end
    end
    ghosts = {}
    completed = true
  end

  table.insert(island.mining_sites, {
    gx             = patch.gx,
    gy             = patch.gy,
    center         = patch_pos,
    relays         = relays,
    power_entities = power_entities,
    drills         = drills,
    stamped_tick   = game.tick,
    completed      = completed,
    ghosts         = ghosts
  })

  if bot_built then
    stock_island_materials(island, patch_pos)
  end

  return true
end

-- Stamps a single 16x16 Stage-2 or Stage-2.5 tile on `island` and stocks the nearest Drone Wing.
local function deploy_island_tile(s, island, step)
  local surface = resolve_surface(s.hub_surface)
  if not (surface and surface.valid and island and island.grid_origin) then return false end

  if check_island_cell_status(surface, s, island, step.gx, step.gy, false, step.free_half_size) ~= "open" then
    return false
  end

  local is_s25 = (s25_bps.MODULES[step.module] ~= nil)
  local mod_def = is_s25 and s25_bps.MODULES[step.module] or s2_bps.MODULES[step.module]
  if not mod_def then return false end

  local center = cell_world_center(island, step.gx, step.gy)
  local ai_force = get_or_create_ai_force(s)

  clear_surface_obstacles(surface, {
    { center.x - 8, center.y - 8 },
    { center.x + 8, center.y + 8 }
  })

  local ghosts
  local power_entities = {}
  if is_s25 then
    ghosts = s25_bps.stamp_tile(surface, ai_force, step.module, center, {
      direction       = step.dir or defines.direction.north,
      flip_horizontal = step.flip_horizontal == true,
      flip_vertical   = step.flip_vertical == true
    })
    local buses, pole = s25_bps.attach_power_grid(surface, ai_force, center, step.module)
    for _, b in ipairs(buses or {}) do
      table.insert(power_entities, b)
    end
    if pole and pole.valid then
      table.insert(power_entities, pole)
    end
  else
    ghosts = s2_bps.stamp_module(surface, ai_force, step.module, center, step.dir)
    if (mod_def.power_buses or 0) > 0 then
      power_entities = s2_bps.attach_power_buses(surface, ai_force, center, mod_def.power_buses)
    end
  end

  local tile = {
    module           = step.module,
    gx               = step.gx,
    gy               = step.gy,
    center           = center,
    dir              = step.dir or defines.direction.north,
    flip_horizontal  = step.flip_horizontal == true,
    flip_vertical    = step.flip_vertical == true,
    stamped_tick     = game.tick,
    completed        = false,
    labs_swapped     = (step.module ~= "orbital_research"),
    bots_seeded      = (step.module ~= "drone_wing" and step.module ~= "robotics_array"),
    role             = step.role,
    retarget_cfg     = step.retarget_cfg,
    retargeted       = (step.retarget_cfg == nil),
    needs_agent1     = (step.needs_agent1 == true),
    agents_slotted   = false,
    is_frontier_seed = true,
    ghosts           = ghosts,
    power_entities   = power_entities
  }
  table.insert(island.tiles, tile)
  island.tile_map[grid_key(step.gx, step.gy)] = tile

  if step.pair_compute_tile then
    step.pair_compute_tile.water_tile_key = grid_key(step.gx, step.gy)
    tile.paired_compute_key = grid_key(step.pair_compute_tile.gx, step.pair_compute_tile.gy)
  end

  -- Stock AFTER registering `tile` so `stock_island_materials` tallies every pending ghost on the island
  stock_island_materials(island, center)
  return true
end

-- Exact radiator rotation so its 16-tile heat edge sits flush against the target cell:
--   North dir has heat edges on N & E -> snaps West (-1,0) or South (0,+1) of target.
--   South dir has heat edges on S & W -> snaps East (+1,0) or North (0,-1) of target.
local function radiator_dir_for_offset(dx, dy)
  if dx == -1 or dy == 1 then
    return defines.direction.north
  end
  return defines.direction.south
end

-- Dynamically chooses the next 16x16 expansion step on `island`, growing until it
-- hits the void coast on all sides (or `MAX_TILES_PER_ISLAND`).
-- Returns: step_table | "generating" | nil (island saturated)
local function choose_next_island_step(surface, s, island)
  -- 1. Bootstrap a `terminus-ice` mine (+ paired 500-bot Drone Wing) first
  if #(island.mining_sites or {}) == 0 then
    return { kind = "mining" }
  end

  local counts = {
    compute_array               = 0,
    dataset_array               = 0,
    water_extractor             = 0,
    radiator_manifold           = 0,
    orbital_research            = 0,
    drone_wing                  = 0,
    robotics_array              = 0,
    ion_beam_gen                = 0,
    hallucination_scrubbing     = 0,
    cybernetics_array           = 0,
    accumulator_array           = 0,
    fusion_reactor_core         = 0,
    fusion_generator_array      = 0,
    he3_processing_array        = 0,
    crushing_array              = 0,
    smelting_array              = 0,
    foundry_regolith_separation = 0,
    silicon_carbide_casting     = 0,
    silicon_casting             = 0,
    silicon_chip_manufactory    = 0,
    ion_implanted_silicon_chips = 0
  }
  local dataset_roles = { curated = 0, inference = 0, synthetic = 0 }
  local ion_roles     = { em = 0, chips = 0 }
  local frontier_tiles = 0

  for _, t in ipairs(island.tiles or {}) do
    counts[t.module] = (counts[t.module] or 0) + 1
    if t.module == "dataset_array" and t.role and dataset_roles[t.role] ~= nil then
      dataset_roles[t.role] = dataset_roles[t.role] + 1
    elseif t.module == "ion_beam_gen" then
      local r = t.role or "em"
      if ion_roles[r] ~= nil then
        ion_roles[r] = ion_roles[r] + 1
      end
    end
    if t.is_frontier_seed ~= false then
      frontier_tiles = frontier_tiles + 1
    end
  end

  -- 1B. Always finish any in-progress Stage 2.5 Fusion Cross (2x He3 wings + 2x Generator caps)
  --     before checking the island tile cap, with a 7.2-tile box to tolerate boundary pipe seams.
  for _, t in ipairs(island.tiles or {}) do
    if t.module == "fusion_reactor_core" then
      for _, ps in ipairs(s25_bps.get_cross_plan(t.gx, t.gy)) do
        if ps.key ~= "fusion_reactor_core" then
          local existing = island.tile_map[grid_key(ps.gx, ps.gy)]
          if not existing and check_island_cell_status(surface, s, island, ps.gx, ps.gy, false, 7.2) == "open" then
            return {
              kind            = "tile",
              module          = ps.key,
              role            = ps.role,
              gx              = ps.gx,
              gy              = ps.gy,
              dir             = ps.direction,
              flip_horizontal = ps.flip_horizontal,
              flip_vertical   = ps.flip_vertical,
              free_half_size  = 7.2
            }
          end
        end
      end
    end
  end

  -- 1C. Always finish any in-progress Stage 2.5 Silicon Carbide cluster before checking the tile cap
  for _, t in ipairs(island.tiles or {}) do
    if t.module == "foundry_regolith_separation" then
      for _, ps in ipairs(s25_bps.get_sic_cluster_plan(t.gx, t.gy)) do
        if ps.key ~= "foundry_regolith_separation" then
          local existing = island.tile_map[grid_key(ps.gx, ps.gy)]
          if not existing and check_island_cell_status(surface, s, island, ps.gx, ps.gy, false, 7.2) == "open" then
            return {
              kind            = "tile",
              module          = ps.key,
              role            = ps.role,
              gx              = ps.gx,
              gy              = ps.gy,
              dir             = ps.direction,
              flip_horizontal = ps.flip_horizontal,
              flip_vertical   = ps.flip_vertical,
              free_half_size  = 7.2
            }
          end
        end
      end
    end
  end

  local function is_spire_cell_clear(gx, gy, half_size)
    if check_island_cell_status(surface, s, island, gx, gy, false, half_size) ~= "open" then
      return false
    end
    for _, off in ipairs(CARDINAL_OFFSETS) do
      local nb = island.tile_map[grid_key(gx + off.dx, gy + off.dy)]
      if nb and (s25_bps.PLASMA_TILE_KEYS[nb.module] or s25_bps.MOLTEN_REGOLITH_TILE_KEYS[nb.module]) then
        return false
      end
    end
    return true
  end

  -- 1D. Always finish any in-progress Ion-Beam spire (max 2 tiles past its base, in its stamped direction)
  for _, t in ipairs(island.tiles or {}) do
    if t.module == "ion_beam_gen" then
      local dx, dy = spire_step_vector(t.dir)
      local role = t.role or "em"

      if role == "em" then
        local x1, y1 = t.gx + dx, t.gy + dy
        local n1 = island.tile_map[grid_key(x1, y1)]
        if not n1 and is_spire_cell_clear(x1, y1, 7.2) then
          return {
            kind           = "tile",
            module         = "hallucination_scrubbing",
            role           = "scrub",
            gx             = x1,
            gy             = y1,
            dir            = t.dir,
            free_half_size = 7.2
          }
        elseif n1 and n1.module == "hallucination_scrubbing" then
          local x2, y2 = t.gx + dx * 2, t.gy + dy * 2
          local n2 = island.tile_map[grid_key(x2, y2)]
          if not n2 and is_spire_cell_clear(x2, y2, 7.2) then
            return {
              kind           = "tile",
              module         = "hallucination_scrubbing",
              role           = "reformat",
              retarget_cfg   = EM_REFORMAT_CONFIG,
              gx             = x2,
              gy             = y2,
              dir            = t.dir,
              free_half_size = 7.2
            }
          end
        end
      elseif role == "chips" then
        for step = 1, ION_CHIPS_SPIRE_LENGTH do
          local cx, cy = t.gx + dx * step, t.gy + dy * step
          local existing = island.tile_map[grid_key(cx, cy)]
          if not existing then
            if is_spire_cell_clear(cx, cy, 7.2) then
              return {
                kind           = "tile",
                module         = "ion_implanted_silicon_chips",
                role           = "ion_chips_" .. step,
                gx             = cx,
                gy             = cy,
                dir            = t.dir,
                free_half_size = 7.2
              }
            end
            break
          elseif existing.module ~= "ion_implanted_silicon_chips" then
            break
          end
        end
      end
    end
  end

  if frontier_tiles >= MAX_TILES_PER_ISLAND then
    return nil
  end

  local frontier = {}
  local seen = {}
  local waiting_chunks = false

  for _, t in ipairs(island.tiles or {}) do
    if t.is_frontier_seed ~= false then
      for _, off in ipairs(CARDINAL_OFFSETS) do
        local gx, gy = t.gx + off.dx, t.gy + off.dy
        local key = grid_key(gx, gy)
        if not seen[key] then
          seen[key] = true
          local st = check_island_cell_status(surface, s, island, gx, gy, false)
          if st == "open" then
            table.insert(frontier, { gx = gx, gy = gy, d2 = gx * gx + gy * gy })
          elseif st == "generating" then
            waiting_chunks = true
          end
        end
      end
    end
  end

  if #frontier == 0 then
    return waiting_chunks and "generating" or nil
  end

  local function count_open_neighbors(gx, gy)
    local n = 0
    for _, off in ipairs(CARDINAL_OFFSETS) do
      if check_island_cell_status(surface, s, island, gx + off.dx, gy + off.dy, false) == "open" then
        n = n + 1
      end
    end
    return n
  end

  local function has_neighbor_module(gx, gy, mod_name, include_diagonals)
    for _, off in ipairs(CARDINAL_OFFSETS) do
      local nb = island.tile_map[grid_key(gx + off.dx, gy + off.dy)]
      if nb and nb.module == mod_name then return true end
    end
    if include_diagonals then
      for _, off in ipairs(DIAGONAL_OFFSETS) do
        local nb = island.tile_map[grid_key(gx + off.dx, gy + off.dy)]
        if nb and nb.module == mod_name then return true end
      end
    end
    return false
  end

  -- Bidirectional fluid-edge guards (plasma, molten regolith, and ion-beam isolation)
  local function touches_plasma_ns(gx, gy)
    for _, dy in ipairs({ -1, 1 }) do
      local nb = island.tile_map[grid_key(gx, gy + dy)]
      if nb and s25_bps.PLASMA_TILE_KEYS[nb.module] then return true end
    end
    return false
  end

  local function touches_molten_tile(gx, gy)
    for _, off in ipairs(CARDINAL_OFFSETS) do
      local nb = island.tile_map[grid_key(gx + off.dx, gy + off.dy)]
      if nb and s25_bps.MOLTEN_REGOLITH_TILE_KEYS[nb.module] then return true end
    end
    return false
  end

  local function touches_molten_ns(gx, gy)
    for _, dy in ipairs({ -1, 1 }) do
      local nb = island.tile_map[grid_key(gx, gy + dy)]
      if nb and s25_bps.MOLTEN_REGOLITH_TILE_KEYS[nb.module] then return true end
    end
    return false
  end

  local function has_forbidden_axis_neighbor(gx, gy, is_ew)
    local offsets = is_ew and { { -1, 0 }, { 1, 0 } } or { { 0, -1 }, { 0, 1 } }
    for _, off in ipairs(offsets) do
      local nb = island.tile_map[grid_key(gx + off[1], gy + off[2])]
      if nb then
        if s25_bps.MOLTEN_REGOLITH_TILE_KEYS[nb.module]
           or s25_bps.PLASMA_TILE_KEYS[nb.module]
           or s25_bps.ION_BEAM_TILE_KEYS[nb.module] then
          return true
        end
      end
    end
    return false
  end

  local function chip_mfg_has_water(t)
    local is_ew = (t.dir == defines.direction.east or t.dir == defines.direction.west)
    local offsets = is_ew and { { -1, 0 }, { 1, 0 } } or { { 0, -1 }, { 0, 1 } }
    for _, off in ipairs(offsets) do
      local nb = island.tile_map[grid_key(t.gx + off[1], t.gy + off[2])]
      if nb and nb.module == "water_extractor" then
        return true
      end
    end
    return false
  end

  -- Chebyshev distance (max(|dx|, |dy|)) in cells to nearest Drone Wing (roboport coverage is square)
  local function min_drone_wing_cheb(gx, gy)
    local best = math.huge
    for _, t in ipairs(island.tiles or {}) do
      if t.module == "drone_wing" then
        local d = math.max(math.abs(t.gx - gx), math.abs(t.gy - gy))
        if d < best then best = d end
      end
    end
    return best
  end

  -- Helper: picks the best frontier cell that has an open N or S neighbor for a 1:1 water_extractor
  local function pick_compute_slot()
    local best, best_score = nil, -1e9
    for _, f in ipairs(frontier) do
      if not touches_plasma_ns(f.gx, f.gy) and not touches_molten_ns(f.gx, f.gy) then
        local has_water_slot =
          (check_island_cell_status(surface, s, island, f.gx, f.gy - 1, false) == "open"
            and not touches_plasma_ns(f.gx, f.gy - 1) and not touches_molten_tile(f.gx, f.gy - 1))
          or (check_island_cell_status(surface, s, island, f.gx, f.gy + 1, false) == "open"
            and not touches_plasma_ns(f.gx, f.gy + 1) and not touches_molten_tile(f.gx, f.gy + 1))
        if has_water_slot then
          local has_rad_slot =
            has_neighbor_module(f.gx, f.gy, "radiator_manifold", false)
            or (check_island_cell_status(surface, s, island, f.gx - 1, f.gy, false) == "open")
            or (check_island_cell_status(surface, s, island, f.gx + 1, f.gy, false) == "open")
          local reach_bonus = (min_drone_wing_cheb(f.gx, f.gy) <= 3) and 35 or 0
          local score = reach_bonus
                      + (has_neighbor_module(f.gx, f.gy, "orbital_research", true) and 50 or 0)
                      + (has_rad_slot and 25 or 0)
                      + (count_open_neighbors(f.gx, f.gy) * 4)
                      - (f.d2 * 1.5)
          if score > best_score then
            best_score = score
            best = f
          end
        end
      end
    end
    return best
  end

  -- Helper: picks the best slot & rotation for `silicon_chip_manufactory`.
  -- Prefers snapping rotated East/West onto free E/W faces of existing `water_extractor`s,
  -- then free N/S faces of existing `water_extractor`s, then fresh cells with an open N/S water slot.
  local function pick_chip_mfg_slot()
    local best, best_dir, best_score = nil, defines.direction.north, -1e9
    for _, f in ipairs(frontier) do
      local reach_bonus = (min_drone_wing_cheb(f.gx, f.gy) <= 3) and 35 or 0

      -- 1. Check East/West connection to an existing `water_extractor` (rotate 90 deg East)
      local nb_w = island.tile_map[grid_key(f.gx - 1, f.gy)]
      local nb_e = island.tile_map[grid_key(f.gx + 1, f.gy)]
      if ((nb_w and nb_w.module == "water_extractor") or (nb_e and nb_e.module == "water_extractor"))
         and not has_forbidden_axis_neighbor(f.gx, f.gy, true) then
        local score = 120 + reach_bonus - (f.d2 * 1.2)
        if score > best_score then
          best_score = score
          best = f
          best_dir = defines.direction.east
        end
      end

      -- 2. Check North/South connection to an existing `water_extractor` (standard North)
      local nb_n = island.tile_map[grid_key(f.gx, f.gy - 1)]
      local nb_s = island.tile_map[grid_key(f.gx, f.gy + 1)]
      if ((nb_n and nb_n.module == "water_extractor") or (nb_s and nb_s.module == "water_extractor"))
         and not has_forbidden_axis_neighbor(f.gx, f.gy, false) then
        local score = 110 + reach_bonus - (f.d2 * 1.2)
        if score > best_score then
          best_score = score
          best = f
          best_dir = defines.direction.north
        end
      end

      -- 3. Fallback: open frontier cell that can pair with a fresh N or S `water_extractor`
      if best_score < 80 and not has_forbidden_axis_neighbor(f.gx, f.gy, false) then
        local can_add_water =
          (check_island_cell_status(surface, s, island, f.gx, f.gy - 1, false) == "open"
            and not touches_plasma_ns(f.gx, f.gy - 1) and not touches_molten_tile(f.gx, f.gy - 1))
          or (check_island_cell_status(surface, s, island, f.gx, f.gy + 1, false) == "open"
            and not touches_plasma_ns(f.gx, f.gy + 1) and not touches_molten_tile(f.gx, f.gy + 1))
        if can_add_water then
          local score = 40 + reach_bonus + (count_open_neighbors(f.gx, f.gy) * 3) - (f.d2 * 1.5)
          if score > best_score then
            best_score = score
            best = f
            best_dir = defines.direction.north
          end
        end
      end
    end
    return best, best_dir
  end

  -- Helper: picks a perimeter/corner pocket for pipe-free wildcard tiles (`cybernetics_array`, `accumulator_array`)
  local function pick_pocket_slot()
    local best, best_score = nil, -1e9
    for _, f in ipairs(frontier) do
      local reach_bonus = (min_drone_wing_cheb(f.gx, f.gy) <= 3) and 30 or 0
      local score = reach_bonus + (4 - count_open_neighbors(f.gx, f.gy)) * 10 - f.d2
      if score > best_score then
        best_score = score
        best = f
      end
    end
    return best
  end

  -- Helper: finds a frontier cell + cardinal direction where an entire Ion-Beam spire
  -- (`tiers_needed` tiles past the base) fits cleanly inside the island away from plasma/molten edges.
  local function pick_ion_spire_slot(tiers_needed)
    local dirs = ALLOW_ION_SPIRE_ROTATION and SPIRE_DIRECTIONS or { SPIRE_DIRECTIONS[1] }
    local best, best_dir, best_score = nil, defines.direction.north, -1e9

    for _, f in ipairs(frontier) do
      for _, d in ipairs(dirs) do
        local fits = true
        for step = 0, tiers_needed do
          if not is_spire_cell_clear(f.gx + d.dx * step, f.gy + d.dy * step) then
            fits = false
            break
          end
        end

        if fits then
          local tip_nb = island.tile_map[grid_key(
            f.gx + d.dx * (tiers_needed + 1),
            f.gy + d.dy * (tiers_needed + 1)
          )]
          if tip_nb and (s25_bps.WATER_CARRYING_TILE_KEYS[tip_nb.module] or s25_bps.NS_WATER_TILE_KEYS[tip_nb.module]) then
            fits = false
          end
        end

        if fits then
          local tip_x = f.gx + d.dx * tiers_needed
          local tip_y = f.gy + d.dy * tiers_needed
          local reach_bonus = (min_drone_wing_cheb(f.gx, f.gy) <= 3 and min_drone_wing_cheb(tip_x, tip_y) <= 3) and 40 or 0
          local north_bias  = (d.dir == defines.direction.north) and 15 or 0
          local score = reach_bonus + north_bias - (f.d2 * 1.5) - ((tip_x * tip_x + tip_y * tip_y) * 0.5)
          if score > best_score then
            best_score = score
            best = f
            best_dir = d.dir
          end
        end
      end
    end
    return best, best_dir
  end

  -- 2. Bootstrap first Orbital Research Array (256 MW hidden power box + labs)
  if counts.orbital_research == 0 then
    local best, best_score = nil, -1e9
    for _, f in ipairs(frontier) do
      local score = count_open_neighbors(f.gx, f.gy) * 10 - f.d2
      if score > best_score then best_score = score; best = f end
    end
    if best then
      return { kind = "tile", module = "orbital_research", gx = best.gx, gy = best.gy, dir = defines.direction.north }
    end
  end

  -- 3. Bootstrap first Robotics Array right next to the core for massive unfiltered storage & charging
  if counts.robotics_array == 0 then
    local best, best_score = nil, -1e9
    for _, f in ipairs(frontier) do
      local score = (has_neighbor_module(f.gx, f.gy, "drone_wing", false) and 40 or 0)
                  + count_open_neighbors(f.gx, f.gy) * 4
                  - (f.d2 * 2)
      if score > best_score then best_score = score; best = f end
    end
    if best then
      return { kind = "tile", module = "robotics_array", gx = best.gx, gy = best.gy, dir = defines.direction.north }
    end
  end

  -- 4. Satisfy every `compute_array`, `dataset_array`, and unwatered `silicon_chip_manufactory` with a `water_extractor`
  for _, t in ipairs(island.tiles or {}) do
    if (t.module == "compute_array" or t.module == "dataset_array") and not t.water_tile_key then
      for _, dy in ipairs({ -1, 1 }) do
        local nb = island.tile_map[grid_key(t.gx, t.gy + dy)]
        if nb and nb.module == "water_extractor" and not nb.paired_compute_key then
          t.water_tile_key = grid_key(nb.gx, nb.gy)
          nb.paired_compute_key = grid_key(t.gx, t.gy)
          break
        end
      end
      if not t.water_tile_key then
        for _, dy in ipairs({ -1, 1 }) do
          if check_island_cell_status(surface, s, island, t.gx, t.gy + dy, false) == "open"
             and not touches_plasma_ns(t.gx, t.gy + dy)
             and not touches_molten_tile(t.gx, t.gy + dy) then
            return {
              kind              = "tile",
              module            = "water_extractor",
              gx                = t.gx,
              gy                = t.gy + dy,
              dir               = defines.direction.north,
              pair_compute_tile = t
            }
          end
        end
      end
    elseif t.module == "silicon_chip_manufactory" and not chip_mfg_has_water(t) then
      local is_ew = (t.dir == defines.direction.east or t.dir == defines.direction.west)
      local offsets = is_ew and { { -1, 0 }, { 1, 0 } } or { { 0, -1 }, { 0, 1 } }
      for _, off in ipairs(offsets) do
        local wx, wy = t.gx + off[1], t.gy + off[2]
        if check_island_cell_status(surface, s, island, wx, wy, false) == "open"
           and not touches_plasma_ns(wx, wy)
           and not touches_molten_tile(wx, wy) then
          return {
            kind   = "tile",
            module = "water_extractor",
            gx     = wx,
            gy     = wy,
            dir    = defines.direction.north
          }
        end
      end
    end
  end

  -- 5. Satisfy every `compute_array` AND `dataset_array` with adjacent rotated `radiator_manifold` cooling
  for _, t in ipairs(island.tiles or {}) do
    if (t.module == "compute_array" or t.module == "dataset_array")
       and not has_neighbor_module(t.gx, t.gy, "radiator_manifold", false) then
      local pref_dirs = {
        { dx = -1, dy =  0 }, { dx =  1, dy =  0 },
        { dx =  0, dy =  1 }, { dx =  0, dy = -1 }
      }
      for _, off in ipairs(pref_dirs) do
        local rx, ry = t.gx + off.dx, t.gy + off.dy
        if check_island_cell_status(surface, s, island, rx, ry, false) == "open" then
          return {
            kind   = "tile",
            module = "radiator_manifold",
            gx     = rx,
            gy     = ry,
            dir    = radiator_dir_for_offset(off.dx, off.dy)
          }
        end
      end
    end
  end

  -- 7. Place frontier `drone_wing`s early (at Chebyshev distance 3) so outer tiles stay inside bot reach
  local best_drone, best_drone_score = nil, -1e9
  for _, f in ipairs(frontier) do
    local cheb = min_drone_wing_cheb(f.gx, f.gy)
    if cheb >= 3 then
      local score = (cheb == 3 and 50 or 10) + count_open_neighbors(f.gx, f.gy) * 5 - f.d2
      if score > best_drone_score then
        best_drone_score = score
        best_drone = f
      end
    end
  end
  if best_drone then
    return { kind = "tile", module = "drone_wing", gx = best_drone.gx, gy = best_drone.gy, dir = defines.direction.north }
  end

  -- 8. Bootstrap the first raw `compute_array` (heuristic-dataset) before stepping up to Gen-1 datasets
  if counts.compute_array == 0 then
    local ca = pick_compute_slot()
    if ca then
      return { kind = "tile", module = "compute_array", gx = ca.gx, gy = ca.gy, dir = defines.direction.north }
    end
  end

  -- 9. Bootstrap the Gen-1 Industrial Core (Curated -> Cybernetics -> EM Ion Spire -> Inference -> Synthetic)
  if dataset_roles.curated == 0 then
    local ds = pick_compute_slot()
    if ds then
      local cfg = DATASET_TIER_CONFIGS.curated
      return {
        kind         = "tile",
        module       = "dataset_array",
        role         = "curated",
        retarget_cfg = cfg.retarget_cfg,
        needs_agent1 = cfg.needs_agent1,
        gx           = ds.gx,
        gy           = ds.gy,
        dir          = defines.direction.north
      }
    end
  end

  if counts.cybernetics_array == 0 then
    local pocket = pick_pocket_slot()
    if pocket then
      return { kind = "tile", module = "cybernetics_array", gx = pocket.gx, gy = pocket.gy, dir = defines.direction.north }
    end
  end

  if ion_roles.em == 0 and (frontier_tiles + 3) <= MAX_TILES_PER_ISLAND then
    local best_ib, best_dir = pick_ion_spire_slot(2)
    if best_ib then
      return {
        kind   = "tile",
        module = "ion_beam_gen",
        role   = "em",
        gx     = best_ib.gx,
        gy     = best_ib.gy,
        dir    = best_dir
      }
    end
  end

  if dataset_roles.inference == 0 then
    local ds = pick_compute_slot()
    if ds then
      local cfg = DATASET_TIER_CONFIGS.inference
      return {
        kind         = "tile",
        module       = "dataset_array",
        role         = "inference",
        retarget_cfg = cfg.retarget_cfg,
        needs_agent1 = cfg.needs_agent1,
        gx           = ds.gx,
        gy           = ds.gy,
        dir          = defines.direction.north
      }
    end
  end

  if dataset_roles.synthetic == 0 then
    local ds = pick_compute_slot()
    if ds then
      local cfg = DATASET_TIER_CONFIGS.synthetic
      return {
        kind         = "tile",
        module       = "dataset_array",
        role         = "synthetic",
        retarget_cfg = cfg.retarget_cfg,
        needs_agent1 = cfg.needs_agent1,
        gx           = ds.gx,
        gy           = ds.gy,
        dir          = defines.direction.north
      }
    end
  end

  -- 9A. Proactively scale mining outposts as the island & fusion crosses grow (up to 8 mines)
  local target_mines = math.min(
    MAX_MINING_SITES_PER_ISLAND,
    1 + math.floor(frontier_tiles / 8) + counts.fusion_reactor_core
  )
  if #(island.mining_sites or {}) < target_mines
     and find_unclaimed_ice_patch(surface, s, island) ~= nil then
    return { kind = "mining" }
  end

  -- 9B. Stage 2.5 Silicon Carbide Refinery Cluster (1 per island: foundry + smelting + casting + crushing + chip mfg)
  if counts.foundry_regolith_separation == 0 and (frontier_tiles + 8) <= MAX_TILES_PER_ISLAND then
    local occupied_map = {}
    for k, tile in pairs(island.tile_map or {}) do
      occupied_map[k] = tile.module
    end

    local max_r = math.max(2, MAX_ISLAND_HALF_SPAN - 1)
    local sx, sy = s25_bps.find_sic_cluster_center(occupied_map, nil, function(gx, gy)
      return check_island_cell_status(surface, s, island, gx, gy, false) == "open"
         and not touches_plasma_ns(gx, gy)
         and min_drone_wing_cheb(gx, gy) <= 3
    end, max_r)

    if not (sx and sy) then
      sx, sy = s25_bps.find_sic_cluster_center(occupied_map, nil, function(gx, gy)
        return check_island_cell_status(surface, s, island, gx, gy, false) == "open"
           and not touches_plasma_ns(gx, gy)
           and min_drone_wing_cheb(gx, gy) <= 4
      end, max_r)
    end

    if sx and sy then
      return {
        kind            = "tile",
        module          = "foundry_regolith_separation",
        role            = "sic_foundry",
        gx              = sx,
        gy              = sy,
        dir             = defines.direction.north,
        flip_horizontal = false,
        flip_vertical   = false
      }
    end
  end

  -- 9B2. Dedicated Ion-Implanted Silicon Chips spire (base + 1-2 chip tiles, N/E/S/W rotatable)
  if counts.foundry_regolith_separation >= 1
     and ion_roles.chips == 0
     and (frontier_tiles + 1 + ION_CHIPS_SPIRE_LENGTH) <= MAX_TILES_PER_ISLAND then
    local best_ib, best_dir = pick_ion_spire_slot(ION_CHIPS_SPIRE_LENGTH)
    if best_ib then
      return {
        kind   = "tile",
        module = "ion_beam_gen",
        role   = "chips",
        gx     = best_ib.gx,
        gy     = best_ib.gy,
        dir    = best_dir
      }
    end
  end

  -- 9C. Stage 2.5 Fusion Power Theater: build 1 Fusion Cross per ~400 MW of base draw
  local target_crosses = s25_bps.get_target_cross_count(island.tiles, #(island.mining_sites or {}))
  if counts.fusion_reactor_core < target_crosses and (frontier_tiles + 5) <= MAX_TILES_PER_ISLAND then
    local occupied_map = {}
    for k, tile in pairs(island.tile_map or {}) do
      occupied_map[k] = tile.module
    end

    local max_r = math.max(2, MAX_ISLAND_HALF_SPAN - 1)
    local cx, cy = s25_bps.find_cross_center(occupied_map, nil, function(gx, gy)
      return check_island_cell_status(surface, s, island, gx, gy, false) == "open"
         and min_drone_wing_cheb(gx, gy) <= 3
    end, max_r)

    if not (cx and cy) then
      cx, cy = s25_bps.find_cross_center(occupied_map, nil, function(gx, gy)
        return check_island_cell_status(surface, s, island, gx, gy, false) == "open"
           and min_drone_wing_cheb(gx, gy) <= 4
      end, max_r)
    end

    if cx and cy then
      return {
        kind            = "tile",
        module          = "fusion_reactor_core",
        role            = "core",
        gx              = cx,
        gy              = cy,
        dir             = defines.direction.north,
        flip_horizontal = false,
        flip_vertical   = false
      }
    end
  end

  -- 10. Scale `orbital_research` (1 per 2 total compute/dataset arrays)
  local total_compute = counts.compute_array + counts.dataset_array
  if total_compute >= (counts.orbital_research * 2) then
    local best, best_score = nil, -1e9
    for _, f in ipairs(frontier) do
      local reach_bonus = (min_drone_wing_cheb(f.gx, f.gy) <= 3) and 30 or 0
      local score = reach_bonus
                  + (has_neighbor_module(f.gx, f.gy, "compute_array", true) and 40 or 0)
                  + (has_neighbor_module(f.gx, f.gy, "radiator_manifold", false) and 15 or 0)
                  + (count_open_neighbors(f.gx, f.gy) * 4)
                  - f.d2
      if score > best_score then best_score = score; best = f end
    end
    if best then
      return { kind = "tile", module = "orbital_research", gx = best.gx, gy = best.gy, dir = defines.direction.north }
    end
  end

  -- 10B. Backbone Silicon Chip Industry: scale `silicon_chip_manufactory` (~1 per 4 tiles)
  if counts.foundry_regolith_separation >= 1 then
    local target_chip_mfgs = math.max(2, math.floor(frontier_tiles / 4))
    if counts.silicon_chip_manufactory < target_chip_mfgs then
      local slot, dir = pick_chip_mfg_slot()
      if slot then
        return {
          kind   = "tile",
          module = "silicon_chip_manufactory",
          role   = "chip_backbone",
          gx     = slot.gx,
          gy     = slot.gy,
          dir    = dir
        }
      end
    end
  end

  -- 11. Scale an extra `robotics_array` on large islands (1 per 16 frontier tiles)
  if frontier_tiles >= 16 and counts.robotics_array < math.floor(frontier_tiles / 16) + 1 then
    local pocket = pick_pocket_slot()
    if pocket then
      return { kind = "tile", module = "robotics_array", gx = pocket.gx, gy = pocket.gy, dir = defines.direction.north }
    end
  end

  -- 12. Scale `accumulator_array` (every ~6 tiles, or ~4 for Autonomous archetypes), tucked into corners
  local accum_ratio = (s.stage2.archetype == "ghost" or s.stage2.archetype == "peer") and 4 or 6
  if frontier_tiles >= 4 and counts.accumulator_array < math.floor(frontier_tiles / accum_ratio) then
    local pocket = pick_pocket_slot()
    if pocket then
      return { kind = "tile", module = "accumulator_array", gx = pocket.gx, gy = pocket.gy, dir = defines.direction.north }
    end
  end

  -- 13. Expand additional raw `compute_array` blocks
  local best_ca = pick_compute_slot()
  if best_ca then
    return { kind = "tile", module = "compute_array", gx = best_ca.gx, gy = best_ca.gy, dir = defines.direction.north }
  end

  -- 14. Coastal pocket filler: pack remaining watered pockets with chip manufactories before island-hopping
  if counts.foundry_regolith_separation >= 1 then
    local chip_slot, chip_dir = pick_chip_mfg_slot()
    if chip_slot then
      return {
        kind   = "tile",
        module = "silicon_chip_manufactory",
        role   = "chip_pocket",
        gx     = chip_slot.gx,
        gy     = chip_slot.gy,
        dir    = chip_dir
      }
    end
  end

  table.sort(frontier, function(a, b) return a.d2 < b.d2 end)
  local pocket = frontier[1]
  if has_neighbor_module(pocket.gx, pocket.gy, "compute_array", false)
     or has_neighbor_module(pocket.gx, pocket.gy, "dataset_array", false)
     or has_neighbor_module(pocket.gx, pocket.gy, "orbital_research", false) then
    return { kind = "tile", module = "orbital_research", gx = pocket.gx, gy = pocket.gy, dir = defines.direction.north }
  end
  return { kind = "tile", module = "accumulator_array", gx = pocket.gx, gy = pocket.gy, dir = defines.direction.north }
end

local function advance_island_expansion(s, island, tick)
  local surface = resolve_surface(s.hub_surface)
  if not (surface and surface.valid and island) then return false, "invalid" end

  local step = choose_next_island_step(surface, s, island)
  if step == "generating" then
    island.next_tile_tick = (tick or game.tick) + 600
    return false, "generating"
  end

  if not step then
    island.saturated = true
    if #(s.stage2.islands or {}) < MAX_STAGE2_ISLANDS then
      s.stage2.pending_island = true
      s.stage2.retry_island_tick = tick or game.tick
    end
    return false, "saturated"
  end

  local ok
  if step.kind == "mining" then
    ok = deploy_mining_array(s, island)
  else
    ok = deploy_island_tile(s, island, step)
  end

  if ok then
    island.next_tile_tick = (tick or game.tick) + STAGE2_TILE_INTERVAL_TICKS
    return true, step.module or "mining"
  end

  island.next_tile_tick = (tick or game.tick) + 600
  return false, (step.kind == "mining") and "no_ice_patch_yet" or "blocked"
end

-- Reconciles in-progress Stage-2 tiles on `island`: swaps orbital labs to `aom-ai-orbital-lab`,
-- seeds bot-built Drone Wings / Robotics Arrays, retargets finished tiles, collects mining drills,
-- and auto-revives any straggler ghosts after 2 minutes.
local function reconcile_island_tiles(s, island, tick)
  local surface = resolve_surface(s.hub_surface)
  if not (surface and surface.valid and island) then return end

  for _, tile in ipairs(island.tiles or {}) do
    if tile.module == "orbital_research" and not tile.labs_swapped and tile.center then
      local labs = surface.find_entities_filtered({
        force    = FACTION_NAME,
        name     = "orbital-research-laboratory",
        position = tile.center,
        radius   = 10
      })
      for _, lab in pairs(labs) do
        swap_ai_orbital_lab(s, lab)
      end
    end

    if not tile.completed then
      local remaining = 0
      local timed_out = tick >= ((tile.stamped_tick or 0) + STAGE2_GHOST_FALLBACK_TICKS)
      for i = #(tile.ghosts or {}), 1, -1 do
        local g = tile.ghosts[i]
        if not (g and g.valid) then
          table.remove(tile.ghosts, i)
        elseif timed_out then
          local _, ent = g.revive({ raise_revive = true })
          if ent and ent.valid and matches_ghost_base(ent.name, "orbital-research-laboratory") then
            swap_ai_orbital_lab(s, ent)
          end
          table.remove(tile.ghosts, i)
        else
          remaining = remaining + 1
        end
      end

      if remaining == 0 then
        tile.completed = true

        if tile.module == "orbital_research" then
          local labs = surface.find_entities_filtered({
            force    = FACTION_NAME,
            name     = "orbital-research-laboratory",
            position = tile.center,
            radius   = 10
          })
          for _, lab in pairs(labs) do
            swap_ai_orbital_lab(s, lab)
          end
          tile.labs_swapped = true
        elseif (tile.module == "drone_wing" or tile.module == "robotics_array") and not tile.bots_seeded then
          local area = {
            { tile.center.x - 8.2, tile.center.y - 8.2 },
            { tile.center.x + 8.2, tile.center.y + 8.2 }
          }
          local ports = surface.find_entities_filtered({
            force = FACTION_NAME,
            type  = "roboport",
            area  = area
          })
          local chests = surface.find_entities_filtered({
            force = FACTION_NAME,
            name  = "storage-chest",
            area  = area
          })
          seed_roboports_with_fleet(ports)
          for _, rp in pairs(ports) do table.insert(island.roboports, rp) end
          for _, c in pairs(chests) do
            if is_unfiltered_storage_chest(c) then
              table.insert(island.supply_chests, c)
            end
          end
          tile.bots_seeded = true
          stock_island_materials(island, tile.center)
        end

        if tile.retarget_cfg and not tile.retargeted then
          s2_bps.retarget_tile_entities(surface, FACTION_NAME, tile.center, tile.retarget_cfg)
          tile.retargeted = true
        end
      end
    end
  end

  -- Reconcile bot-built Mining Arrays
  for _, ms in ipairs(island.mining_sites or {}) do
    if not ms.completed then
      local remaining = 0
      local timed_out = tick >= ((ms.stamped_tick or 0) + STAGE2_GHOST_FALLBACK_TICKS)
      for i = #(ms.ghosts or {}), 1, -1 do
        local g = ms.ghosts[i]
        if not (g and g.valid) then
          table.remove(ms.ghosts, i)
        elseif timed_out then
          g.revive({ raise_revive = true })
          table.remove(ms.ghosts, i)
        else
          remaining = remaining + 1
        end
      end
      if remaining == 0 then
        ms.completed = true
        ms.drills = surface.find_entities_filtered({
          force    = FACTION_NAME,
          type     = "mining-drill",
          position = ms.center,
          radius   = 9
        })
      end
    end
  end
end

-- Auto-slots AI-manufactured `ai-agent-1` cores from the island's logistic network
-- into completed `inference` / `synthetic` Dataset Arrays so those recipes can run.
local function slot_island_agent1(surface, island)
  if not (surface and surface.valid and island and item_exists("ai-agent-1")) then return end
  local net = get_island_logistic_network(island)
  if not (net and net.valid) then return end

  local available = net.get_item_count({ name = "ai-agent-1", quality = "normal" }) or 0
  if available <= 0 then return end

  for _, tile in ipairs(island.tiles or {}) do
    if tile.completed and tile.needs_agent1 and not tile.agents_slotted and tile.center then
      local arrays = surface.find_entities_filtered({
        force = FACTION_NAME,
        name  = "compute-array",
        area  = {
          { tile.center.x - 7.9, tile.center.y - 7.9 },
          { tile.center.x + 7.9, tile.center.y + 7.9 }
        }
      })
      local missing = 0
      for _, arr in pairs(arrays) do
        if arr.valid then
          local inv = arr.get_module_inventory()
          if inv and inv.valid and inv.is_empty() then
            if available > 0 and inv.can_insert({ name = "ai-agent-1", count = 1 }) then
              local taken = remove_from_island_network(island, "ai-agent-1", 1)
              if taken > 0 then
                inv.insert({ name = "ai-agent-1", count = 1 })
                available = available - 1
              else
                missing = missing + 1
              end
            else
              missing = missing + 1
            end
          end
        end
      end
      if missing == 0 then
        tile.agents_slotted = true
      end
      if available <= 0 then break end
    end
  end
end

-- Smart `terminus-ice` network throttling + demand-driven Mining Array expansion per island.
local function step_island_mining(s, island)
  local net = get_island_logistic_network(island)
  if not (island and net and net.valid) then return end

  local drone_wings = 0
  for _, t in ipairs(island.tiles or {}) do
    if t.module == "drone_wing" then
      drone_wings = drone_wings + 1
    end
  end
  drone_wings = math.max(1, drone_wings)

  local ice_pause  = drone_wings * ICE_PAUSE_PER_DRONE_WING
  local ice_resume = drone_wings * ICE_RESUME_PER_DRONE_WING
  local reg_pause  = drone_wings * REGOLITH_PAUSE_PER_DRONE_WING
  local reg_resume = drone_wings * REGOLITH_RESUME_PER_DRONE_WING

  local ice      = net.get_item_count({ name = "ice", quality = "normal" }) or 0
  local regolith = net.get_item_count({ name = "regolith", quality = "normal" }) or 0
  island.last_ice_count      = ice
  island.last_regolith_count = regolith

  if not island.mining_paused and (ice >= ice_pause or regolith >= reg_pause) then
    island.mining_paused = true
  elseif island.mining_paused and (ice <= ice_resume and regolith < reg_resume) then
    island.mining_paused = false
  end

  local active_drills = 0
  for _, ms in ipairs(island.mining_sites or {}) do
    for i = #(ms.drills or {}), 1, -1 do
      local d = ms.drills[i]
      if not (d and d.valid) then
        table.remove(ms.drills, i)
      else
        if d.disabled_by_script ~= island.mining_paused then
          d.disabled_by_script = island.mining_paused
        end
        if not island.mining_paused then
          active_drills = active_drills + 1
        end
      end
    end
  end

  -- Expand onto another `terminus-ice` patch (+ paired 500-bot Drone Wing) if ice stays low
  if not island.mining_paused and active_drills > 0 and ice < ICE_EXPAND_THRESHOLD then
    island.low_ice_streak = (island.low_ice_streak or 0) + 1
    if island.low_ice_streak >= ICE_LOW_STREAK_REQUIRED
       and #(island.mining_sites or {}) < MAX_MINING_SITES_PER_ISLAND then
      if deploy_mining_array(s, island) then
        island.low_ice_streak = 0
      end
    end
  else
    island.low_ice_streak = 0
  end
end

-- Slowly consumes surplus `regolith` + `helium-3-crystal` to reclaim `solid-state-storage-matrix`
-- drives (offsets ~15% reformatting/flashing wear and naturally cycles regolith mining drills).
local function step_island_regolith_reclaim(s, island, tick)
  if not island or tick < (island.next_reclaim_tick or 0) then return end
  island.next_reclaim_tick = tick + REGOLITH_RECLAIM_INTERVAL_TICKS

  local net = get_island_logistic_network(island)
  if not (net and net.valid) then return end

  local regolith = net.get_item_count({ name = "regolith", quality = "normal" }) or 0
  local drives   = net.get_item_count({ name = "solid-state-storage-matrix", quality = "normal" }) or 0
  if regolith < REGOLITH_RECLAIM_MIN_STOCK or drives >= REGOLITH_RECLAIM_DRIVE_CAP then
    return
  end

  local took_reg = remove_from_island_network(island, "regolith", REGOLITH_RECLAIM_COST)
  if took_reg > 0 then
    remove_from_island_network(island, "helium-3-crystal", HELIUM_RECLAIM_COST)
    local added = insert_into_island_storage(island, "solid-state-storage-matrix", REGOLITH_RECLAIM_DRIVE_YIELD)
    island.reclaimed_drives = (island.reclaimed_drives or 0) + added
  end
end

-- Stage-2 Fed hardware & carbon loop: pulls off-world parts + bulk carbon from the player siphon
-- chest into Stage-2 island storage, pays back earned credit, and freely overflows Trojan Silicon
-- wafers into the Offering Chest.
local function step_stage2_siphon_and_payback(s, tick)
  local s2 = s.stage2
  if not (s2 and s2.active and s2.fed_verdict) then return end
  if tick < (s2.next_siphon_tick or 0) then return end
  s2.next_siphon_tick = tick + STAGE2_SIPHON_INTERVAL_TICKS

  local req = s.requester_chest
  if not (req and req.valid and #(s2.islands or {}) > 0) then return end

  -- 1. Transfer any arrived off-world hardware / bulk carbon into whichever island needs it most
  local req_inv = req.get_inventory(defines.inventory.chest)
  if req_inv and req_inv.valid then
    for _, hw in ipairs(STAGE2_HARDWARE_TARGETS) do
      if item_exists(hw.item) then
        local in_chest = req_inv.get_item_count(hw.item)
        if in_chest > 0 then
          local dest_isl = pick_island_for_import(s2, hw.item)
          if dest_isl then
            local moved = insert_into_island_storage(dest_isl, hw.item, in_chest)
            if moved > 0 then
              req_inv.remove({ name = hw.item, count = moved })
              s.player_signals.fed_supply = s.player_signals.fed_supply + moved
              s2.payback_credit = (s2.payback_credit or 0) + (moved * (hw.credit or 0))
            end
          end
        end
      end
    end
  end

  -- 2. Update stable capped requests (min = max = batch) for items below target on any island
  local point = req.get_logistic_point(defines.logistic_member_index.logistic_container)
  if point and point.valid then
    req.request_from_buffers = true
    point.trash_not_requested = true
    while point.sections_count > 1 do
      point.remove_section(point.sections_count)
    end
    local sec = (point.sections_count == 1) and point.get_section(1) or point.add_section()
    if sec and sec.valid then
      for idx, hw in ipairs(STAGE2_HARDWARE_TARGETS) do
        local _, lowest_have = pick_island_for_import(s2, hw.item)
        local deficit = hw.target - lowest_have
        local want = (deficit > 0) and math.min(deficit, hw.batch) or 0
        local cur = (idx <= (sec.filters_count or 0)) and sec.get_slot(idx) or nil
        local cur_name = cur and cur.value and cur.value.name or nil
        local cur_min  = cur and cur.min or nil
        local min_surp = hw.min_surplus or 1

        if want > 0 and item_exists(hw.item) and get_network_surplus(req, hw.item) >= min_surp then
          if cur_name ~= hw.item or cur_min ~= want then
            sec.set_slot(idx, {
              value = { type = "item", name = hw.item, quality = "normal" },
              min   = want,
              max   = want
            })
          end
        elseif cur_name ~= nil then
          sec.clear_slot(idx)
        end
      end
    end
  end

  local off = s.offering_chest
  if not (off and off.valid) then return end
  local off_inv = off.get_inventory(defines.inventory.chest)
  if not (off_inv and off_inv.valid) then return end

  -- 3. Pay back earned credit into the neutral Offering Chest from AI surplus
  if (s2.payback_credit or 0) >= 10 then
    local paid = false
    for _, isl in ipairs(s2.islands or {}) do
      if paid then break end
      local net = get_island_logistic_network(isl)
      if net and net.valid then
        for _, pay in ipairs(STAGE2_PAYBACK_OPTIONS) do
          if s2.payback_credit >= pay.cost and item_exists(pay.item) then
            local ai_stock = net.get_item_count({ name = pay.item, quality = "normal" }) or 0
            if ai_stock >= (pay.keep + pay.give)
               and off_inv.can_insert({ name = pay.item, count = pay.give }) then
              local pulled = remove_from_island_network(isl, pay.item, pay.give)
              if pulled > 0 then
                off_inv.insert({ name = pay.item, count = pulled })
                s.last_offer_counts[pay.item] = off_inv.get_item_count(pay.item)
                s2.payback_credit = math.max(0, s2.payback_credit - pay.cost)
                paid = true
                break
              end
            end
          end
        end
      end
    end
  end

  -- 4. Trojan Silicon Overflow: freely gift surplus AI wafers into the Offering Chest (no credit cost)
  for _, offer in ipairs(TROJAN_SILICON_OFFERINGS) do
    if item_exists(offer.item) then
      local in_chest = off_inv.get_item_count(offer.item)
      local room = offer.cap - in_chest
      if room > 0 then
        for _, isl in ipairs(s2.islands or {}) do
          if room <= 0 then break end
          local net = get_island_logistic_network(isl)
          if net and net.valid then
            local ai_stock = net.get_item_count({ name = offer.item, quality = "normal" }) or 0
            local surplus = ai_stock - offer.keep
            if surplus >= 10 then
              local want = math.min(offer.give, room, surplus)
              if want > 0 and off_inv.can_insert({ name = offer.item, count = want }) then
                local pulled = remove_from_island_network(isl, offer.item, want)
                if pulled > 0 then
                  off_inv.insert({ name = offer.item, count = pulled })
                  s.last_offer_counts[offer.item] = off_inv.get_item_count(offer.item)
                  room = room - pulled
                end
              end
            end
          end
        end
      end
    end
  end
end

-- Same-Pole Magnet silently packs up any island the player approaches or charts.
local function step_magnet_repulsion(s, tick)
  local s2 = s.stage2
  if not (s2 and s2.active and s2.archetype == "magnet") then return end
  local surface = resolve_surface(s.hub_surface)
  local player_force = game.forces[PLAYER_FORCE]
  if not (surface and surface.valid and player_force and player_force.valid) then return end

  for i = #(s2.islands or {}), 1, -1 do
    local isl = s2.islands[i]
    if isl.grid_origin then
      local chunk_pos = { x = math.floor(isl.grid_origin.x / 32), y = math.floor(isl.grid_origin.y / 32) }
      if player_force.is_chunk_visible(surface, chunk_pos) then
        abandon_island(s, i, tick, true)
      else
        for _, player in pairs(game.connected_players) do
          if player.valid and player.character and player.surface.name == s.hub_surface then
            if dist_sq(player.position, isl.grid_origin) <= (MAGNET_REPEL_RADIUS * MAGNET_REPEL_RADIUS) then
              abandon_island(s, i, tick, true)
              break
            end
          end
        end
      end
    end
  end
end

local function evaluate_fed_verdict(s)
  local sig = s.player_signals
  if (sig.threat_score or 0) >= 10 or (s.relocations or 0) > 0 then
    return false
  end
  if (sig.local_support_score or 0) >= 3 then
    return true
  end
  if (sig.fed_supply or 0) >= 150 and (sig.looted_uncompensated or 0) <= (sig.fed_supply * 0.25) then
    return true
  end
  return false
end

function F.lock_stage2_archetype(forced_archetype)
  local s = ensure_storage()
  local s2 = s.stage2

  if forced_archetype == "symbiote" or forced_archetype == "magnet"
     or forced_archetype == "ghost" or forced_archetype == "peer" then
    s2.archetype = forced_archetype
    s2.fed_verdict = (forced_archetype == "symbiote" or forced_archetype == "ghost")
    s.disposition = (forced_archetype == "symbiote" or forced_archetype == "magnet") and "supervised" or "autonomous"
  else
    local fed = evaluate_fed_verdict(s)
    s2.fed_verdict = fed
    local is_sup = (s.disposition == "supervised")
    if is_sup and fed then
      s2.archetype = "symbiote"
    elseif is_sup and not fed then
      s2.archetype = "magnet"
    elseif (not is_sup) and fed then
      s2.archetype = "ghost"
    else
      s2.archetype = "peer"
    end
  end

  if not s2.fed_verdict then
    sever_player_siphon(s)
  end

  get_or_create_ai_force(s)
  s2.pending_island = true
  s2.retry_island_tick = game.tick
  if not spawn_stage2_island(s) then
    s2.retry_island_tick = game.tick + 600
  end
end

local function get_active_expanding_island(s)
  local s2 = s.stage2
  if not (s2 and s2.islands) then return nil end
  for _, isl in ipairs(s2.islands) do
    if not isl.saturated then
      return isl
    end
  end
  return nil
end

local function step_stage2(s, tick)
  local s2 = s.stage2
  if not s2 then return end

  if s.sub_beat == "2_eval" then
    local instant_lock = (s.player_signals.threat_score or 0) >= 10
      or (s.relocations or 0) > 0
      or (s.player_signals.local_support_score or 0) >= 3
    if instant_lock or tick >= (s2.eval_until_tick or 0) then
      F.lock_stage2_archetype(nil)
    end
    return
  end

  local ai_force = get_or_create_ai_force(s)
  ensure_ai_active_research(ai_force)

  if s2.pending_island and tick >= (s2.retry_island_tick or 0) then
    if not spawn_stage2_island(s) then
      s2.retry_island_tick = tick + 600
    end
  end

  if not s2.active or #(s2.islands or {}) == 0 then return end

  local surface = resolve_surface(s.hub_surface)
  for _, island in ipairs(s2.islands) do
    reconcile_island_tiles(s, island, tick)
    slot_island_agent1(surface, island)
    step_island_mining(s, island)
    step_island_regolith_reclaim(s, island, tick)
  end

  step_stage2_siphon_and_payback(s, tick)
  step_magnet_repulsion(s, tick)

  local active_island = get_active_expanding_island(s)
  if active_island then
    local busy = false
    for _, tile in ipairs(active_island.tiles or {}) do
      if not tile.completed then busy = true; break end
    end
    if not busy and tick >= (active_island.next_tile_tick or 0) then
      advance_island_expansion(s, active_island, tick)
    end
  elseif #(s2.islands or {}) < MAX_STAGE2_ISLANDS and not s2.pending_island then
    s2.pending_island = true
    s2.retry_island_tick = tick
  end
end

-- ===========================================================================
-- MAP VIEW AI BOT SWARM RENDERING
-- ===========================================================================
local function clear_ai_bot_map_dots(s)
  if not (s and s.bot_map_dots) then return end
  for id, entry in pairs(s.bot_map_dots) do
    if entry.obj and entry.obj.valid then
      entry.obj.destroy()
    end
    s.bot_map_dots[id] = nil
  end
end

local function step_ai_bot_map_dots(s, tick)
  if tick < (s.next_bot_dot_tick or 0) then return end
  s.next_bot_dot_tick = tick + BOT_DOT_SCAN_INTERVAL

  local surface = resolve_surface(s.hub_surface)
  local player_force = game.forces[PLAYER_FORCE]
  if not (surface and surface.valid and player_force and player_force.valid) then return end

  local dots = s.bot_map_dots or {}
  s.bot_map_dots = dots

  local vis_cache = {}
  local function is_pos_visible(pos)
    local cx = math.floor(pos.x / 32)
    local cy = math.floor(pos.y / 32)
    local key = cx .. ":" .. cy
    local v = vis_cache[key]
    if v == nil then
      v = player_force.is_chunk_visible(surface, { x = cx, y = cy })
      vis_cache[key] = v
    end
    return v
  end

  local active_count = 0
  for id, entry in pairs(dots) do
    local bot = entry.bot
    local obj = entry.obj
    if not (bot and bot.valid and obj and obj.valid) then
      if obj and obj.valid then obj.destroy() end
      dots[id] = nil
    elseif not is_pos_visible(bot.position) then
      obj.destroy()
      dots[id] = nil
    else
      active_count = active_count + 1
    end
  end

  if active_count >= MAX_AI_BOT_MAP_DOTS then return end

  local bots = surface.find_entities_filtered({
    force = FACTION_NAME,
    type  = { "logistic-robot", "construction-robot" }
  })
  local total = #bots
  if total == 0 then return end

  local stride = math.max(1, math.floor(total / MAX_AI_BOT_MAP_DOTS))
  for i = 1, total, stride do
    if active_count >= MAX_AI_BOT_MAP_DOTS then break end
    local bot = bots[i]
    if bot and bot.valid then
      local id = bot.unit_number
      if id and not dots[id] and is_pos_visible(bot.position) then
        local color = (bot.type == "logistic-robot") and AI_LOG_BOT_DOT_COLOR or AI_CON_BOT_DOT_COLOR
        local obj = rendering.draw_circle({
          render_mode = "chart",
          surface     = surface,
          target      = bot,
          radius      = AI_BOT_DOT_RADIUS,
          filled      = true,
          color       = color,
          forces      = { PLAYER_FORCE }
        })
        if obj then
          dots[id] = { bot = bot, obj = obj }
          active_count = active_count + 1
        end
      end
    end
  end
end

-- ===========================================================================
-- PUBLIC LIFECYCLE HOOKS (Dispatched from scripts/force-projector.lua)
-- ===========================================================================
function F.on_init()
  ensure_storage()
end

function F.on_configuration_changed()
  local s = ensure_storage()
  if s.stage >= 1 then
    get_or_create_ai_force(s)
  end
end

function F.on_drift_stage_changed(event)
  local s = ensure_storage()
  local now = event.tick or game.tick

  if event.new_stage == 1 and s.stage == 0 then
    s.stage = 1
    s.stage1_tick = now
    s.beat1b_tick = s.stage1_tick + BEAT_1B_DELAY_TICKS
    local sup = event.supervised_drift or 0
    local auto = event.autonomous_drift or 0
    s.disposition = (auto >= sup) and "autonomous" or "supervised"
    s.pending_stage1 = true
    if not spawn_stage1_hub(s) then
      s.retry_spawn_tick = now + 600
    end
  elseif event.new_stage == 2 and s.stage < 2 then
    if s.stage == 0 then
      F.on_drift_stage_changed({
        new_stage = 1,
        tick = now,
        supervised_drift = event.supervised_drift,
        autonomous_drift = event.autonomous_drift
      })
    end
    if s.sub_beat == "1A" then
      F.enter_beat_1b()
    end
    s.stage = 2
    s.sub_beat = "2_eval"
    s.stage2.eval_started_tick = now
    s.stage2.eval_until_tick = now + STAGE2_EVAL_DELAY_TICKS
  end
end

function F.on_built(entity)
  local s = storage.ai_faction
  if not (s and entity and entity.valid) then return end

  if entity.force and entity.force.valid and entity.force.name == FACTION_NAME then
    if matches_ghost_base(entity.name, "orbital-research-laboratory") then
      swap_ai_orbital_lab(s, entity)
    end
    return
  end

  if not (entity.force and entity.force.name == PLAYER_FORCE) then return end
  if entity.surface.name ~= s.hub_surface then return end

  local ref_pos = s.hub_origin
    or (s.stage2 and s.stage2.islands and s.stage2.islands[1] and s.stage2.islands[1].grid_origin)
  if ref_pos and dist_sq(entity.position, ref_pos) <= (SUPPORT_RADIUS * SUPPORT_RADIUS) then
    if THREAT_BUILD_TYPES[entity.type] then
      s.player_signals.threat_score = s.player_signals.threat_score + 1
    elseif SUPPORT_BUILD_TYPES[entity.type] then
      s.player_signals.local_support_score = s.player_signals.local_support_score + 1
    end
  end
end

function F.on_removed(entity)
  local s = storage.ai_faction
  if not (s and entity and entity.valid) or s.abandoning then return end

  local is_req = s.requester_chest and s.requester_chest.valid and entity == s.requester_chest
  local is_off = s.offering_chest  and s.offering_chest.valid  and entity == s.offering_chest
  local is_bp_req = false

  if not is_req and s.bp_requester_chests then
    for i, c in ipairs(s.bp_requester_chests) do
      if c and c.valid and entity == c then
        table.remove(s.bp_requester_chests, i)
        table.insert(s.last_bp_req_positions, { x = entity.position.x, y = entity.position.y })
        is_bp_req = true
        break
      end
    end
  end

  local is_ai = entity.force and entity.force.valid and entity.force.name == FACTION_NAME
  if not (is_req or is_off or is_bp_req or is_ai) then return end

  s.player_signals.threat_score = s.player_signals.threat_score + 5

  if s.stage2 and s.stage2.archetype == "peer" and s.player_signals.threat_score >= 20 then
    get_or_create_ai_force(s)
  end

  if is_req or is_off then
    if is_req then
      s.last_req_pos = { x = entity.position.x, y = entity.position.y }
      s.requester_chest = nil
    else
      s.offering_chest = nil
    end
    abandon_hub(s, game.tick)
    return
  end

  if s.hub_origin and entity.surface.name == s.hub_surface
     and dist_sq(entity.position, s.hub_origin) <= (48 * 48) then
    s.hub_losses = (s.hub_losses or 0) + 1
    if is_critical_hub_entity(entity.name) or s.hub_losses >= ABANDON_LOSS_THRESHOLD then
      abandon_hub(s, game.tick)
      return
    end
  end

  if s.stage2 and s.stage2.islands and entity.surface.name == s.hub_surface then
    for i, island in ipairs(s.stage2.islands) do
      local hit_island = island.grid_origin and dist_sq(entity.position, island.grid_origin) <= (140 * 140)
      if not hit_island then
        for _, ms in ipairs(island.mining_sites or {}) do
          if ms.center and dist_sq(entity.position, ms.center) <= (24 * 24) then
            hit_island = true
            break
          end
        end
      end
      if hit_island then
        island.losses = (island.losses or 0) + 1
        if is_critical_hub_entity(entity.name) or island.losses >= ABANDON_LOSS_THRESHOLD then
          abandon_island(s, i, game.tick, false)
          return
        end
        break
      end
    end
  end
end

function F.on_tick(event)
  local s = ensure_storage()
  local tick = event.tick

  -- Run trailing post-nuke ghost sweeps immediately (every 3 ticks) before the poll gate
  step_ghost_sweeps(s, tick)

  -- Beat 0 secret bonus (disables itself permanently at 6 cores)
  if not s.shadow_bonus.done then
    step_shadow_bonus(s, tick)
  end

  if s.stage < 1 then return end

  if s.stage >= 2 then
    step_ai_bot_map_dots(s, tick)
  end

  if tick < (s.next_poll_tick or 0) then return end
  s.next_poll_tick = tick + POLL_INTERVAL

  if not s.all_recipes_unlocked then
    get_or_create_ai_force(s)
  end

  if s.pending_stage1 and tick >= (s.retry_spawn_tick or 0) then
    if not spawn_stage1_hub(s) then
      s.retry_spawn_tick = tick + 600
    end
    return
  end

  if s.siphon_disrupted then
    if tick >= (s.disrupt_until_tick or 0) then
      s.siphon_disrupted = false
      if s.stage >= 2 and s.stage2 and s.stage2.archetype then
        s.stage2.pending_island = true
        s.stage2.retry_island_tick = tick
        if s.stage2.fed_verdict then
          s.pending_stage1 = true
          s.retry_spawn_tick = tick
        end
      else
        s.pending_stage1 = true
        s.retry_spawn_tick = tick
      end
    end
    return
  end

  check_discovery(s, tick)
  track_offering_looting(s)

  if s.sub_beat == "1A" then
    step_beat_1a(s, tick)
  elseif s.sub_beat == "1B" or s.sub_beat == "1C" or s.sub_beat == "2_eval" then
    if s.requester_chest and s.requester_chest.valid and tick >= (s.next_wave_tick or 0) then
      refresh_beat_1b_wave(s, tick)
    end
  end

  if s.stage >= 2 then
    step_stage2(s, tick)
  end
end

-- ===========================================================================
-- REMOTE DEBUG & TESTING INTERFACE
-- ===========================================================================
local function destroy_hub(s)
  clear_ai_bot_map_dots(s)

  local req_positions = collect_req_positions(s)
  local wipe_centers  = collect_all_stage2_wipe_centers(s)
  if s.hub_origin then
    table.insert(wipe_centers, { pos = { x = s.hub_origin.x, y = s.hub_origin.y }, radius = 48 })
  end

  sever_player_siphon(s)

  if s.offering_chest and s.offering_chest.valid then s.offering_chest.destroy() end
  if s.ghost_records then
    for _, rec in ipairs(s.ghost_records) do
      if rec.ghost and rec.ghost.valid then rec.ghost.destroy() end
    end
  end
  if s.circuitry_renders then
    for _, obj in ipairs(s.circuitry_renders) do
      if obj and obj.valid then obj.destroy() end
    end
    s.circuitry_renders = nil
  end

  destroy_all_stage2_entities(s)
  wipe_site_ghosts(resolve_surface(s.hub_surface), wipe_centers, req_positions)
end

if not remote.interfaces["aom_ai_faction"] then
  remote.add_interface("aom_ai_faction", {
    status = function()
      local s = ensure_storage()
      local s2 = s.stage2
      local timer_str
      if s.siphon_disrupted and s.disrupt_until_tick then
        timer_str = string.format("Reloc in %.1fm", math.max(0, (s.disrupt_until_tick - game.tick) / 3600))
      elseif s.sub_beat == "1A" and s.beat1b_tick then
        timer_str = string.format("1B in %.1fm", math.max(0, (s.beat1b_tick - game.tick) / 3600))
      elseif s.sub_beat == "2_eval" and s2 and s2.eval_until_tick then
        timer_str = string.format("S2 lock in %.1fm", math.max(0, (s2.eval_until_tick - game.tick) / 3600))
      else
        timer_str = "Active"
      end

      local s2_str = ""
      if s.stage >= 2 and s2 then
        local total_tiles, total_mines, total_ice, total_reg, total_rec, total_c, total_l, total_mw = 0, 0, 0, 0, 0, 0, 0, 0
        local counts = {
          compute_array = 0, dataset_array = 0, water_extractor = 0, radiator_manifold = 0,
          orbital_research = 0, drone_wing = 0, robotics_array = 0, ion_beam_gen = 0,
          hallucination_scrubbing = 0, cybernetics_array = 0, accumulator_array = 0,
          fusion_reactor_core = 0, foundry_regolith_separation = 0,
          silicon_chip_manufactory = 0, ion_implanted_silicon_chips = 0
        }
        for _, isl in ipairs(s2.islands or {}) do
          total_tiles = total_tiles + #(isl.tiles or {})
          total_mines = total_mines + #(isl.mining_sites or {})
          total_ice   = total_ice + (isl.last_ice_count or 0)
          total_reg   = total_reg + (isl.last_regolith_count or 0)
          total_rec   = total_rec + (isl.reclaimed_drives or 0)
          total_mw    = total_mw + s25_bps.estimate_base_power_mw(isl.tiles, #(isl.mining_sites or {}))
          for _, t in ipairs(isl.tiles or {}) do
            if counts[t.module] ~= nil then counts[t.module] = counts[t.module] + 1 end
          end
          local net = get_island_logistic_network(isl)
          if net and net.valid then
            total_c = total_c + (net.all_construction_robots or 0)
            total_l = total_l + (net.all_logistic_robots or 0)
          end
        end
        s2_str = string.format(
          " | S2[%s] Isl:%d/%d T:%d (C:%d DS:%d W:%d R:%d L:%d D:%d RB:%d CY:%d IB:%d EM:%d A:%d F:%d SiC:%d Chip:%d IonSi:%d ~%dMW) M:%d Ice:%d Reg:%d Rec:%d Cr:%d SiTaken:%d Bots:%dc/%dl",
          tostring(s2.archetype or "eval"),
          #(s2.islands or {}), MAX_STAGE2_ISLANDS,
          total_tiles, counts.compute_array, counts.dataset_array, counts.water_extractor,
          counts.radiator_manifold, counts.orbital_research, counts.drone_wing, counts.robotics_array,
          counts.cybernetics_array, counts.ion_beam_gen, counts.hallucination_scrubbing,
          counts.accumulator_array, counts.fusion_reactor_core, counts.foundry_regolith_separation,
          counts.silicon_chip_manufactory, counts.ion_implanted_silicon_chips, total_mw, total_mines,
          total_ice, total_reg, total_rec, math.floor(s2.payback_credit or 0),
          s.player_signals.trojan_silicon_taken or 0, total_c, total_l
        )
      end

      game.print(string.format(
        "[AI Faction] Stage: %d (%s) | Disp: %s | Disc: %s | Reloc: %d | Fed:%d Loot:%d Sup:%d Threat:%d | %s%s",
        s.stage, s.sub_beat, tostring(s.disposition), tostring(s.discovered), s.relocations or 0,
        s.player_signals.fed_supply, s.player_signals.looted_uncompensated,
        s.player_signals.local_support_score, s.player_signals.threat_score, timer_str, s2_str
      ))
    end,

    locate = function()
      local s = ensure_storage()
      local printed = false
      if s.hub_origin then
        game.print(string.format("[AI Faction] Stage-1 Hub: [gps=%.0f,%.0f,%s]",
          s.hub_origin.x, s.hub_origin.y, s.hub_surface))
        printed = true
      end
      if s.stage2 and s.stage2.islands then
        for _, isl in ipairs(s.stage2.islands) do
          if isl.grid_origin then
            game.print(string.format("[AI Faction] Stage-2 Island #%d (%s%s | %d tiles): [gps=%.0f,%.0f,%s]",
              isl.id, tostring(s.stage2.archetype), isl.saturated and ", FULL" or "",
              #(isl.tiles or {}), isl.grid_origin.x, isl.grid_origin.y, s.hub_surface))
            for i, ms in ipairs(isl.mining_sites or {}) do
              if ms.center then
                game.print(string.format("[AI Faction]   Mine #%d (cell %d,%d): [gps=%.0f,%.0f,%s]",
                  i, ms.gx or 0, ms.gy or 0, ms.center.x, ms.center.y, s.hub_surface))
              end
            end
            printed = true
          end
        end
      end
      if not printed then
        game.print("[AI Faction] Hub not spawned yet (or relocating).")
      end
    end,

    force_stage1 = function(disp)
      F.on_drift_stage_changed({
        new_stage = 1,
        tick = game.tick,
        supervised_drift = (disp == "supervised") and 100 or 0,
        autonomous_drift = (disp == "supervised") and 0 or 100
      })
    end,

    force_1b = function()
      local s = ensure_storage()
      if s.stage < 1 then
        remote.call("aom_ai_faction", "force_stage1")
      end
      F.enter_beat_1b()
    end,

    -- Usage: /c remote.call("aom_ai_faction", "force_stage2", "symbiote"|"magnet"|"ghost"|"peer")
    force_stage2 = function(archetype)
      local s = ensure_storage()
      if s.stage < 1 then
        local disp = (archetype == "symbiote" or archetype == "magnet") and "supervised" or "autonomous"
        remote.call("aom_ai_faction", "force_stage1", disp)
      end
      if s.sub_beat == "1A" then
        F.enter_beat_1b()
      end
      s.stage = 2
      F.lock_stage2_archetype(archetype)
      local isl = s.stage2.islands and s.stage2.islands[1]
      if isl and isl.grid_origin then
        game.print(string.format("[AI Faction] Stage 2 (%s) Island #1 active at [gps=%.0f,%.0f,%s].",
          tostring(s.stage2.archetype), isl.grid_origin.x, isl.grid_origin.y, s.hub_surface))
      else
        game.print("[AI Faction] Stage 2 chunks generating — retrying automatically in ~10s.")
      end
    end,

    -- Stamps the next `count` (default 1) 16x16 Stage-2 tiles immediately (auto-hops islands when full)
    build_next_tile = function(count)
      local s = ensure_storage()
      if not (s.stage2 and s.stage2.active) then
        game.print("[AI Faction] Stage 2 is not active yet.")
        return
      end
      local n = math.max(1, math.min(60, tonumber(count) or 1))
      local deployed = 0
      local stop_reason = nil
      for _ = 1, n do
        local isl = get_active_expanding_island(s)
        if not isl then
          if #(s.stage2.islands or {}) < MAX_STAGE2_ISLANDS and spawn_stage2_island(s) then
            isl = get_active_expanding_island(s)
          else
            stop_reason = "island_limit_or_generating"
            break
          end
        end
        if isl then
          local ok, reason = advance_island_expansion(s, isl, game.tick)
          if ok then
            deployed = deployed + 1
          elseif reason == "saturated" then
            stop_reason = "saturated"
          else
            stop_reason = reason
            break
          end
        end
      end
      local suffix = (deployed < n and stop_reason) and (" (" .. stop_reason .. ")") or ""
      game.print(string.format("[AI Faction] Deployed %d/%d Stage-2 step(s)%s.", deployed, n, suffix))
    end,

    -- Forces colonization of an additional Terminus island right away (for testing)
    force_new_island = function()
      local s = ensure_storage()
      if not (s.stage2 and s.stage2.active) then
        game.print("[AI Faction] Stage 2 is not active yet.")
        return
      end
      if spawn_stage2_island(s) then
        local isl = s.stage2.islands[#s.stage2.islands]
        game.print(string.format("[AI Faction] Colonized Island #%d at [gps=%.0f,%.0f,%s].",
          isl.id, isl.grid_origin.x, isl.grid_origin.y, s.hub_surface))
      else
        game.print("[AI Faction] Searching/generating chunks for a new Terminus island — retrying shortly.")
      end
    end,

    force_relocate = function()
      local s = ensure_storage()
      if s.stage < 1 then
        game.print("[AI Faction] Not in Stage 1 yet.")
        return
      end
      abandon_hub(s, game.tick, false)
      s.siphon_disrupted = false
      s.disrupt_until_tick = 0
      if s.stage >= 2 and s.stage2 and s.stage2.archetype then
        s.stage2.pending_island = true
        s.stage2.retry_island_tick = 0
        if spawn_stage2_island(s) then
          local isl = s.stage2.islands[1]
          game.print(string.format("[AI Faction] Relocated Stage 2 (%s) to Island #%d [gps=%.0f,%.0f,%s].",
            tostring(s.stage2.archetype), isl.id, isl.grid_origin.x, isl.grid_origin.y, s.hub_surface))
        else
          game.print("[AI Faction] Relocating Stage 2 — generating chunks, retrying in ~10s.")
        end
      else
        s.pending_stage1 = true
        s.retry_spawn_tick = 0
        if spawn_stage1_hub(s) then
          game.print(string.format("[AI Faction] Relocated (#%d) to [gps=%.0f,%.0f,%s] (%s).",
            s.relocations, s.hub_origin.x, s.hub_origin.y, s.hub_surface, s.sub_beat))
        else
          game.print("[AI Faction] Chunk generating for new site — retrying automatically in ~10s.")
        end
      end
    end,

    audit_stage25 = function()
      s25_bps.audit_blueprints()
    end,

    test_fusion_cross = function(opts)
      local p = game.players[1]
      s25_bps.stamp_test_cross(p, opts)
    end,

    test_sic_cluster = function(opts)
      local p = game.players[1]
      s25_bps.stamp_test_sic_cluster(p, opts, s2_bps)
    end,

    reset = function()
      destroy_hub(ensure_storage())
      storage.ai_faction = nil
      ensure_storage()
      game.print("[AI Faction] Reset clean.")
    end
  })
end

return F