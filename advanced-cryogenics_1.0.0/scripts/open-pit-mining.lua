-- =============================================================================
-- OPEN-PIT STRIP MINING (On-Ore Alternating Charges + Rolling N->S Cliff Wave)
-- =============================================================================
local M = {}

local CONFIG = {
  CHARGE_NAME            = "strip-mining-charge",
  REMOTE_NAME            = "strip-mining-detonator",

  MIN_CHARGES            = 12,    -- Minimum charges required for a valid quarry blast
  ALLOW_DIAGONAL_CHARGES = true,  -- true = checkerboard allowed (blocks N/S/E/W); false = blocks diagonals too
  CHARGE_RADIUS          = 2.1,   -- Base organic radius per charge (fluctuates ~1.7-2.5)
  SKIRT_MIN_REACH        = 1.1,   -- Minimum outward organic expansion (tiles)
  SKIRT_MAX_REACH        = 4.0,   -- Maximum outward organic lobe expansion (tiles)
  BEDROCK_LIP_WIDTH      = 0.65,  -- Leaves a jagged bare-bedrock lip outside the ore fringe
  ROW_BAND_HEIGHT        = 2.0,   -- Vertical band (tiles) grouped into one simultaneous line

  ARMING_DELAY           = 24,    -- 0.4s beat after clicking remote before line 1 fires
  ROW_INTERVAL           = 12,    -- 0.2s (18 ticks) tempo between each North -> South line
  CLIFF_ROW_DELAY        = 2,     -- Ticks after each row's flash before its flanking cliffs erupt

  BLAST_DAMAGE_RADIUS    = 7.5,   -- Friendly-fire shockwave radius around each detonating line
  BLAST_DAMAGE_MAX       = 450,   -- Point-blank explosion damage (falls off linearly with distance)
  BLAST_DAMAGE_MIN       = 40,    -- Shrapnel/concussion damage at the outer edge of the radius
  
  CLIFF_RAMP_CELLS       = 1,     -- Southern entrance gap in 4-tile cliff cells (0 = fully enclosed)
  CLIFF_CLEARANCE        = 2.2,   -- Safety clearance around vehicles, buildings, and existing cliffs

  MAX_EXPLOSIONS_PER_ROW = 6,     -- Evenly spaced big-artillery-explosions across the line
  MAX_DEBRIS_PER_ROW     = 42,    -- Total flying rock/ore particles launched per line
  MAX_SMOKE_PER_ROW      = 18,    -- Total initial smoke puffs per line
  AFTER_SMOKE_PUFFS      = 2,     -- Billowing after-plume puffs per sampled blast point

  ORE_MULTIPLIER         = 1.2,   -- Richness multiplier for existing ore inside the pit
  NEW_ORE_RATIO          = 0.80,  -- Richness of filled interior gaps vs. boosted patch average
  SKIRT_MAX_RATIO        = 0.65,  -- Richness right next to original patch edge
  SKIRT_MIN_RATIO        = 0.12,  -- Feathered richness at outer geological fringe tips

  MAX_ALREADY_BLASTED_RATIO = 0.25, -- Prevents re-blasting an excavated quarry
  REJECT_FEEDBACK_COOLDOWN  = 20    -- Prevents flying text/sound spam when click-dragging
}

local particle_ok = {}
local smoke_ok = {}

local CLIFF_MARCHING_MAP = {
  [1]  = {from = "north", to = "west"},   
  [2]  = {from = "east",  to = "north"},  
  [3]  = {from = "east",  to = "west"},   
  [4]  = {from = "south", to = "east"},   
  [6]  = {from = "south", to = "north"}, 
  [7]  = {from = "south", to = "west"},   
  [8]  = {from = "west",  to = "south"},  
  [9]  = {from = "north", to = "south"},  
  [11] = {from = "east",  to = "south"},  
  [12] = {from = "west",  to = "east"},   
  [13] = {from = "north", to = "east"},   
  [14] = {from = "west",  to = "north"}   
}

local DIR_DELTA = {
  north = { 0, -1},
  east  = { 1,  0},
  south = { 0,  1},
  west  = {-1,  0}
}

local DIR_OPPOSITE = {
  north = "south",
  east  = "west",
  south = "north",
  west  = "east"
}

-- =============================================================================
-- STORAGE SETUP
-- =============================================================================
local function setup()
  storage.open_pit = storage.open_pit or {}
  local state = storage.open_pit
  state.active_blasts    = state.active_blasts or {}
  state.armed_charges    = state.armed_charges or {} 
  state.blasted_tiles    = state.blasted_tiles or {} 
  state.last_reject_tick = state.last_reject_tick or {} 
end

M.on_init = setup
M.on_configuration_changed = setup

-- =============================================================================
-- HELPERS & DETERMINISTIC ORGANIC NOISE
-- =============================================================================
local function tile_key(x, y)
  return x .. "," .. y
end

local function parse_tile_key(key)
  local sep = string.find(key, ",", 1, true)
  return tonumber(string.sub(key, 1, sep - 1)), tonumber(string.sub(key, sep + 1))
end

local function hash2d(ix, iy, seed)
  local h = bit32.bxor(
    bit32.band(ix * 374761, 0xFFFFFFFF),
    bit32.band(iy * 668265, 0xFFFFFFFF),
    bit32.band(seed * 214748, 0xFFFFFFFF)
  )
  h = bit32.bxor(h, bit32.rshift(h, 13))
  h = bit32.band(h * 1664525 + 1013904223, 0xFFFFFFFF)
  h = bit32.bxor(h, bit32.rshift(h, 16))
  return h / 4294967296
end

local function smooth_noise(x, y, scale, seed)
  local sx, sy = x / scale, y / scale
  local ix, iy = math.floor(sx), math.floor(sy)
  local fx, fy = sx - ix, sy - iy
  local ux = fx * fx * (3 - 2 * fx)
  local uy = fy * fy * (3 - 2 * fy)

  local a = hash2d(ix,     iy,     seed)
  local b = hash2d(ix + 1, iy,     seed)
  local c = hash2d(ix,     iy + 1, seed)
  local d = hash2d(ix + 1, iy + 1, seed)

  return (a * (1 - ux) + b * ux) * (1 - uy) + (c * (1 - ux) + d * ux) * uy
end

local function organic_noise(tx, ty, seed)
  local n1 = smooth_noise(tx, ty, 5.5, seed)
  local n2 = smooth_noise(tx, ty, 2.0, seed + 17)
  return (n1 * 0.68) + (n2 * 0.32)
end

local function get_bedrock_tile_name()
  if prototypes.tile["volcanic-cracked-dark"] then
    return "volcanic-cracked-dark"
  end
  return "nuclear-ground"
end

local function get_cliff_prototype_name(surface)
  local mgs = surface.map_gen_settings
  local cs = mgs and mgs.cliff_settings
  if cs and cs.name and cs.name ~= "" then
    local proto = prototypes.entity[cs.name]
    if proto and proto.type == "cliff" then
      return cs.name
    end
  end
  if prototypes.entity["cliff"] and prototypes.entity["cliff"].type == "cliff" then
    return "cliff"
  end
  return nil
end

local function is_solid_resource(entity)
  if not (entity and entity.valid and entity.type == "resource") then return false end
  local mineable = entity.prototype.mineable_properties
  if not (mineable and mineable.products and mineable.products[1]) then return false end
  return mineable.products[1].type == "item"
end

local function has_solid_ore_on_tile(surface, tx, ty)
  local resources = surface.find_entities_filtered{
    type = "resource",
    area = {{tx + 0.2, ty + 0.2}, {tx + 0.8, ty + 0.8}}
  }
  for _, res in ipairs(resources) do
    if is_solid_resource(res) then
      return true
    end
  end
  return false
end

local function has_adjacent_charge(surface, self_entity, tx, ty)
  local area = {{tx - 1, ty - 1}, {tx + 2, ty + 2}}

  local function conflicts(list)
    for _, ent in ipairs(list) do
      if ent.valid and ent ~= self_entity then
        local ex, ey = math.floor(ent.position.x), math.floor(ent.position.y)
        local dx = math.abs(ex - tx)
        local dy = math.abs(ey - ty)
        if CONFIG.ALLOW_DIAGONAL_CHARGES then
          if (dx + dy) == 1 then return true end
        else
          if dx <= 1 and dy <= 1 and (dx + dy) > 0 then return true end
        end
      end
    end
    return false
  end

  local placed = surface.find_entities_filtered{
    area = area,
    name = CONFIG.CHARGE_NAME
  }
  if conflicts(placed) then return true end

  local ghosts = surface.find_entities_filtered{
    area = area,
    type = "entity-ghost",
    ghost_name = CONFIG.CHARGE_NAME
  }
  return conflicts(ghosts)
end

local function notify_player(player, msg, pos, color)
  if not (player and player.valid) then return end
  player.create_local_flying_text{
    text = msg,
    position = pos,
    color = color or {r = 1, g = 0.4, b = 0.2}
  }
end

local function safe_create_particle(surface, name, params)
  if particle_ok[name] == false then return false end
  params.name = name
  if particle_ok[name] == true then
    surface.create_particle(params)
    return true
  end
  local ok = pcall(surface.create_particle, params)
  particle_ok[name] = ok
  return ok
end

local function safe_create_smoke(surface, name, pos)
  if smoke_ok[name] == false then return false end
  if smoke_ok[name] == true then
    surface.create_trivial_smoke{name = name, position = pos}
    return true
  end
  local ok = pcall(surface.create_trivial_smoke, {name = name, position = pos})
  smoke_ok[name] = ok
  return ok
end

local function find_nearest_row_idx(y, rows)
  local best_idx = 1
  local best_dy = math.huge
  for idx, row in ipairs(rows) do
    local dy = math.abs(y - row.avg_y)
    if dy < best_dy then
      best_dy = dy
      best_idx = idx
    end
  end
  return best_idx
end

local function sample_row_positions(charges, max_count)
  local n = #charges
  if n == 0 then return {} end
  if n <= max_count then
    local out = {}
    for i = 1, n do out[i] = charges[i].pos end
    return out
  end
  if max_count <= 1 then
    return {charges[math.ceil(n * 0.5)].pos}
  end

  local out = {}
  for k = 1, max_count do
    local idx = math.floor(1 + ((k - 1) * (n - 1) / (max_count - 1)) + 0.5)
    out[k] = charges[idx].pos
  end
  return out
end

local function spawn_anchor_fx(surface, pos, dominant_ore, debris_count, smoke_count)
  local particle_pool = {"stone-particle", "explosion-remnants-particle"}
  local ore_particle = dominant_ore and (dominant_ore .. "-particle")
  if ore_particle and ore_particle ~= "stone-particle" then
    particle_pool[#particle_pool + 1] = ore_particle
  end

  for _ = 1, debris_count do
    local angle = math.random() * math.pi * 2
    local speed = 0.06 + (math.random() * 0.14)
    local offset_r = math.random() * 1.2
    local chosen = particle_pool[math.random(#particle_pool)]

    local params = {
      position = {
        pos.x + math.cos(angle) * offset_r,
        pos.y + math.sin(angle) * offset_r
      },
      movement = {
        math.cos(angle) * speed,
        math.sin(angle) * speed
      },
      height = 0.3 + (math.random() * 0.6),
      vertical_speed = 0.18 + (math.random() * 0.22),
      frame_speed = 0.6 + (math.random() * 0.7)
    }

    if not safe_create_particle(surface, chosen, params) and chosen ~= "stone-particle" then
      safe_create_particle(surface, "stone-particle", params)
    end
  end

  local smoke_pool = {"artillery-smoke", "artillery-smoke", "smoke-fast"}
  for _ = 1, smoke_count do
    local angle = math.random() * math.pi * 2
    local dist = math.random() * 2.4
    local spos = {
      pos.x + math.cos(angle) * dist,
      pos.y + math.sin(angle) * dist
    }
    local sname = smoke_pool[math.random(#smoke_pool)]
    if not safe_create_smoke(surface, sname, spos) then
      safe_create_smoke(surface, "artillery-smoke", spos)
    end
  end

  if prototypes.entity["medium-scorchmark-tintable"] then
    surface.create_entity{
      name = "medium-scorchmark-tintable",
      position = pos
    }
  end
end

-- =============================================================================
-- STRICT ON-ORE & ALTERNATING PLACEMENT (Players, Blueprint Ghosts & Bots)
-- =============================================================================
function M.on_built_entity(event)
  local entity = event.entity or event.created_entity or event.destination
  if not (entity and entity.valid) then return false end

  local is_ghost = (entity.name == "entity-ghost" and entity.ghost_name == CONFIG.CHARGE_NAME)
  local is_charge = (entity.name == CONFIG.CHARGE_NAME)
  if not (is_ghost or is_charge) then return false end

  setup()
  local surface = entity.surface
  local pos = entity.position
  local tx, ty = math.floor(pos.x), math.floor(pos.y)
  local surface_blasted = storage.open_pit.blasted_tiles[surface.index]

  local reject_msg = nil
  if surface_blasted and surface_blasted[tile_key(tx, ty)] then
    reject_msg = "Bedrock already excavated here!"
  elseif not has_solid_ore_on_tile(surface, tx, ty) then
    reject_msg = "Charges must be placed directly on solid ore!"
  elseif has_adjacent_charge(surface, entity, tx, ty) then
    reject_msg = "Charges cannot be placed side-by-side!"
  end

  if not reject_msg then
    return false
  end

  entity.destroy()

  local consumed = event.consumed_items
  if is_charge and consumed and consumed.valid and not consumed.is_empty() then
    if event.player_index then
      local player = game.get_player(event.player_index)
      if player and player.valid and player.controller_type ~= defines.controllers.editor then
        local cursor = player.cursor_stack
        for i = 1, #consumed do
          local item = consumed[i]
          if item and item.valid_for_read then
            local item_qual = (item.quality and item.quality.name) or "normal"
            local stack = {name = item.name, count = item.count, quality = item_qual}

            if cursor and cursor.valid_for_read
               and cursor.name == item.name
               and ((cursor.quality and cursor.quality.name) or "normal") == item_qual
               and (cursor.count + item.count) <= cursor.prototype.stack_size then
              cursor.count = cursor.count + item.count
            else
              local inserted = player.insert(stack)
              if inserted < stack.count then
                stack.count = stack.count - inserted
                surface.spill_item_stack{position = pos, stack = stack, enable_looted = true}
              end
            end
          end
        end
        consumed.clear()
      end
    elseif event.robot and event.robot.valid then
      local inv = event.robot.get_inventory(defines.inventory.robot_cargo)
      for i = 1, #consumed do
        local item = consumed[i]
        if item and item.valid_for_read then
          local item_qual = (item.quality and item.quality.name) or "normal"
          local stack = {name = item.name, count = item.count, quality = item_qual}
          local inserted = inv and inv.insert(stack) or 0
          if inserted < stack.count then
            stack.count = stack.count - inserted
            surface.spill_item_stack{position = pos, stack = stack, enable_looted = true}
          end
        end
      end
      consumed.clear()
    end
  end

  if event.player_index then
    local player = game.get_player(event.player_index)
    if player and player.valid then
      local last = storage.open_pit.last_reject_tick[event.player_index] or 0
      if (event.tick - last) >= CONFIG.REJECT_FEEDBACK_COOLDOWN then
        storage.open_pit.last_reject_tick[event.player_index] = event.tick
        notify_player(player, reject_msg, pos, {r = 1, g = 0.35, b = 0.2})
        if is_charge then
          player.play_sound{path = "utility/cannot_build"}
        end
      end
    end
  end

  return true
end
-- =============================================================================
-- PATTERN VALIDATION & ROW SCHEDULING
-- =============================================================================
local function analyze_pattern(surface, charges)
  setup()
  local surface_blasted = storage.open_pit.blasted_tiles[surface.index] or {}

  local min_x, min_y = math.huge, math.huge
  local max_x, max_y = -math.huge, -math.huge
  local already_blasted_count = 0

  for _, charge in ipairs(charges) do
    local p = charge.position
    if p.x < min_x then min_x = p.x end
    if p.y < min_y then min_y = p.y end
    if p.x > max_x then max_x = p.x end
    if p.y > max_y then max_y = p.y end

    local tx, ty = math.floor(p.x), math.floor(p.y)
    if surface_blasted[tile_key(tx, ty)] then
      already_blasted_count = already_blasted_count + 1
    end
  end

  local center = {x = (min_x + max_x) * 0.5, y = (min_y + max_y) * 0.5}

  if #charges < CONFIG.MIN_CHARGES then
    return nil, "Need at least " .. CONFIG.MIN_CHARGES .. " charges (" .. #charges .. " selected)", center
  end

  if (already_blasted_count / #charges) > CONFIG.MAX_ALREADY_BLASTED_RATIO then
    return nil, "Bedrock already excavated here!", center
  end

  local pad = 1.5
  local resources = surface.find_entities_filtered{
    type = "resource",
    area = {{min_x - pad, min_y - pad}, {max_x + pad, max_y + pad}}
  }

  local ore_counts = {}
  local ore_totals = {}
  local solid_tiles = {}

  for _, res in ipairs(resources) do
    if is_solid_resource(res) then
      local name = res.name
      ore_counts[name] = (ore_counts[name] or 0) + 1
      ore_totals[name] = (ore_totals[name] or 0) + res.amount
      solid_tiles[tile_key(math.floor(res.position.x), math.floor(res.position.y))] = true
    end
  end

  local dominant_ore, dominant_count = nil, 0
  for name, count in pairs(ore_counts) do
    if count > dominant_count then
      dominant_ore = name
      dominant_count = count
    end
  end

  if not dominant_ore or dominant_count < 10 then
    return nil, "Charges must be placed over a solid ore patch!", center
  end

  local charges_on_ore = 0
  for _, charge in ipairs(charges) do
    local cx, cy = math.floor(charge.position.x), math.floor(charge.position.y)
    if solid_tiles[tile_key(cx, cy)] then
      charges_on_ore = charges_on_ore + 1
    end
  end

  if (charges_on_ore / #charges) < 0.75 then
    return nil, "Too many charges are no longer sitting on solid ore!", center
  end

  local avg_amount = math.max(500, math.floor(ore_totals[dominant_ore] / dominant_count))
  local seed = math.abs(math.floor(min_x * 31 + min_y * 17)) % 100000

  return {
    dominant_ore = dominant_ore,
    avg_amount   = avg_amount,
    center       = center,
    seed         = seed
  }, nil, center
end

local function build_detonation_schedule(charges, start_tick)
  local min_y = math.huge
  for _, charge in ipairs(charges) do
    if charge.position.y < min_y then min_y = charge.position.y end
  end

  local rows_map = {}
  local row_ids = {}
  for _, charge in ipairs(charges) do
    local rid = math.floor((charge.position.y - min_y) / CONFIG.ROW_BAND_HEIGHT)
    if not rows_map[rid] then
      rows_map[rid] = {}
      row_ids[#row_ids + 1] = rid
    end
    rows_map[rid][#rows_map[rid] + 1] = charge
  end
  table.sort(row_ids)

  local rows = {}
  local current_tick = start_tick + CONFIG.ARMING_DELAY

  for idx, rid in ipairs(row_ids) do
    local raw_row = rows_map[rid]
    table.sort(raw_row, function(a, b) return a.position.x < b.position.x end)

    local row_charges = {}
    local sum_y = 0
    for _, charge in ipairs(raw_row) do
      sum_y = sum_y + charge.position.y
      row_charges[#row_charges + 1] = {
        entity   = charge,
        unit_num = charge.unit_number,
        pos      = {x = charge.position.x, y = charge.position.y}
      }
    end
    rows[#rows + 1] = {
      row_idx       = idx,
      avg_y         = sum_y / #row_charges,
      detonate_tick = current_tick,
      charges       = row_charges,
      tiles         = {}
    }
    current_tick = current_tick + CONFIG.ROW_INTERVAL
  end

  return rows
end

-- =============================================================================
-- PRE-COMPUTE FULL ORGANIC FOOTPRINT + PROGRESSIVE N->S CLIFF SCHEDULE
-- =============================================================================
local function plan_quarry_cliffs(surface, planned_tiles, rows)
  local cliff_name = get_cliff_prototype_name(surface)
  if not cliff_name then return {}, nil end

  local low_verts = {}
  local min_gx, min_gy = math.huge, math.huge
  local max_gx, max_gy = -math.huge, -math.huge
  local sum_x, tile_count = 0, 0

  for key, _ in pairs(planned_tiles) do
    local tx, ty = parse_tile_key(key)
    sum_x = sum_x + tx
    tile_count = tile_count + 1

    local gx = math.floor((tx + 2.5) / 4)
    local gy = math.floor((ty + 1.5) / 4)

    low_verts[tile_key(gx,     gy    )] = true
    low_verts[tile_key(gx + 1, gy    )] = true
    low_verts[tile_key(gx,     gy + 1)] = true
    low_verts[tile_key(gx + 1, gy + 1)] = true

    if gx < min_gx then min_gx = gx end
    if gy < min_gy then min_gy = gy end
    if gx > max_gx then max_gx = gx end
    if gy > max_gy then max_gy = gy end
  end

  if tile_count == 0 then return {}, cliff_name end
  local pit_center_x = sum_x / tile_count

  local scan_min_x, scan_max_x = min_gx - 2, max_gx + 2
  local scan_min_y, scan_max_y = min_gy - 2, max_gy + 2

  for _ = 1, 2 do
    local to_fill = {}
    for vx = scan_min_x, scan_max_x + 1 do
      for vy = scan_min_y, scan_max_y + 1 do
        local vk = tile_key(vx, vy)
        if not low_verts[vk] then
          local n = (low_verts[tile_key(vx + 1, vy)] and 1 or 0)
                  + (low_verts[tile_key(vx - 1, vy)] and 1 or 0)
                  + (low_verts[tile_key(vx, vy + 1)] and 1 or 0)
                  + (low_verts[tile_key(vx, vy - 1)] and 1 or 0)
          if n >= 3 then
            to_fill[#to_fill + 1] = vk
          end
        end
      end
    end
    if #to_fill == 0 then break end
    for _, vk in ipairs(to_fill) do low_verts[vk] = true end
  end

  for _ = 1, 8 do
    local fixed_any = false
    for gx = scan_min_x, scan_max_x do
      for gy = scan_min_y, scan_max_y do
        local nw = low_verts[tile_key(gx,     gy    )]
        local ne = low_verts[tile_key(gx + 1, gy    )]
        local se = low_verts[tile_key(gx + 1, gy + 1)]
        local sw = low_verts[tile_key(gx,     gy + 1)]

        if (nw and se and not ne and not sw) then
          low_verts[tile_key(gx + 1, gy    )] = true
          low_verts[tile_key(gx,     gy + 1)] = true
          fixed_any = true
        elseif (ne and sw and not nw and not se) then
          low_verts[tile_key(gx,     gy    )] = true
          low_verts[tile_key(gx + 1, gy + 1)] = true
          fixed_any = true
        end
      end
    end
    if not fixed_any then break end
  end

  local cells = {}
  for gx = scan_min_x, scan_max_x do
    for gy = scan_min_y, scan_max_y do
      local mask = (low_verts[tile_key(gx,     gy    )] and 1 or 0)
                 + (low_verts[tile_key(gx + 1, gy    )] and 2 or 0)
                 + (low_verts[tile_key(gx + 1, gy + 1)] and 4 or 0)
                 + (low_verts[tile_key(gx,     gy + 1)] and 8 or 0)

      local entry = CLIFF_MARCHING_MAP[mask]
      if entry then
        cells[tile_key(gx, gy)] = {
          gx   = gx,
          gy   = gy,
          cx   = gx * 4,
          cy   = gy * 4 + 1,
          from = entry.from,
          to   = entry.to
        }
      end
    end
  end

  if not next(cells) then return {}, cliff_name end

  if CONFIG.CLIFF_RAMP_CELLS > 0 then
    local best_ramp = nil
    local best_gy = -math.huge
    local best_dx = math.huge

    for _, cell in pairs(cells) do
      if cell.from == "east" and cell.to == "west" then
        local dx = math.abs(cell.cx - pit_center_x)
        if cell.gy > best_gy or (cell.gy == best_gy and dx < best_dx) then
          best_gy = cell.gy
          best_dx = dx
          best_ramp = cell
        end
      end
    end

    if best_ramp then
      local removed = 0
      local half = math.floor(CONFIG.CLIFF_RAMP_CELLS / 2)
      for offset = -half, CONFIG.CLIFF_RAMP_CELLS - 1 - half do
        local rk = tile_key(best_ramp.gx + offset, best_ramp.gy)
        if cells[rk] and cells[rk].from == "east" and cells[rk].to == "west" then
          cells[rk] = nil
          removed = removed + 1
        end
      end
      if removed == 0 then
        cells[tile_key(best_ramp.gx, best_ramp.gy)] = nil
      end
    end
  end

  local world_box = {
    {scan_min_x * 4 - 4, scan_min_y * 4 - 3},
    {scan_max_x * 4 + 4, scan_max_y * 4 + 5}
  }

  local blockers = {}
  local raw_entities = surface.find_entities_filtered{area = world_box}
  for _, ent in ipairs(raw_entities) do
    if ent.valid then
      local etype = ent.type
      local is_our_charge = (ent.name == CONFIG.CHARGE_NAME)
                         or (etype == "entity-ghost" and ent.ghost_name == CONFIG.CHARGE_NAME)

      if not is_our_charge then
        if etype == "cliff"
           or etype == "car"
           or etype == "tank"
           or etype == "spider-vehicle"
           or etype == "locomotive"
           or etype == "cargo-wagon"
           or etype == "fluid-wagon"
           or etype == "artillery-wagon"
           or (ent.force and ent.force.name ~= "neutral" and ent.force.name ~= "enemy"
               and etype ~= "character"
               and etype ~= "logistic-robot"
               and etype ~= "construction-robot") then
          blockers[#blockers + 1] = ent.position
        end
      end
    end
  end

  local clear_r_sq = CONFIG.CLIFF_CLEARANCE ^ 2
  for k, cell in pairs(cells) do
    local cx, cy = cell.cx, cell.cy
    local blocked = false

	for dx = -2, 1 do
      for dy = -2, 1 do
        local t = surface.get_tile(cx + dx, cy + dy)
        if not (t and t.valid and t.collides_with("ground_tile")) then
          blocked = true
          break
        end
      end
      if blocked then break end
    end

    if not blocked then
      for _, bp in ipairs(blockers) do
        local dx, dy = bp.x - cx, bp.y - cy
        if (dx * dx + dy * dy) <= clear_r_sq then
          blocked = true
          break
        end
      end
    end

    if blocked then
      cells[k] = nil
    end
  end

  local function has_connection(cell, which_end)
    local dir = cell[which_end]
    local d = DIR_DELTA[dir]
    local neighbor = cells[tile_key(cell.gx + d[1], cell.gy + d[2])]
    if not neighbor then return false end
    local other_end = (which_end == "from") and "to" or "from"
    return neighbor[other_end] == DIR_OPPOSITE[dir]
  end

  while true do
    local pruned = false
    for k, cell in pairs(cells) do
      if not has_connection(cell, "from") and not has_connection(cell, "to") then
        cells[k] = nil
        pruned = true
      end
    end
    if not pruned then break end
  end

  local scheduled_cliffs = {}
  for _, cell in pairs(cells) do
    local f_ok = has_connection(cell, "from")
    local t_ok = has_connection(cell, "to")
    local orient = (f_ok and cell.from or "none") .. "-to-" .. (t_ok and cell.to or "none")

    local row_idx = find_nearest_row_idx(cell.cy, rows)
    local base_tick = rows[row_idx].detonate_tick + CONFIG.CLIFF_ROW_DELAY

    scheduled_cliffs[#scheduled_cliffs + 1] = {
      cx         = cell.cx,
      cy         = cell.cy,
      orient     = orient,
      spawn_tick = base_tick
    }
  end

  table.sort(scheduled_cliffs, function(a, b)
    if a.spawn_tick ~= b.spawn_tick then return a.spawn_tick < b.spawn_tick end
    if a.cy ~= b.cy then return a.cy < b.cy end
    return a.cx < b.cx
  end)

  return scheduled_cliffs, cliff_name
end

local function precompute_quarry_plan(surface, rows, seed)
  local surface_blasted = storage.open_pit.blasted_tiles[surface.index] or {}
  local planned_tiles = {}
  local max_r = CONFIG.CHARGE_RADIUS + 0.5
  local ir = math.ceil(max_r)

  for _, row in ipairs(rows) do
    local batch = row.tiles
    for _, item in ipairs(row.charges) do
      local cx, cy = math.floor(item.pos.x), math.floor(item.pos.y)
      for dx = -ir, ir do
        for dy = -ir, ir do
          local dist = math.sqrt(dx * dx + dy * dy)
          if dist <= max_r then
            local nx, ny = cx + dx, cy + dy
            local k = tile_key(nx, ny)
            if not planned_tiles[k] and not surface_blasted[k] then
              local local_r = (CONFIG.CHARGE_RADIUS - 0.4) + (organic_noise(nx, ny, seed) * 0.8)
              if dist <= local_r then
                local tile = surface.get_tile(nx, ny)
                if tile and tile.valid and tile.collides_with("ground_tile") then
                  planned_tiles[k] = true
                  batch[#batch + 1] = {
                    x         = nx,
                    y         = ny,
                    ore_ratio = CONFIG.NEW_ORE_RATIO
                  }
                end
              end
            end
          end
        end
      end
    end
  end

  local edge_tiles = {}
  for key, _ in pairs(planned_tiles) do
    local tx, ty = parse_tile_key(key)
    if not planned_tiles[tile_key(tx + 1, ty)]
    or not planned_tiles[tile_key(tx - 1, ty)]
    or not planned_tiles[tile_key(tx, ty + 1)]
    or not planned_tiles[tile_key(tx, ty - 1)] then
      edge_tiles[#edge_tiles + 1] = {x = tx, y = ty}
    end
  end

  local skirt_r = math.ceil(CONFIG.SKIRT_MAX_REACH)
  local skirt_r_sq = (CONFIG.SKIRT_MAX_REACH + 0.25) ^ 2
  local candidate_dist_sq = {}
  local candidate_coords = {}

  for _, edge in ipairs(edge_tiles) do
    for dx = -skirt_r, skirt_r do
      for dy = -skirt_r, skirt_r do
        local d_sq = dx * dx + dy * dy
        if d_sq <= skirt_r_sq then
          local nx, ny = edge.x + dx, edge.y + dy
          local k = tile_key(nx, ny)
          if not planned_tiles[k] and not surface_blasted[k] then
            local prev = candidate_dist_sq[k]
            if not prev then
              candidate_dist_sq[k] = d_sq
              candidate_coords[k] = {x = nx, y = ny}
            elseif d_sq < prev then
              candidate_dist_sq[k] = d_sq
            end
          end
        end
      end
    end
  end

  local reach_span = CONFIG.SKIRT_MAX_REACH - CONFIG.SKIRT_MIN_REACH
  local ratio_span = CONFIG.SKIRT_MAX_RATIO - CONFIG.SKIRT_MIN_RATIO

  for k, coord in pairs(candidate_coords) do
    local dist = math.sqrt(candidate_dist_sq[k])
    local n = organic_noise(coord.x, coord.y, seed)
    local local_bedrock_reach = CONFIG.SKIRT_MIN_REACH + (n * reach_span)

    if dist <= local_bedrock_reach then
      local tile = surface.get_tile(coord.x, coord.y)
      if tile and tile.valid and tile.collides_with("ground_tile") then
        planned_tiles[k] = true

        local local_ore_reach = local_bedrock_reach - CONFIG.BEDROCK_LIP_WIDTH
        local ore_ratio = 0
        if dist <= local_ore_reach and local_ore_reach > 0.25 then
          local t = 1.0 - (dist / local_ore_reach)
          ore_ratio = CONFIG.SKIRT_MIN_RATIO + (t * t) * ratio_span
        end

        local row_idx = find_nearest_row_idx(coord.y + 0.5, rows)
        local batch = rows[row_idx].tiles
        batch[#batch + 1] = {
          x         = coord.x,
          y         = coord.y,
          ore_ratio = ore_ratio
        }
      end
    end
  end

  return plan_quarry_cliffs(surface, planned_tiles, rows)
end

-- =============================================================================
-- BATCHED EXCAVATION & PROGRESSIVE CLIFF ERUPTION
-- =============================================================================
local function excavate_tile_list(surface, tile_coords, job)
  if #tile_coords == 0 then return end

  local surface_blasted = storage.open_pit.blasted_tiles[surface.index]
  if not surface_blasted then
    surface_blasted = {}
    storage.open_pit.blasted_tiles[surface.index] = surface_blasted
  end

  local bedrock = get_bedrock_tile_name()
  local accepted_coords = {}
  local target_set = {}
  local tiles_to_set = {}

  local min_tx, min_ty = math.huge, math.huge
  local max_tx, max_ty = -math.huge, -math.huge

  for _, coord in ipairs(tile_coords) do
    local tx, ty = coord.x, coord.y
    local key = tile_key(tx, ty)

    if not job.excavated_tiles[key] and not surface_blasted[key] then
      local current_tile = surface.get_tile(tx, ty)
      if current_tile and current_tile.valid and current_tile.collides_with("ground_tile") then
        job.excavated_tiles[key] = true
        surface_blasted[key] = true
        target_set[key] = true
        accepted_coords[#accepted_coords + 1] = coord
        tiles_to_set[#tiles_to_set + 1] = {name = bedrock, position = {tx, ty}}

        if tx < min_tx then min_tx = tx end
        if ty < min_ty then min_ty = ty end
        if tx > max_tx then max_tx = tx end
        if ty > max_ty then max_ty = ty end
      end
    end
  end

  if #accepted_coords == 0 then return end

  local box = {{min_tx, min_ty}, {max_tx + 1, max_ty + 1}}

  local obstacles = surface.find_entities_filtered{
    area = box,
    type = {"tree", "simple-entity"}
  }
  for _, obst in ipairs(obstacles) do
    if obst.valid then
      local op = obst.position
      if target_set[tile_key(math.floor(op.x), math.floor(op.y))] then
        if obst.type == "tree" or string.find(obst.name, "rock", 1, true) then
          obst.destroy()
        end
      end
    end
  end

  surface.set_tiles(tiles_to_set, true)

  local occupied_resource_tiles = {}
  local resources = surface.find_entities_filtered{
    area = box,
    type = "resource"
  }
  for _, res in ipairs(resources) do
    if res.valid then
      local rp = res.position
      local key = tile_key(math.floor(rp.x), math.floor(rp.y))
      if target_set[key] then
        occupied_resource_tiles[key] = true
        if is_solid_resource(res) then
          local boosted = math.floor(res.amount * CONFIG.ORE_MULTIPLIER)
          res.amount = math.min(4000000000, math.max(res.amount + 100, boosted))
        end
      end
    end
  end

  local base_boosted = job.avg_amount * CONFIG.ORE_MULTIPLIER
  local dominant_ore = job.dominant_ore

  for _, coord in ipairs(accepted_coords) do
    local ratio = coord.ore_ratio or 0
    if ratio > 0 then
      local key = tile_key(coord.x, coord.y)
      if not occupied_resource_tiles[key] then
        local jitter = 0.8 + (math.random() * 0.4)
        local new_amount = math.max(200, math.floor(base_boosted * ratio * jitter))
        surface.create_entity{
          name = dominant_ore,
          position = {coord.x + 0.5, coord.y + 0.5},
          amount = new_amount
        }
      end
    end
  end
end

local function apply_row_blast_damage(surface, row, job, min_x, min_y, max_x, max_y)
  local r = CONFIG.BLAST_DAMAGE_RADIUS
  if not r or r <= 0 then return end

  local r_sq = r * r
  local force = (job.force_name and game.forces[job.force_name]) or "neutral"
  local targets = surface.find_entities_filtered{
    area = {{min_x - r, min_y - r}, {max_x + r, max_y + r}}
  }

  for _, ent in ipairs(targets) do
    if ent.valid and ent.is_entity_with_health and ent.destructible and ent.name ~= CONFIG.CHARGE_NAME then
      local ep = ent.position
      local min_d_sq = math.huge

      for _, item in ipairs(row.charges) do
        local dx = ep.x - item.pos.x
        local dy = ep.y - item.pos.y
        local d_sq = dx * dx + dy * dy
        if d_sq < min_d_sq then
          min_d_sq = d_sq
        end
      end

      if min_d_sq <= r_sq then
        local falloff = 1.0 - (math.sqrt(min_d_sq) / r)
        local dmg = CONFIG.BLAST_DAMAGE_MIN + (falloff * (CONFIG.BLAST_DAMAGE_MAX - CONFIG.BLAST_DAMAGE_MIN))
        ent.damage(dmg, force, "explosion")
      end
    end
  end
end

local function detonate_row(surface, row, job, tick)
  local max_r = CONFIG.CHARGE_RADIUS + 1.0
  local min_x, min_y = math.huge, math.huge
  local max_x, max_y = -math.huge, -math.huge

  for _, item in ipairs(row.charges) do
    if item.unit_num then
      storage.open_pit.armed_charges[item.unit_num] = nil
    end
    if item.entity and item.entity.valid then
      item.entity.destroy()
    end

    local p = item.pos
    if p.x < min_x then min_x = p.x end
    if p.y < min_y then min_y = p.y end
    if p.x > max_x then max_x = p.x end
    if p.y > max_y then max_y = p.y end
  end

  if #row.charges == 0 then return end

  surface.destroy_decoratives{
    area = {{min_x - max_r, min_y - max_r}, {max_x + max_r, max_y + max_r}}
  }

  local fx_anchors = sample_row_positions(row.charges, CONFIG.MAX_EXPLOSIONS_PER_ROW)
  local anchor_count = math.max(1, #fx_anchors)
  local debris_per_anchor = math.max(3, math.floor(CONFIG.MAX_DEBRIS_PER_ROW / anchor_count))
  local smoke_per_anchor  = math.max(2, math.floor(CONFIG.MAX_SMOKE_PER_ROW / anchor_count))

  for _, pos in ipairs(fx_anchors) do
    surface.create_entity{
      name = "big-artillery-explosion",
      position = pos
    }
    spawn_anchor_fx(surface, pos, job.dominant_ore, debris_per_anchor, smoke_per_anchor)
  end
  apply_row_blast_damage(surface, row, job, min_x, min_y, max_x, max_y)
  excavate_tile_list(surface, row.tiles or {}, job)

  job.after_smoke[#job.after_smoke + 1] = {
    tick      = tick + 10,
    positions = fx_anchors,
    spread    = 3.0,
    puffs     = CONFIG.AFTER_SMOKE_PUFFS
  }
end

local function spawn_cliff_batch(surface, cliff_name, batch)
  if not (cliff_name and #batch > 0) then return end

  local min_x, min_y = math.huge, math.huge
  local max_x, max_y = -math.huge, -math.huge
  local tile_mask = {}

  for _, c in ipairs(batch) do
    if c.cx < min_x then min_x = c.cx end
    if c.cy < min_y then min_y = c.cy end
    if c.cx > max_x then max_x = c.cx end
    if c.cy > max_y then max_y = c.cy end
    for dx = -2, 1 do
      for dy = -2, 1 do
        tile_mask[tile_key(c.cx + dx, c.cy + dy)] = true
      end
    end
  end

  local box = {{min_x - 3, min_y - 3}, {max_x + 3, max_y + 3}}

  local obstacles = surface.find_entities_filtered{
    area = box,
    type = {"tree", "simple-entity"}
  }
  for _, obst in ipairs(obstacles) do
    if obst.valid then
      local op = obst.position
      if tile_mask[tile_key(math.floor(op.x), math.floor(op.y))] then
        if obst.type == "tree" or string.find(obst.name, "rock", 1, true) then
          obst.destroy()
        end
      end
    end
  end

  local characters = {}
  local hard_blockers = {}
  local raw = surface.find_entities_filtered{area = box}
  for _, ent in ipairs(raw) do
    if ent.valid then
      local etype = ent.type
      if etype == "character" then
        characters[#characters + 1] = ent
      elseif etype == "cliff"
          or etype == "car"
          or etype == "tank"
          or etype == "spider-vehicle"
          or etype == "locomotive"
          or etype == "cargo-wagon"
          or etype == "fluid-wagon"
          or etype == "artillery-wagon"
          or (ent.force and ent.force.name ~= "neutral" and ent.force.name ~= "enemy"
              and ent.name ~= CONFIG.CHARGE_NAME
              and etype ~= "logistic-robot"
              and etype ~= "construction-robot") then
        hard_blockers[#hard_blockers + 1] = ent.position
      end
    end
  end

  local clear_r_sq = CONFIG.CLIFF_CLEARANCE ^ 2

  for _, c in ipairs(batch) do
    local blocked = false
    for _, bp in ipairs(hard_blockers) do
      local dx, dy = bp.x - c.cx, bp.y - c.cy
      if (dx * dx + dy * dy) <= clear_r_sq then
        blocked = true
        break
      end
    end

    if not blocked then
      surface.destroy_decoratives{
        area = {{c.cx - 2, c.cy - 2}, {c.cx + 2, c.cy + 2}}
      }

      surface.create_entity{
        name              = cliff_name,
        position          = {c.cx, c.cy},
        cliff_orientation = c.orient
      }

      for _, char in ipairs(characters) do
        if char.valid then
          local cp = char.position
          local dx, dy = cp.x - c.cx, cp.y - c.cy
          if (dx * dx + dy * dy) <= clear_r_sq then
            local safe = surface.find_non_colliding_position(char.name, cp, 10, 0.5)
            if safe then
              char.teleport(safe)
            end
          end
        end
      end

      for _ = 1, 2 do
        safe_create_smoke(surface, "artillery-smoke", {
          c.cx + (math.random() - 0.5) * 3.0,
          c.cy + (math.random() - 0.5) * 3.0
        })
      end
      for _ = 1, 3 do
        local a = math.random() * math.pi * 2
        local spd = 0.05 + (math.random() * 0.09)
        safe_create_particle(surface, "stone-particle", {
          position       = {c.cx + (math.random() - 0.5) * 2.0, c.cy + (math.random() - 0.5) * 2.0},
          movement       = {math.cos(a) * spd, math.sin(a) * spd},
          height         = 0.5 + (math.random() * 0.6),
          vertical_speed = 0.14 + (math.random() * 0.16),
          frame_speed    = 0.7
        })
      end
    end
  end
end

-- =============================================================================
-- EVENT HANDLERS
-- =============================================================================
function M.on_player_selected_area(event)
  if event.item ~= CONFIG.REMOTE_NAME then return end
  setup()

  local player = game.get_player(event.player_index)
  local surface = event.surface
  if not (player and player.valid and surface and surface.valid) then return end

  local charges = {}
  for _, ent in ipairs(event.entities) do
    if ent.valid and ent.name == CONFIG.CHARGE_NAME and not storage.open_pit.armed_charges[ent.unit_number] then
      charges[#charges + 1] = ent
    end
  end
  if #charges == 0 then return end

  local analysis, err, center = analyze_pattern(surface, charges)
  if err then
    notify_player(player, err, center, {r = 1, g = 0.35, b = 0.2})
    return
  end

  local rows = build_detonation_schedule(charges, event.tick)
  local scheduled_cliffs, cliff_name = precompute_quarry_plan(surface, rows, analysis.seed)

  for _, row in ipairs(rows) do
    local ttl = math.max(1, row.detonate_tick - event.tick)
    for _, item in ipairs(row.charges) do
      if item.unit_num then
        storage.open_pit.armed_charges[item.unit_num] = true
      end
      rendering.draw_circle{
        color = {r = 1, g = 0.45, b = 0.1, a = 0.8},
        radius = 0.45,
        filled = true,
        target = item.pos,
        surface = surface,
        time_to_live = ttl
      }
    end
  end

  notify_player(
    player,
    "FIRING " .. #charges .. " CHARGES (" .. #rows .. " LINES) — CLEAR THE PIT!",
    center,
    {r = 1, g = 0.75, b = 0.1}
  )

  storage.open_pit.active_blasts[#storage.open_pit.active_blasts + 1] = {
    surface_index   = surface.index,
    force_name      = player.force.name,
    dominant_ore    = analysis.dominant_ore,
    avg_amount      = analysis.avg_amount,
    seed            = analysis.seed,
    rows            = rows,
    row_cursor      = 1,
    cliff_name      = cliff_name,
    cliffs          = scheduled_cliffs,
    cliff_cursor    = 1,
    after_smoke     = {},
    excavated_tiles = {}
  }
end

function M.on_player_alt_selected_area(event)
  if event.item ~= CONFIG.REMOTE_NAME then return end
  setup()

  local player = game.get_player(event.player_index)
  local surface = event.surface
  if not (player and player.valid and surface and surface.valid) then return end

  local charges = {}
  for _, ent in ipairs(event.entities) do
    if ent.valid and ent.name == CONFIG.CHARGE_NAME then
      charges[#charges + 1] = ent
    end
  end
  if #charges == 0 then return end

  local analysis, err, center = analyze_pattern(surface, charges)
  if err then
    notify_player(player, err, center, {r = 1, g = 0.35, b = 0.2})
    return
  end

  local rows = build_detonation_schedule(charges, event.tick)
  local total_rows = math.max(1, #rows)
  local ttl = 180

  for _, row in ipairs(rows) do
    local t = (total_rows == 1) and 0 or ((row.row_idx - 1) / (total_rows - 1))
    local col = {
      r = 0.2 + (0.8 * t),
      g = 0.85 - (0.40 * t),
      b = 1.0 - (0.90 * t),
      a = 0.45
    }
    local label = "R" .. row.row_idx

    for _, item in ipairs(row.charges) do
      rendering.draw_circle{
        color = col,
        radius = CONFIG.CHARGE_RADIUS,
        width = 2,
        target = item.pos,
        surface = surface,
        players = {player.index},
        time_to_live = ttl
      }
      rendering.draw_text{
        text = label,
        surface = surface,
        target = item.pos,
        color = {r = col.r, g = col.g, b = col.b},
        scale = 0.9,
        alignment = "center",
        players = {player.index},
        time_to_live = ttl
      }
    end
  end

  notify_player(
    player,
    #charges .. " charges in " .. #rows .. " lines (" .. analysis.dominant_ore .. ") — North to South",
    center,
    {r = 0.3, g = 0.95, b = 1.0}
  )
end

function M.on_tick(event)
  local state = storage.open_pit
  if not (state and state.active_blasts and #state.active_blasts > 0) then return end

  local tick = event.tick
  for i = #state.active_blasts, 1, -1 do
    local job = state.active_blasts[i]
    local surface = game.surfaces[job.surface_index]

    if not (surface and surface.valid and job.rows) then
      table.remove(state.active_blasts, i)
    else
      while job.row_cursor <= #job.rows do
        local row = job.rows[job.row_cursor]
        if tick >= row.detonate_tick then
          detonate_row(surface, row, job, tick)
          job.row_cursor = job.row_cursor + 1
        else
          break
        end
      end

      if job.cliffs and job.cliff_cursor and job.cliff_cursor <= #job.cliffs then
        local due_cliffs = {}
        while job.cliff_cursor <= #job.cliffs do
          local c = job.cliffs[job.cliff_cursor]
          if tick >= c.spawn_tick then
            due_cliffs[#due_cliffs + 1] = c
            job.cliff_cursor = job.cliff_cursor + 1
          else
            break
          end
        end
        if #due_cliffs > 0 then
          spawn_cliff_batch(surface, job.cliff_name, due_cliffs)
        end
      end

      if job.after_smoke then
        for s = #job.after_smoke, 1, -1 do
          local plume = job.after_smoke[s]
          if tick >= plume.tick then
            for _, p in ipairs(plume.positions) do
              for _ = 1, plume.puffs do
                local a = math.random() * math.pi * 2
                local d = math.random() * plume.spread
                safe_create_smoke(surface, "artillery-smoke", {
                  p.x + math.cos(a) * d,
                  p.y + math.sin(a) * d
                })
              end
            end
            table.remove(job.after_smoke, s)
          end
        end
      end

      local cliffs_done = (not job.cliffs) or (not job.cliff_cursor) or (job.cliff_cursor > #job.cliffs)
      if job.row_cursor > #job.rows
         and cliffs_done
         and (not job.after_smoke or #job.after_smoke == 0) then
        table.remove(state.active_blasts, i)
      end
    end
  end
end

return M