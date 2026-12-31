-- scripts/ai-faction-shards.lua
-- Coordinated Tier-1 Tensor Shard swarm, unbroken player-siphoned relay logistics,
-- neutral inserter bridging, hidden Cybernetics Mk3 synthesis, and synchronized hub/shard rotation.

local shard_bps = require("scripts.ai-faction-shard-blueprints")

local M = {}

local PLAYER_FORCE         = "player"
local AI_FORCE             = "aom_ai_faction"
local HIDDEN_RELAY_NAME    = "aom-hidden-relay-roboport"
local REQUESTER_CHEST_NAME = "requester-chest"
local OFFERING_CHEST_NAME  = "steel-chest"

local MIN_SHARDS           = 3
local MAX_SHARDS           = 5
local DATASET_BATCH_GOAL   = 100

local SHARD_POLL_TICKS     = 5 * 60        -- 5 seconds (low UPS overhead)
local SHARD_SPAWN_INTERVAL = 10 * 60 * 60  -- 10 minutes between shard spawns
local RELAY_HOP_DIST       = 40            -- Chebyshev-safe hop spacing for guaranteed linkage
local SOLID_MARGIN         = 3             -- Extra solid-rock margin outside half_size (22x22 for 16x16)

local UNBUILDABLE_TILE_PATTERNS = { "void", "space", "water", "lava", "chasm", "pit", "out-of-map" }

-- ---------------------------------------------------------------------------
-- Small Utility Helpers
-- ---------------------------------------------------------------------------

local function dist_sq(a, b)
  local dx = a.x - b.x
  local dy = a.y - b.y
  return dx * dx + dy * dy
end

local function is_unbuildable_tile_name(name)
  if not name then return true end
  for _, pat in ipairs(UNBUILDABLE_TILE_PATTERNS) do
    if name:find(pat, 1, true) then return true end
  end
  return false
end

local function is_tile_buildable(tile)
  if not (tile and tile.valid) then return false end
  if is_unbuildable_tile_name(tile.name) then return false end
  local mask = tile.prototype and tile.prototype.collision_mask
  if mask and mask.layers then
    if mask.layers.water_tile or mask.layers.empty_space or mask.layers.out_of_map then
      return false
    end
  end
  return true
end

local function resolve_surface(name)
  if not name then return nil end
  local surf = game.surfaces[name]
  return (surf and surf.valid) and surf or nil
end

local function get_ai_force()
  return game.forces[AI_FORCE]
end

local function ensure_shards_state(s)
  if not s.shards_state then
    s.shards_state = {
      active_idx          = 1,    -- Index into shard_bps.DOMAIN_CYCLE (1 = metric-stability-dataset)
      target_shard_count  = math.random(MIN_SHARDS, MAX_SHARDS),
      next_shard_id       = 1,
      shards              = {},
      next_poll_tick      = 0,
      next_spawn_tick     = 0,
      completed_cycles    = 0,
      controllers_offered = 0,
      controllers_kept    = 0,
      next_to_offering    = true, -- Alternates 50/50 between Offering Chest and AI internal use
      pending_synth       = nil   -- Active hidden Cybernetics Plant craft state
    }
  end
  return s.shards_state
end

local function get_active_domain(st)
  local idx = st.active_idx or 1
  return shard_bps.DOMAIN_CYCLE[idx] or shard_bps.DOMAIN_CYCLE[1]
end

-- ---------------------------------------------------------------------------
-- Site Finding (Full 1-Tile Ground Check + All Overlapping Chunks Verified)
-- ---------------------------------------------------------------------------

-- Returns true if every chunk overlapping `origin ± pad` is already generated.
local function are_footprint_chunks_generated(surface, origin, pad)
  local min_cx = math.floor((origin.x - pad) / 32)
  local max_cx = math.floor((origin.x + pad) / 32)
  local min_cy = math.floor((origin.y - pad) / 32)
  local max_cy = math.floor((origin.y + pad) / 32)
  for cx = min_cx, max_cx do
    for cy = min_cy, max_cy do
      if not surface.is_chunk_generated({ x = cx, y = cy }) then
        return false
      end
    end
  end
  return true
end

local function is_area_clear_for_shard(surface, origin, half_size, s, st)
  local pad = half_size + SOLID_MARGIN

  -- Fast reject on center + 4 outer corners before doing full 1-tile scan
  if not (is_tile_buildable(surface.get_tile(origin.x, origin.y))
      and is_tile_buildable(surface.get_tile(origin.x - pad, origin.y - pad))
      and is_tile_buildable(surface.get_tile(origin.x + pad, origin.y - pad))
      and is_tile_buildable(surface.get_tile(origin.x - pad, origin.y + pad))
      and is_tile_buildable(surface.get_tile(origin.x + pad, origin.y + pad))) then
    return false
  end

  -- Avoid main hub, Stage-2 islands, existing shards, and crater avoid_sites
  if s.hub_origin and dist_sq(origin, s.hub_origin) < (128 * 128) then return false end
  for _, avoid in ipairs(s.avoid_sites or {}) do
    if dist_sq(origin, avoid) < (128 * 128) then return false end
  end
  if s.stage2 and s.stage2.islands then
    for _, isl in ipairs(s.stage2.islands) do
      if isl.grid_origin and dist_sq(origin, isl.grid_origin) < (128 * 128) then return false end
    end
  end
  for _, sh in ipairs(st.shards or {}) do
    if sh.active and sh.origin and dist_sq(origin, sh.origin) < (140 * 140) then return false end
  end

  -- Full 1-tile-by-1-tile check across the padded 22x22 footprint so no void shoreline clips an edge
  for dx = -pad, pad do
    for dy = -pad, pad do
      if not is_tile_buildable(surface.get_tile(origin.x + dx, origin.y + dy)) then
        return false
      end
    end
  end

  -- Must be clear of buildings, cliffs, or turrets across the full padded box
  local area = {
    { origin.x - pad, origin.y - pad },
    { origin.x + pad, origin.y + pad }
  }
  local blockers = surface.find_entities_filtered({
    area = area,
    type = {
      "assembling-machine", "roboport", "logistic-container", "container",
      "cliff", "turret", "ammo-turret", "electric-turret", "fluid-turret",
      "furnace", "mining-drill", "lab", "reactor", "fusion-reactor"
    }
  })
  return #blockers == 0
end

-- Finds the nearest player-force roboport that belongs to a live logistic network with robots.
local function find_best_player_roboport(surface, pos)
  local ports = surface.find_entities_filtered({
    force = PLAYER_FORCE,
    type  = "roboport"
  })

  local best_active, best_active_d2 = nil, math.huge
  local best_any, best_any_d2       = nil, math.huge

  for _, p in ipairs(ports) do
    if p and p.valid and p.name ~= HIDDEN_RELAY_NAME then
      local d2 = dist_sq(p.position, pos)
      if d2 < best_any_d2 then
        best_any_d2 = d2
        best_any = p
      end
      local net = p.logistic_network
      if net and net.valid and (net.all_logistic_robots or 0) > 0 then
        if d2 < best_active_d2 then
          best_active_d2 = d2
          best_active = p
        end
      end
    end
  end

  return best_active or best_any
end

-- Finds a distant site (240-480 tiles outward from outer player roboports, >=200 tiles from all ports).
-- Prefers uncharted fog and requests chunk generation when outer fog chunks aren't ready yet.
local function find_shard_origin(surface, player_force, s, st, half_size)
  local ports = surface.find_entities_filtered({ force = PLAYER_FORCE, type = "roboport" })
  local all_ports = {}
  local cx, cy = 0, 0
  for _, p in ipairs(ports) do
    if p and p.valid and p.name ~= HIDDEN_RELAY_NAME then
      table.insert(all_ports, p.position)
      cx = cx + p.position.x
      cy = cy + p.position.y
    end
  end

  local anchor = s.hub_origin or { x = 0, y = 0 }
  if #all_ports == 0 then
    table.insert(all_ports, anchor)
    cx, cy = anchor.x, anchor.y
  else
    cx = cx / #all_ports
    cy = cy / #all_ports
  end

  -- Sort outermost roboports first, then shuffle top 16 so shards spread around different sides
  local outer = {}
  for _, pos in ipairs(all_ports) do table.insert(outer, pos) end
  table.sort(outer, function(a, b)
    return dist_sq(a, { x = cx, y = cy }) > dist_sq(b, { x = cx, y = cy })
  end)
  local take = math.min(16, #outer)
  for i = take, 2, -1 do
    local j = math.random(1, i)
    outer[i], outer[j] = outer[j], outer[i]
  end

  local pad           = half_size + SOLID_MARGIN
  local distances     = { 240, 300, 360, 420, 480 }
  local angle_offsets = { 0, 0.35, -0.35, 0.7, -0.7, 1.05, -1.05 }
  local requested_chunks = 0

  -- Pass 1: strictly uncharted fog; Pass 2: charted-but-not-visible fog
  for pass = 1, 2 do
    for i = 1, take do
      local base = outer[i]
      local dx, dy = base.x - cx, base.y - cy
      local base_ang = (dx == 0 and dy == 0) and (math.random() * math.pi * 2) or math.atan2(dy, dx)

      for _, dist in ipairs(distances) do
        for _, off in ipairs(angle_offsets) do
          local ang = base_ang + off
          local cand = {
            x = math.floor(base.x + math.cos(ang) * dist),
            y = math.floor(base.y + math.sin(ang) * dist)
          }

          -- Enforce >=200-tile standoff from every player roboport
          local too_close = false
          for _, pp in ipairs(all_ports) do
            if dist_sq(cand, pp) < (200 * 200) then
              too_close = true
              break
            end
          end

          if not too_close then
            if not are_footprint_chunks_generated(surface, cand, pad) then
              if requested_chunks < 8 then
                surface.request_to_generate_chunks(cand, 2)
                requested_chunks = requested_chunks + 1
              end
            else
              local chunk_pos = { x = math.floor(cand.x / 32), y = math.floor(cand.y / 32) }
              local hidden = (pass == 1)
                and (not player_force.is_chunk_charted(surface, chunk_pos))
                or  (not player_force.is_chunk_visible(surface, chunk_pos))

              if hidden and is_area_clear_for_shard(surface, cand, half_size, s, st) then
                return cand, nil
              end
            end
          end
        end
      end
    end
  end

  return nil, (requested_chunks > 0) and "generating_chunks" or "no_clear_site"
end

-- ---------------------------------------------------------------------------
-- Unbroken Stealth Relay Bridge & Neutral Inserter Bridging
-- ---------------------------------------------------------------------------

-- Builds a guaranteed, powered (if electric) stealth relay chain from the shard to the nearest
-- active player roboport, generating any ungenerated corridor chunks along the way so no hop drops.
local function build_stealth_relay_bridge(surface, origin, requester_chests)
  local relays = {}
  local relay_proto = prototypes.entity[HIDDEN_RELAY_NAME]
  if not relay_proto then return relays, false end

  local needs_electric = (relay_proto.electric_energy_source_prototype ~= nil)
  local target_port = find_best_player_roboport(surface, origin)
  if not (target_port and target_port.valid) then return relays, false end

  -- Compute all hop coordinates from `origin` -> `target_port` using Chebyshev spacing <= 40
  local dx = target_port.position.x - origin.x
  local dy = target_port.position.y - origin.y
  local max_axis = math.max(math.abs(dx), math.abs(dy))
  local hops = math.max(1, math.ceil(max_axis / RELAY_HOP_DIST))

  local hop_positions = {}
  for h = 0, hops do
    local t = h / hops
    table.insert(hop_positions, { x = origin.x + dx * t, y = origin.y + dy * t })
  end

  -- Ensure every corridor chunk is generated so `create_entity` never silently drops a middle hop
  local missing_chunks = false
  for _, hp in ipairs(hop_positions) do
    local cpos = { x = math.floor(hp.x / 32), y = math.floor(hp.y / 32) }
    if not surface.is_chunk_generated(cpos) then
      surface.request_to_generate_chunks(hp, 0)
      missing_chunks = true
    end
  end
  if missing_chunks then
    surface.force_generate_chunk_requests()
  end

  local function place_relay(pos)
    local r = surface.create_entity({
      name        = HIDDEN_RELAY_NAME,
      position    = pos,
      force       = PLAYER_FORCE,
      raise_built = false
    })
    if r and r.valid then
      r.destructible = false
      table.insert(relays, r)
      if needs_electric then
        if prototypes.entity["aom-ai-power-bus"] then
          local bus = surface.create_entity({
            name = "aom-ai-power-bus", position = pos, force = PLAYER_FORCE, raise_built = false
          })
          if bus then bus.destructible = false; table.insert(relays, bus) end
        end
        if prototypes.entity["aom-ai-power-pole"] then
          local pole = surface.create_entity({
            name = "aom-ai-power-pole", position = pos, force = PLAYER_FORCE, raise_built = false
          })
          if pole then pole.destructible = false; table.insert(relays, pole) end
        end
      end
      return r
    end
    return nil
  end

  for _, hp in ipairs(hop_positions) do
    place_relay(hp)
  end

  -- Verify every requester chest is covered by the relay's logistic radius (add a local relay if any fell outside)
  local target_net = target_port.logistic_network
  local all_linked = (#(requester_chests or {}) > 0)
  for _, chest in ipairs(requester_chests or {}) do
    if chest and chest.valid then
      if not (chest.logistic_network and chest.logistic_network.valid
              and (not target_net or chest.logistic_network == target_net)) then
        place_relay(chest.position)
      end
      if not (chest.logistic_network and chest.logistic_network.valid
              and (not target_net or chest.logistic_network == target_net)) then
        all_linked = false
      end
    end
  end

  return relays, all_linked
end

-- Switches shard inserters pulling from player-force requester chests to `neutral`
-- so they can bridge ice / SSSM into `aom_ai_faction` machines while `set_friend` is false.
local function bridge_shard_inserters(surface, origin, requester_chests)
  if not (requester_chests and #requester_chests > 0) then return 0 end

  local bridged = 0
  local inserters = surface.find_entities_filtered({
    force    = AI_FORCE,
    type     = "inserter",
    position = origin,
    radius   = 14
  })

  for _, ins in ipairs(inserters) do
    if ins and ins.valid then
      local p = ins.pickup_position
      local chests = surface.find_entities_filtered({
        force = PLAYER_FORCE,
        name  = REQUESTER_CHEST_NAME,
        area  = { { p.x - 0.35, p.y - 0.35 }, { p.x + 0.35, p.y + 0.35 } }
      })
      if #chests > 0 then
        ins.force = "neutral"
        ins.pickup_target = chests[1]
        ins.direction = ins.direction
        bridged = bridged + 1
      end
    end
  end

  return bridged
end

-- ---------------------------------------------------------------------------
-- Recipe Rotation (Shards + Original Stage-1 Hub in Unison)
-- ---------------------------------------------------------------------------

local function salvage_ejected_items(output_chests, returned)
  if not returned then return end
  local target = nil
  for _, c in ipairs(output_chests or {}) do
    if c and c.valid then target = c; break end
  end
  if not target then return end

  local inv = target.get_inventory(defines.inventory.chest)
  if not (inv and inv.valid) then return end
  for _, stack in ipairs(returned) do
    if stack and stack.name and (stack.count or 0) > 0 then
      inv.insert(stack)
    end
  end
end

-- Retargets non-feeder Compute Arrays in `arrays` to `new_recipe`, preserving feeders
-- and updating any circuit-network condition referencing the previous dataset.
local function retarget_compute_arrays(arrays, ai_force, old_recipe, new_recipe, output_chests)
  if not (new_recipe and prototypes.recipe[new_recipe]) then return 0 end
  if ai_force and ai_force.recipes[new_recipe] then
    ai_force.recipes[new_recipe].enabled = true
  end

  local changed = 0
  for _, ent in ipairs(arrays or {}) do
    if ent and ent.valid then
      local cur = ent.get_recipe()
      local cur_name = cur and cur.name or nil
      if not (cur_name and shard_bps.PROTECTED_FEEDER_RECIPES[cur_name]) then
        if cur_name ~= new_recipe then
          local returned = ent.set_recipe(new_recipe)
          salvage_ejected_items(output_chests, returned)
        end

        if old_recipe then
          local cb = ent.get_control_behavior()
          if cb and cb.valid and cb.circuit_enable_disable then
            local cond = cb.circuit_condition
            if cond and cond.first_signal and cond.first_signal.name == old_recipe then
              cond.first_signal = { type = "item", name = new_recipe }
              cb.circuit_condition = cond
            end
          end
        end
        changed = changed + 1
      end
    end
  end
  return changed
end

-- Updates the original Stage-1 hub's domain Compute Arrays (the quiet clue for the player).
local function sync_stage1_hub_recipe(s, ai_force, old_recipe, new_recipe)
  local surface = resolve_surface(s.hub_surface)
  if not (surface and s.hub_origin) then return 0 end

  local hub_arrays = surface.find_entities_filtered({
    position = s.hub_origin,
    radius   = 11,
    name     = "compute-array"
  })
  local hub_out = (s.offering_chest and s.offering_chest.valid) and { s.offering_chest } or {}
  return retarget_compute_arrays(hub_arrays, ai_force, old_recipe, new_recipe, hub_out)
end

-- Flips every active shard AND the Stage-1 hub onto `new_dataset`.
local function sync_all_shards_and_hub(s, st, ai_force, old_dataset, new_dataset)
  for _, sh in ipairs(st.shards or {}) do
    if sh.active then
      retarget_compute_arrays(sh.compute_arrays, ai_force, old_dataset, new_dataset, sh.output_chests)
      sh.current_recipe = new_dataset
    end
  end
  sync_stage1_hub_recipe(s, ai_force, old_dataset, new_dataset)
end

-- ---------------------------------------------------------------------------
-- Spawning a Tier-1 Shard (Preserving Exact Blueprint Requester Chests)
-- ---------------------------------------------------------------------------

function M.spawn_tier1_shard(s, force_origin)
  local st = ensure_shards_state(s)
  if #(st.shards or {}) >= MAX_SHARDS then return false, "at_cap" end
  if not shard_bps.has_tier_bp(1) then return false, "missing_bp" end

  local surface = resolve_surface(s.hub_surface)
  local player_force = game.forces[PLAYER_FORCE]
  local ai_force = get_ai_force()
  if not (surface and player_force and ai_force) then return false, "missing_surface_or_force" end

  local cfg = shard_bps.TIERS[1]
  local origin, fail_reason = force_origin, nil
  if not origin then
    origin, fail_reason = find_shard_origin(surface, player_force, s, st, cfg.half_size)
  end
  if not origin then return false, (fail_reason or "no_clear_site") end

  -- Clear simple rocks/trees across the full padded footprint
  local pad = cfg.half_size + SOLID_MARGIN
  local clear_area = {
    { origin.x - pad, origin.y - pad },
    { origin.x + pad, origin.y + pad }
  }
  for _, e in ipairs(surface.find_entities_filtered({ area = clear_area, type = { "simple-entity", "tree" } })) do
    if e.valid then e.destroy() end
  end

  -- Revive blueprint (fails cleanly if any entity was clipped; preserves blueprint requester chests)
  local built, stamp_err = shard_bps.stamp_shard_entities(surface, ai_force, origin, 1, player_force)
  if #built == 0 then return false, (stamp_err or "stamp_failed") end

  local power_ents = shard_bps.attach_shard_power(surface, ai_force, origin, 1)

  local compute_arrays   = {}
  local requester_chests = {}
  local output_chests    = {}
  local all_entities     = {}

  for _, ent in ipairs(built) do
    if ent and ent.valid then
      table.insert(all_entities, ent)
      if ent.name == "compute-array" then
        table.insert(compute_arrays, ent)
      elseif ent.name == REQUESTER_CHEST_NAME then
        ent.force = PLAYER_FORCE
        ent.request_from_buffers = true
        table.insert(requester_chests, ent)
      elseif ent.type == "container" or ent.type == "logistic-container" then
        if ent.name == OFFERING_CHEST_NAME then
          table.insert(output_chests, 1, ent)
        else
          table.insert(output_chests, ent)
        end
      end
    end
  end

  -- Bridge inserters pulling from player-force requester chests to `neutral` BEFORE laying relays
  local bridged_count = bridge_shard_inserters(surface, origin, requester_chests)

  -- Bridge all blueprint requester chests into the player's live logistic network via stealth relays
  local relays, net_linked = build_stealth_relay_bridge(surface, origin, requester_chests)

  local domain = get_active_domain(st)
  retarget_compute_arrays(compute_arrays, ai_force, nil, domain.dataset, output_chests)

  local shard = {
    id               = st.next_shard_id,
    tier             = 1,
    active           = true,
    origin           = origin,
    current_recipe   = domain.dataset,
    entities         = all_entities,
    compute_arrays   = compute_arrays,
    requester_chests = requester_chests,
    output_chests    = output_chests,
    power_ents       = power_ents,
    relays           = relays,
    net_linked       = net_linked,
    bridged_inserters = bridged_count
  }
  st.next_shard_id = st.next_shard_id + 1
  table.insert(st.shards, shard)
  return true, shard
end

-- ---------------------------------------------------------------------------
-- Coordinated 100-Dataset Collection & Hidden Cybernetics Mk3 Synthesis
-- ---------------------------------------------------------------------------

-- Finds a live, completed Cybernetics Plant on any Stage-2 island.
local function find_stage2_cybernetics_plant(s)
  local s2 = s.stage2
  if not (s2 and s2.active and s2.islands) then return nil, nil end
  local surface = resolve_surface(s.hub_surface)
  if not surface then return nil, nil end

  for _, isl in ipairs(s2.islands) do
    for _, tile in ipairs(isl.tiles or {}) do
      if tile.completed and tile.module == "cybernetics_array" and tile.center then
        local machines = surface.find_entities_filtered({
          position = tile.center,
          radius   = 9,
          force    = AI_FORCE,
          type     = "assembling-machine"
        })
        for _, m in ipairs(machines) do
          if m and m.valid and m.prototype.crafting_categories and m.prototype.crafting_categories["cybernetics"] then
            return m, isl
          end
        end
      end
    end
  end
  return nil, nil
end

-- Counts `dataset_name` across all active shards' output chests + the original Stage-1 hub.
local function count_coordinated_datasets(s, st, dataset_name)
  local total = 0
  for _, sh in ipairs(st.shards or {}) do
    if sh.active then
      for _, chest in ipairs(sh.output_chests or {}) do
        if chest and chest.valid then
          local inv = chest.get_inventory(defines.inventory.chest)
          if inv and inv.valid then
            total = total + inv.get_item_count(dataset_name)
          end
        end
      end
    end
  end
  if s.offering_chest and s.offering_chest.valid then
    local inv = s.offering_chest.get_inventory(defines.inventory.chest)
    if inv and inv.valid then
      total = total + inv.get_item_count(dataset_name)
    end
  end
  return total
end

-- Pulls `amount` of `dataset_name` from shard output chests first, then Stage-1 hub if needed.
local function pull_coordinated_datasets(s, st, dataset_name, amount)
  local remaining = amount
  for _, sh in ipairs(st.shards or {}) do
    if remaining <= 0 then break end
    if sh.active then
      for _, chest in ipairs(sh.output_chests or {}) do
        if remaining <= 0 then break end
        if chest and chest.valid then
          local inv = chest.get_inventory(defines.inventory.chest)
          if inv and inv.valid then
            local have = inv.get_item_count(dataset_name)
            if have > 0 then
              local take = math.min(have, remaining)
              remaining = remaining - inv.remove({ name = dataset_name, count = take })
            end
          end
        end
      end
    end
  end
  if remaining > 0 and s.offering_chest and s.offering_chest.valid then
    local inv = s.offering_chest.get_inventory(defines.inventory.chest)
    if inv and inv.valid then
      local have = inv.get_item_count(dataset_name)
      if have > 0 then
        local take = math.min(have, remaining)
        remaining = remaining - inv.remove({ name = dataset_name, count = take })
      end
    end
  end
  return amount - remaining
end

-- Inserts returned drives or stockpiled controllers into Stage-2 island storage.
local function deposit_into_island(island, item_name, count)
  if not (island and item_name and count and count > 0 and prototypes.item[item_name]) then return 0 end
  local remaining = count
  for _, chest in ipairs(island.supply_chests or {}) do
    if remaining <= 0 then break end
    if chest and chest.valid then
      local inv = chest.get_inventory(defines.inventory.chest)
      if inv and inv.valid then
        remaining = remaining - inv.insert({ name = item_name, count = remaining })
      end
    end
  end
  return count - remaining
end

-- Tries to auto-slot an AI-kept Mk3 controller into a matching live AI building on Stage-2 islands.
local function try_auto_slot_controller(s, controller_name, target_entity_name)
  if not target_entity_name then return false end
  local surface = resolve_surface(s.hub_surface)
  if not (surface and s.stage2 and s.stage2.islands) then return false end

  for _, isl in ipairs(s.stage2.islands) do
    if isl.grid_origin then
      local targets = surface.find_entities_filtered({
        position = isl.grid_origin,
        radius   = 96,
        force    = AI_FORCE,
        name     = target_entity_name
      })
      for _, t in ipairs(targets) do
        if t and t.valid then
          local mod_inv = t.get_module_inventory()
          if mod_inv and mod_inv.valid and mod_inv.can_insert({ name = controller_name, count = 1 }) then
            if mod_inv.insert({ name = controller_name, count = 1 }) > 0 then
              return true
            end
          end
        end
      end
    end
  end
  return false
end

-- Splits a finished Mk3 controller 50/50 between the Stage-1 Offering Chest and AI internal use.
local function distribute_mk3_controller(s, st, domain, island)
  local ctrl = domain.controller
  if not prototypes.item[ctrl] then return end

  local send_to_offering = st.next_to_offering
  st.next_to_offering = not st.next_to_offering

  if send_to_offering and s.offering_chest and s.offering_chest.valid then
    local inv = s.offering_chest.get_inventory(defines.inventory.chest)
    if inv and inv.valid and inv.can_insert({ name = ctrl, count = 1 }) then
      inv.insert({ name = ctrl, count = 1 })
      if s.last_offer_counts then
        s.last_offer_counts[ctrl] = inv.get_item_count(ctrl)
      end
      st.controllers_offered = (st.controllers_offered or 0) + 1
      return
    end
  end

  if not try_auto_slot_controller(s, ctrl, domain.auto_slot_target) then
    deposit_into_island(island, ctrl, 1)
  end
  st.controllers_kept = (st.controllers_kept or 0) + 1
end

-- Starts the hidden Cybernetics recipe once 100 datasets are ready and a Cybernetics Plant exists.
local function start_hidden_controller_synth(s, st, ai_force, domain)
  local plant, island = find_stage2_cybernetics_plant(s)
  if not (plant and plant.valid) then return false end
  if not prototypes.recipe[domain.hidden_recipe] then return false end

  local pulled = pull_coordinated_datasets(s, st, domain.dataset, DATASET_BATCH_GOAL)
  if pulled < DATASET_BATCH_GOAL then return false end

  if ai_force.recipes[domain.hidden_recipe] then
    ai_force.recipes[domain.hidden_recipe].enabled = true
  end

  local prev = plant.get_recipe()
  local prev_name = prev and prev.name or nil
  local ejected = plant.set_recipe(domain.hidden_recipe)
  if ejected then
    for _, stack in ipairs(ejected) do
      deposit_into_island(island, stack.name, stack.count)
    end
  end

  local in_inv = plant.get_inventory(defines.inventory.assembling_machine_input)
  if in_inv and in_inv.valid then
    in_inv.insert({ name = domain.dataset, count = pulled })
  end

  st.pending_synth = {
    plant          = plant,
    island         = island,
    prev_recipe    = prev_name,
    start_finished = plant.products_finished or 0,
    domain_idx     = st.active_idx
  }
  return true
end

-- Monitors an active hidden Cybernetics craft; on completion, distributes the Mk3 controller,
-- restores the plant's previous recipe, and rotates all shards + the Stage-1 hub in unison.
local function step_pending_synth(s, st, ai_force)
  local ps = st.pending_synth
  if not ps then return end

  local plant = ps.plant
  if not (plant and plant.valid) then
    st.pending_synth = nil
    return
  end

  if (plant.products_finished or 0) <= (ps.start_finished or 0) then
    return
  end

  local domain = shard_bps.DOMAIN_CYCLE[ps.domain_idx] or get_active_domain(st)
  local out_inv = plant.get_inventory(defines.inventory.assembling_machine_output)
  if out_inv and out_inv.valid then
    local made = out_inv.remove({ name = domain.controller, count = 1 })
    if made > 0 then
      distribute_mk3_controller(s, st, domain, ps.island)
    end
    for _, ret_item in ipairs({ "solid-state-storage-matrix", "depleted-storage-matrix" }) do
      local cnt = out_inv.get_item_count(ret_item)
      if cnt > 0 then
        local took = out_inv.remove({ name = ret_item, count = cnt })
        deposit_into_island(ps.island, ret_item, took)
      end
    end
  end

  if ps.prev_recipe and prototypes.recipe[ps.prev_recipe] then
    plant.set_recipe(ps.prev_recipe)
  end

  st.pending_synth = nil
  st.completed_cycles = (st.completed_cycles or 0) + 1

  local old_dataset = domain.dataset
  st.active_idx = ((st.active_idx or 1) % #shard_bps.DOMAIN_CYCLE) + 1
  local next_domain = get_active_domain(st)
  sync_all_shards_and_hub(s, st, ai_force, old_dataset, next_domain.dataset)
end

-- ---------------------------------------------------------------------------
-- Destruction / Cleanup
-- ---------------------------------------------------------------------------

local function cleanup_shard(s, shard)
  shard.active = false
  for _, list in ipairs({ shard.power_ents, shard.relays }) do
    for _, e in ipairs(list or {}) do
      if e and e.valid then e.destroy() end
    end
  end
  if shard.origin then
    s.avoid_sites = s.avoid_sites or {}
    table.insert(s.avoid_sites, { x = shard.origin.x, y = shard.origin.y })
  end
end

-- Call from on_entity_died / on_player_mined_entity in scripts/ai-faction.lua.
function M.on_entity_removed(s, entity)
  if not (s and s.shards_state and entity and entity.valid) then return end
  local st = s.shards_state
  local pos = entity.position

  for i = #st.shards, 1, -1 do
    local sh = st.shards[i]
    if sh.active and sh.origin and dist_sq(pos, sh.origin) <= (12 * 12) then
      local alive = 0
      for _, ca in ipairs(sh.compute_arrays or {}) do
        if ca and ca.valid and ca ~= entity then alive = alive + 1 end
      end
      if alive == 0 then
        cleanup_shard(s, sh)
        table.remove(st.shards, i)
      end
      return
    end
  end
end

-- ---------------------------------------------------------------------------
-- Main Stage-2 Poll Entry Point
-- ---------------------------------------------------------------------------

function M.step(s, tick)
  if not (s and s.stage and s.stage >= 2 and s.stage2 and s.stage2.active) then return end

  local st = ensure_shards_state(s)
  if tick < (st.next_poll_tick or 0) then return end
  st.next_poll_tick = tick + SHARD_POLL_TICKS

  local ai_force = get_ai_force()
  if not ai_force then return end

  -- 1. Gradually spawn up to 3-5 remote Tier-1 shards
  if #st.shards < (st.target_shard_count or MIN_SHARDS) and tick >= (st.next_spawn_tick or 0) then
    local ok = M.spawn_tier1_shard(s)
    st.next_spawn_tick = tick + (ok and SHARD_SPAWN_INTERVAL or (2 * 60 * 60))
  end

  -- 2. Progress active hidden Cybernetics craft, OR trigger one once 100 datasets are ready
  if st.pending_synth then
    step_pending_synth(s, st, ai_force)
  else
    local domain = get_active_domain(st)
    if count_coordinated_datasets(s, st, domain.dataset) >= DATASET_BATCH_GOAL then
      start_hidden_controller_synth(s, st, ai_force, domain)
    end
  end
end

-- ---------------------------------------------------------------------------
-- Status & Debug Helpers
-- ---------------------------------------------------------------------------

function M.get_status_string(s)
  local st = s and s.shards_state
  if not st then return "Shards: inactive" end
  local domain = get_active_domain(st)
  local count = count_coordinated_datasets(s, st, domain.dataset)
  local linked = 0
  for _, sh in ipairs(st.shards or {}) do
    if sh.active and sh.net_linked then linked = linked + 1 end
  end
  return string.format(
    "Shards:%d/%d (Linked:%d) Active:%s (%d/%d) Synth:%s Cycles:%d Mk3(Off:%d/AI:%d)",
    #st.shards, st.target_shard_count or MIN_SHARDS, linked,
    domain.dataset, count, DATASET_BATCH_GOAL,
    st.pending_synth and "crafting" or "idle",
    st.completed_cycles or 0,
    st.controllers_offered or 0,
    st.controllers_kept or 0
  )
end

function M.force_rotate(s)
  local st = ensure_shards_state(s)
  local ai_force = get_ai_force()
  if not ai_force then return nil end
  local old_dataset = get_active_domain(st).dataset
  st.active_idx = ((st.active_idx or 1) % #shard_bps.DOMAIN_CYCLE) + 1
  local new_dataset = get_active_domain(st).dataset
  sync_all_shards_and_hub(s, st, ai_force, old_dataset, new_dataset)
  return new_dataset
end

return M