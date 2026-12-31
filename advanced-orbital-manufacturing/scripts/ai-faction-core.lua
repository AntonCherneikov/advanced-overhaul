-- scripts/ai-faction-core.lua
-- Shared configuration, storage/migration, force setup, spatial/chest helpers,
-- and nuke ghost-wipe / abandonment routines for `aom_ai_faction`.

local s2_bps = require("scripts.ai-faction-stage2-blueprints")

local C = {}

-- ===========================================================================
-- CONFIGURATION
-- ===========================================================================
C.FACTION_NAME    = "aom_ai_faction"
C.PLAYER_FORCE    = "player"
C.PRIMARY_SURFACE = "terminus"
C.POLL_INTERVAL   = 300 -- 5s cadence (lightweight on large saves)

-- Map View AI bot swarm rendering (C++ animates attached dots at 60 FPS)
C.BOT_DOT_SCAN_INTERVAL = 120
C.MAX_AI_BOT_MAP_DOTS   = 500
C.AI_BOT_DOT_RADIUS     = 0.9
C.AI_LOG_BOT_DOT_COLOR  = { r = 0.06, g = 0.08, b = 0.10, a = 0.95 }
C.AI_CON_BOT_DOT_COLOR  = { r = 0.16, g = 0.36, b = 0.42, a = 0.90 }

C.REQUESTER_CHEST_NAME = "requester-chest"
C.OFFERING_CHEST_NAME  = "steel-chest"
C.RELAY_NAME           = "aom-hidden-relay-roboport"
C.RESOURCE_NAME        = "terminus-ice"

C.BEAT_1B_DELAY_TICKS  = 20 * 60 * 60 -- 72,000 ticks (20 minutes after 1A)
C.WAVE_MIN_TICKS       = 90 * 60      -- 1.5 min between randomized 1B waves
C.WAVE_MAX_TICKS       = 150 * 60     -- 2.5 min between randomized 1B waves
C.DISCOVERY_RADIUS     = 52           -- Tiles from hub center for proximity discovery
C.SUPPORT_RADIUS       = 96           -- Radius watching for player-built mines/support
C.DISRUPT_COOLDOWN     = 18 * 60 * 60 -- 18 min backoff if player breaks/nukes a hub/island

-- Nuke / destruction ghost-wipe & relocation tuning
C.AVOID_SITE_RADIUS          = 160      -- Tiles (5 chunks) kept clear of any nuked/abandoned site
C.ABANDON_LOSS_THRESHOLD     = 3        -- Total hub/island entity losses before abandoning
C.GHOST_SWEEP_TICKS          = 5 * 60   -- 5s trailing sweep catches post-death & shockwave ghosts
C.RELOAD_OFFERING_AFTER_NUKE = false    -- Prevent infinite Offering Chest farming by nuking

-- Stage 2 dynamic island expansion & bot fleet tuning (UPS-capped)
C.STAGE2_EVAL_DELAY_TICKS     = 20 * 60 * 60 -- 20 min post-discovery eval window (if not forced)
C.STAGE2_TILE_INTERVAL_TICKS  = 90 * 60      -- 90s between new 16x16 expansion tiles
C.STAGE2_GHOST_FALLBACK_TICKS = 120 * 60     -- Auto-revive any straggler ghost after 2 min
C.STAGE2_CON_BOTS_PER_PORT    = 15           -- 4 roboports * 15 = 60 construction bots / Drone Wing
C.STAGE2_LOG_BOTS_PER_PORT    = 50           -- 4 roboports * 50 = 200 logistic bots / Drone Wing
C.MAGNET_REPEL_RADIUS         = 84           -- Same-Pole Magnet packs up if player gets this close

-- Same-Pole Magnet rapid bot pack-up tuning (peaceful unless fired upon)
C.MAGNET_SPAWN_GRACE_TICKS    = 30 * 60      -- 30s grace before a newly relocated Magnet island re-triggers on radar
C.MAGNET_DECON_ZONES_PER_WAVE = 8            -- Sweep 8 outer tiles/mines per 5s poll for fast outside-in pack-up
C.MAGNET_DECON_WAVE_INTERVAL  = 5 * 60       -- Every poll cycle (5s)
C.MAGNET_EVAC_WINDOW_TICKS    = 90 * 60      -- Max 90s Phase 2 strip-down before Phase 3 breakout
C.MAGNET_REARGUARD_TICKS      = 20 * 60      -- Max 20s to pull outer roboports/shields before lift-off
C.MAGNET_SCOUT_INTERVAL_TICKS = 5 * 60       -- Retry distant hidden-site scouting every 5s
C.MAGNET_BOOST_CON_BOTS       = 45           -- Top up each roboport to 45 construction bots for rapid teardown
C.MAGNET_BOOST_CON_BOTS_CAP   = 240          -- Hard cap on extra bots added per island (UPS safety)

C.MAX_STAGE2_ISLANDS          = 3            -- Max separate Terminus islands colonized in Stage 2
C.MAX_TILES_PER_ISLAND        = 44           -- Max 16x16 tiles per island before hopping (or coast-full)
C.MAX_ISLAND_HALF_SPAN        = 7            -- Max grid cell offset (±7 = 240x240 island scan span)
C.MAX_MINING_SITES_PER_ISLAND = 5            -- Max `terminus-ice` mines per island

-- Stage 2 Evacuation (Trigger + Phase 1 Combat Screen & Distant Scouting)
C.EVAC_DISTRACTOR_NAME        = "distractor"
C.EVAC_DESTROYER_NAME         = "aom-ai-destroyer"
C.EVAC_MAX_COMBAT_ROBOTS      = 48           -- Hard cap on live combat robots per evacuating island
C.EVAC_DRONE_BASE_INTERVAL    = 15 * 60      -- 15s base wave interval (scales down to 6s under heavy fire)
C.EVAC_DRONE_MIN_INTERVAL     = 6 * 60       -- 6s minimum interval at max intensity
C.EVAC_DRONE_IDLE_INTERVAL    = 30 * 60      -- 30s light guard maintenance when player backs off
C.EVAC_INTENSITY_MAX          = 10
C.EVAC_INTENSITY_DECAY_TICKS  = 20 * 60      -- Decay 1 intensity every 20s without attacks (floor 1)
C.EVAC_DAMAGE_RAMP_COOLDOWN   = 2 * 60       -- Throttle damage-based intensity bumps to 1x per 2s
C.EVAC_SCOUT_INTERVAL_TICKS   = 15 * 60      -- Probe for distant fallback island every 15s
C.EVAC_SCOUT_DISTANCES        = { 288, 352, 416, 480, 544 }
C.EVAC_SCOUT_MIN_ORIGIN_DIST  = 240          -- Min distance from evacuating island
C.EVAC_SCOUT_MIN_PLAYER_DIST  = 160          -- Min distance from player structures
C.EVAC_SCOUT_MAX_CHUNK_REQS   = 4            -- Cap new chunk requests per scout cycle (UPS safety)
C.EVAC_PHASE1_WINDOW_TICKS    = 7 * 60 * 60  -- 7-minute evacuation/defense window (used by Phases 2-4)

-- Phase 2 Outside-In Deconstruction & Cargo Triage tuning
C.EVAC_PHASE2_DELAY_TICKS     = 15 * 60      -- 15s after trigger for logistic bots to dock
C.EVAC_DECON_WAVE_INTERVAL    = 10 * 60      -- Order next outer batch every 10s
C.EVAC_DECON_ZONES_PER_WAVE   = 2            -- 2 outer tiles/mines per wave
C.EVAC_STORAGE_MIN_FREE_SLOTS = 16           -- Keep >=16 free slots in unfiltered chests to prevent bot stall

-- Phase 3 (Breakout / Overrun Diaspora) & Phase 4 (Lift-Off & Lootable Ruins)
C.EVAC_PHASE3_REARGUARD_TICKS   = 45 * 60    -- Max 45s to pack rear-guard shields & outer roboports
C.EVAC_PHASE3_CHUNK_WAIT_TICKS  = 15 * 60    -- Extra grace window for fallback chunk generation
C.EVAC_DIASPORA_MIN_ISLANDS     = 2          -- Panic diaspora queues 2-3 new secret islands
C.EVAC_DIASPORA_MAX_ISLANDS     = 3
C.EVAC_DIASPORA_STAGGER_TICKS   = 20 * 60    -- Stagger diaspora landings by 20s to protect UPS
C.EVAC_DIASPORA_DISTANCES       = { 384, 448, 512, 576, 640 } -- Max standoff band (12-20 chunks)
C.EVAC_BONUS_SLOTS_PER_OVERRUN  = 2          -- +2 max islands per crushed base
C.EVAC_MAX_BONUS_ISLANDS        = 4          -- Raises island cap cleanly (3 -> 7)
C.EVAC_SPEED_MULT_STEP          = 0.35       -- +35% colonization speed per crushed island
C.EVAC_MAX_COLONIZE_SPEED_MULT  = 2.75       -- Hard ceiling on late-game expansion acceleration
C.EVAC_RUIN_SWEEP_RADIUS        = 176        -- Covers full island grid + outer mining/shields
C.EVAC_AVOID_SITE_RADIUS        = 192        -- 6-chunk crater blacklist after Phase 4 lift-off

-- Entities torn down during Phase 3 rear-guard (innermost core roboport + storage chests stay last)
C.EVAC_REARGUARD_NAMES = {
  ["field-projector"]           = true,
  ["planetary-field-projector"] = true,
  ["laser-turret"]              = true,
  ["tesla-turret"]              = true,
  ["gun-turret"]                = true
}

-- Hidden infrastructure & shield hardware destroyed cleanly in Phase 4 (never flipped to neutral loot)
C.EVAC_DESTROY_ON_LIFTOFF = {
  [C.RELAY_NAME]                             = true,
  ["aom-ai-power-bus"]                       = true,
  ["aom-ai-power-pole"]                      = true,
  ["field-projector"]                        = true,
  ["planetary-field-projector"]              = true,
  ["field-projector-dome-segment"]           = true,
  ["planetary-field-projector-segment"]      = true,
  ["planetary-field-projector-dome-segment"] = true
}

-- Bulk raw items intentionally left behind (lootable in Phase 4; purged only if unfiltered chests jam)
C.EVAC_BULK_OVERFLOW_ITEMS = {
  ["regolith"]          = true,
  ["ice"]               = true,
  ["clathrate-hydrate"] = true,
  ["stone"]             = true,
  ["carbon"]            = true,
  ["iron-ore"]          = true,
  ["copper-ore"]        = true
}

-- High-value hardware, modules, datasets & machines banked into `evac.manifest` during Phase 2
C.EVAC_PRIORITY_ITEMS = {
  -- AI Agents
  ["ai-agent-1"]                    = true,
  ["ai-agent-2"]                    = true,
  ["ai-agent-3-aligned"]            = true,
  ["ai-agent-3-unaligned"]          = true,
  -- Cybernetic sub-parts & storage media
  ["solid-state-storage-matrix"]    = true,
  ["depleted-storage-matrix"]       = true,
  ["diamond-substrate-storage"]     = true,
  ["neural-bus-interconnect"]       = true,
  ["controller-chassis"]            = true,
  ["neural-routing-matrix"]         = true,
  ["moe-routing-matrix"]            = true,
  ["quantum-processor"]             = true,
  ["superconductor"]                = true,
  ["supercapacitor"]                = true,
  ["promethium-plate"]              = true,
  ["purified-silicon-wafer"]        = true,
  -- Core AOM & Space-Age buildings + bots
  ["compute-array"]                 = true,
  ["orbital-research-laboratory"]   = true,
  ["aom-ai-orbital-lab"]            = true,
  ["radiative-thermal-manifold"]    = true,
  ["field-projector"]               = true,
  ["planetary-field-projector"]     = true,
  ["pulse-discharge-accumulator"]   = true,
  ["advanced-roboport"]             = true,
  ["roboport"]                      = true,
  ["fusion-reactor"]                = true,
  ["fusion-generator"]              = true,
  ["electromagnetic-plant"]         = true,
  ["foundry"]                       = true,
  ["cryogenic-plant"]               = true,
  ["big-mining-drill"]              = true,
  ["crusher"]                       = true,
  ["chemical-plant"]                = true,
  ["assembling-machine-3"]          = true,
  ["beacon"]                        = true,
  ["accumulator"]                   = true,
  ["construction-robot"]            = true,
  ["logistic-robot"]                = true,
  ["speed-module-3"]                = true,
  ["productivity-module-3"]         = true,
  ["efficiency-module-3"]           = true,
  ["quality-module-3"]              = true
}

-- Ion-Beam spire splitting & rotation tuning (max 2 tiles past any `ion_beam_gen` base)
C.ALLOW_ION_SPIRE_ROTATION    = true         -- Allow Ion-Beam spires to aim N/E/S/W around coastlines
C.ION_CHIPS_SPIRE_LENGTH      = 1            -- Wafer-implantation tiles past the 2nd ion_beam_gen base (1 or 2)

-- Smart `terminus-ice` mining thresholds (scaled per `drone_wing` on the island)
C.ICE_PAUSE_PER_DRONE_WING        = 20000     -- 8 wings = 160,000 ice (~74% of filtered chests)
C.ICE_RESUME_PER_DRONE_WING       = 14000     -- 8 wings = 112,000 ice
C.CLATHRATE_PAUSE_PER_DRONE_WING  = 20000     -- 8 wings = 160,000 clathrate-hydrate
C.CLATHRATE_RESUME_PER_DRONE_WING = 14000     -- 8 wings = 112,000 clathrate-hydrate
C.REGOLITH_PAUSE_PER_DRONE_WING   = 55000     -- 8 wings = 440,000 regolith (~72% at stack 50)
C.REGOLITH_RESUME_PER_DRONE_WING  = 40000     -- 8 wings = 320,000 regolith
C.ICE_EXPAND_THRESHOLD            = 16000     -- Demand-trigger for extra mines if stock dips
C.ICE_LOW_STREAK_REQUIRED         = 12        -- 12 polls (~60s at 5s cadence) of low ice adds a mine

-- Stage 2 hardware & bulk feedstock siphon (Fed archetypes) + Offering Chest payback tuning
C.STAGE2_SIPHON_INTERVAL_TICKS = 30 * 60 -- 30s check for off-world hardware, carbon & payback
C.STAGE2_HARDWARE_TARGETS = {
  { item = "solid-state-storage-matrix", target = 160,  batch = 20,  credit = 1,    min_surplus = 1   },
  { item = "neural-bus-interconnect",    target = 16,   batch = 4,   credit = 4,    min_surplus = 1   },
  { item = "controller-chassis",         target = 8,    batch = 2,   credit = 8,    min_surplus = 1   },
  { item = "carbon",                     target = 4000, batch = 400, credit = 0.05, min_surplus = 200 }
}
C.STAGE2_PAYBACK_OPTIONS = {
  { item = "ai-agent-1",                 keep = 6,  give = 1, cost = 20 },
  { item = "verified-synthetic-dataset", keep = 24, give = 5, cost = 15 },
  { item = "curated-training-dataset",   keep = 24, give = 5, cost = 10 }
}

-- "Trojan Silicon": Fed AI islands freely overflow surplus wafers into the Offering Chest.
-- Extracting them incurs zero looting penalty, but silently adds Autonomous Alignment Drift.
C.TROJAN_SILICON_OFFERINGS = {
  { item = "purified-silicon-wafer", keep = 200, give = 50,  cap = 400, drift_per_item = 15 },
  { item = "silicon-wafer",          keep = 400, give = 100, cap = 800, drift_per_item = 4  }
}
C.TROJAN_SILICON_DRIFT = {
  ["purified-silicon-wafer"] = 15,
  ["silicon-wafer"]          = 4
}

-- Periodic regolith reclamation (slowly cycles regolith mines & offsets ~15% drive wear)
C.REGOLITH_RECLAIM_INTERVAL_TICKS = 75 * 60 -- Every 75s per island
C.REGOLITH_RECLAIM_MIN_STOCK      = 2000
C.REGOLITH_RECLAIM_COST           = 300
C.HELIUM_RECLAIM_COST             = 3
C.REGOLITH_RECLAIM_DRIVE_YIELD    = 2
C.REGOLITH_RECLAIM_DRIVE_CAP      = 220

-- Retarget profiles passed to `s2_bps.retarget_tile_entities()` once bot construction finishes
C.DATASET_TIER_CONFIGS = {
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

C.EM_REFORMAT_CONFIG = {
  recipe        = "storage-matrix-reformatting",
  request_slots = { { item = "depleted-storage-matrix", count = 32 } }
}

-- Losing any of these (or their `-aom-*` controller clones) triggers immediate abandonment
C.CRITICAL_HUB_BASES = {
  "aom-ai-orbital-lab",
  "orbital-research-laboratory",
  "compute-array",
  "radiative-thermal-manifold",
  "advanced-roboport",
  "field-projector"
}

-- Beat 0 secret productivity bonus on `ai-agent-3-unaligned`
C.SHADOW_BONUS_CAP     = 6   -- Total extra cores ever granted (first 12 crafts at 50%)
C.SHADOW_BANK_TARGET   = 3   -- First 3 banked silently to seed the rogue faction
C.SHADOW_SCAN_INTERVAL = 600 -- 10s scan while bonus is still active

-- Maximum number of Stage-1 hub Compute Arrays allowed to hold a slotted AI Agent 3
C.MAX_HUB_AGENT_ARRAYS = 1

-- Recipe priority when choosing which Stage-1 Compute Array receives the single Agent 3
C.AGENT3_PRIORITY_RECIPES = {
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
C.STAGE1A_BUILD_QUEUE = {
  { item = "compute-array",               count = 2, min_surplus = 1, ghost_base = "compute-array" },
  { item = "radiative-thermal-manifold",  count = 2, min_surplus = 1, ghost_base = "radiative-thermal-manifold" },
  { item = "orbital-research-laboratory", count = 1, min_surplus = 1, ghost_base = "orbital-research-laboratory" },
  { item = "ai-agent-3-unaligned",        count = 1, min_surplus = 1, slot_agent = true },
  { item = "advanced-roboport",           count = 1, min_surplus = 1, ghost_base = "advanced-roboport" },
  { item = "chemical-plant",              count = 4, min_surplus = 1, ghost_base = "chemical-plant" }
}

-- Beat 1B dataset/hardware pool (scaled dynamically to hit 20-40 bots per wave)
C.STAGE1B_REQUEST_POOL = {
  { item = "solid-state-storage-matrix",   min_surplus = 50, weight = 2 },
  { item = "diamond-substrate-storage",    min_surplus = 40, weight = 2 },
  { item = "curated-training-dataset",     min_surplus = 20, weight = 2 },
  { item = "unverified-reasoning-dataset", min_surplus = 15, weight = 2 },
  { item = "neural-bus-interconnect",      min_surplus = 15, weight = 1 },
  { item = "controller-chassis",           min_surplus = 6,  weight = 1 },
  { item = "neural-routing-matrix",        min_surplus = 10, weight = 1 },
  { item = "promethium-plate",             min_surplus = 40, weight = 1 }
}

-- High-end surplus loaded into the Offering Chest at Beat 1B (deceptive perfection)
C.STAGE1B_OFFERING_ITEMS = {
  { item = "ai-agent-3-aligned",                count = 3 },
  { item = "verified-architecture-dataset",     count = 15 },
  { item = "verified-simulation-dataset",       count = 15 },
  { item = "verified-reasoning-dataset",        count = 15 },
  { item = "tensor-stabilization-controller-3", count = 1 },
  { item = "blackbody-harmonic-controller-3",   count = 1 }
}

C.SUPPORT_BUILD_TYPES = {
  ["mining-drill"]       = true,
  ["transport-belt"]     = true,
  ["underground-belt"]   = true,
  ["splitter"]           = true,
  ["inserter"]           = true,
  ["pipe"]               = true,
  ["pipe-to-ground"]     = true,
  ["heat-pipe"]          = true,
  ["electric-pole"]      = true,
  ["logistic-container"] = true,
  ["container"]          = true,
  ["roboport"]           = true
}

C.THREAT_BUILD_TYPES = {
  ["ammo-turret"]      = true,
  ["electric-turret"]  = true,
  ["fluid-turret"]     = true,
  ["artillery-turret"] = true,
  ["wall"]             = true,
  ["gate"]             = true
}

C.IGNORED_STEALTH_ENTITIES = {
  [C.RELAY_NAME]                             = true,
  ["aom-ai-power-bus"]                       = true,
  ["aom-ai-power-pole"]                      = true,
  ["field-projector-dome-segment"]           = true,
  ["planetary-field-projector-segment"]      = true,
  ["planetary-field-projector-dome-segment"] = true
}

C.NON_BLOCKING_TYPES = {
  ["logistic-robot"]     = true,
  ["construction-robot"] = true,
  ["combat-robot"]       = true,
  ["character"]          = true,
  ["car"]                = true,
  ["spider-vehicle"]     = true,
  ["item-entity"]        = true,
  ["corpse"]             = true
}

C.CARDINAL_OFFSETS = {
  { dx =  1, dy =  0 },
  { dx = -1, dy =  0 },
  { dx =  0, dy =  1 },
  { dx =  0, dy = -1 }
}

C.DIAGONAL_OFFSETS = {
  { dx =  1, dy =  1 },
  { dx = -1, dy =  1 },
  { dx =  1, dy = -1 },
  { dx = -1, dy = -1 }
}

C.SPIRE_DIRECTIONS = {
  { dir = defines.direction.north, dx =  0, dy = -1 },
  { dir = defines.direction.east,  dx =  1, dy =  0 },
  { dir = defines.direction.south, dx =  0, dy =  1 },
  { dir = defines.direction.west,  dx = -1, dy =  0 }
}

-- ===========================================================================
-- GEOMETRY, GRID & PROTOTYPE HELPERS
-- ===========================================================================
function C.spire_step_vector(dir)
  if dir == defines.direction.east  then return  1,  0 end
  if dir == defines.direction.south then return  0,  1 end
  if dir == defines.direction.west  then return -1,  0 end
  return 0, -1
end

function C.grid_key(gx, gy)
  return tostring(gx) .. ":" .. tostring(gy)
end

function C.dist_sq(a, b)
  local dx = a.x - b.x
  local dy = a.y - b.y
  return dx * dx + dy * dy
end

function C.item_exists(name)
  return prototypes and prototypes.item and prototypes.item[name] ~= nil
end

function C.entity_exists(name)
  return prototypes and prototypes.entity and prototypes.entity[name] ~= nil
end

function C.matches_ghost_base(entity_name, base_name)
  if entity_name == base_name then return true end
  local prefix = base_name .. "-aom-"
  return entity_name:sub(1, #prefix) == prefix
end

function C.is_critical_hub_entity(entity_name)
  if not entity_name then return false end
  for _, base in ipairs(C.CRITICAL_HUB_BASES) do
    if C.matches_ghost_base(entity_name, base) then
      return true
    end
  end
  return false
end

function C.is_priority_evac_item(item_name)
  if not item_name or C.EVAC_BULK_OVERFLOW_ITEMS[item_name] then
    return false
  end
  if C.EVAC_PRIORITY_ITEMS[item_name] then
    return true
  end
  return item_name:find("-dataset", 1, true) ~= nil
      or item_name:find("-controller-", 1, true) ~= nil
      or item_name:sub(1, 9) == "ai-agent-"
end

function C.get_max_stage2_islands(s)
  local bonus = (s and s.stage2 and s.stage2.bonus_island_slots) or 0
  return C.MAX_STAGE2_ISLANDS + math.min(math.max(0, bonus), C.EVAC_MAX_BONUS_ISLANDS)
end

function C.scale_colonize_delay(s, base_ticks)
  local mult = (s and s.stage2 and s.stage2.colonize_speed_mult) or 1.0
  return math.max(60, math.floor(base_ticks / math.max(1.0, mult)))
end

function C.is_protected_neutral_entity(name)
  local lower = name:lower()
  return lower:find("accelerator", 1, true) ~= nil
      or lower:find("aperture", 1, true) ~= nil
      or lower:find("wreck", 1, true) ~= nil
      or lower:find("precursor", 1, true) ~= nil
end

function C.clear_surface_obstacles(surface, area)
  if not (surface and surface.valid and area) then return end
  local obstacles = surface.find_entities_filtered({
    area  = area,
    force = "neutral",
    type  = { "simple-entity", "tree", "plant", "cliff" }
  })
  for _, ent in pairs(obstacles) do
    if ent.valid and not C.is_protected_neutral_entity(ent.name) then
      ent.destroy()
    end
  end
end

function C.is_unbuildable_tile_name(name)
  return name == "out-of-map"
      or name == "empty-space"
      or name:find("void") ~= nil
      or name:find("water") ~= nil
      or name:find("lava") ~= nil
end

function C.is_solid_buildable_area(surface, center, half_w, half_h)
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
    if C.is_unbuildable_tile_name(t.name) then
      return false
    end
  end
  return true
end

-- Returns true if the straight line between `a` and `b` crosses a void gap (separate asteroid island)
function C.line_crosses_void(surface, a, b)
  for step = 1, 7 do
    local f = step / 8
    local x = a.x + (b.x - a.x) * f
    local y = a.y + (b.y - a.y) * f
    local t = surface.get_tile(x, y)
    if t and t.valid and C.is_unbuildable_tile_name(t.name) then
      return true
    end
  end
  return false
end

function C.resolve_surface(surf)
  if type(surf) == "string" then
    return game.surfaces[surf]
  end
  return surf
end

function C.is_near_avoid_site(origin, avoid_sites)
  if not avoid_sites then return false end
  for _, site in ipairs(avoid_sites) do
    local rad = site.radius or C.AVOID_SITE_RADIUS
    if C.dist_sq(origin, site) < (rad * rad) then
      return true
    end
  end
  return false
end

function C.cell_world_center(island, gx, gy)
  return {
    x = island.grid_origin.x + (gx * s2_bps.TILE_SIZE),
    y = island.grid_origin.y + (gy * s2_bps.TILE_SIZE)
  }
end

function C.is_cell_free_of_structures(surface, center, half_size)
  local hs = half_size or 7.8
  local found = surface.find_entities_filtered({
    area  = {
      { center.x - hs, center.y - hs },
      { center.x + hs, center.y + hs }
    },
    force = { C.PLAYER_FORCE, C.FACTION_NAME }
  })
  for _, ent in pairs(found) do
    if ent.valid
       and not C.IGNORED_STEALTH_ENTITIES[ent.name]
       and not C.NON_BLOCKING_TYPES[ent.type] then
      return false
    end
  end
  return true
end

-- Returns: "open" | "blocked" | "generating"
function C.check_island_cell_status(surface, s, island, gx, gy, allow_out_of_span, free_half_size)
  if not allow_out_of_span then
    if math.abs(gx) > C.MAX_ISLAND_HALF_SPAN or math.abs(gy) > C.MAX_ISLAND_HALF_SPAN then
      return "blocked"
    end
  end

  local key = C.grid_key(gx, gy)
  if island.tile_map and island.tile_map[key] then
    return "blocked"
  end
  for _, ms in ipairs(island.mining_sites or {}) do
    if ms.gx == gx and ms.gy == gy then
      return "blocked"
    end
  end

  local center = C.cell_world_center(island, gx, gy)
  if C.is_near_avoid_site(center, s.avoid_sites) then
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

  if not C.is_solid_buildable_area(surface, center, 7.6, 7.6) then
    return "blocked"
  end
  if not C.is_cell_free_of_structures(surface, center, free_half_size or 7.8) then
    return "blocked"
  end
  return "open"
end

-- ===========================================================================
-- STORAGE & FORCE HELPERS
-- ===========================================================================
function C.create_evac_state()
  return {
    active              = false,
    is_magnet           = false, -- True during peaceful Same-Pole Magnet rapid bot pack-up
    phase               = 0,     -- 0=idle, 1=combat screen + scout, 2=decon + triage, 3=breakout, 4=liftoff
    started_tick        = 0,
    phase_tick          = 0,
    intensity           = 0,     -- Adaptive combat pressure (1..10)
    last_attack_tick    = 0,
    last_ramp_tick      = 0,
    last_decay_tick     = 0,
    next_drone_tick     = 0,
    next_scout_tick     = 0,
    scout_attempts      = 0,
    scout_origin        = nil,   -- { x = n, y = n } distant destination found in Phase 1
    last_attacker_pos   = nil,   -- { x = n, y = n }
    overrun             = false, -- Set true if all projectors & roboports fall
    manifest            = {},    -- [item_name] = count (Phase 2/3 priority salvage)
    manifest_total      = 0,
    decon_zones         = nil,   -- Sorted outside-in list of { kind, center, radius, ordered, label }
    decon_cursor        = 1,
    next_decon_tick     = 0,
    decon_pending_count = 0,
    ready_for_phase3    = false,
    rearguard_ordered   = false, -- Phase 3: outer roboports, turrets & shields marked for decon
    rearguard_tick      = 0,     -- Tick Phase 3 rear-guard teardown began
    relocated           = false, -- True once breakout island or diaspora queue is dispatched
    diaspora_triggered  = false  -- True once overrun panic diaspora has fired
  }
end

function C.create_stage2_state()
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
    colonize_speed_mult = 1.0,    -- Escalated by Phase 3 panic diaspora
    bonus_island_slots  = 0,      -- Extra island slots unlocked on overrun diaspora
    diaspora_queue      = {},     -- { { ready_tick = n, scout_origin = pos|nil, attempts = n } }
    islands             = {}      -- Array of island records
  }
end

function C.create_island_record(id, origin)
  return {
    id                   = id,
    grid_origin          = origin,
    tiles                = {},
    tile_map             = {},     -- [grid_key(gx, gy)] = tile
    mining_sites         = {},
    roboports            = {},
    supply_chests        = {},
    mining_paused        = false,
    low_ice_streak       = 0,
    ice_search_ring      = 1,
    last_ice_count       = 0,
    last_clathrate_count = 0,
    last_regolith_count  = 0,
    next_tile_tick       = 0,
    saturated            = false,
    next_reclaim_tick    = 0,
    reclaimed_drives     = 0,
    losses               = 0,
    pending_manifest     = {},     -- [item_name] = count overflow awaiting storage capacity
    evac                 = C.create_evac_state()
  }
end

function C.ensure_storage()
  storage.ai_faction = storage.ai_faction or {
    stage                           = 0,
    sub_beat                        = "incubation", -- incubation | 1A | 1B | 1C | 2_eval | 2_active
    disposition                     = nil,          -- "supervised" | "autonomous"
    techs_unlocked                  = false,
    all_recipes_unlocked            = false,
    heuristic_tech_tree_initialized = false,
    stage1_tick                     = nil,
    beat1b_tick                     = nil,
    next_wave_tick                  = 0,
    next_poll_tick                  = 0,
    next_shadow_tick                = 0,
    retry_spawn_tick                = 0,
    pending_stage1                  = false,

    hub_surface           = C.PRIMARY_SURFACE,
    hub_origin            = nil,
    anchor_pos            = nil,
    relay_entities        = {},
    requester_chest       = nil,
    offering_chest        = nil,
    bp_requester_chests   = {},
    last_req_pos          = nil,
    last_bp_req_positions = {},
    ai_lab                = nil,
    ghost_records         = {}, -- { ghost = LuaEntity, ghost_name = string }
    build_progress        = {}, -- [item_name] = count delivered in 1A
    revived_minor         = false,
    offering_loaded       = false,
    offering_ever_loaded  = false,
    last_offer_counts     = {},
    last_req_counts       = {},

    discovered            = false,
    discovered_tick       = nil,
    discovered_method     = nil,
    siphon_disrupted      = false,
    disrupt_until_tick    = 0,
    avoid_sites           = {}, -- { { x = n, y = n, radius = n } }
    pending_sweeps        = {}, -- { { surface = str, centers = {pos}, req_positions = {pos}, until_tick = n, ghosts_only = bool } }
    bot_map_dots          = {},
    next_bot_dot_tick     = 0,
    relocations           = 0,
    hub_losses            = 0,
    relocate_resume_beat  = nil,
    abandoning            = false,

    stage2                = C.create_stage2_state(),

    shadow_bonus = {
      done           = false,
      progress       = 0,
      granted_total  = 0,
      banked         = 0,
      bled_to_player = 0,
      machines       = {} -- [unit_number] = { entity = LuaEntity, last_finished = n }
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

  -- Safe migration for saves created before multi-island Stage 2 / 2.5 / Evacuation / Heuristic Tech Tree existed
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
  if s.all_recipes_unlocked == nil then s.all_recipes_unlocked = false end
  if s.heuristic_tech_tree_initialized == nil then s.heuristic_tech_tree_initialized = false end
  if s.offering_ever_loaded == nil then s.offering_ever_loaded = (s.offering_loaded == true) end

  if not s.stage2 then
    s.stage2 = C.create_stage2_state()
  end
  local s2 = s.stage2
  if not s2.islands then
    s2.islands = {}
    s2.next_island_id = 1
    s2.pending_island = s2.pending_spawn or false
    s2.retry_island_tick = s2.retry_spawn_tick or 0
    if s2.grid_origin then
      local isl = C.create_island_record(1, s2.grid_origin)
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
          isl.tile_map[C.grid_key(t.gx, t.gy)] = t
        end
      end
      table.insert(s2.islands, isl)
      s2.next_island_id = 2
    end
  end
  s2.next_island_id      = s2.next_island_id or (#s2.islands + 1)
  s2.next_siphon_tick    = s2.next_siphon_tick or 0
  s2.payback_credit      = s2.payback_credit or 0
  s2.colonize_speed_mult = s2.colonize_speed_mult or 1.0
  s2.bonus_island_slots  = s2.bonus_island_slots or 0
  s2.diaspora_queue      = s2.diaspora_queue or {}

  for _, isl in ipairs(s2.islands or {}) do
    isl.ice_search_ring      = isl.ice_search_ring or 1
    isl.next_reclaim_tick    = isl.next_reclaim_tick or 0
    isl.reclaimed_drives     = isl.reclaimed_drives or 0
    isl.last_clathrate_count = isl.last_clathrate_count or 0
    isl.pending_manifest     = isl.pending_manifest or {}
    if not isl.evac then
      isl.evac = C.create_evac_state()
    end
    local ev = isl.evac
    if ev.is_magnet == nil then ev.is_magnet = false end
    ev.manifest            = ev.manifest or {}
    ev.manifest_total      = ev.manifest_total or 0
    ev.decon_cursor        = ev.decon_cursor or 1
    ev.next_decon_tick     = ev.next_decon_tick or 0
    ev.decon_pending_count = ev.decon_pending_count or 0
    if ev.ready_for_phase3 == nil then ev.ready_for_phase3 = false end
    if ev.rearguard_ordered == nil then ev.rearguard_ordered = false end
    ev.rearguard_tick      = ev.rearguard_tick or 0
    if ev.relocated == nil then ev.relocated = false end
    if ev.diaspora_triggered == nil then ev.diaspora_triggered = false end
  end
  s.abandoning = false
  return s
end

function C.has_evacuating_island(s)
  local s2 = s and s.stage2
  if not (s2 and s2.islands) then return false end
  local now = game and game.tick or 0
  for _, isl in ipairs(s2.islands) do
    local hostile_evac = isl.evac and isl.evac.active and not isl.evac.is_magnet
    if hostile_evac or (isl.alert_until_tick and now < isl.alert_until_tick) then
      return true
    end
  end
  return false
end

-- ===========================================================================
-- AI-EXCLUSIVE SEQUENTIAL HEURISTIC TECH TREE
-- ===========================================================================
C._bulk_researching = false

C.AI_HEURISTIC_TECHS = {
  {
    tech = "aom-ai-tech-fusion",
    recipes = { "aom-ai-he3-fusion", "aom-ai-d-he3-fusion" }
  },
  {
    tech = "aom-ai-tech-sic-polymerization",
    recipes = { "aom-ai-sic-polymerization" }
  },
  {
    tech = "aom-ai-tech-shard-synthesis",
    recipes = {
      "aom-ai-synth-tensor-stabilization-controller-3",
      "aom-ai-synth-blackbody-harmonic-controller-3",
      "aom-ai-synth-mhd-plasma-controller-3",
      "aom-ai-synth-luminosity-optics-controller-3",
      "aom-ai-synth-quantum-coherence-controller-3",
      "aom-ai-synth-deflector-harmonics-controller-3",
      "aom-ai-synth-neutron-flux-controller-3"
    }
  }
}

function C.is_ai_tech_researched(ai_force, tech_name)
  if not (ai_force and ai_force.valid) then return false end
  local tech = ai_force.technologies[tech_name]
  -- If an optional tech wasn't registered (e.g., cross-mod dependency missing), don't deadlock
  if not (tech and tech.valid) then return true end
  return tech.researched == true
end

function C.queue_next_ai_research(ai_force)
  if not (ai_force and ai_force.valid) then return false end

  for _, entry in ipairs(C.AI_HEURISTIC_TECHS) do
    local tech = ai_force.technologies[entry.tech]
    if tech and tech.valid and tech.enabled and not tech.researched then
      if not (ai_force.current_research and ai_force.current_research.name == tech.name) then
        local ok = pcall(function() ai_force.research_queue = { tech.name } end)
        if not ok or not (ai_force.current_research and ai_force.current_research.name == tech.name) then
          pcall(function() ai_force.add_research(tech.name) end)
        end
      end
      return true
    end
  end

  local inf = ai_force.technologies["heuristic-research-speed"]
  if inf and inf.valid and inf.enabled and not inf.researched then
    if not (ai_force.current_research and ai_force.current_research.name == inf.name) then
      local ok = pcall(function() ai_force.research_queue = { inf.name } end)
      if not ok or not (ai_force.current_research and ai_force.current_research.name == inf.name) then
        pcall(function() ai_force.add_research(inf.name) end)
      end
    end
    return true
  end

  return false
end

function C.sync_ai_heuristic_techs(s, ai_force)
  if not (ai_force and ai_force.valid) then return end

  for _, entry in ipairs(C.AI_HEURISTIC_TECHS) do
    local tech = ai_force.technologies[entry.tech]
    if tech and tech.valid then
      tech.enabled = true
      local unlocked = tech.researched == true
      for _, r_name in ipairs(entry.recipes) do
        local rec = ai_force.recipes[r_name]
        if rec and rec.valid then
          rec.enabled = unlocked
        end
      end
    end
  end

  s.heuristic_tech_tree_initialized = true
  C.queue_next_ai_research(ai_force)
end

function C.ensure_ai_active_research(ai_force)
  if not (ai_force and ai_force.valid) then return end
  if C.queue_next_ai_research(ai_force) then return end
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

function C.get_or_create_ai_force(s)
  local ai_force = game.forces[C.FACTION_NAME]
  local player_force = game.forces[C.PLAYER_FORCE]
  if not (ai_force and ai_force.valid) then
    ai_force = game.create_force(C.FACTION_NAME)
  end
  ai_force.custom_color = { r = 0.35, g = 0.85, b = 0.95, a = 1.0 }
  if player_force and player_force.valid then
    local hostile_peer = s and s.stage2 and s.stage2.archetype == "peer" and (s.player_signals.threat_score or 0) >= 20
    local hostile = hostile_peer or C.has_evacuating_island(s)
    ai_force.set_friend(player_force, false)
    player_force.set_friend(ai_force, false)
    ai_force.set_cease_fire(player_force, not hostile)
    player_force.set_cease_fire(ai_force, not hostile)
    ai_force.share_chart = false
  end

  s = s or C.ensure_storage()
  if not s.all_recipes_unlocked then
    -- Preserve any heuristic tiers the AI already earned before a mod update
    local preserved = {}
    if s.heuristic_tech_tree_initialized then
      for _, entry in ipairs(C.AI_HEURISTIC_TECHS) do
        local tech = ai_force.technologies[entry.tech]
        if tech and tech.valid and tech.researched then
          preserved[entry.tech] = true
        end
      end
    end

    C._bulk_researching = true
    ai_force.enable_all_technologies()
    ai_force.research_all_technologies(true)
    ai_force.enable_all_recipes()
    C._bulk_researching = false

    -- Re-lock unearned AI heuristic techs after the bulk unlock
    for _, entry in ipairs(C.AI_HEURISTIC_TECHS) do
      local tech = ai_force.technologies[entry.tech]
      if tech and tech.valid then
        tech.enabled = true
        tech.researched = (preserved[entry.tech] == true)
      end
    end

    C.sync_ai_heuristic_techs(s, ai_force)
    C.ensure_ai_active_research(ai_force)
    s.techs_unlocked = true
    s.all_recipes_unlocked = true
  end

  return ai_force
end

-- ===========================================================================
-- LOGISTIC CHEST & RELAY HELPERS
-- ===========================================================================
function C.clear_requester_slots(chest)
  if not (chest and chest.valid) then return end
  chest.request_from_buffers = true
  local point = chest.get_logistic_point(defines.logistic_member_index.logistic_container)
  if not (point and point.valid) then return end
  point.trash_not_requested = false
  while point.sections_count > 0 do
    point.remove_section(1)
  end
end

function C.set_requester_slots(chest, slot_list)
  if not (chest and chest.valid) then return end
  C.clear_requester_slots(chest)
  if not slot_list or #slot_list == 0 then return end

  local point = chest.get_logistic_point(defines.logistic_member_index.logistic_container)
  if not (point and point.valid) then return end
  local section = point.add_section()
  if not (section and section.valid) then return end

  local idx = 1
  for _, req in ipairs(slot_list) do
    if req.item and req.count and req.count > 0 and C.item_exists(req.item) then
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
function C.sync_stage1a_slots(chest, desired_by_index)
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

  local total_slots = math.max(#C.STAGE1A_BUILD_QUEUE, section.filters_count or 0)
  for idx = 1, total_slots do
    local req = desired_by_index[idx]
    local cur = (idx <= (section.filters_count or 0)) and section.get_slot(idx) or nil
    local cur_name = cur and cur.value and cur.value.name or nil
    local cur_min  = cur and cur.min or nil
    local cur_max  = cur and cur.max or nil

    if req and req.item and req.count and req.count > 0 and C.item_exists(req.item) then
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

function C.get_network_surplus(chest, item_name)
  if not (chest and chest.valid) then return 0 end
  local net = chest.logistic_network
  if not (net and net.valid) then return 0 end
  return net.get_item_count({ name = item_name, quality = "normal" }) or 0
end

function C.create_relay_chain(surface, force, from_pos, to_pos, anchor_rp)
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
      name        = C.RELAY_NAME,
      position    = rpos,
      force       = force,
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
        name        = C.RELAY_NAME,
        position    = { x = from_pos.x + total_dx * 0.5, y = from_pos.y + total_dy * 0.5 },
        force       = force,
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

-- ===========================================================================
-- NUKE / DESTRUCTION GHOST WIPE & CLEAN ABANDONMENT (STAGE 1 + MULTI-ISLAND S2)
-- ===========================================================================
function C.collect_req_positions(s)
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

function C.wipe_site_ghosts(surface, centers, req_positions, ghosts_only)
  if not (surface and surface.valid) then return end

  if centers then
    for _, entry in ipairs(centers) do
      local pos = entry.pos or entry
      local rad = entry.radius or 48
      local ghosts = surface.find_entities_filtered({
        force    = C.FACTION_NAME,
        position = pos,
        radius   = rad,
        type     = { "entity-ghost", "tile-ghost", "item-request-proxy" }
      })
      for _, g in pairs(ghosts) do
        if g.valid then g.destroy() end
      end

      if not ghosts_only then
        local remnants = surface.find_entities_filtered({
          force    = C.FACTION_NAME,
          position = pos,
          radius   = rad
        })
        for _, ent in pairs(remnants) do
          if ent.valid then ent.destroy() end
        end
      end
    end
  end

  if req_positions then
    for _, pos in ipairs(req_positions) do
      local player_ghosts = surface.find_entities_filtered({
        force    = C.PLAYER_FORCE,
        position = pos,
        radius   = 3,
        type     = "entity-ghost"
      })
      for _, g in pairs(player_ghosts) do
        if g.valid and (g.ghost_name == C.REQUESTER_CHEST_NAME or g.ghost_name == C.RELAY_NAME) then
          g.destroy()
        end
      end
    end
  end
end

function C.step_ghost_sweeps(s, tick)
  local sweeps = s.pending_sweeps
  if not sweeps or #sweeps == 0 then return end

  for i = #sweeps, 1, -1 do
    local sw = sweeps[i]
    local surface = C.resolve_surface(sw.surface)
    local centers = sw.centers or (sw.center and { { pos = sw.center, radius = sw.radius or 48 } }) or {}
    C.wipe_site_ghosts(surface, centers, sw.req_positions, sw.ghosts_only)
    if tick >= (sw.until_tick or 0) then
      table.remove(sweeps, i)
    end
  end
end

function C.sever_player_siphon(s)
  local surface = C.resolve_surface(s.hub_surface)
  local req_positions = C.collect_req_positions(s)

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
    C.wipe_site_ghosts(surface, nil, req_positions)
  end
end

function C.collect_island_wipe_centers(island)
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

function C.destroy_island_entities(island)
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
  for _, entry in ipairs(island.reactive_ghosts or {}) do
    if entry and entry.ghost and entry.ghost.valid then
      entry.ghost.destroy()
    end
  end
  island.reactive_ghosts = {}
end

function C.collect_all_stage2_wipe_centers(s)
  local centers = {}
  local s2 = s.stage2
  if not s2 then return centers end
  for _, island in ipairs(s2.islands or {}) do
    for _, c in ipairs(C.collect_island_wipe_centers(island)) do
      table.insert(centers, c)
    end
  end
  return centers
end

function C.destroy_all_stage2_entities(s)
  local s2 = s.stage2
  if not s2 then return end
  for _, island in ipairs(s2.islands or {}) do
    C.destroy_island_entities(island)
  end
  s2.islands = {}
end

-- One-way trust break if a Fed archetype gets nuked or attacked
function C.apply_trust_break(s)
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
function C.abandon_island(s, island_idx, tick, is_magnet_packup)
  local s2 = s.stage2
  if s.abandoning or not (s2 and s2.islands and s2.islands[island_idx]) then return end
  s.abandoning = true

  local surface = C.resolve_surface(s.hub_surface)
  local island = s2.islands[island_idx]
  local wipe_centers = C.collect_island_wipe_centers(island)

  if island.grid_origin then
    table.insert(s.avoid_sites, {
      x      = island.grid_origin.x,
      y      = island.grid_origin.y,
      radius = C.AVOID_SITE_RADIUS
    })
  end

  if not is_magnet_packup then
    C.apply_trust_break(s)
    if not s2.fed_verdict then
      C.sever_player_siphon(s)
    end
  end

  C.destroy_island_entities(island)
  table.remove(s2.islands, island_idx)

  C.wipe_site_ghosts(surface, wipe_centers, nil)
  table.insert(s.pending_sweeps, {
    surface       = s.hub_surface,
    centers       = wipe_centers,
    req_positions = nil,
    until_tick    = (tick or game.tick) + C.GHOST_SWEEP_TICKS
  })

  s.relocations        = (s.relocations or 0) + 1
  s2.pending_island    = true
  s2.retry_island_tick = (tick or game.tick) + (is_magnet_packup and (3 * 60 * 60) or C.DISRUPT_COOLDOWN)
  s.abandoning         = false
  C.get_or_create_ai_force(s)
end

function C.abandon_hub(s, tick, is_magnet_packup)
  if s.abandoning then return end
  if not s.hub_origin and not (s.stage2 and #(s.stage2.islands or {}) > 0) then return end
  s.abandoning = true

  local surface = C.resolve_surface(s.hub_surface)
  local req_positions = C.collect_req_positions(s)
  local wipe_centers = C.collect_all_stage2_wipe_centers(s)

  if s.hub_origin then
    local old_origin = { x = s.hub_origin.x, y = s.hub_origin.y }
    table.insert(wipe_centers, { pos = old_origin, radius = 48 })
    table.insert(s.avoid_sites, {
      x      = old_origin.x,
      y      = old_origin.y,
      radius = C.AVOID_SITE_RADIUS
    })
  end

  if s.stage2 then
    for _, island in ipairs(s.stage2.islands or {}) do
      if island.grid_origin then
        table.insert(s.avoid_sites, {
          x      = island.grid_origin.x,
          y      = island.grid_origin.y,
          radius = C.AVOID_SITE_RADIUS
        })
      end
    end
  end

  if not is_magnet_packup then
    C.apply_trust_break(s)
  end

  if s.sub_beat == "1A" or s.sub_beat == "1B" or s.sub_beat == "1C" then
    s.relocate_resume_beat = s.sub_beat
  end

  C.sever_player_siphon(s)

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
  C.destroy_all_stage2_entities(s)

  C.wipe_site_ghosts(surface, wipe_centers, req_positions)
  table.insert(s.pending_sweeps, {
    surface       = s.hub_surface,
    centers       = wipe_centers,
    req_positions = req_positions,
    until_tick    = (tick or game.tick) + C.GHOST_SWEEP_TICKS
  })

  s.ghost_records         = {}
  s.offering_chest        = nil
  s.ai_lab                = nil
  s.hub_origin            = nil
  s.anchor_pos            = nil
  s.hub_losses            = 0
  s.relocations           = (s.relocations or 0) + 1
  s.siphon_disrupted      = true
  s.disrupt_until_tick    = (tick or game.tick) + (is_magnet_packup and (3 * 60 * 60) or C.DISRUPT_COOLDOWN)
  s.pending_stage1        = false
  if had_stage2 then
    s.stage2.pending_island = true
    s.stage2.retry_island_tick = s.disrupt_until_tick
  end
  s.abandoning            = false
  C.get_or_create_ai_force(s)
end

function C.clear_ai_bot_map_dots(s)
  if not (s and s.bot_map_dots) then return end
  for id, entry in pairs(s.bot_map_dots) do
    if entry.obj and entry.obj.valid then
      entry.obj.destroy()
    end
    s.bot_map_dots[id] = nil
  end
end

function C.destroy_hub(s)
  C.clear_ai_bot_map_dots(s)

  local req_positions = C.collect_req_positions(s)
  local wipe_centers  = C.collect_all_stage2_wipe_centers(s)
  if s.hub_origin then
    table.insert(wipe_centers, { pos = { x = s.hub_origin.x, y = s.hub_origin.y }, radius = 48 })
  end

  C.sever_player_siphon(s)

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

  C.destroy_all_stage2_entities(s)
  C.wipe_site_ghosts(C.resolve_surface(s.hub_surface), wipe_centers, req_positions)
end

return C