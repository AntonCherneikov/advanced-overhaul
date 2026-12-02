local FOUNDATION_TILE = "coriolis-regolith-foundation"
local ANCHOR_NAME = "atmospheric-anchor"
local SURFACE_NAME = "coriolis"
local MAX_RADIUS_SQ = 12.16 * 12.16
local ANCHOR_MAX_RING = 0
local ANCHOR_RING_OFFSETS = {}

do
  for x = -12, 11 do
    local dx = x + 0.5
    local dx_sq = dx * dx
    for y = -12, 11 do
      local dy = y + 0.5
      local dist_sq = dx_sq + dy * dy
      if dist_sq <= MAX_RADIUS_SQ then
        local ring_index = 0
        while (ring_index + 1) * (ring_index + 1) <= dist_sq do
          ring_index = ring_index + 1
        end
        local ring = ANCHOR_RING_OFFSETS[ring_index]
        if not ring then
          ring = {}
          ANCHOR_RING_OFFSETS[ring_index] = ring
        end
        ring[#ring + 1] = {x, y}
        if ring_index > ANCHOR_MAX_RING then
          ANCHOR_MAX_RING = ring_index
        end
      end
    end
  end
end

local function on_diver_tick(event)
  local divers = storage.doomed_divers
  if not divers then
    script.on_nth_tick(30, nil)
    return
  end

  local tick = event.tick
  for player_index, diver in pairs(divers) do
    local player = game.players[player_index]
    if player and player.valid and player.character and player.character.valid and player.character.surface.name == SURFACE_NAME then
      local character = player.character
      local current_tile = character.surface.get_tile(character.position)
      if current_tile.name == FOUNDATION_TILE then
        player.print("Footing secured. Atmospheric pressure stabilizing.", {r=0.2, g=1, b=0.2})
        divers[player_index] = nil
      else
        if type(diver) == "number" then
          diver = {doom_tick = diver, warned_stage = 0}
          divers[player_index] = diver
        end
        local ticks_left = diver.doom_tick - tick
        if ticks_left <= 0 then
          player.print("Catastrophic implosion.", {r=1, g=0, b=0})
          character.die()
          divers[player_index] = nil
        elseif ticks_left <= 900 and diver.warned_stage < 3 then
          player.print("CRITICAL: Suit collapse imminent. Jetpack non-functional. Passing first supercritical fluid layer.", {r=1, g=0, b=0})
          diver.warned_stage = 3
        elseif ticks_left <= 1800 and diver.warned_stage < 2 then
          player.print("Suit Integrity Warning: 150 kilometers below cloud top. Supercritical fluid layers detected.", {r=1, g=0.3, b=0})
          diver.warned_stage = 2
        elseif ticks_left <= 2700 and diver.warned_stage < 1 then
          player.print("Altitude Warning: 50 kilometers below cloud top. External pressure rising.", {r=1, g=0.5, b=0})
          diver.warned_stage = 1
        end
      end
    else
      divers[player_index] = nil
    end
  end

  if next(divers) == nil then
    script.on_nth_tick(30, nil)
  end
end

local function on_unfold_tick(event)
  local anchors = storage.unfolding_anchors
  if not anchors then
    script.on_event(defines.events.on_tick, nil)
    return
  end

  local tick = event.tick
  for id, data in pairs(anchors) do
    if tick >= data.next_tick then
      local surface = data.surface
      if surface and surface.valid then
        local ring_tiles = data.rings[data.current_ring]
        if ring_tiles then
          surface.set_tiles(ring_tiles)
        end

        data.current_ring = data.current_ring + 1
        data.next_tick = tick + 20

        if data.current_ring > data.max_ring then
          if data.force and data.force.valid then
            data.force.set_spawn_position(data.center, surface)
            if data.is_orbital_drop then
              data.force.print("Atmospheric Anchor unfolded. 24x24 beachhead established.", {r=0.2, g=1, b=1})
            end
          end
          anchors[id] = nil
        end
      else
        anchors[id] = nil
      end
    end
  end

  if next(anchors) == nil then
    script.on_event(defines.events.on_tick, nil)
  end
end

local function update_event_handlers()
  if storage.unfolding_anchors and next(storage.unfolding_anchors) ~= nil then
    script.on_event(defines.events.on_tick, on_unfold_tick)
  else
    script.on_event(defines.events.on_tick, nil)
  end

  if storage.doomed_divers and next(storage.doomed_divers) ~= nil then
    script.on_nth_tick(30, on_diver_tick)
  else
    script.on_nth_tick(30, nil)
  end
end

local function migrate_storage()
  storage.doomed_divers = storage.doomed_divers or {}
  storage.unfolding_anchors = storage.unfolding_anchors or {}

  for player_index, diver in pairs(storage.doomed_divers) do
    if type(diver) == "number" then
      storage.doomed_divers[player_index] = {
        doom_tick = diver,
        warned_stage = 0
      }
    end
  end
end

script.on_init(function()
  migrate_storage()
  update_event_handlers()
end)

script.on_load(function()
  update_event_handlers()
end)

script.on_configuration_changed(function()
  migrate_storage()
  update_event_handlers()
end)

local function resolve_force(entity_force, player)
  if player and player.valid and player.force and player.force.valid then
    return player.force
  end
  if entity_force and entity_force.valid and entity_force.name ~= "neutral" then
    return entity_force
  end
  return game.forces["player"]
end

local function trigger_radial_unfolding(surface, pos, force, player, is_orbital_drop)
  local cx, cy = math.floor(pos.x), math.floor(pos.y)
  storage.unfolding_anchors = storage.unfolding_anchors or {}

  local existing_tiles = surface.find_tiles_filtered{
    area = {{cx - 12, cy - 12}, {cx + 12, cy + 12}},
    name = FOUNDATION_TILE
  }
  local existing_map = {}
  for i = 1, #existing_tiles do
    local tpos = existing_tiles[i].position
    local col = existing_map[tpos.x]
    if not col then
      col = {}
      existing_map[tpos.x] = col
    end
    col[tpos.y] = true
  end

  local rings = {}
  local max_ring = 0
  local refund_count = 0

  for ring_index = 0, ANCHOR_MAX_RING do
    local offsets = ANCHOR_RING_OFFSETS[ring_index]
    if offsets then
      local ring_tiles
      for i = 1, #offsets do
        local offset = offsets[i]
        local tx = cx + offset[1]
        local ty = cy + offset[2]
        local col = existing_map[tx]
        if col and col[ty] then
          refund_count = refund_count + 1
        else
          if not ring_tiles then
            ring_tiles = {}
            rings[ring_index] = ring_tiles
          end
          ring_tiles[#ring_tiles + 1] = {
            name = FOUNDATION_TILE,
            position = {tx, ty}
          }
          if ring_index > max_ring then
            max_ring = ring_index
          end
        end
      end
    end
  end

  if refund_count > 0 then
    local spilled_items = surface.spill_item_stack({
      position = pos,
      stack = {name = FOUNDATION_TILE, count = refund_count},
      enable_looted = true,
      force = force,
      allow_belts = false
    })

    if spilled_items then
      for i = 1, #spilled_items do
        local dropped_item = spilled_items[i]
        if dropped_item.valid then
          dropped_item.order_deconstruction(force)
        end
      end
    end
    if player and player.valid then
      player.print("Overlap detected. " .. refund_count .. " foundation tiles refunded and marked for robotic retrieval.", {r=1, g=1, b=0})
    end
  end

  local unique_id = tostring(cx) .. "_" .. tostring(cy)
  storage.unfolding_anchors[unique_id] = {
    surface = surface,
    force = force,
    center = {pos.x, pos.y},
    rings = rings,
    current_ring = 0,
    max_ring = max_ring,
    is_orbital_drop = is_orbital_drop,
    next_tick = game.tick
  }

  update_event_handlers()
end

local function handle_dropped_anchor_item(item_entity, player, is_orbital_drop)
  if not (item_entity and item_entity.valid) then return end
  if item_entity.surface.name ~= SURFACE_NAME then return end

  local stack = item_entity.stack
  if not (stack and stack.valid_for_read and stack.name == ANCHOR_NAME) then return end

  local surface = item_entity.surface
  local pos = item_entity.position
  local force = resolve_force(item_entity.force, player)

  local ghosts = surface.find_entities_filtered{
    type = "entity-ghost",
    ghost_name = ANCHOR_NAME,
    position = pos,
    radius = 2
  }
  for i = 1, #ghosts do
    if ghosts[i].valid then
      ghosts[i].destroy()
    end
  end

  item_entity.destroy()
  trigger_radial_unfolding(surface, pos, force, player, is_orbital_drop)
end

script.on_event(defines.events.on_player_changed_surface, function(event)
  local player = game.players[event.player_index]
  if not player or not player.valid then return end

  if player.controller_type ~= defines.controllers.character then return end

  local character = player.character
  if not character or not character.valid then return end

  if player.surface.name == SURFACE_NAME and character.surface.name == SURFACE_NAME then
    local inventory = player.get_inventory(defines.inventory.character_armor)
    local is_safe = false

    if inventory and not inventory.is_empty() then
      local armor = inventory[1]
      if armor and armor.valid_for_read and armor.name == "mech-armor" then
        is_safe = true
      end
    end

    if not is_safe then
      player.print("WARNING: The troposphere behaves like a supercritical fluid quicksand. Without a jetpack, you are sinking. Find solid ground immediately.", {r=1, g=0.5, b=0})
      storage.doomed_divers = storage.doomed_divers or {}
      storage.doomed_divers[event.player_index] = {
        doom_tick = event.tick + 7200,
        warned_stage = 0
      }
      update_event_handlers()
    else
      local has_beachhead = character.surface.count_entities_filtered{
        name = "cargo-landing-pad",
        force = player.force,
        limit = 1
      } > 0
      if not has_beachhead then
        local main_inv = player.get_inventory(defines.inventory.character_main)
        if main_inv and main_inv.get_item_count(ANCHOR_NAME) == 0 and main_inv.get_item_count("cargo-landing-pad") == 0 then
          player.print("CRITICAL OVERSIGHT: You did not pack an Atmospheric Anchor or Landing Pad! You are stranded in the upper atmosphere.", {r=1, g=0.2, b=0.2})
        end
      end
    end
  end
end)

script.on_event(defines.events.on_player_dropped_item, function(event)
  local entity = event.entity
  if not (entity and entity.valid) then return end
  if entity.surface.name ~= SURFACE_NAME then return end

  local player = game.players[event.player_index]
  handle_dropped_anchor_item(entity, player, true)
end)

if defines.events.on_cargo_pod_finished_descending then
  script.on_event(defines.events.on_cargo_pod_finished_descending, function(event)
    local pod = event.cargo_pod
    if not (pod and pod.valid) then return end
    if pod.surface.name ~= SURFACE_NAME then return end

    local loose_items = pod.surface.find_entities_filtered{
      type = "item-entity",
      position = pod.position,
      radius = 8
    }
    for i = 1, #loose_items do
      handle_dropped_anchor_item(loose_items[i], nil, true)
    end
  end)
end

local function on_anchor_built(event)
  local entity = event.entity
  if not (entity and entity.valid) then return end

  if entity.surface.name == SURFACE_NAME then
    local surface = entity.surface
    local pos = entity.position
    local force = entity.force
    local player = event.player_index and game.players[event.player_index]
    entity.destroy()
    trigger_radial_unfolding(surface, pos, force, player, false)
  end
end

local ANCHOR_BUILD_FILTER = {{filter = "name", name = ANCHOR_NAME}}

script.on_event(defines.events.on_built_entity, on_anchor_built, ANCHOR_BUILD_FILTER)
script.on_event(defines.events.on_robot_built_entity, on_anchor_built, ANCHOR_BUILD_FILTER)