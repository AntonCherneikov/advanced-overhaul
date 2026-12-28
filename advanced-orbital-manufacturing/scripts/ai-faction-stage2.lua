-- scripts/ai-faction-stage2.lua
-- Stage 2 & 2.5 runtime controller: multi-island colonization, instant Drone Wings,
-- mining deployment & throttling, tile reconciliation, Agent-1 slotting,
-- Fed siphon/payback/Trojan Silicon, Magnet repulsion, and gated map bot dots.

local s2_bps  = require("scripts.ai-faction-stage2-blueprints")
local s25_bps = require("scripts.ai-faction-stage2_5-blueprints")
local C       = require("scripts.ai-faction-core")
local P       = require("scripts.ai-faction-planner")

local S2 = {}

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
  return best_isl or (s2 and s2.islands and s2.islands[1]), (best_count < math.huge and best_count or 0)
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

  local function is_valid_island_site(origin, require_hidden)
    if C.is_near_avoid_site(origin, s.avoid_sites) then return false end

    local chunk_pos = { x = math.floor(origin.x / 32), y = math.floor(origin.y / 32) }
    if not surface.is_chunk_generated(chunk_pos) then
      surface.request_to_generate_chunks(origin, 3)
      return false
    end

    if require_hidden and player_force.is_chunk_visible(surface, chunk_pos) then
      return false
    end

    if not C.is_solid_buildable_area(surface, origin, 24, 24) then return false end
    if s.hub_origin and C.dist_sq(origin, s.hub_origin) < (38 * 38) then return false end

    for _, isl in ipairs(s2.islands or {}) do
      if isl.grid_origin and C.dist_sq(origin, isl.grid_origin) < (112 * 112) then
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

function S2.spawn_stage2_island(s)
  local s2 = s.stage2
  if not s2 or #(s2.islands or {}) >= C.MAX_STAGE2_ISLANDS then return false end

  local surface = C.resolve_surface(s.hub_surface)
  local player_force = game.forces[C.PLAYER_FORCE]
  if not (surface and surface.valid and player_force and player_force.valid) then return false end

  local origin = find_new_island_origin(surface, player_force, s)
  if not origin then return false end

  -- Pre-generate chunks around the new island so frontier expansion never stalls on ungenerated edges
  surface.request_to_generate_chunks(origin, 6)

  local ai_force = C.get_or_create_ai_force(s)
  C.ensure_ai_active_research(ai_force)

  local island_id = s2.next_island_id or (#s2.islands + 1)
  s2.next_island_id = island_id + 1

  local island = C.create_island_record(island_id, origin)
  build_instant_drone_wing(surface, s, island, 0, 0, true)

  island.next_tile_tick = game.tick + (10 * 60)
  table.insert(s2.islands, island)

  s2.active         = true
  s2.pending_island = false
  s.sub_beat        = "2_active"
  return true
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

  local step = P.choose_next_island_step(surface, s, island)
  if step == "generating" then
    island.next_tile_tick = (tick or game.tick) + 600
    return false, "generating"
  end

  if not step then
    island.saturated = true
    if #(s.stage2.islands or {}) < C.MAX_STAGE2_ISLANDS then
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

  if ok then
    island.next_tile_tick = (tick or game.tick) + C.STAGE2_TILE_INTERVAL_TICKS
    return true, step.module or "mining"
  end

  island.next_tile_tick = (tick or game.tick) + 600
  return false, (step.kind == "mining") and "no_ice_patch_yet" or "blocked"
end

-- ===========================================================================
-- RECONCILIATION, AGENT SLOTTING, MINING THROTTLE & ECONOMY LOOPS
-- ===========================================================================
-- Reconciles in-progress Stage-2 tiles on `island`: swaps orbital labs to `aom-ai-orbital-lab`,
-- seeds bot-built Drone Wings / Robotics Arrays, retargets finished tiles, collects mining drills,
-- and auto-revives any straggler ghosts after 2 minutes.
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

  -- 1. Transfer any arrived off-world hardware / bulk carbon into whichever island needs it most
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
        local _, lowest_have = pick_island_for_import(s2, hw.item)
        local deficit = hw.target - lowest_have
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

  -- 4. Trojan Silicon Overflow: freely gift surplus AI wafers into the Offering Chest (no credit cost)
  for _, offer in ipairs(C.TROJAN_SILICON_OFFERINGS) do
    if C.item_exists(offer.item) then
      local in_chest = off_inv.get_item_count(offer.item)
      local room = offer.cap - in_chest
      if room > 0 then
        for _, isl in ipairs(s2.islands or {}) do
          if room <= 0 then break end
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

-- Same-Pole Magnet silently packs up any island the player approaches or charts.
local function step_magnet_repulsion(s, tick)
  local s2 = s.stage2
  if not (s2 and s2.active and s2.archetype == "magnet") then return end
  local surface = C.resolve_surface(s.hub_surface)
  local player_force = game.forces[C.PLAYER_FORCE]
  if not (surface and surface.valid and player_force and player_force.valid) then return end

  for i = #(s2.islands or {}), 1, -1 do
    local isl = s2.islands[i]
    if isl.grid_origin then
      local chunk_pos = { x = math.floor(isl.grid_origin.x / 32), y = math.floor(isl.grid_origin.y / 32) }
      if player_force.is_chunk_visible(surface, chunk_pos) then
        C.abandon_island(s, i, tick, true)
      else
        for _, player in pairs(game.connected_players) do
          if player.valid and player.character and player.surface.name == s.hub_surface then
            if C.dist_sq(player.position, isl.grid_origin) <= (C.MAGNET_REPEL_RADIUS * C.MAGNET_REPEL_RADIUS) then
              C.abandon_island(s, i, tick, true)
              break
            end
          end
        end
      end
    end
  end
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
    if not isl.saturated then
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

  if s2.pending_island and tick >= (s2.retry_island_tick or 0) then
    if not S2.spawn_stage2_island(s) then
      s2.retry_island_tick = tick + 600
    end
  end

  if not s2.active or #(s2.islands or {}) == 0 then return end

  local surface = C.resolve_surface(s.hub_surface)
  for _, island in ipairs(s2.islands) do
    reconcile_island_tiles(s, island, tick)
    slot_island_agent1(surface, island)
    step_island_mining(s, island)
    step_island_regolith_reclaim(s, island, tick)
  end

  step_stage2_siphon_and_payback(s, tick)
  step_magnet_repulsion(s, tick)

  local active_island = S2.get_active_expanding_island(s)
  if active_island then
    local busy = false
    for _, tile in ipairs(active_island.tiles or {}) do
      if not tile.completed then busy = true; break end
    end
    if not busy and tick >= (active_island.next_tile_tick or 0) then
      S2.advance_island_expansion(s, active_island, tick)
    end
  elseif #(s2.islands or {}) < C.MAX_STAGE2_ISLANDS and not s2.pending_island then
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

return S2