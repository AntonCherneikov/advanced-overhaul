-- scripts/ai-faction-stage2.lua
-- Stage 2 & 2.5 runtime controller: multi-island colonization, instant Drone Wings,
-- mining deployment & throttling, tile reconciliation, Agent-1 slotting,
-- Fed siphon/payback/Trojan Silicon, Magnet rapid bot pack-up, Shield Warning Sorties,
-- Full 4-Phase Evacuation (Drones/Scouting, Outside-In Decon/Triage,
-- Breakout vs. Overrun Diaspora, Final Lift-Off & Lootable Ruins),
-- and gated map bot dots.

local s2_bps  = require("scripts.ai-faction-stage2-blueprints")
local s25_bps = require("scripts.ai-faction-stage2_5-blueprints")
local C       = require("scripts.ai-faction-core")
local P       = require("scripts.ai-faction-planner")

local S2 = {}

local ISLAND_ATTACK_ABANDON_THRESHOLD = 12
local REACTIVE_PROJECTOR_COOLDOWN     = 900
local MAX_ISLAND_PROJECTORS           = 4
local PROJECTOR_STANDOFF              = 10

-- ===========================================================================
-- ISLAND FLEET, LOGISTIC NETWORK & STORAGE HELPERS
-- ===========================================================================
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
        if C.item_exists("construction-robot") then
          bot_inv.insert({ name = "construction-robot", count = C.STAGE2_CON_BOTS_PER_PORT })
        end
        if C.item_exists("logistic-robot") then
          bot_inv.insert({ name = "logistic-robot", count = C.STAGE2_LOG_BOTS_PER_PORT })
        end
      end
    end
  end
end

function S2.get_island_logistic_network(island)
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
    if not (isl.evac and isl.evac.active) then
      local net = S2.get_island_logistic_network(isl)
      if net and net.valid then
        local have = (item_name and C.item_exists(item_name))
          and (net.get_item_count({ name = item_name, quality = "normal" }) or 0) or 0
        if have < best_count then
          best_count = have
          best_isl = isl
        end
      end
    end
  end
  return best_isl, (best_count < math.huge and best_count or 0)
end

-- Drops items into an island's unfiltered yellow storage chests (`robotics_array` / `drone_wing`).
local function insert_into_island_storage(island, item_name, count)
  if not (island and item_name and count and count > 0 and C.item_exists(item_name)) then return 0 end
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

-- Injects evacuated priority manifest into a new island's storage; banks overflow in `pending_manifest`.
local function inject_manifest_into_island(new_island, manifest)
  if not (new_island and manifest) then return 0 end
  new_island.pending_manifest = new_island.pending_manifest or {}
  local injected_total = 0

  for item_name, count in pairs(manifest) do
    if count and count > 0 and C.item_exists(item_name) then
      local placed = insert_into_island_storage(new_island, item_name, count)
      injected_total = injected_total + placed
      local leftover = count - placed
      if leftover > 0 then
        new_island.pending_manifest[item_name] = (new_island.pending_manifest[item_name] or 0) + leftover
      end
    end
  end

  return injected_total
end

-- Trickles overflowed `pending_manifest` into storage chests as capacity frees up or new wings complete.
local function flush_pending_manifest(island)
  if not (island and island.pending_manifest) then return end
  if next(island.pending_manifest) == nil then return end

  for item_name, count in pairs(island.pending_manifest) do
    if count and count > 0 and C.item_exists(item_name) then
      local placed = insert_into_island_storage(island, item_name, count)
      if placed >= count then
        island.pending_manifest[item_name] = nil
      elseif placed > 0 then
        island.pending_manifest[item_name] = count - placed
      end
    else
      island.pending_manifest[item_name] = nil
    end
  end
end

-- Pulls up to `count` items from an island's AI logistic network (storage/provider chests).
local function remove_from_island_network(island, item_name, count)
  local net = S2.get_island_logistic_network(island)
  if not (net and net.valid and item_name and count and count > 0 and C.item_exists(item_name)) then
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
      return C.dist_sq(a.position, target_pos) < C.dist_sq(b.position, target_pos)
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

  local net = S2.get_island_logistic_network(island)
  for item_name, needed in pairs(total_need) do
    if needed > 0 and C.item_exists(item_name) then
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
function S2.swap_ai_orbital_lab(s, entity)
  if not (entity and entity.valid) then return nil end
  if not (entity.force and entity.force.valid and entity.force.name == C.FACTION_NAME) then return nil end
  if not C.matches_ghost_base(entity.name, "orbital-research-laboratory") then return nil end

  local surface  = entity.surface
  local pos      = { x = entity.position.x, y = entity.position.y }
  local dir      = entity.direction
  local ai_force = C.get_or_create_ai_force(s)

  entity.destroy()
  local ai_lab = surface.create_entity({
    name        = "aom-ai-orbital-lab",
    position    = pos,
    direction   = dir,
    force       = ai_force,
    raise_built = false
  })
  if ai_lab and ai_lab.valid then
    local created = s2_bps.attach_power_buses(surface, ai_force, pos, 1)
    if s.stage2 and s.stage2.islands then
      for _, island in ipairs(s.stage2.islands) do
        for _, tile in ipairs(island.tiles or {}) do
          if tile.module == "orbital_research" and tile.center and C.dist_sq(tile.center, pos) <= (12 * 12) then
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

-- ===========================================================================
-- ISLAND COLONIZATION, DRONE WINGS & TILE / MINE DEPLOYMENT
-- ===========================================================================
-- Stamps & revives an instant `drone_wing` (seeded per `STAGE2_*_BOTS_PER_PORT`) at (gx, gy).
local function build_instant_drone_wing(surface, s, island, gx, gy, is_frontier_seed)
  local ai_force = C.get_or_create_ai_force(s)
  local center = C.cell_world_center(island, gx, gy)

  C.clear_surface_obstacles(surface, {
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
  island.tile_map[C.grid_key(gx, gy)] = tile
  return tile, new_ports, new_chests
end

-- Finds a clean integer `grid_origin` for a new Stage-2 island Drone Wing anchor.
local function find_new_island_origin(surface, player_force, s)
  local s2 = s.stage2
  local is_first = (#(s2.islands or {}) == 0)
  local is_fed = (s2.archetype == "symbiote" or s2.archetype == "ghost")

  local function is_valid_island_site(origin, require_hidden, pad_half)
    if C.is_near_avoid_site(origin, s.avoid_sites) then return false end

    local hs = pad_half or 20
    local c_min_x = math.floor((origin.x - hs) / 32)
    local c_max_x = math.floor((origin.x + hs) / 32)
    local c_min_y = math.floor((origin.y - hs) / 32)
    local c_max_y = math.floor((origin.y + hs) / 32)
    for cx = c_min_x, c_max_x do
      for cy = c_min_y, c_max_y do
        if not surface.is_chunk_generated({ x = cx, y = cy }) then
          surface.request_to_generate_chunks(origin, 3)
          return false
        end
      end
    end

    local chunk_pos = { x = math.floor(origin.x / 32), y = math.floor(origin.y / 32) }
    if require_hidden and player_force.is_chunk_visible(surface, chunk_pos) then
      return false
    end

    if not C.is_solid_buildable_area(surface, origin, hs, hs) then return false end
    if s.hub_origin and C.dist_sq(origin, s.hub_origin) < (38 * 38) then return false end

    for _, isl in ipairs(s2.islands or {}) do
      local min_sep = (isl.evac and isl.evac.active) and 208 or 160
      if isl.grid_origin and C.dist_sq(origin, isl.grid_origin) < (min_sep * min_sep) then
        return false
      end
      for _, t in ipairs(isl.tiles or {}) do
        if t.center and C.dist_sq(origin, t.center) < (64 * 64) then
          return false
        end
      end
    end

    local player_blocking = surface.count_entities_filtered({
      force    = C.PLAYER_FORCE,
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
      if is_valid_island_site(origin, false, 20) then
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
    if rp.valid and rp.name ~= C.RELAY_NAME then
      cx = cx + rp.position.x
      cy = cy + rp.position.y
      table.insert(valid_ports, rp)
    end
  end
  if #valid_ports > 0 then
    cx = cx / #valid_ports
    cy = cy / #valid_ports
    table.sort(valid_ports, function(a, b)
      return C.dist_sq(a.position, { x = cx, y = cy }) > C.dist_sq(b.position, { x = cx, y = cy })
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

  local distances = is_first and { 144, 176, 208, 256 } or { 176, 224, 272, 320, 384 }
  local num_angles = 12
  local fallback_origin = nil

  for pass = 1, 2 do
    local require_hidden = (pass == 1) and (not is_fed or not is_first)
    local pad_half = (pass == 1) and 20 or 12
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
          if is_valid_island_site(origin, require_hidden, pad_half) then
            if is_first or C.line_crosses_void(surface, ap, origin) then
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

function S2.spawn_stage2_island(s, forced_origin, allow_replacement)
  local s2 = s.stage2
  local max_islands = C.get_max_stage2_islands(s)
  if not s2 or (not allow_replacement and #(s2.islands or {}) >= max_islands) then
    return false, nil
  end

  local surface = C.resolve_surface(s.hub_surface)
  local player_force = game.forces[C.PLAYER_FORCE]
  if not (surface and surface.valid and player_force and player_force.valid) then
    return false, nil
  end

  local origin = forced_origin or find_new_island_origin(surface, player_force, s)
  if not origin then return false, nil end

  -- Pre-generate chunks around the new island so frontier expansion never stalls on ungenerated edges
  surface.request_to_generate_chunks(origin, 6)

  local ai_force = C.get_or_create_ai_force(s)
  C.ensure_ai_active_research(ai_force)

  local island_id = s2.next_island_id or (#s2.islands + 1)
  s2.next_island_id = island_id + 1

  local island = C.create_island_record(island_id, origin)
  island.spawned_tick = game.tick
  local chunk_pos = { x = math.floor(origin.x / 32), y = math.floor(origin.y / 32) }
  island.hidden_on_spawn = not player_force.is_chunk_visible(surface, chunk_pos)

  build_instant_drone_wing(surface, s, island, 0, 0, true)

  island.next_tile_tick = game.tick + C.scale_colonize_delay(s, 10 * 60)
  table.insert(s2.islands, island)

  s2.active         = true
  s2.pending_island = false
  s.sub_beat        = "2_active"
  return true, island
end

-- Stamps a grid-aligned 16x16 Mining Array onto `terminus-ice`, paired with its own
-- fresh Drone Wing in an adjacent cell so its fleet builds & hauls live.
local function deploy_mining_array(s, island, preselected_patch)
  local surface = C.resolve_surface(s.hub_surface)
  if not (surface and surface.valid and island and island.grid_origin) then return false end
  if #(island.mining_sites or {}) >= C.MAX_MINING_SITES_PER_ISLAND then return false end

  local patch = preselected_patch or P.find_unclaimed_ice_patch(surface, s, island)
  if not patch then return false end

  local patch_pos = patch.pos
  local ai_force = C.get_or_create_ai_force(s)
  local relays = {}

  -- 1. Place the paired Drone Wing right beside the mine
  local drone_cell = patch.drone_cell or P.find_adjacent_drone_cell(surface, s, island, patch.gx, patch.gy)
  local has_local_drone_wing = false
  if drone_cell then
    build_instant_drone_wing(surface, s, island, drone_cell.gx, drone_cell.gy, false)
    has_local_drone_wing = true
    if C.dist_sq(drone_cell.pos, island.grid_origin) > (48 * 48) then
      relays = C.create_relay_chain(surface, ai_force, island.grid_origin, drone_cell.pos, island.roboports[1])
    end
  elseif C.dist_sq(patch_pos, island.grid_origin) > (55 * 55) then
    relays = C.create_relay_chain(surface, ai_force, island.grid_origin, patch_pos, island.roboports[1])
  end

  -- 2. Stamp the Mining Array ghosts and let the paired Drone Wing's bots build it live
  C.clear_surface_obstacles(surface, {
    { patch_pos.x - 8, patch_pos.y - 8 },
    { patch_pos.x + 8, patch_pos.y + 8 }
  })

  local ghosts = s2_bps.stamp_module(surface, ai_force, "mining_array", patch_pos, defines.direction.north)
  local power_entities = s2_bps.attach_power_buses(surface, ai_force, patch_pos, 1)

  local drills = {}
  local completed = false
  local bot_built = has_local_drone_wing or C.dist_sq(patch_pos, island.grid_origin) <= (56 * 56)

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

  -- Reset expanding-ring search back to inner ring for future mine checks
  island.ice_search_ring = 1
  island.next_ice_scan_tick = nil

  if bot_built then
    stock_island_materials(island, patch_pos)
  end

  return true
end

-- Stamps a single 16x16 Stage-2 or Stage-2.5 tile on `island` and stocks the nearest Drone Wing.
local function deploy_island_tile(s, island, step)
  local surface = C.resolve_surface(s.hub_surface)
  if not (surface and surface.valid and island and island.grid_origin) then return false end

  if C.check_island_cell_status(surface, s, island, step.gx, step.gy, false, step.free_half_size) ~= "open" then
    return false
  end

  local is_s25 = (s25_bps.MODULES[step.module] ~= nil)
  local mod_def = is_s25 and s25_bps.MODULES[step.module] or s2_bps.MODULES[step.module]
  if not mod_def then return false end

  local center = C.cell_world_center(island, step.gx, step.gy)
  local ai_force = C.get_or_create_ai_force(s)

  C.clear_surface_obstacles(surface, {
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
  island.tile_map[C.grid_key(step.gx, step.gy)] = tile

  if step.pair_compute_tile then
    step.pair_compute_tile.water_tile_key = C.grid_key(step.gx, step.gy)
    tile.paired_compute_key = C.grid_key(step.pair_compute_tile.gx, step.pair_compute_tile.gy)
  end

  -- Stock AFTER registering `tile` so `stock_island_materials` tallies every pending ghost on the island
  stock_island_materials(island, center)
  return true
end

function S2.advance_island_expansion(s, island, tick)
  local surface = C.resolve_surface(s.hub_surface)
  if not (surface and surface.valid and island) then return false, "invalid" end
  if island.evac and island.evac.active then return false, "evacuating" end

  local step = P.choose_next_island_step(surface, s, island)
  if step == "generating" then
    island.next_tile_tick = (tick or game.tick) + 600
    return false, "generating"
  end

  local max_islands = C.get_max_stage2_islands(s)
  if not step then
    island.saturated = true
    if #(s.stage2.islands or {}) < max_islands and #(s.stage2.diaspora_queue or {}) == 0 then
      s.stage2.pending_island = true
      s.stage2.retry_island_tick = tick or game.tick
    end
    return false, "saturated"
  end

  local ok
  if step.kind == "mining" then
    ok = deploy_mining_array(s, island, step.patch)
  else
    ok = deploy_island_tile(s, island, step)
  end

  local interval = math.max(15 * 60, C.scale_colonize_delay(s, C.STAGE2_TILE_INTERVAL_TICKS))

  if ok then
    island.next_tile_tick = (tick or game.tick) + interval
    return true, step.module or "mining"
  end

  island.next_tile_tick = (tick or game.tick) + 600
  return false, (step.kind == "mining") and "no_ice_patch_yet" or "blocked"
end

-- ===========================================================================
-- RECONCILIATION, AGENT SLOTTING, MINING THROTTLE & ECONOMY LOOPS
-- ===========================================================================
local function reconcile_island_tiles(s, island, tick)
  local surface = C.resolve_surface(s.hub_surface)
  if not (surface and surface.valid and island) then return end

  for _, tile in ipairs(island.tiles or {}) do
    if tile.module == "orbital_research" and not tile.labs_swapped and tile.center then
      local labs = surface.find_entities_filtered({
        force    = C.FACTION_NAME,
        name     = "orbital-research-laboratory",
        position = tile.center,
        radius   = 10
      })
      for _, lab in pairs(labs) do
        S2.swap_ai_orbital_lab(s, lab)
      end
    end

    if not tile.completed then
      local remaining = 0
      local timed_out = tick >= ((tile.stamped_tick or 0) + C.STAGE2_GHOST_FALLBACK_TICKS)
      for i = #(tile.ghosts or {}), 1, -1 do
        local g = tile.ghosts[i]
        if not (g and g.valid) then
          table.remove(tile.ghosts, i)
        elseif timed_out then
          local _, ent = g.revive({ raise_revive = true })
          if ent and ent.valid and C.matches_ghost_base(ent.name, "orbital-research-laboratory") then
            S2.swap_ai_orbital_lab(s, ent)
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
            force    = C.FACTION_NAME,
            name     = "orbital-research-laboratory",
            position = tile.center,
            radius   = 10
          })
          for _, lab in pairs(labs) do
            S2.swap_ai_orbital_lab(s, lab)
          end
          tile.labs_swapped = true
        elseif (tile.module == "drone_wing" or tile.module == "robotics_array") and not tile.bots_seeded then
          local area = {
            { tile.center.x - 8.2, tile.center.y - 8.2 },
            { tile.center.x + 8.2, tile.center.y + 8.2 }
          }
          local ports = surface.find_entities_filtered({
            force = C.FACTION_NAME,
            type  = "roboport",
            area  = area
          })
          local chests = surface.find_entities_filtered({
            force = C.FACTION_NAME,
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
          flush_pending_manifest(island)
        end

        if tile.retarget_cfg and not tile.retargeted then
          s2_bps.retarget_tile_entities(surface, C.FACTION_NAME, tile.center, tile.retarget_cfg)
          tile.retargeted = true
        end
      end
    end
  end

  -- Reconcile bot-built Mining Arrays
  for _, ms in ipairs(island.mining_sites or {}) do
    if not ms.completed then
      local remaining = 0
      local timed_out = tick >= ((ms.stamped_tick or 0) + C.STAGE2_GHOST_FALLBACK_TICKS)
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
          force    = C.FACTION_NAME,
          type     = "mining-drill",
          position = ms.center,
          radius   = 9
        })
      end
    end
  end

  if island.reactive_ghosts and #island.reactive_ghosts > 0 then
    for i = #island.reactive_ghosts, 1, -1 do
      local entry = island.reactive_ghosts[i]
      local g = entry and entry.ghost
      if not (g and g.valid) then
        table.remove(island.reactive_ghosts, i)
      elseif tick >= ((entry.stamped_tick or 0) + C.STAGE2_GHOST_FALLBACK_TICKS) then
        g.revive({ raise_revive = true })
        table.remove(island.reactive_ghosts, i)
      end
    end
  end
end

-- Auto-slots AI-manufactured `ai-agent-1` cores from the island's logistic network
-- into completed `inference` / `synthetic` Dataset Arrays so those recipes can run.
local function slot_island_agent1(surface, island)
  if not (surface and surface.valid and island and C.item_exists("ai-agent-1")) then return end
  local net = S2.get_island_logistic_network(island)
  if not (net and net.valid) then return end

  local available = net.get_item_count({ name = "ai-agent-1", quality = "normal" }) or 0
  if available <= 0 then return end

  for _, tile in ipairs(island.tiles or {}) do
    if tile.completed and tile.needs_agent1 and not tile.agents_slotted and tile.center then
      local arrays = surface.find_entities_filtered({
        force = C.FACTION_NAME,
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
  local net = S2.get_island_logistic_network(island)
  if not (island and net and net.valid) then return end

  local drone_wings = 0
  for _, t in ipairs(island.tiles or {}) do
    if t.module == "drone_wing" then
      drone_wings = drone_wings + 1
    end
  end
  drone_wings = math.max(1, drone_wings)

  local ice_pause    = drone_wings * C.ICE_PAUSE_PER_DRONE_WING
  local ice_resume   = drone_wings * C.ICE_RESUME_PER_DRONE_WING
  local clath_pause  = drone_wings * C.CLATHRATE_PAUSE_PER_DRONE_WING
  local clath_resume = drone_wings * C.CLATHRATE_RESUME_PER_DRONE_WING
  local reg_pause    = drone_wings * C.REGOLITH_PAUSE_PER_DRONE_WING
  local reg_resume   = drone_wings * C.REGOLITH_RESUME_PER_DRONE_WING

  local ice       = net.get_item_count({ name = "ice", quality = "normal" }) or 0
  local clathrate = C.item_exists("clathrate-hydrate")
    and (net.get_item_count({ name = "clathrate-hydrate", quality = "normal" }) or 0) or 0
  local regolith  = net.get_item_count({ name = "regolith", quality = "normal" }) or 0
  island.last_ice_count       = ice
  island.last_clathrate_count = clathrate
  island.last_regolith_count  = regolith

  if not island.mining_paused
     and (ice >= ice_pause or clathrate >= clath_pause or regolith >= reg_pause) then
    island.mining_paused = true
  elseif island.mining_paused
     and (ice <= ice_resume and clathrate <= clath_resume and regolith < reg_resume) then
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

  -- Expand onto another `terminus-ice` patch (+ paired Drone Wing) if both ice & clathrate stay low
  if not island.mining_paused and active_drills > 0 and (ice + clathrate) < C.ICE_EXPAND_THRESHOLD then
    island.low_ice_streak = (island.low_ice_streak or 0) + 1
    if island.low_ice_streak >= C.ICE_LOW_STREAK_REQUIRED
       and #(island.mining_sites or {}) < C.MAX_MINING_SITES_PER_ISLAND then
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
  island.next_reclaim_tick = tick + C.REGOLITH_RECLAIM_INTERVAL_TICKS

  local net = S2.get_island_logistic_network(island)
  if not (net and net.valid) then return end

  local regolith = net.get_item_count({ name = "regolith", quality = "normal" }) or 0
  local drives   = net.get_item_count({ name = "solid-state-storage-matrix", quality = "normal" }) or 0
  if regolith < C.REGOLITH_RECLAIM_MIN_STOCK or drives >= C.REGOLITH_RECLAIM_DRIVE_CAP then
    return
  end

  local took_reg = remove_from_island_network(island, "regolith", C.REGOLITH_RECLAIM_COST)
  if took_reg > 0 then
    remove_from_island_network(island, "helium-3-crystal", C.HELIUM_RECLAIM_COST)
    local added = insert_into_island_storage(island, "solid-state-storage-matrix", C.REGOLITH_RECLAIM_DRIVE_YIELD)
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
  s2.next_siphon_tick = tick + C.STAGE2_SIPHON_INTERVAL_TICKS

  local req = s.requester_chest
  if not (req and req.valid and #(s2.islands or {}) > 0) then return end

  -- 1. Transfer any arrived off-world hardware / bulk carbon into whichever non-evacuating island needs it most
  local req_inv = req.get_inventory(defines.inventory.chest)
  if req_inv and req_inv.valid then
    for _, hw in ipairs(C.STAGE2_HARDWARE_TARGETS) do
      if C.item_exists(hw.item) then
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
      for idx, hw in ipairs(C.STAGE2_HARDWARE_TARGETS) do
        local dest_isl, lowest_have = pick_island_for_import(s2, hw.item)
        local deficit = dest_isl and (hw.target - lowest_have) or 0
        local want = (deficit > 0) and math.min(deficit, hw.batch) or 0
        local cur = (idx <= (sec.filters_count or 0)) and sec.get_slot(idx) or nil
        local cur_name = cur and cur.value and cur.value.name or nil
        local cur_min  = cur and cur.min or nil
        local min_surp = hw.min_surplus or 1

        if want > 0 and C.item_exists(hw.item) and C.get_network_surplus(req, hw.item) >= min_surp then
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
      if not (isl.evac and isl.evac.active) then
        local net = S2.get_island_logistic_network(isl)
        if net and net.valid then
          for _, pay in ipairs(C.STAGE2_PAYBACK_OPTIONS) do
            if s2.payback_credit >= pay.cost and C.item_exists(pay.item) then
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
  end

  -- 4. Trojan Silicon Overflow: freely gift surplus AI wafers into the Offering Chest (no credit cost)
  for _, offer in ipairs(C.TROJAN_SILICON_OFFERINGS) do
    if C.item_exists(offer.item) then
      local in_chest = off_inv.get_item_count(offer.item)
      local room = offer.cap - in_chest
      if room > 0 then
        for _, isl in ipairs(s2.islands or {}) do
          if room <= 0 then break end
          if not (isl.evac and isl.evac.active) then
            local net = S2.get_island_logistic_network(isl)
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
end

-- Same-Pole Magnet triggers a rapid, bot-driven pack-up & relocation whenever the player approaches or charts an island.
local function step_magnet_repulsion(s, tick)
  local s2 = s.stage2
  if not (s2 and s2.active and s2.archetype == "magnet") then return end
  local surface = C.resolve_surface(s.hub_surface)
  local player_force = game.forces[C.PLAYER_FORCE]
  if not (surface and surface.valid and player_force and player_force.valid) then return end

  local grace = C.MAGNET_SPAWN_GRACE_TICKS or (30 * 60)

  for i = #(s2.islands or {}), 1, -1 do
    local isl = s2.islands[i]
    if isl.grid_origin and not (isl.evac and isl.evac.active) then
      local triggered = false
      local repel_pos = nil

      -- 1. Radar / chart visibility trigger (respects spawn grace + hidden-on-spawn guard)
      if tick >= ((isl.spawned_tick or 0) + grace) and isl.hidden_on_spawn ~= false then
        local chunk_pos = { x = math.floor(isl.grid_origin.x / 32), y = math.floor(isl.grid_origin.y / 32) }
        if player_force.is_chunk_visible(surface, chunk_pos) then
          triggered = true
        end
      end

      -- 2. Player proximity trigger (short 10s grace so walking up reacts immediately)
      if not triggered and tick >= ((isl.spawned_tick or 0) + (10 * 60)) then
        for _, player in pairs(game.connected_players) do
          if player.valid and player.character and player.surface.name == s.hub_surface then
            if C.dist_sq(player.position, isl.grid_origin) <= (C.MAGNET_REPEL_RADIUS * C.MAGNET_REPEL_RADIUS) then
              triggered = true
              repel_pos = { x = player.position.x, y = player.position.y }
              break
            end
          end
        end
      end

      if triggered then
        S2.begin_island_evacuation(s, isl, tick, nil, {
          is_magnet = true,
          repel_pos = repel_pos
        })
      end
    end
  end
end

-- ===========================================================================
-- EVACUATION PHASES 1-4 (SCREEN/SCOUT -> DECON/TRIAGE -> BREAKOUT/DIASPORA -> RUINS)
-- ===========================================================================
local PHASE2_PROTECTED_NAMES = {
  ["field-projector"]           = true,
  ["planetary-field-projector"] = true,
  ["storage-chest"]             = true
}

local PHASE2_PROTECTED_TYPES = {
  ["roboport"]         = true,
  ["ammo-turret"]      = true,
  ["electric-turret"]  = true,
  ["fluid-turret"]     = true,
  ["artillery-turret"] = true
}

local function has_active_evacuation(s)
  local s2 = s and s.stage2
  if not (s2 and s2.islands) then return false end
  for _, isl in ipairs(s2.islands) do
    if isl.evac and isl.evac.active then
      return true
    end
  end
  return false
end

local function is_closer_to_other_island(s, island, pos)
  if not (s and s.stage2 and island and island.grid_origin and pos) then return false end
  local own_d2 = C.dist_sq(pos, island.grid_origin)
  for _, other in ipairs(s.stage2.islands or {}) do
    if other ~= island and other.grid_origin then
      if C.dist_sq(pos, other.grid_origin) < own_d2 then
        return true
      end
    end
  end
  return false
end

local function get_island_scan_regions(island, base_radius)
  local regions = {}
  if island.grid_origin then
    table.insert(regions, { pos = island.grid_origin, radius = base_radius or 140 })
  end
  for _, ms in ipairs(island.mining_sites or {}) do
    if ms.center then
      table.insert(regions, { pos = ms.center, radius = 28 })
    end
  end
  return regions
end

-- Hard-switch cleanup: wipes all unfinished build/reactive ghosts so construction bots go idle.
local function clear_island_pending_ghosts(surface, island)
  if not (surface and surface.valid and island) then return end

  for _, tile in ipairs(island.tiles or {}) do
    for _, g in ipairs(tile.ghosts or {}) do
      if g and g.valid then g.destroy() end
    end
    tile.ghosts = {}
  end

  for _, ms in ipairs(island.mining_sites or {}) do
    for _, g in ipairs(ms.ghosts or {}) do
      if g and g.valid then g.destroy() end
    end
    ms.ghosts = {}
  end

  for _, entry in ipairs(island.reactive_ghosts or {}) do
    if entry and entry.ghost and entry.ghost.valid then
      entry.ghost.destroy()
    end
  end
  island.reactive_ghosts = {}

  for _, reg in ipairs(get_island_scan_regions(island)) do
    local ghosts = surface.find_entities_filtered({
      force    = C.FACTION_NAME,
      position = reg.pos,
      radius   = reg.radius,
      type     = { "entity-ghost", "tile-ghost", "item-request-proxy" }
    })
    for _, g in pairs(ghosts) do
      if g.valid then g.destroy() end
    end
  end
end

-- Hard-switch logistic recall: pauses production/drills and clears requester/buffer slots
-- so logistic robots finish their current carry and dock back into roboports.
local function halt_island_logistics_and_production(surface, island)
  if not (surface and surface.valid and island) then return end
  island.mining_paused = true

  local seen = {}
  for _, reg in ipairs(get_island_scan_regions(island)) do
    local machines = surface.find_entities_filtered({
      force    = C.FACTION_NAME,
      position = reg.pos,
      radius   = reg.radius,
      type     = { "assembling-machine", "furnace", "mining-drill", "lab" }
    })
    for _, ent in pairs(machines) do
      if ent.valid then
        local uid = ent.unit_number
        if not uid or not seen[uid] then
          if uid then seen[uid] = true end
          ent.disabled_by_script = true
        end
      end
    end

    local containers = surface.find_entities_filtered({
      force    = C.FACTION_NAME,
      position = reg.pos,
      radius   = reg.radius,
      type     = "logistic-container"
    })
    for _, chest in pairs(containers) do
      if chest.valid then
        local uid = chest.unit_number
        if not uid or not seen[uid] then
          if uid then seen[uid] = true end
          local mode = chest.prototype and chest.prototype.logistic_mode
          if mode == "requester" or mode == "buffer" then
            C.clear_requester_slots(chest)
          end
        end
      end
    end
  end
end

-- Live surface scan for all non-relay roboports belonging to `island`, plus the innermost anchor.
local function find_core_anchor_roboport(surface, island, s)
  local origin = island.grid_origin or { x = 0, y = 0 }
  local ports = {}
  local seen = {}
  local best, best_d2 = nil, math.huge

  for _, reg in ipairs(get_island_scan_regions(island, C.EVAC_RUIN_SWEEP_RADIUS)) do
    local found = surface.find_entities_filtered({
      force    = C.FACTION_NAME,
      type     = "roboport",
      position = reg.pos,
      radius   = reg.radius
    })
    for _, rp in pairs(found) do
      if rp.valid and rp.name ~= C.RELAY_NAME and not is_closer_to_other_island(s, island, rp.position) then
        local uid = rp.unit_number
        if not uid or not seen[uid] then
          if uid then seen[uid] = true end
          table.insert(ports, rp)
          local d2 = C.dist_sq(rp.position, origin)
          if d2 < best_d2 then
            best_d2 = d2
            best = rp
          end
        end
      end
    end
  end

  return best, ports
end

-- Finds active `field-projector` anchors on the island (falling back to live surface-scanned roboports).
local function collect_evac_defense_anchors(surface, island, s)
  local projectors = {}
  local seen = {}

  for _, reg in ipairs(get_island_scan_regions(island, C.EVAC_RUIN_SWEEP_RADIUS)) do
    local found = surface.find_entities_filtered({
      force    = C.FACTION_NAME,
      name     = { "field-projector", "planetary-field-projector" },
      position = reg.pos,
      radius   = reg.radius
    })
    for _, p in pairs(found) do
      if p.valid and p.unit_number and not seen[p.unit_number]
         and not is_closer_to_other_island(s, island, p.position) then
        seen[p.unit_number] = true
        table.insert(projectors, p)
      end
    end
  end

  if #projectors > 0 then
    return projectors, true
  end

  local _, ports = find_core_anchor_roboport(surface, island, s)
  return ports, false
end

-- Spawns Distractor + orbiting `aom-ai-destroyer` waves scaled to current attack intensity.
local function dispatch_evac_combat_drones(surface, ai_force, island, tick, attacker_pos, s)
  if not (surface and surface.valid and ai_force and ai_force.valid and island and island.evac) then
    return 0
  end

  local evac = island.evac
  local anchors, has_projectors = collect_evac_defense_anchors(surface, island, s)
  if #anchors == 0 then
    -- Only flag overrun during Phases 1-2; in Phase 3A the AI is tearing down its own rear-guard
    if (evac.phase or 0) < 3 then
      evac.overrun = true
      evac.ready_for_phase3 = true
    end
    evac.next_drone_tick = tick + C.EVAC_DRONE_IDLE_INTERVAL
    return 0
  end

  local ref_pos = island.grid_origin or anchors[1].position
  local alive_drones = surface.count_entities_filtered({
    force    = C.FACTION_NAME,
    type     = "combat-robot",
    position = ref_pos,
    radius   = 175
  })

  local intensity = math.max(1, math.min(C.EVAC_INTENSITY_MAX, math.floor((evac.intensity or 1) + 0.5)))
  local under_active_fire = (tick - (evac.last_attack_tick or 0)) <= (30 * 60)

  -- When the player has retreated, maintain a modest perimeter guard instead of max-cap waves
  local target_cap = under_active_fire
    and C.EVAC_MAX_COMBAT_ROBOTS
    or  math.min(C.EVAC_MAX_COMBAT_ROBOTS, 8 + math.min(4, #anchors) * 3)

  local headroom = target_cap - alive_drones
  local cooldown = under_active_fire
    and math.max(C.EVAC_DRONE_MIN_INTERVAL, C.EVAC_DRONE_BASE_INTERVAL - (intensity * 55))
    or  C.EVAC_DRONE_IDLE_INTERVAL
  evac.next_drone_tick = tick + cooldown

  if headroom <= 0 then
    return 0
  end

  local aim_pos = attacker_pos or evac.last_attacker_pos
  if aim_pos then
    table.sort(anchors, function(a, b)
      return C.dist_sq(a.position, aim_pos) < C.dist_sq(b.position, aim_pos)
    end)
  end

  local destroyer_name = C.entity_exists(C.EVAC_DESTROYER_NAME) and C.EVAC_DESTROYER_NAME or C.EVAC_DISTRACTOR_NAME
  local distractor_ok  = C.entity_exists(C.EVAC_DISTRACTOR_NAME)

  local wave_budget = under_active_fire
    and math.min(headroom, 14 + intensity * 6)
    or  math.min(headroom, 10)

  -- Divide the wave across however many projectors exist (so 1-2 projectors still launch a thick cloud)
  local per_anchor_budget      = math.max(4, math.ceil(wave_budget / #anchors))
  local distractors_per_anchor = under_active_fire and math.max(2, math.floor(per_anchor_budget * 0.35)) or 1
  local destroyers_per_anchor  = under_active_fire and math.max(4, math.ceil(per_anchor_budget * 0.65)) or 2
  local spawned = 0

  for _, anchor in ipairs(anchors) do
    if spawned >= wave_budget then break end
    if anchor and anchor.valid then
      local apos = anchor.position
      local base_ang = aim_pos
        and math.atan2(aim_pos.y - apos.y, aim_pos.x - apos.x)
        or  (math.random() * math.pi * 2)

      -- 1. Spawn hovering Distractors out near the perimeter edge facing the attacker
      if distractor_ok then
        for i = 1, distractors_per_anchor do
          if spawned >= wave_budget then break end
          local spread = aim_pos
            and (((i - (distractors_per_anchor + 1) * 0.5) * 0.45) + (math.random() - 0.5) * 0.25)
            or  ((i / distractors_per_anchor) * math.pi * 2)
          local ang = base_ang + spread
          local dist = (has_projectors and 20 or 12) + math.random() * 6
          local pos = {
            x = apos.x + math.cos(ang) * dist,
            y = apos.y + math.sin(ang) * dist
          }
          local bot = surface.create_entity({
            name     = C.EVAC_DISTRACTOR_NAME,
            position = pos,
            force    = ai_force
          })
          if bot and bot.valid then
            spawned = spawned + 1
          end
        end
      end

      -- 2. Spawn orbiting `aom-ai-destroyer` drones tethered directly to the projector/roboport
      for i = 1, destroyers_per_anchor do
        if spawned >= wave_budget then break end
        local spread = aim_pos
          and (((i - (destroyers_per_anchor + 1) * 0.5) * 0.55) + (math.random() - 0.5) * 0.30)
          or  ((i / destroyers_per_anchor) * math.pi * 2)
        local ang = base_ang + spread
        local dist = 10 + math.random() * 6
        local pos = {
          x = apos.x + math.cos(ang) * dist,
          y = apos.y + math.sin(ang) * dist
        }
        local bot = surface.create_entity({
          name     = destroyer_name,
          position = pos,
          force    = ai_force,
          target   = anchor
        })
        if bot and bot.valid then
          spawned = spawned + 1
        end
      end
    end
  end

  return spawned
end

-- Shared deep scout used by Phase 1 fallback scouting (`EVAC_SCOUT_DISTANCES`) and
-- Phase 3 Overrun Diaspora (`EVAC_DIASPORA_DISTANCES`).
local function scout_distant_island_origin(surface, player_force, s, home, attempt_num, distances, last_attacker_pos)
  if not (surface and surface.valid and player_force and player_force.valid and home) then
    return nil
  end

  local s2 = s.stage2
  local dist_list = distances or C.EVAC_SCOUT_DISTANCES
  local attempt = math.max(1, attempt_num or 1)

  -- Push outward away from the player's roboport centroid (or away from the attacker)
  local repel_x, repel_y = home.x, home.y
  local rports = surface.find_entities_filtered({ force = player_force, type = "roboport" })
  local count = 0
  local sum_x, sum_y = 0, 0
  for _, rp in pairs(rports) do
    if rp.valid and rp.name ~= C.RELAY_NAME then
      sum_x = sum_x + rp.position.x
      sum_y = sum_y + rp.position.y
      count = count + 1
    end
  end
  if count > 0 then
    repel_x = sum_x / count
    repel_y = sum_y / count
  elseif last_attacker_pos then
    repel_x = last_attacker_pos.x
    repel_y = last_attacker_pos.y
  end

  local away_ang = (home.x == repel_x and home.y == repel_y)
    and (math.random() * math.pi * 2)
    or  math.atan2(home.y - repel_y, home.x - repel_x)

  local chunk_reqs = 0
  local max_chunk_reqs = math.max(12, C.EVAC_SCOUT_MAX_CHUNK_REQS or 12)
  local min_home_d2 = C.EVAC_SCOUT_MIN_ORIGIN_DIST * C.EVAC_SCOUT_MIN_ORIGIN_DIST
  local min_player_rad = (attempt >= 6) and 96 or C.EVAC_SCOUT_MIN_PLAYER_DIST
  local num_angles = 16
  local fallback = nil

  local function is_valid_evac_site(origin, require_hidden, pad_half)
    if C.is_near_avoid_site(origin, s.avoid_sites) then return false end
    if C.dist_sq(origin, home) < min_home_d2 then return false end

    local hs = pad_half or 20
    local c_min_x = math.floor((origin.x - hs) / 32)
    local c_max_x = math.floor((origin.x + hs) / 32)
    local c_min_y = math.floor((origin.y - hs) / 32)
    local c_max_y = math.floor((origin.y + hs) / 32)
    local missing_chunk = false
    for cx = c_min_x, c_max_x do
      for cy = c_min_y, c_max_y do
        if not surface.is_chunk_generated({ x = cx, y = cy }) then
          missing_chunk = true
          break
        end
      end
      if missing_chunk then break end
    end
    if missing_chunk then
      if chunk_reqs < max_chunk_reqs then
        surface.request_to_generate_chunks(origin, 3)
        chunk_reqs = chunk_reqs + 1
      end
      return false
    end

    local chunk_pos = { x = math.floor(origin.x / 32), y = math.floor(origin.y / 32) }
    if require_hidden and player_force.is_chunk_visible(surface, chunk_pos) then
      return false
    end

    if not C.is_solid_buildable_area(surface, origin, hs, hs) then return false end

    for _, isl in ipairs((s2 and s2.islands) or {}) do
      if isl.grid_origin and C.dist_sq(origin, isl.grid_origin) < (160 * 160) then
        return false
      end
      if isl.evac and isl.evac.scout_origin and C.dist_sq(origin, isl.evac.scout_origin) < (160 * 160) then
        return false
      end
    end

    for _, job in ipairs((s2 and s2.diaspora_queue) or {}) do
      if job.scout_origin and C.dist_sq(origin, job.scout_origin) < (160 * 160) then
        return false
      end
    end

    local player_near = surface.count_entities_filtered({
      force    = C.PLAYER_FORCE,
      position = origin,
      radius   = min_player_rad
    })
    if player_near > 0 then return false end

    return true
  end

  local rot_offset = ((attempt - 1) % num_angles) * (math.pi * 2 / num_angles)
  for pass = 1, 2 do
    local require_hidden = (pass == 1)
    local pad_half = (pass == 1) and 20 or 12
    for _, dist in ipairs(dist_list) do
      for a = 0, num_angles - 1 do
        local ang = away_ang + rot_offset + (a * (math.pi * 2 / num_angles))
        local origin = {
          x = math.floor(home.x + math.cos(ang) * dist),
          y = math.floor(home.y + math.sin(ang) * dist)
        }
        if s.hub_origin then
          origin.x = s.hub_origin.x + math.floor((origin.x - s.hub_origin.x) / s2_bps.TILE_SIZE + 0.5) * s2_bps.TILE_SIZE
          origin.y = s.hub_origin.y + math.floor((origin.y - s.hub_origin.y) / s2_bps.TILE_SIZE + 0.5) * s2_bps.TILE_SIZE
        end
        if is_valid_evac_site(origin, require_hidden, pad_half) then
          if C.line_crosses_void(surface, home, origin) then
            surface.request_to_generate_chunks(origin, 6)
            return origin
          elseif not fallback then
            fallback = origin
          end
        end
      end
    end
    if fallback then
      surface.request_to_generate_chunks(fallback, 6)
      return fallback
    end
  end

  return nil
end

-- Parallel Phase-1 deep scout wrapper for an evacuating island.
local function scout_evac_destination(surface, player_force, s, island)
  if not (island and island.grid_origin and island.evac) then return nil end
  local evac = island.evac
  evac.scout_attempts = (evac.scout_attempts or 0) + 1
  return scout_distant_island_origin(
    surface, player_force, s, island.grid_origin, evac.scout_attempts,
    C.EVAC_SCOUT_DISTANCES, evac.last_attacker_pos
  )
end

-- Phase 2 helper: builds the outside-in deconstruction queue (mining sites + outer production tiles).
-- Holds back `drone_wing` and `robotics_array` tiles so roboports, storage, and shield cores stay online.
local function build_evac_decon_zones(island)
  local zones = {}
  local origin = island.grid_origin or { x = 0, y = 0 }

  for i, ms in ipairs(island.mining_sites or {}) do
    if ms.center then
      table.insert(zones, {
        kind    = "mine",
        center  = { x = ms.center.x, y = ms.center.y },
        half    = 9.5,
        dist2   = C.dist_sq(ms.center, origin),
        ordered = false,
        label   = "mine_" .. tostring(i)
      })
    end
  end

  for _, tile in ipairs(island.tiles or {}) do
    if tile.center and tile.module ~= "drone_wing" and tile.module ~= "robotics_array" then
      table.insert(zones, {
        kind    = "tile",
        center  = { x = tile.center.x, y = tile.center.y },
        half    = 8.1,
        dist2   = C.dist_sq(tile.center, origin),
        ordered = false,
        label   = tile.module or "tile"
      })
    end
  end

  -- Sort furthest-to-closest so construction bots sweep from the perimeter inward
  table.sort(zones, function(a, b)
    if a.dist2 ~= b.dist2 then
      return a.dist2 > b.dist2
    end
    return a.kind == "mine" and b.kind ~= "mine"
  end)

  return zones
end

-- Marks minable, non-defense entities inside `zone` for AI construction-bot deconstruction.
local function order_decon_for_zone(surface, ai_force, zone)
  if not (surface and surface.valid and ai_force and ai_force.valid and zone and zone.center) then
    return 0
  end

  local h = zone.half or 8.1
  local found = surface.find_entities_filtered({
    force = C.FACTION_NAME,
    area  = {
      { zone.center.x - h, zone.center.y - h },
      { zone.center.x + h, zone.center.y + h }
    }
  })

  local marked = 0
  for _, ent in pairs(found) do
    if ent.valid
       and not C.IGNORED_STEALTH_ENTITIES[ent.name]
       and not C.NON_BLOCKING_TYPES[ent.type]
       and not PHASE2_PROTECTED_NAMES[ent.name]
       and not PHASE2_PROTECTED_TYPES[ent.type]
       and not ent.to_be_deconstructed() then
      local proto = ent.prototype
      local mp = proto and proto.mineable_properties
      if mp and mp.minable then
        if ent.order_deconstruction(ai_force) then
          marked = marked + 1
        end
      end
    end
  end

  zone.ordered = true
  return marked
end

-- Phase 2/3 Cargo Triage: banks priority items from the island's logistic network into `evac.manifest`
-- and prevents unfiltered construction storage from deadlocking without touching filtered ore chests.
local function triage_island_cargo(island)
  local evac = island and island.evac
  if not (evac and evac.active) then return 0 end

  local net = S2.get_island_logistic_network(island)
  if not (net and net.valid) then return 0 end

  evac.manifest = evac.manifest or {}
  local banked = 0

  -- 1. Pull every Priority Extract item out of the logistic network (all quality tiers) into `evac.manifest`
  local contents = net.get_contents()
  for _, stack in ipairs(contents or {}) do
    local name = stack.name
    local count = stack.count or 0
    local quality = stack.quality or "normal"
    if name and count > 0 and C.is_priority_evac_item(name) then
      local ok, removed = pcall(function()
        return net.remove_item({ name = name, count = count, quality = quality })
      end)
      if ok and removed and removed > 0 then
        evac.manifest[name] = (evac.manifest[name] or 0) + removed
        evac.manifest_total = (evac.manifest_total or 0) + removed
        banked = banked + removed
      end
    end
  end

  -- 2. Storage-deadlock guard on unfiltered yellow chests (never touches filtered `drone_wing` ore chests)
  local free_slots = 0
  local valid_chests = {}
  for _, c in ipairs(island.supply_chests or {}) do
    if c and c.valid then
      local inv = c.get_inventory(defines.inventory.chest)
      if inv and inv.valid then
        free_slots = free_slots + inv.count_empty_stacks()
        table.insert(valid_chests, inv)
      end
    end
  end

  if #valid_chests > 0 and free_slots < C.EVAC_STORAGE_MIN_FREE_SLOTS then
    for _, inv in ipairs(valid_chests) do
      if free_slots >= C.EVAC_STORAGE_MIN_FREE_SLOTS then break end
      for bulk_item, _ in pairs(C.EVAC_BULK_OVERFLOW_ITEMS) do
        local qty = inv.get_item_count(bulk_item)
        if qty > 0 then
          inv.remove({ name = bulk_item, count = qty })
          free_slots = free_slots + inv.count_empty_stacks()
          if free_slots >= C.EVAC_STORAGE_MIN_FREE_SLOTS then break end
        end
      end
    end
  end

  return banked
end

-- Counts entities still awaiting construction-bot pickup across the island.
local function count_island_pending_decon(surface, island, s)
  if not (surface and surface.valid and island) then return 0 end
  local total = 0
  local counted = {}
  for _, reg in ipairs(get_island_scan_regions(island)) do
    local marked = surface.find_entities_filtered({
      force               = C.FACTION_NAME,
      to_be_deconstructed = true,
      position            = reg.pos,
      radius              = reg.radius
    })
    for _, ent in pairs(marked) do
      if ent.valid and not is_closer_to_other_island(s, island, ent.position) then
        local uid = ent.unit_number
        if not uid or not counted[uid] then
          if uid then counted[uid] = true end
          total = total + 1
        end
      end
    end
  end
  return total
end

-- Phase 3A: orders deconstruction on rear-guard shields, turrets, and outer roboports
-- (leaving the single innermost anchor roboport and storage chests up until lift-off).
local function order_rearguard_deconstruction(surface, ai_force, island, s)
  local core_rp, ports = find_core_anchor_roboport(surface, island, s)
  local ordered = 0

  for _, rp in ipairs(ports) do
    if rp.valid and rp ~= core_rp and not rp.to_be_deconstructed() then
      local mp = rp.prototype and rp.prototype.mineable_properties
      if mp and mp.minable and rp.order_deconstruction(ai_force) then
        ordered = ordered + 1
      end
    end
  end

  local seen = {}
  for _, reg in ipairs(get_island_scan_regions(island, C.EVAC_RUIN_SWEEP_RADIUS)) do
    local found = surface.find_entities_filtered({
      force    = C.FACTION_NAME,
      position = reg.pos,
      radius   = reg.radius
    })
    for _, ent in pairs(found) do
      if ent.valid and C.EVAC_REARGUARD_NAMES[ent.name]
         and not is_closer_to_other_island(s, island, ent.position) then
        local uid = ent.unit_number
        if not uid or not seen[uid] then
          if uid then seen[uid] = true end
          if not ent.to_be_deconstructed() then
            local mp = ent.prototype and ent.prototype.mineable_properties
            if mp and mp.minable and ent.order_deconstruction(ai_force) then
              ordered = ordered + 1
            end
          end
        end
      end
    end
  end

  return ordered
end

-- Counts how many rear-guard shields, turrets, and outer roboports remain standing.
local function count_remaining_rearguard(surface, island, s)
  local core_rp, ports = find_core_anchor_roboport(surface, island, s)
  local remaining = 0

  for _, rp in ipairs(ports) do
    if rp.valid and rp ~= core_rp then
      remaining = remaining + 1
    end
  end

  local seen = {}
  for _, reg in ipairs(get_island_scan_regions(island, C.EVAC_RUIN_SWEEP_RADIUS)) do
    local found = surface.find_entities_filtered({
      force    = C.FACTION_NAME,
      position = reg.pos,
      radius   = reg.radius
    })
    for _, ent in pairs(found) do
      if ent.valid and C.EVAC_REARGUARD_NAMES[ent.name]
         and not is_closer_to_other_island(s, island, ent.position) then
        local uid = ent.unit_number
        if not uid or not seen[uid] then
          if uid then seen[uid] = true end
          remaining = remaining + 1
        end
      end
    end
  end

  return remaining
end

-- Extracts docked worker robots from surviving roboports into `evac.manifest` right before orderly breakout.
local function harvest_docked_robots_to_manifest(surface, island, s)
  local evac = island and island.evac
  if not (evac and evac.active) then return 0 end
  evac.manifest = evac.manifest or {}

  local _, ports = find_core_anchor_roboport(surface, island, s)
  local harvested = 0
  for _, rp in ipairs(ports) do
    if rp.valid then
      local bot_inv = rp.get_inventory(defines.inventory.roboport_robot)
      if bot_inv and bot_inv.valid and not bot_inv.is_empty() then
        for _, stack in ipairs(bot_inv.get_contents()) do
          if stack.name and (stack.count or 0) > 0 and C.is_priority_evac_item(stack.name) then
            local removed = bot_inv.remove({
              name    = stack.name,
              count   = stack.count,
              quality = stack.quality or "normal"
            })
            if removed > 0 then
              evac.manifest[stack.name] = (evac.manifest[stack.name] or 0) + removed
              evac.manifest_total = (evac.manifest_total or 0) + removed
              harvested = harvested + removed
            end
          end
        end
      end
    end
  end

  return harvested
end

-- Phase 3B (Overrun): expands island cap, steps up colonization speed, and queues 2-3 max-standoff secret islands.
local function trigger_overrun_diaspora(s, island, tick)
  local s2 = s.stage2
  local evac = island.evac
  if not (s2 and evac) or evac.diaspora_triggered then return end
  evac.diaspora_triggered = true

  s2.bonus_island_slots = math.min(
    C.EVAC_MAX_BONUS_ISLANDS,
    (s2.bonus_island_slots or 0) + C.EVAC_BONUS_SLOTS_PER_OVERRUN
  )
  s2.colonize_speed_mult = math.min(
    C.EVAC_MAX_COLONIZE_SPEED_MULT,
    (s2.colonize_speed_mult or 1.0) + C.EVAC_SPEED_MULT_STEP
  )

  s2.diaspora_queue = s2.diaspora_queue or {}
  local count = math.random(C.EVAC_DIASPORA_MIN_ISLANDS, C.EVAC_DIASPORA_MAX_ISLANDS)
  local home = island.grid_origin and { x = island.grid_origin.x, y = island.grid_origin.y } or { x = 0, y = 0 }
  local att  = evac.last_attacker_pos and { x = evac.last_attacker_pos.x, y = evac.last_attacker_pos.y } or nil

  for idx = 1, count do
    table.insert(s2.diaspora_queue, {
      ready_tick        = tick + (idx * C.EVAC_DIASPORA_STAGGER_TICKS),
      scout_origin      = (idx == 1 and evac.scout_origin)
        and { x = evac.scout_origin.x, y = evac.scout_origin.y } or nil,
      home_origin       = { x = home.x, y = home.y },
      last_attacker_pos = att and { x = att.x, y = att.y } or nil,
      attempts          = 0
    })
  end
end

-- Processes queued panic-diaspora islands one at a time at max standoff distance (UPS-safe).
local function step_diaspora_queue(s, tick)
  local s2 = s and s.stage2
  local q = s2 and s2.diaspora_queue
  if not (q and #q > 0) then return end

  local job = q[1]
  if tick < (job.ready_tick or 0) then return end

  local surface = C.resolve_surface(s.hub_surface)
  local player_force = game.forces[C.PLAYER_FORCE]
  if not (surface and surface.valid and player_force and player_force.valid) then return end

  if #(s2.islands or {}) >= C.get_max_stage2_islands(s) then
    table.remove(q, 1)
    return
  end

  if not job.scout_origin then
    job.attempts = (job.attempts or 0) + 1
    local origin = nil
    if job.attempts <= 4 then
      origin = scout_distant_island_origin(
        surface, player_force, s, job.home_origin or { x = 0, y = 0 },
        job.attempts, C.EVAC_DIASPORA_DISTANCES, job.last_attacker_pos
      )
    elseif job.attempts <= 10 then
      origin = scout_distant_island_origin(
        surface, player_force, s, job.home_origin or { x = 0, y = 0 },
        job.attempts, C.EVAC_SCOUT_DISTANCES, job.last_attacker_pos
      )
    else
      origin = find_new_island_origin(surface, player_force, s)
    end

    if origin then
      job.scout_origin = origin
      surface.request_to_generate_chunks(origin, 4)
      job.ready_tick = tick + (5 * 60)
      return
    elseif job.attempts >= 24 then
      table.remove(q, 1)
      return
    else
      job.ready_tick = tick + (5 * 60)
      return
    end
  end

  local cx = math.floor(job.scout_origin.x / 32)
  local cy = math.floor(job.scout_origin.y / 32)
  if not surface.is_chunk_generated({ x = cx, y = cy }) then
    surface.request_to_generate_chunks(job.scout_origin, 4)
    job.ready_tick = tick + (3 * 60)
    return
  end

  S2.spawn_stage2_island(s, job.scout_origin, false)
  table.remove(q, 1)
end

-- Phase 4: Final Lift-Off & Lootable Ruins. Removes `island_idx` from `s.stage2.islands`.
local function execute_phase4_liftoff(s, island, island_idx, tick)
  local surface = C.resolve_surface(s.hub_surface)
  local ai_force = C.get_or_create_ai_force(s)
  local origin = island.grid_origin

  if surface and surface.valid and origin then
    local sweep_regions = get_island_scan_regions(island, C.EVAC_RUIN_SWEEP_RADIUS)
    local sweep_centers = {}
    for _, reg in ipairs(sweep_regions) do
      table.insert(sweep_centers, {
        pos    = { x = reg.pos.x, y = reg.pos.y },
        radius = reg.radius + 16
      })
    end

    -- Guard F.on_removed while tearing down stealth infrastructure & remaining shield projectors
    s.abandoning = true
    local ok, err = pcall(function()
      -- 1. Destroy tracked stealth power buses/poles, mine relay chains, and build ghosts
      C.destroy_island_entities(island)

      -- 2. Wipe all remaining AI ghosts and item-request proxies across the island footprint
      for _, reg in ipairs(sweep_regions) do
        local ghosts = surface.find_entities_filtered({
          force    = C.FACTION_NAME,
          type     = { "entity-ghost", "tile-ghost", "item-request-proxy" },
          position = reg.pos,
          radius   = reg.radius + 24
        })
        for _, g in pairs(ghosts) do
          if g.valid and not is_closer_to_other_island(s, island, g.position) then
            g.destroy()
          end
        end
      end

      -- 3. Sweep all surviving AI entities: destroy stealth/shields, flip lootable structures to "neutral"
      local handled = {}
      for _, reg in ipairs(sweep_regions) do
        local ents = surface.find_entities_filtered({
          force    = C.FACTION_NAME,
          position = reg.pos,
          radius   = reg.radius
        })
        for _, ent in pairs(ents) do
          if ent.valid and not is_closer_to_other_island(s, island, ent.position) then
            local uid = ent.unit_number
            if not uid or not handled[uid] then
              if uid then handled[uid] = true end

              if C.EVAC_DESTROY_ON_LIFTOFF[ent.name] then
                -- raise_destroy=true lets scripts/force-projector.lua cleanly deregister active domes
                local raise = (ent.name == "field-projector" or ent.name == "planetary-field-projector")
                ent.destroy({ raise_destroy = raise })
              elseif ent.type == "combat-robot" then
                -- Leave active combat drones to burn out their remaining TTL as a parting screen
              elseif ent.type == "construction-robot" or ent.type == "logistic-robot" then
                -- Clear airborne worker bots so they don't hover orphaned over neutral ruins
                ent.destroy()
              else
                -- Surviving chests, machines, roboports, belts, pipes -> clean neutral lootable ruins
                if ai_force and ent.to_be_deconstructed() then
                  ent.cancel_deconstruction(ai_force)
                end
                if ent.type == "roboport" then
                  local bot_inv = ent.get_inventory(defines.inventory.roboport_robot)
                  if bot_inv and bot_inv.valid then bot_inv.clear() end
                end
                pcall(function() ent.disabled_by_script = false end)
                ent.force = "neutral"
              end
            end
          end
        end
      end

      -- 4. Belt-and-suspenders sweep for any stray dome segments left after projector teardown
      for _, reg in ipairs(sweep_regions) do
        local segs = surface.find_entities_filtered({
          name     = {
            "field-projector-dome-segment",
            "planetary-field-projector-segment",
            "planetary-field-projector-dome-segment"
          },
          position = reg.pos,
          radius   = reg.radius + 40
        })
        for _, seg in pairs(segs) do
          if seg.valid and not is_closer_to_other_island(s, island, seg.position) then
            seg.destroy()
          end
        end
      end
    end)
    s.abandoning = false
    if not ok then
      log("[AOM AI Faction] Phase 4 liftoff error: " .. tostring(err))
    end

    -- 5. Queue a short ghost-only trailing sweep so player bombardment leaves no AI ghosts without touching neutral ruins
    s.pending_sweeps = s.pending_sweeps or {}
    table.insert(s.pending_sweeps, {
      surface     = s.hub_surface,
      centers     = sweep_centers,
      until_tick  = tick + C.GHOST_SWEEP_TICKS,
      ghosts_only = true
    })

    -- 6. Blacklist the ruined site in `avoid_sites`
    s.avoid_sites = s.avoid_sites or {}
    table.insert(s.avoid_sites, {
      x      = origin.x,
      y      = origin.y,
      radius = C.EVAC_AVOID_SITE_RADIUS
    })
  end

  -- 7. Remove island record, record relocation stat, and re-sync cease-fire diplomacy
  table.remove(s.stage2.islands, island_idx)
  s.relocations = (s.relocations or 0) + 1
  C.get_or_create_ai_force(s)
  return true
end

-- Tops up construction bots in surviving roboports so Magnet pack-ups strip the base rapidly.
local function boost_magnet_construction_fleet(surface, island, s)
  if not (surface and surface.valid and island and C.item_exists("construction-robot")) then return 0 end
  local target_per_port = C.MAGNET_BOOST_CON_BOTS or 45
  local max_added       = C.MAGNET_BOOST_CON_BOTS_CAP or 240
  local added_total     = 0

  local _, ports = find_core_anchor_roboport(surface, island, s)
  for _, rp in ipairs(ports) do
    if added_total >= max_added then break end
    if rp and rp.valid then
      local bot_inv = rp.get_inventory(defines.inventory.roboport_robot)
      if bot_inv and bot_inv.valid and #bot_inv > 0 then
        local have = bot_inv.get_item_count("construction-robot")
        local need = math.min(target_per_port - have, max_added - added_total)
        if need > 0 then
          local inserted = bot_inv.insert({ name = "construction-robot", count = need })
          added_total = added_total + inserted
        end
      end
    end
  end

  return added_total
end

-- If the player opens fire on a peacefully packing Magnet island, escalate to full combat evacuation.
local function escalate_magnet_to_combat_evac(s, island, tick, attacker_pos)
  local evac = island and island.evac
  if not (evac and evac.active and evac.is_magnet) then return false end

  local now = tick or game.tick
  evac.is_magnet        = false
  evac.last_attack_tick = now
  evac.last_ramp_tick   = now
  evac.intensity        = math.max(evac.intensity or 0, 3)
  if attacker_pos then
    evac.last_attacker_pos = { x = attacker_pos.x, y = attacker_pos.y }
  end

  local surface  = C.resolve_surface(s.hub_surface)
  local ai_force = C.get_or_create_ai_force(s)
  if surface and surface.valid then
    dispatch_evac_combat_drones(surface, ai_force, island, now, evac.last_attacker_pos, s)
  end
  return true
end

-- Hard-Switch Trigger: locks island into Combat Evacuation (Phase 1) or Magnet Rapid Pack-Up (instant Phase 2).
function S2.begin_island_evacuation(s, island, tick, cause, opts)
  if not (s and island) then return false end
  island.evac = island.evac or C.create_evac_state()
  local evac = island.evac
  if evac.active then return false end

  local now = tick or game.tick
  local surface = C.resolve_surface(s.hub_surface)
  if not (surface and surface.valid) then return false end

  local is_magnet = (opts and opts.is_magnet == true) or false

  evac.active              = true
  evac.is_magnet           = is_magnet
  evac.phase               = is_magnet and 2 or 1
  evac.started_tick        = now
  evac.phase_tick          = now
  evac.last_attack_tick    = now
  evac.last_ramp_tick      = now
  evac.last_decay_tick     = now
  evac.next_drone_tick     = now
  evac.next_scout_tick     = now
  evac.scout_attempts      = 0
  evac.scout_origin        = nil
  evac.overrun             = false
  evac.manifest            = {}
  evac.manifest_total      = 0
  evac.decon_zones         = nil
  evac.decon_cursor        = 1
  evac.next_decon_tick     = 0
  evac.decon_pending_count = 0
  evac.ready_for_phase3    = false
  evac.rearguard_ordered   = false
  evac.rearguard_tick      = 0
  evac.relocated           = false
  evac.diaspora_triggered  = false
  island.alert_until_tick  = nil

  local attacker_pos = (cause and cause.valid) and { x = cause.position.x, y = cause.position.y }
    or (opts and opts.repel_pos and { x = opts.repel_pos.x, y = opts.repel_pos.y })
    or nil
  evac.last_attacker_pos = attacker_pos

  if not is_magnet then
    -- Correlate opening combat robotics scale to the player's attack intensity so far
    local initial = math.floor((island.attacked_count or 12) / 4) + math.floor((island.losses or 0) / 2)
    evac.intensity = math.max(2, math.min(6, initial))

    -- Break trust & cease-fire so Distractors and Destroyers engage immediately
    C.apply_trust_break(s)
    if s.stage2 and not s.stage2.fed_verdict then
      C.sever_player_siphon(s)
    end
  else
    evac.intensity = 0
  end

  local ai_force = C.get_or_create_ai_force(s)

  -- Hard-switch: wipe pending build ghosts & recall all logistics robots to roboports
  clear_island_pending_ghosts(surface, island)
  halt_island_logistics_and_production(surface, island)

  if is_magnet then
    -- Top up construction bots and launch the first outside-in pack-up wave immediately
    boost_magnet_construction_fleet(surface, island, s)
    local zones = build_evac_decon_zones(island)
    evac.decon_zones = zones
    local per_wave = C.MAGNET_DECON_ZONES_PER_WAVE or 8
    local end_idx  = math.min(#zones, per_wave)
    for idx = 1, end_idx do
      order_decon_for_zone(surface, ai_force, zones[idx])
    end
    evac.decon_cursor    = end_idx + 1
    evac.next_decon_tick = now + (C.MAGNET_DECON_WAVE_INTERVAL or (5 * 60))
  else
    -- Immediate Phase 1 opening combat drone screen around every shield generator
    dispatch_evac_combat_drones(surface, ai_force, island, now, attacker_pos, s)
  end

  -- Kick off distant relocation scouting right away
  local player_force = game.forces[C.PLAYER_FORCE]
  if player_force and player_force.valid then
    evac.scout_origin = scout_evac_destination(surface, player_force, s, island)
    if not evac.scout_origin then
      local scout_cd = is_magnet and (C.MAGNET_SCOUT_INTERVAL_TICKS or (5 * 60)) or C.EVAC_SCOUT_INTERVAL_TICKS
      evac.next_scout_tick = now + scout_cd
    end
  end

  return true
end

-- Runs every Stage-2 poll cycle for any evacuating or Magnet-packing island (Phases 1-4).
-- Returns true if the island lifted off and was removed from `s.stage2.islands`.
local function step_island_evacuation(s, island, island_idx, tick)
  local evac = island and island.evac
  if not (evac and evac.active) then return false end

  local surface = C.resolve_surface(s.hub_surface)
  local player_force = game.forces[C.PLAYER_FORCE]
  if not (surface and surface.valid) then return false end

  local ai_force  = C.get_or_create_ai_force(s)
  local is_magnet = (evac.is_magnet == true)

  -- 0. Overrun check (combat Phases 1-2 only): if all projectors AND non-relay roboports fall before Phase 3A, escalate
  if not is_magnet and not evac.overrun and (evac.phase or 0) < 3 then
    local anchors = collect_evac_defense_anchors(surface, island, s)
    if #anchors == 0 then
      evac.overrun = true
      evac.ready_for_phase3 = true
    end
  end

  -- 1. Decay intensity slowly if the player has backed off (combat evac only)
  if not is_magnet
     and (tick - (evac.last_attack_tick or 0)) >= C.EVAC_INTENSITY_DECAY_TICKS
     and (tick - (evac.last_decay_tick or 0)) >= C.EVAC_INTENSITY_DECAY_TICKS then
    evac.intensity = math.max(1, (evac.intensity or 1) - 1)
    evac.last_decay_tick = tick
  end

  -- 2. Maintain / escalate perimeter combat drone screen throughout combat Phases 1-3
  if not is_magnet and evac.phase < 4 and tick >= (evac.next_drone_tick or 0) then
    dispatch_evac_combat_drones(surface, ai_force, island, tick, evac.last_attacker_pos, s)
  end

  -- 3. Parallel deep scouting until a distant fallback island is locked in
  if not evac.scout_origin and player_force and player_force.valid and tick >= (evac.next_scout_tick or 0) then
    evac.scout_origin = scout_evac_destination(surface, player_force, s, island)
    if not evac.scout_origin then
      local scout_cd = is_magnet and (C.MAGNET_SCOUT_INTERVAL_TICKS or (5 * 60)) or C.EVAC_SCOUT_INTERVAL_TICKS
      evac.next_scout_tick = tick + scout_cd
    end
  end

  -- 4. Transition Phase 1 -> Phase 2 (or fast-track straight to Phase 3 if overrun)
  if evac.phase == 1 then
    if evac.overrun then
      evac.phase = 3
      evac.phase_tick = tick
      evac.ready_for_phase3 = true
    elseif tick >= ((evac.started_tick or 0) + C.EVAC_PHASE2_DELAY_TICKS) then
      evac.phase = 2
      evac.phase_tick = tick
      evac.decon_zones = build_evac_decon_zones(island)
      evac.decon_cursor = 1
      evac.next_decon_tick = tick
    end
  end

  -- 5. Phase 2: Outside-in deconstruction waves + priority cargo triage
  if evac.phase == 2 then
    local per_wave      = is_magnet and (C.MAGNET_DECON_ZONES_PER_WAVE or 8) or C.EVAC_DECON_ZONES_PER_WAVE
    local wave_interval = is_magnet and (C.MAGNET_DECON_WAVE_INTERVAL or (5 * 60)) or C.EVAC_DECON_WAVE_INTERVAL
    local phase2_window = is_magnet and (C.MAGNET_EVAC_WINDOW_TICKS or (90 * 60)) or C.EVAC_PHASE1_WINDOW_TICKS

    if not evac.ready_for_phase3 then
      if not evac.decon_zones then
        evac.decon_zones = build_evac_decon_zones(island)
        evac.decon_cursor = 1
      end

      local zones = evac.decon_zones
      if evac.decon_cursor <= #zones and tick >= (evac.next_decon_tick or 0) then
        local end_idx = math.min(#zones, evac.decon_cursor + per_wave - 1)
        for idx = evac.decon_cursor, end_idx do
          order_decon_for_zone(surface, ai_force, zones[idx])
        end
        evac.decon_cursor = end_idx + 1
        evac.next_decon_tick = tick + wave_interval
      end
    end

    -- Continuously bank priority salvage out of storage chests so bots never stall
    triage_island_cargo(island)

    if not evac.ready_for_phase3 then
      local zones = evac.decon_zones or {}
      local all_ordered = (evac.decon_cursor > #zones)
      if all_ordered then
        evac.decon_pending_count = count_island_pending_decon(surface, island, s)
      end

      local window_expired = tick >= ((evac.started_tick or 0) + phase2_window)
      if evac.overrun or window_expired or (all_ordered and (evac.decon_pending_count or 0) <= 5) then
        evac.ready_for_phase3 = true
      end
    end

    if evac.ready_for_phase3 then
      evac.phase = 3
      evac.phase_tick = tick
      evac.rearguard_ordered = false
      evac.rearguard_tick = tick
    end
  end

  -- 6. Phase 3: Breakout (Orderly Retreat / Magnet Hop) vs. Overrun Panic Diaspora
  if evac.phase == 3 then
    if evac.overrun then
      -- Player crushed the base: fire panic diaspora and lift off immediately
      if not evac.relocated then
        trigger_overrun_diaspora(s, island, tick)
        evac.relocated = true
      end
      evac.phase = 4
      evac.phase_tick = tick
    else
      local rearguard_window = is_magnet and (C.MAGNET_REARGUARD_TICKS or (20 * 60)) or C.EVAC_PHASE3_REARGUARD_TICKS

      -- Orderly Retreat / Magnet Hop: strip rear-guard shields/turrets/outer roboports while keeping 1 core roboport alive
      if not evac.rearguard_ordered then
        order_rearguard_deconstruction(surface, ai_force, island, s)
        evac.rearguard_ordered = true
        evac.rearguard_tick = tick
      end

      -- Keep banking reclaimed projectors, turrets, and outer roboports into `evac.manifest`
      triage_island_cargo(island)

      local rearguard_left = count_remaining_rearguard(surface, island, s)
      local rearguard_done = (rearguard_left == 0)
                          or ((tick - (evac.rearguard_tick or tick)) >= rearguard_window)

      if rearguard_done and not evac.relocated then
        local grace_deadline = (evac.rearguard_tick or tick)
                             + rearguard_window
                             + C.EVAC_PHASE3_CHUNK_WAIT_TICKS

        -- Make sure we have a destination origin locked
        if not evac.scout_origin and player_force and player_force.valid then
          evac.scout_origin = scout_evac_destination(surface, player_force, s, island)
          if not evac.scout_origin and tick >= grace_deadline then
            evac.scout_origin = find_new_island_origin(surface, player_force, s)
          end
        end

        if evac.scout_origin then
          local cx = math.floor(evac.scout_origin.x / 32)
          local cy = math.floor(evac.scout_origin.y / 32)
          if not surface.is_chunk_generated({ x = cx, y = cy }) then
            surface.request_to_generate_chunks(evac.scout_origin, 4)
            if tick < grace_deadline then
              return false
            end
          end

          -- Final cargo triage; skip harvesting boosted Magnet robots so new wing fleets stay balanced
          triage_island_cargo(island)
          if not is_magnet then
            harvest_docked_robots_to_manifest(surface, island, s)
          end

          -- Deploy replacement island (allowed even if currently at max_islands, since Phase 4 removes this one)
          local spawned, new_island = S2.spawn_stage2_island(s, evac.scout_origin, true)
          if spawned and new_island then
            inject_manifest_into_island(new_island, evac.manifest)
          end

          evac.relocated = true
          evac.phase = 4
          evac.phase_tick = tick
        elseif tick >= grace_deadline then
          -- No valid fallback terrain found after grace window: lift off cleanly anyway
          evac.relocated = true
          evac.phase = 4
          evac.phase_tick = tick
        end
      end
    end
  end

  -- 7. Phase 4: Final Lift-Off & Lootable Ruins
  if evac.phase == 4 then
    return execute_phase4_liftoff(s, island, island_idx, tick)
  end

  return false
end

-- ===========================================================================
-- ARCHETYPE LOCKING, MAIN STAGE 2 STEP & MAP BOT DOTS
-- ===========================================================================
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

function S2.lock_stage2_archetype(forced_archetype)
  local s = C.ensure_storage()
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
    C.sever_player_siphon(s)
  end

  C.get_or_create_ai_force(s)
  s2.pending_island = true
  s2.retry_island_tick = game.tick
  if not S2.spawn_stage2_island(s) then
    s2.retry_island_tick = game.tick + 600
  end
end

function S2.get_active_expanding_island(s)
  local s2 = s.stage2
  if not (s2 and s2.islands) then return nil end
  for _, isl in ipairs(s2.islands) do
    if not isl.saturated and not (isl.evac and isl.evac.active) then
      return isl
    end
  end
  return nil
end

function S2.step_stage2(s, tick)
  local s2 = s.stage2
  if not s2 then return end

  if s.sub_beat == "2_eval" then
    local instant_lock = (s.player_signals.threat_score or 0) >= 10
      or (s.relocations or 0) > 0
      or (s.player_signals.local_support_score or 0) >= 3
    if instant_lock or tick >= (s2.eval_until_tick or 0) then
      S2.lock_stage2_archetype(nil)
    end
    return
  end

  local ai_force = C.get_or_create_ai_force(s)
  C.ensure_ai_active_research(ai_force)

  -- Process overrun panic-diaspora landings even if the player just wiped the last active island
  if s2.active then
    step_diaspora_queue(s, tick)
  end

  if s2.pending_island
     and #(s2.diaspora_queue or {}) == 0
     and not has_active_evacuation(s)
     and tick >= (s2.retry_island_tick or 0) then
    if not S2.spawn_stage2_island(s) then
      s2.retry_island_tick = tick + 600
    end
  end

  if not s2.active or #(s2.islands or {}) == 0 then return end

  local surface = C.resolve_surface(s.hub_surface)
  local alert_stood_down = false

  -- Iterate backward so Phase 4 lift-off removal never skips an island
  for i = #(s2.islands or {}), 1, -1 do
    local island = s2.islands[i]
    if island then
      if island.evac and island.evac.active then
        step_island_evacuation(s, island, i, tick)
      else
        if island.alert_until_tick and tick >= island.alert_until_tick then
          island.alert_until_tick = nil
          island.shield_pressure = 0
          island.shield_pressure_steps = 0
          alert_stood_down = true
        end
        reconcile_island_tiles(s, island, tick)
        flush_pending_manifest(island)
        slot_island_agent1(surface, island)
        step_island_mining(s, island)
        step_island_regolith_reclaim(s, island, tick)
      end
    end
  end

  if alert_stood_down then
    C.get_or_create_ai_force(s)
  end

  step_stage2_siphon_and_payback(s, tick)
  step_magnet_repulsion(s, tick)

  local max_islands = C.get_max_stage2_islands(s)
  local active_island = S2.get_active_expanding_island(s)
  if active_island then
    local busy = false
    for _, tile in ipairs(active_island.tiles or {}) do
      if not tile.completed then busy = true; break end
    end
    if not busy and tick >= (active_island.next_tile_tick or 0) then
      S2.advance_island_expansion(s, active_island, tick)
    end
  elseif #(s2.islands or {}) < max_islands
     and #(s2.diaspora_queue or {}) == 0
     and not has_active_evacuation(s)
     and not s2.pending_island then
    s2.pending_island = true
    s2.retry_island_tick = tick
  end
end

-- ===========================================================================
-- MAP VIEW AI BOT SWARM RENDERING (Gated to connected Terminus map viewers)
-- ===========================================================================
function S2.step_ai_bot_map_dots(s, tick)
  if tick < (s.next_bot_dot_tick or 0) then return end
  s.next_bot_dot_tick = tick + C.BOT_DOT_SCAN_INTERVAL

  local surface = C.resolve_surface(s.hub_surface)
  local player_force = game.forces[C.PLAYER_FORCE]
  if not (surface and surface.valid and player_force and player_force.valid) then return end

  -- Only run surface scans & draw chart dots while at least one player is viewing Terminus in map/chart mode
  local viewer_on_map = false
  for _, p in pairs(game.connected_players) do
    if p.valid and p.surface == surface and p.render_mode ~= defines.render_mode.game then
      viewer_on_map = true
      break
    end
  end

  if not viewer_on_map then
    if s.bot_map_dots and next(s.bot_map_dots) ~= nil then
      C.clear_ai_bot_map_dots(s)
    end
    return
  end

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

  if active_count >= C.MAX_AI_BOT_MAP_DOTS then return end

  local bots = surface.find_entities_filtered({
    force = C.FACTION_NAME,
    type  = { "logistic-robot", "construction-robot" }
  })
  local total = #bots
  if total == 0 then return end

  local stride = math.max(1, math.floor(total / C.MAX_AI_BOT_MAP_DOTS))
  for i = 1, total, stride do
    if active_count >= C.MAX_AI_BOT_MAP_DOTS then break end
    local bot = bots[i]
    if bot and bot.valid then
      local id = bot.unit_number
      if id and not dots[id] and is_pos_visible(bot.position) then
        local color = (bot.type == "logistic-robot") and C.AI_LOG_BOT_DOT_COLOR or C.AI_CON_BOT_DOT_COLOR
        local obj = rendering.draw_circle({
          render_mode = "chart",
          surface     = surface,
          target      = bot,
          radius      = C.AI_BOT_DOT_RADIUS,
          filled      = true,
          color       = color,
          forces      = { C.PLAYER_FORCE }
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
-- ATTACK TRACKING, SHIELD WARNING SORTIES, REACTIVE PROJECTORS & ESCALATION
-- ===========================================================================
local function direction_toward(from_pos, to_pos)
  local dx = to_pos.x - from_pos.x
  local dy = to_pos.y - from_pos.y
  if math.abs(dx) >= math.abs(dy) then
    return (dx >= 0) and defines.direction.east or defines.direction.west
  end
  return (dy >= 0) and defines.direction.south or defines.direction.north
end

local function find_island_for_entity(s, entity)
  local s2 = s and s.stage2
  if not (s2 and s2.islands and entity and entity.valid) then
    return nil, nil
  end
  if entity.surface.name ~= s.hub_surface then
    return nil, nil
  end
  local pos = entity.position
  local best_isl, best_idx, best_d2 = nil, nil, math.huge
  for i, island in ipairs(s2.islands) do
    if island.grid_origin then
      local d2 = C.dist_sq(pos, island.grid_origin)
      if d2 <= (140 * 140) and d2 < best_d2 then
        best_isl, best_idx, best_d2 = island, i, d2
      end
    end
    for _, ms in ipairs(island.mining_sites or {}) do
      if ms.center then
        local md2 = C.dist_sq(pos, ms.center)
        if md2 <= (24 * 24) and md2 < best_d2 then
          best_isl, best_idx, best_d2 = island, i, md2
        end
      end
    end
  end
  return best_isl, best_idx
end

local function record_island_attack(island, entity)
  island.attacked_units = island.attacked_units or {}
  island.attacked_count = island.attacked_count or 0
  local unit_id = entity.unit_number
  if unit_id then
    if island.attacked_units[unit_id] then
      return false
    end
    island.attacked_units[unit_id] = true
  end
  island.attacked_count = island.attacked_count + 1
  return true
end

local function ensure_island_item_stock(island, item_name, needed)
  if not (island and item_name and needed and needed > 0 and C.item_exists(item_name)) then
    return
  end
  local net = S2.get_island_logistic_network(island)
  local have = (net and net.valid) and (net.get_item_count({ name = item_name, quality = "normal" }) or 0) or 0
  if have < needed then
    insert_into_island_storage(island, item_name, needed - have)
  end
end

local function queue_reactive_projector(island, surface, force, hit_pos, cause, tick)
  if island.evac and island.evac.active then return false end

  island.last_projector_tick = island.last_projector_tick or 0
  if tick - island.last_projector_tick < REACTIVE_PROJECTOR_COOLDOWN then
    return false
  end

  island.reactive_projectors = island.reactive_projectors or 0
  if island.reactive_projectors >= MAX_ISLAND_PROJECTORS then
    return false
  end

  local attack_pos = (cause and cause.valid) and cause.position or hit_pos
  local origin = island.grid_origin or hit_pos
  local dir = direction_toward(origin, attack_pos)

  local ox = 0
  local oy = 0
  if dir == defines.direction.north then
    oy = -PROJECTOR_STANDOFF
  elseif dir == defines.direction.south then
    oy = PROJECTOR_STANDOFF
  elseif dir == defines.direction.east then
    ox = PROJECTOR_STANDOFF
  else
    ox = -PROJECTOR_STANDOFF
  end

  local desired = { x = hit_pos.x + ox, y = hit_pos.y + oy }
  local spot = surface.find_non_colliding_position("field-projector", desired, 12, 2)
  if not spot then
    return false
  end

  local ghost = surface.create_entity({
    name        = "entity-ghost",
    inner_name  = "field-projector",
    position    = spot,
    direction   = dir,
    force       = force,
    raise_built = true
  })
  if not (ghost and ghost.valid) then
    return false
  end

  island.last_projector_tick = tick
  island.reactive_projectors = island.reactive_projectors + 1
  island.reactive_ghosts = island.reactive_ghosts or {}
  table.insert(island.reactive_ghosts, { ghost = ghost, stamped_tick = tick })
  ensure_island_item_stock(island, "field-projector", 1)

  local power_entities = s2_bps.attach_power_buses(surface, force, spot, 1)
  local power_host = island.tiles and island.tiles[1]
  if power_host then
    power_host.power_entities = power_host.power_entities or {}
    for _, pe in ipairs(power_entities or {}) do
      table.insert(power_host.power_entities, pe)
    end
  end

  return true
end

-- Pre-evacuation shield warning sortie around a specific attacked `field-projector`.
local function dispatch_shield_warning_drones(surface, ai_force, island, projector, attacker_pos, tick, intensity)
  if not (surface and surface.valid and ai_force and ai_force.valid and projector and projector.valid) then
    return 0
  end

  local alive = surface.count_entities_filtered({
    force    = C.FACTION_NAME,
    type     = "combat-robot",
    position = projector.position,
    radius   = 80
  })
  local cap = math.min(C.EVAC_MAX_COMBAT_ROBOTS, 10 + intensity * 4)
  local headroom = cap - alive
  if headroom <= 0 then return 0 end

  local destroyer_name = C.entity_exists(C.EVAC_DESTROYER_NAME) and C.EVAC_DESTROYER_NAME or C.EVAC_DISTRACTOR_NAME
  local distractor_ok  = C.entity_exists(C.EVAC_DISTRACTOR_NAME)
  local budget = math.min(headroom, 4 + intensity * 2)
  local n_dist = distractor_ok and math.max(1, math.floor(budget * 0.35)) or 0
  local n_dest = math.max(1, budget - n_dist)

  local apos = projector.position
  local base_ang = attacker_pos
    and math.atan2(attacker_pos.y - apos.y, attacker_pos.x - apos.x)
    or  (math.random() * math.pi * 2)
  local spawned = 0

  for i = 1, n_dist do
    local ang = base_ang + ((i - (n_dist + 1) * 0.5) * 0.45) + (math.random() - 0.5) * 0.2
    local dist = 20 + math.random() * 6
    local bot = surface.create_entity({
      name     = C.EVAC_DISTRACTOR_NAME,
      position = { x = apos.x + math.cos(ang) * dist, y = apos.y + math.sin(ang) * dist },
      force    = ai_force
    })
    if bot and bot.valid then spawned = spawned + 1 end
  end

  for i = 1, n_dest do
    local ang = base_ang + ((i - (n_dest + 1) * 0.5) * 0.55) + (math.random() - 0.5) * 0.25
    local dist = 10 + math.random() * 6
    local bot = surface.create_entity({
      name     = destroyer_name,
      position = { x = apos.x + math.cos(ang) * dist, y = apos.y + math.sin(ang) * dist },
      force    = ai_force,
      target   = projector
    })
    if bot and bot.valid then spawned = spawned + 1 end
  end

  island.next_warning_drone_tick = tick + (8 * 60)
  return spawned
end

-- Tracks cumulative dome energy drain & shield collapses as an early-warning & escalation driver.
function S2.on_ai_shield_hit(s, projector, drained_j, buffer_j, attacker_pos, tick, collapsed)
  if not (s and not s.abandoning and projector and projector.valid) then
    return false
  end
  local island = find_island_for_entity(s, projector)
  if not island then
    return false
  end

  local now = tick or game.tick
  local drain_frac = (buffer_j and buffer_j > 0 and drained_j and drained_j > 0)
    and (drained_j / buffer_j) or 0
  local aim_pos = attacker_pos and { x = attacker_pos.x, y = attacker_pos.y } or nil

  -- Already evacuating: escalate peaceful Magnet pack-up to combat, or accelerate combat drone waves
  if island.evac and island.evac.active then
    if island.evac.is_magnet then
      escalate_magnet_to_combat_evac(s, island, now, aim_pos)
    end
    local evac = island.evac
    evac.last_attack_tick = now
    if aim_pos then
      evac.last_attacker_pos = aim_pos
    end

    local bump = (drain_frac * 5.0) + (collapsed and 3.0 or 0)
    if bump > 0 then
      evac.intensity = math.min(C.EVAC_INTENSITY_MAX, (evac.intensity or 1) + bump)
      evac.last_ramp_tick = now
    end

    -- A shield collapsing triggers an immediate surge instead of waiting out the wave timer
    if collapsed then
      evac.next_drone_tick = now
    end

    if now >= (evac.next_drone_tick or 0) then
      local ai_force = C.get_or_create_ai_force(s)
      dispatch_evac_combat_drones(projector.surface, ai_force, island, now, evac.last_attacker_pos, s)
    end
    return true
  end

  -- Pre-evacuation: accumulate shield stress so domes act as an early warning
  island.shield_pressure = (island.shield_pressure or 0) + drain_frac + (collapsed and 1.0 or 0)
  island.last_shield_hit_tick = now

  -- Convert every 25% of dome capacity drained into +1 island attack pressure (+4 on collapse)
  local prev_steps = island.shield_pressure_steps or 0
  local new_steps = math.floor(island.shield_pressure / 0.25)
  if new_steps > prev_steps then
    local delta = new_steps - prev_steps
    island.shield_pressure_steps = new_steps
    island.attacked_count = (island.attacked_count or 0) + delta
    if s.player_signals then
      s.player_signals.threat_score = (s.player_signals.threat_score or 0) + delta
    end
  end

  -- Escalate straight into full Evacuation Phase 1 if sustained shield fire crosses threshold
  if (island.attacked_count or 0) >= ISLAND_ATTACK_ABANDON_THRESHOLD then
    S2.begin_island_evacuation(s, island, now, nil)
    if aim_pos and island.evac then
      island.evac.last_attacker_pos = aim_pos
    end
    return true
  end

  -- Scramble a local deterrent sortie once the player drains >=18% of a dome (or drops it)
  if collapsed or island.shield_pressure >= 0.18 then
    island.alert_until_tick = now + (45 * 60)
    local ai_force = C.get_or_create_ai_force(s)
    if collapsed or now >= (island.next_warning_drone_tick or 0) then
      local warn_intensity = math.max(1, math.min(6, math.floor(island.shield_pressure * 3) + (collapsed and 2 or 0)))
      dispatch_shield_warning_drones(projector.surface, ai_force, island, projector, aim_pos, now, warn_intensity)
    end
  end

  if collapsed or drain_frac >= 0.15 then
    queue_reactive_projector(island, projector.surface, projector.force, projector.position, nil, now)
  end

  return true
end

function S2.on_ai_damaged(s, entity, cause, tick)
  if not (s and not s.abandoning and entity and entity.valid) then
    return false
  end
  local island = find_island_for_entity(s, entity)
  if not island then
    return false
  end

  local now = tick or game.tick

  -- Already evacuating: escalate peaceful Magnet pack-up or keep scaling combat drone pressure
  if island.evac and island.evac.active then
    if island.evac.is_magnet then
      local aim_pos = (cause and cause.valid) and { x = cause.position.x, y = cause.position.y } or nil
      escalate_magnet_to_combat_evac(s, island, now, aim_pos)
    end
    local evac = island.evac
    evac.last_attack_tick = now
    if cause and cause.valid then
      evac.last_attacker_pos = { x = cause.position.x, y = cause.position.y }
    end
    if (now - (evac.last_ramp_tick or 0)) >= C.EVAC_DAMAGE_RAMP_COOLDOWN then
      evac.intensity = math.min(C.EVAC_INTENSITY_MAX, (evac.intensity or 1) + 0.5)
      evac.last_ramp_tick = now
    end
    if now >= (evac.next_drone_tick or 0) then
      local ai_force = C.get_or_create_ai_force(s)
      dispatch_evac_combat_drones(entity.surface, ai_force, island, now, evac.last_attacker_pos, s)
    end
    return true
  end

  local is_new_target = record_island_attack(island, entity)
  if is_new_target and s.player_signals then
    s.player_signals.threat_score = (s.player_signals.threat_score or 0) + 1
    if s.stage2 and s.stage2.archetype == "peer" and s.player_signals.threat_score >= 20 then
      C.get_or_create_ai_force(s)
    end
  end

  if island.attacked_count >= ISLAND_ATTACK_ABANDON_THRESHOLD then
    S2.begin_island_evacuation(s, island, now, cause)
    return true
  end

  queue_reactive_projector(island, entity.surface, entity.force, entity.position, cause, now)
  return true
end

function S2.on_island_entity_lost(s, entity, tick)
  if not (s and not s.abandoning and entity and entity.valid) then
    return false
  end
  local island = find_island_for_entity(s, entity)
  if not island then
    return false
  end

  local now = tick or game.tick
  record_island_attack(island, entity)
  island.losses = (island.losses or 0) + 1

  -- Already evacuating: escalate peaceful Magnet pack-up or spike combat drone intensity aggressively
  if island.evac and island.evac.active then
    if island.evac.is_magnet then
      escalate_magnet_to_combat_evac(s, island, now, nil)
    end
    local evac = island.evac
    evac.last_attack_tick = now
    evac.intensity = math.min(C.EVAC_INTENSITY_MAX, (evac.intensity or 1) + 1.5)
    evac.last_ramp_tick = now
    if now >= (evac.next_drone_tick or 0) then
      local ai_force = C.get_or_create_ai_force(s)
      dispatch_evac_combat_drones(entity.surface, ai_force, island, now, evac.last_attacker_pos, s)
    end
    return true
  end

  if island.attacked_count >= ISLAND_ATTACK_ABANDON_THRESHOLD then
    S2.begin_island_evacuation(s, island, now, nil)
    return true
  end

  queue_reactive_projector(island, entity.surface, entity.force, entity.position, nil, now)
  return true
end

return S2