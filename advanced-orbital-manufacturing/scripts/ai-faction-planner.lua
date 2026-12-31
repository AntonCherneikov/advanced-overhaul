-- scripts/ai-faction-planner.lua
-- Stage 2 & 2.5 island tile planner, fluid-edge guards, slot pickers,
-- and unclaimed `terminus-ice` patch site finder for `aom_ai_faction`.

local s2_bps  = require("scripts.ai-faction-stage2-blueprints")
local s25_bps = require("scripts.ai-faction-stage2_5-blueprints")
local C       = require("scripts.ai-faction-core")

local P = {}

-- Expanding-ring radii for `find_unclaimed_ice_patch` (avoids synchronous r=420 spikes)
local ICE_SEARCH_RINGS = {
  { radius = 140, chunk_rad = 5  },
  { radius = 280, chunk_rad = 9  },
  { radius = 420, chunk_rad = 13 }
}
local ICE_MISS_COOLDOWN_BOOTSTRAP = 600  -- 10s retry while waiting on chunks for first mine
local ICE_MISS_COOLDOWN_ACTIVE    = 1800 -- 30s backoff when all rings are empty on a mined island

-- ===========================================================================
-- MINING PATCH & PAIRED DRONE-WING SITE FINDERS
-- ===========================================================================
-- Finds an open adjacent 16x16 cell next to `(mgx, mgy)` for a Mining Array's paired Drone Wing.
function P.find_adjacent_drone_cell(surface, s, island, mgx, mgy)
  local origin = island.grid_origin
  local best = nil
  local best_d2 = math.huge

  for _, list in ipairs({ C.CARDINAL_OFFSETS, C.DIAGONAL_OFFSETS }) do
    for _, off in ipairs(list) do
      local dgx, dgy = mgx + off.dx, mgy + off.dy
      if C.check_island_cell_status(surface, s, island, dgx, dgy, true) == "open" then
        local pos = C.cell_world_center(island, dgx, dgy)
        local d2 = C.dist_sq(pos, origin)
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
-- (outside the island's immediate 3x3 core and clear of all structures),
-- stepping one expanding ring per call (`140 -> 280 -> 420`) to avoid UPS spikes.
function P.find_unclaimed_ice_patch(surface, s, island)
  if not (surface and surface.valid and island and island.grid_origin) then return nil end

  local now = game.tick
  if island.next_ice_scan_tick and now < island.next_ice_scan_tick then
    return nil
  end

  local ring_idx = island.ice_search_ring or 1
  if ring_idx < 1 or ring_idx > #ICE_SEARCH_RINGS then
    ring_idx = 1
  end
  local ring = ICE_SEARCH_RINGS[ring_idx]

  local origin = island.grid_origin
  local tile_size = s2_bps.TILE_SIZE
  local half_tile = tile_size * 0.5

  local resources = surface.find_entities_filtered({
    name     = C.RESOURCE_NAME,
    type     = "resource",
    position = origin,
    radius   = ring.radius
  })

  local candidates = {}
  if #resources > 0 then
    local cells = {}
    for i = 1, #resources do
      local res = resources[i]
      if res.valid and res.amount > 0 then
        local gx = math.floor((res.position.x - origin.x + half_tile) / tile_size)
        local gy = math.floor((res.position.y - origin.y + half_tile) / tile_size)
        local key = C.grid_key(gx, gy)
        local cell = cells[key]
        if not cell then
          cell = { gx = gx, gy = gy, count = 0, amount = 0 }
          cells[key] = cell
        end
        cell.count  = cell.count + 1
        cell.amount = cell.amount + res.amount
      end
    end

    for _, cell in pairs(cells) do
      local outside_core = (math.abs(cell.gx) >= 2 or math.abs(cell.gy) >= 2)
      if cell.count >= 6 and outside_core then
        if C.check_island_cell_status(surface, s, island, cell.gx, cell.gy, true) == "open" then
          local pos = C.cell_world_center(island, cell.gx, cell.gy)
          if not (s.hub_origin and C.dist_sq(pos, s.hub_origin) < (24 * 24)) then
            local drone_cell = P.find_adjacent_drone_cell(surface, s, island, cell.gx, cell.gy)
            local dist_tiles = math.sqrt(C.dist_sq(pos, origin))
            local score = dist_tiles - (math.min(cell.count, 64) * 0.75) + (drone_cell and 0 or 80)
            candidates[#candidates + 1] = {
              gx         = cell.gx,
              gy         = cell.gy,
              pos        = pos,
              drone_cell = drone_cell,
              score      = score
            }
          end
        end
      end
    end
  end

  if #candidates > 0 then
    island.ice_search_ring = ring_idx
    island.next_ice_scan_tick = nil
    table.sort(candidates, function(a, b) return a.score < b.score end)
    return candidates[1]
  end

  -- Current ring empty: request chunks for this tier and step outward next poll
  surface.request_to_generate_chunks(origin, ring.chunk_rad)
  if ring_idx < #ICE_SEARCH_RINGS then
    island.ice_search_ring = ring_idx + 1
  else
    island.ice_search_ring = 1
    local cd = (#(island.mining_sites or {}) == 0)
      and ICE_MISS_COOLDOWN_BOOTSTRAP
      or  ICE_MISS_COOLDOWN_ACTIVE
    island.next_ice_scan_tick = now + cd
  end
  return nil
end

-- ===========================================================================
-- ISLAND EXPANSION PLANNER
-- ===========================================================================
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
function P.choose_next_island_step(surface, s, island)
  -- 1. Bootstrap a `terminus-ice` mine (+ paired Drone Wing) first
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
    clathrate_crushing          = 0,
    smelting_array              = 0,
    foundry_regolith_separation = 0,
    silicon_carbide_casting     = 0,
    silicon_casting             = 0,
    volatile_fractionation      = 0,
    methane_to_plastic          = 0,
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
          local existing = island.tile_map[C.grid_key(ps.gx, ps.gy)]
          if not existing and C.check_island_cell_status(surface, s, island, ps.gx, ps.gy, false, 7.2) == "open" then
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

-- 1C. Always finish any in-progress Stage 2.5 SiC Refinery Cluster
  local ai_force = game.forces[C.FACTION_NAME]
  local can_build_plastic = C.is_ai_tech_researched(ai_force, "aom-ai-tech-sic-polymerization")

  for _, t in ipairs(island.tiles or {}) do
    if t.module == "foundry_regolith_separation" then
      for _, step in ipairs(s25_bps.get_sic_cluster_plan(t.gx, t.gy)) do
        if step.module ~= "methane_to_plastic" or can_build_plastic then
          local k = grid_key(step.gx, step.gy)
          if not island.tile_map[k] then
            if check_island_cell_status(surface, s, island, step.gx, step.gy, false) == "open" then
              return {
                kind   = "tile",
                module = step.module,
                gx     = step.gx,
                gy     = step.gy,
                dir    = step.dir or defines.direction.north
              }
            end
          end
        end
      end
    end
  end

  local function is_methane_or_steam_tile(mod_name)
    if not mod_name then return false end
    return (s25_bps.METHANE_TILE_KEYS and s25_bps.METHANE_TILE_KEYS[mod_name])
        or (s25_bps.METHANOL_TILE_KEYS and s25_bps.METHANOL_TILE_KEYS[mod_name])
        or (s25_bps.STEAM_TILE_KEYS and s25_bps.STEAM_TILE_KEYS[mod_name])
        or mod_name == "volatile_fractionation"
        or mod_name == "methane_to_plastic"
  end

  local function is_spire_cell_clear(gx, gy, half_size)
    if C.check_island_cell_status(surface, s, island, gx, gy, false, half_size) ~= "open" then
      return false
    end
    for _, off in ipairs(C.CARDINAL_OFFSETS) do
      local nb = island.tile_map[C.grid_key(gx + off.dx, gy + off.dy)]
      if nb and (s25_bps.PLASMA_TILE_KEYS[nb.module]
                 or s25_bps.MOLTEN_REGOLITH_TILE_KEYS[nb.module]
                 or is_methane_or_steam_tile(nb.module)) then
        return false
      end
    end
    return true
  end

  -- 1D. Always finish any in-progress Ion-Beam spire (max 2 tiles past its base, in its stamped direction)
  for _, t in ipairs(island.tiles or {}) do
    if t.module == "ion_beam_gen" then
      local dx, dy = C.spire_step_vector(t.dir)
      local role = t.role or "em"

      if role == "em" then
        local x1, y1 = t.gx + dx, t.gy + dy
        local n1 = island.tile_map[C.grid_key(x1, y1)]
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
          local n2 = island.tile_map[C.grid_key(x2, y2)]
          if not n2 and is_spire_cell_clear(x2, y2, 7.2) then
            return {
              kind           = "tile",
              module         = "hallucination_scrubbing",
              role           = "reformat",
              retarget_cfg   = C.EM_REFORMAT_CONFIG,
              gx             = x2,
              gy             = y2,
              dir            = t.dir,
              free_half_size = 7.2
            }
          end
        end
      elseif role == "chips" then
        for step = 1, C.ION_CHIPS_SPIRE_LENGTH do
          local cx, cy = t.gx + dx * step, t.gy + dy * step
          local existing = island.tile_map[C.grid_key(cx, cy)]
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

  if frontier_tiles >= C.MAX_TILES_PER_ISLAND then
    return nil
  end

  local frontier = {}
  local seen = {}
  local waiting_chunks = false

  for _, t in ipairs(island.tiles or {}) do
    if t.is_frontier_seed ~= false then
      for _, off in ipairs(C.CARDINAL_OFFSETS) do
        local gx, gy = t.gx + off.dx, t.gy + off.dy
        local key = C.grid_key(gx, gy)
        if not seen[key] then
          seen[key] = true
          local st = C.check_island_cell_status(surface, s, island, gx, gy, false)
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
    for _, off in ipairs(C.CARDINAL_OFFSETS) do
      if C.check_island_cell_status(surface, s, island, gx + off.dx, gy + off.dy, false) == "open" then
        n = n + 1
      end
    end
    return n
  end

  local function has_neighbor_module(gx, gy, mod_name, include_diagonals)
    for _, off in ipairs(C.CARDINAL_OFFSETS) do
      local nb = island.tile_map[C.grid_key(gx + off.dx, gy + off.dy)]
      if nb and nb.module == mod_name then return true end
    end
    if include_diagonals then
      for _, off in ipairs(C.DIAGONAL_OFFSETS) do
        local nb = island.tile_map[C.grid_key(gx + off.dx, gy + off.dy)]
        if nb and nb.module == mod_name then return true end
      end
    end
    return false
  end

  -- Bidirectional fluid-edge guards (plasma, molten regolith, methane/steam, and ion-beam isolation)
  local function touches_plasma_ns(gx, gy)
    for _, dy in ipairs({ -1, 1 }) do
      local nb = island.tile_map[C.grid_key(gx, gy + dy)]
      if nb and s25_bps.PLASMA_TILE_KEYS[nb.module] then return true end
    end
    return false
  end

  local function touches_molten_tile(gx, gy)
    for _, off in ipairs(C.CARDINAL_OFFSETS) do
      local nb = island.tile_map[C.grid_key(gx + off.dx, gy + off.dy)]
      if nb and s25_bps.MOLTEN_REGOLITH_TILE_KEYS[nb.module] then return true end
    end
    return false
  end

  local function touches_molten_ns(gx, gy)
    for _, dy in ipairs({ -1, 1 }) do
      local nb = island.tile_map[C.grid_key(gx, gy + dy)]
      if nb and s25_bps.MOLTEN_REGOLITH_TILE_KEYS[nb.module] then return true end
    end
    return false
  end

  local function touches_methane_or_steam_tile(gx, gy)
    for _, off in ipairs(C.CARDINAL_OFFSETS) do
      local nb = island.tile_map[C.grid_key(gx + off.dx, gy + off.dy)]
      if nb and is_methane_or_steam_tile(nb.module) then return true end
    end
    return false
  end

  local function touches_methane_or_steam_ns(gx, gy)
    for _, dy in ipairs({ -1, 1 }) do
      local nb = island.tile_map[C.grid_key(gx, gy + dy)]
      if nb and is_methane_or_steam_tile(nb.module) then return true end
    end
    return false
  end

  local function has_forbidden_axis_neighbor(gx, gy, is_ew)
    local offsets = is_ew and { { -1, 0 }, { 1, 0 } } or { { 0, -1 }, { 0, 1 } }
    for _, off in ipairs(offsets) do
      local nb = island.tile_map[C.grid_key(gx + off[1], gy + off[2])]
      if nb then
        if s25_bps.MOLTEN_REGOLITH_TILE_KEYS[nb.module]
           or s25_bps.PLASMA_TILE_KEYS[nb.module]
           or s25_bps.ION_BEAM_TILE_KEYS[nb.module]
           or is_methane_or_steam_tile(nb.module) then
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
      local nb = island.tile_map[C.grid_key(t.gx + off[1], t.gy + off[2])]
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
      if not touches_plasma_ns(f.gx, f.gy)
         and not touches_molten_ns(f.gx, f.gy)
         and not touches_methane_or_steam_ns(f.gx, f.gy) then
        local has_water_slot =
          (C.check_island_cell_status(surface, s, island, f.gx, f.gy - 1, false) == "open"
            and not touches_plasma_ns(f.gx, f.gy - 1)
            and not touches_molten_tile(f.gx, f.gy - 1)
            and not touches_methane_or_steam_tile(f.gx, f.gy - 1))
          or (C.check_island_cell_status(surface, s, island, f.gx, f.gy + 1, false) == "open"
            and not touches_plasma_ns(f.gx, f.gy + 1)
            and not touches_molten_tile(f.gx, f.gy + 1)
            and not touches_methane_or_steam_tile(f.gx, f.gy + 1))
        if has_water_slot then
          local has_rad_slot =
            has_neighbor_module(f.gx, f.gy, "radiator_manifold", false)
            or (C.check_island_cell_status(surface, s, island, f.gx - 1, f.gy, false) == "open")
            or (C.check_island_cell_status(surface, s, island, f.gx + 1, f.gy, false) == "open")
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
      local nb_w = island.tile_map[C.grid_key(f.gx - 1, f.gy)]
      local nb_e = island.tile_map[C.grid_key(f.gx + 1, f.gy)]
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
      local nb_n = island.tile_map[C.grid_key(f.gx, f.gy - 1)]
      local nb_s = island.tile_map[C.grid_key(f.gx, f.gy + 1)]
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
          (C.check_island_cell_status(surface, s, island, f.gx, f.gy - 1, false) == "open"
            and not touches_plasma_ns(f.gx, f.gy - 1)
            and not touches_molten_tile(f.gx, f.gy - 1)
            and not touches_methane_or_steam_tile(f.gx, f.gy - 1))
          or (C.check_island_cell_status(surface, s, island, f.gx, f.gy + 1, false) == "open"
            and not touches_plasma_ns(f.gx, f.gy + 1)
            and not touches_molten_tile(f.gx, f.gy + 1)
            and not touches_methane_or_steam_tile(f.gx, f.gy + 1))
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

  -- Helper: picks a perimeter/corner pocket for pipe-free wildcard tiles (`cybernetics_array`, `accumulator_array`, `clathrate_crushing`)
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
    local dirs = C.ALLOW_ION_SPIRE_ROTATION and C.SPIRE_DIRECTIONS or { C.SPIRE_DIRECTIONS[1] }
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
          local tip_nb = island.tile_map[C.grid_key(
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
        local nb = island.tile_map[C.grid_key(t.gx, t.gy + dy)]
        if nb and nb.module == "water_extractor" and not nb.paired_compute_key then
          t.water_tile_key = C.grid_key(nb.gx, nb.gy)
          nb.paired_compute_key = C.grid_key(t.gx, t.gy)
          break
        end
      end
      if not t.water_tile_key then
        for _, dy in ipairs({ -1, 1 }) do
          if C.check_island_cell_status(surface, s, island, t.gx, t.gy + dy, false) == "open"
             and not touches_plasma_ns(t.gx, t.gy + dy)
             and not touches_molten_tile(t.gx, t.gy + dy)
             and not touches_methane_or_steam_tile(t.gx, t.gy + dy) then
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
        if C.check_island_cell_status(surface, s, island, wx, wy, false) == "open"
           and not touches_plasma_ns(wx, wy)
           and not touches_molten_tile(wx, wy)
           and not touches_methane_or_steam_tile(wx, wy) then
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
        if C.check_island_cell_status(surface, s, island, rx, ry, false) == "open" then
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

  -- 6. Pair `clathrate_crushing` 1:1 with `crushing_array` (and bootstrap 1 immediately after `robotics_array`)
  local target_clathrate = math.max(1, counts.crushing_array)
  if counts.clathrate_crushing < target_clathrate then
    local slot = pick_pocket_slot()
    if slot then
      return {
        kind   = "tile",
        module = "clathrate_crushing",
        gx     = slot.gx,
        gy     = slot.gy,
        dir    = defines.direction.north
      }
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
      local cfg = C.DATASET_TIER_CONFIGS.curated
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

  if ion_roles.em == 0 and (frontier_tiles + 3) <= C.MAX_TILES_PER_ISLAND then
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
      local cfg = C.DATASET_TIER_CONFIGS.inference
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
      local cfg = C.DATASET_TIER_CONFIGS.synthetic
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

  -- 9A. Proactively scale mining outposts as the island & fusion crosses grow
  local target_mines = math.min(
    C.MAX_MINING_SITES_PER_ISLAND,
    1 + math.floor(frontier_tiles / 8) + counts.fusion_reactor_core
  )
  if #(island.mining_sites or {}) < target_mines then
    local ice_patch = P.find_unclaimed_ice_patch(surface, s, island)
    if ice_patch ~= nil then
      return { kind = "mining", patch = ice_patch }
    end
  end

  -- 9B. Stage 2.5 Silicon Carbide Refinery Cluster (1 per island: foundry + smelting + casting + crushing + methane/plastics + chip mfg)
  local sic_cluster_size = #s25_bps.get_sic_cluster_plan(0, 0)
  if counts.foundry_regolith_separation == 0 and (frontier_tiles + sic_cluster_size) <= C.MAX_TILES_PER_ISLAND then
    local occupied_map = {}
    for k, tile in pairs(island.tile_map or {}) do
      occupied_map[k] = tile.module
    end

    local max_r = math.max(2, C.MAX_ISLAND_HALF_SPAN - 1)
    local sx, sy = s25_bps.find_sic_cluster_center(occupied_map, nil, function(gx, gy)
      return C.check_island_cell_status(surface, s, island, gx, gy, false) == "open"
         and not touches_plasma_ns(gx, gy)
         and min_drone_wing_cheb(gx, gy) <= 3
    end, max_r)

    if not (sx and sy) then
      sx, sy = s25_bps.find_sic_cluster_center(occupied_map, nil, function(gx, gy)
        return C.check_island_cell_status(surface, s, island, gx, gy, false) == "open"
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
     and (frontier_tiles + 1 + C.ION_CHIPS_SPIRE_LENGTH) <= C.MAX_TILES_PER_ISLAND then
    local best_ib, best_dir = pick_ion_spire_slot(C.ION_CHIPS_SPIRE_LENGTH)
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
  local can_build_fusion = C.is_ai_tech_researched(game.forces[C.FACTION_NAME], "aom-ai-tech-fusion")
  local target_crosses = s25_bps.get_target_cross_count(island.tiles, #(island.mining_sites or {}))
  if can_build_fusion and counts.fusion_reactor_core < target_crosses and (frontier_tiles + 5) <= MAX_TILES_PER_ISLAND then
    local occupied_map = {}
    for k, tile in pairs(island.tile_map or {}) do occupied_map[k] = tile.module end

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

return P