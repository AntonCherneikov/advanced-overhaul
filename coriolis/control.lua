script.on_init(function()
  storage.doomed_divers = storage.doomed_divers or {}
  storage.unfolding_anchors = storage.unfolding_anchors or {}
end)

script.on_configuration_changed(function()
  storage.doomed_divers = storage.doomed_divers or {}
  storage.unfolding_anchors = storage.unfolding_anchors or {}
end)

script.on_event(defines.events.on_player_changed_surface, function(event)
  local player = game.players[event.player_index]
  if not player or not player.valid then return end
  
  if player.controller_type ~= defines.controllers.character then return end
  
  local character = player.character
  if not character or not character.valid then return end
  
  if player.surface.name == "coriolis" and character.surface.name == "coriolis" then
    local pads = character.surface.find_entities_filtered{name = "cargo-landing-pad", force = player.force}
    local has_beachhead = #pads > 0
    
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
      storage.doomed_divers[event.player_index] = event.tick + 7200 
    else
      if not has_beachhead then
        local main_inv = player.get_inventory(defines.inventory.character_main)
        if main_inv and main_inv.get_item_count("atmospheric-anchor") == 0 and main_inv.get_item_count("cargo-landing-pad") == 0 then
          player.print("CRITICAL OVERSIGHT: You did not pack an Atmospheric Anchor or Landing Pad! You are stranded in the upper atmosphere.", {r=1, g=0.2, b=0.2})
        end
      end
    end
  end
end)

local function trigger_radial_unfolding(surface, pos, force, player, is_orbital_drop)
  local cx, cy = math.floor(pos.x), math.floor(pos.y)
  storage.unfolding_anchors = storage.unfolding_anchors or {}
  local rings = {}
  local max_ring = 0
  local refund_count = 0
  
  for x = -12, 11 do
    for y = -12, 11 do
      local dx = x + 0.5
      local dy = y + 0.5
      local r = math.sqrt(dx*dx + dy*dy)
      
      if r <= 12.16 then 
        local target_tile = surface.get_tile(cx + x, cy + y)
        if target_tile.name == "coriolis-regolith-foundation" then
          refund_count = refund_count + 1
        else
          local ring_index = math.floor(r)
          rings[ring_index] = rings[ring_index] or {}
          table.insert(rings[ring_index], {
            name = "coriolis-regolith-foundation", 
            position = {cx + x, cy + y}
          })
          if ring_index > max_ring then max_ring = ring_index end
        end
      end
    end
  end
  
  if refund_count > 0 then
    local spilled_items = surface.spill_item_stack({
      position = pos, 
      stack = {name = "coriolis-regolith-foundation", count = refund_count}, 
      enable_looted = true, 
      force = force, 
      allow_belts = false
    })
    
    if spilled_items then
      for _, dropped_item in pairs(spilled_items) do
        dropped_item.order_deconstruction(force)
      end
    end
    if player then player.print("Overlap detected. " .. refund_count .. " foundation tiles refunded and marked for robotic retrieval.", {r=1, g=1, b=0}) end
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
end

script.on_event(defines.events.on_tick, function(event)
  
  if storage.doomed_divers then
    for player_index, doom_tick in pairs(storage.doomed_divers) do
      local player = game.players[player_index]
      if player and player.character and player.character.valid and player.character.surface.name == "coriolis" then
        local current_tile = player.surface.get_tile(player.position)
        if current_tile.name == "coriolis-regolith-foundation" then
          player.print("Footing secured. Atmospheric pressure stabilizing.", {r=0.2, g=1, b=0.2})
          storage.doomed_divers[player_index] = nil
          goto continue
        end
        local ticks_left = doom_tick - event.tick
        if ticks_left == 2700 then
          player.print("Altitude Warning: 50 kilometers below cloud top. External pressure rising.", {r=1, g=0.5, b=0})
        elseif ticks_left == 1800 then
          player.print("Suit Integrity Warning: 150 kilometers below cloud top. Supercritical fluid layers detected.", {r=1, g=0.3, b=0})
        elseif ticks_left == 900 then
          player.print("CRITICAL: Suit collapse imminent. Jetpack non-functional. Passing first supercritical fluid layer.", {r=1, g=0, b=0})
        elseif ticks_left <= 0 then
          player.print("Catastrophic implosion.", {r=1, g=0, b=0})
          player.character.die() 
          storage.doomed_divers[player_index] = nil
        end
      else
        storage.doomed_divers[player_index] = nil
      end
      ::continue::
    end
  end

  if storage.unfolding_anchors then
    for id, data in pairs(storage.unfolding_anchors) do
      if event.tick >= data.next_tick then
        local surface = data.surface
        if surface and surface.valid then
          local ring_tiles = data.rings[data.current_ring]
          if ring_tiles then
            for _, tile_data in pairs(ring_tiles) do
              local ghost = surface.create_entity({
                name = "tile-ghost",
                inner_name = tile_data.name,
                position = tile_data.position,
                force = data.force
              })
              if ghost then ghost.revive() end
            end
            surface.set_tiles(ring_tiles)
          end
          
          data.current_ring = data.current_ring + 1
          data.next_tick = event.tick + 20 
          
          if data.current_ring > data.max_ring then
            if data.force and data.force.valid then
              data.force.set_spawn_position(data.center, surface)
              
              if data.is_orbital_drop then
                data.force.print("Atmospheric Anchor unfolded. 24x24 beachhead established.", {r=0.2, g=1, b=1})
              end
            end
            storage.unfolding_anchors[id] = nil
          end
        else
          storage.unfolding_anchors[id] = nil
        end
      end
    end
  end
  
  if event.tick % 30 == 0 then
    local surface = game.surfaces["coriolis"]
    if surface then
      local loose_items = surface.find_entities_filtered{type="item-entity"}
      for _, item_entity in pairs(loose_items) do
        if item_entity.valid and item_entity.stack and item_entity.stack.valid_for_read and item_entity.stack.name == "atmospheric-anchor" then
          local pos = item_entity.position
          local force = item_entity.force or game.forces["player"]
          
          local ghosts = surface.find_entities_filtered{type="entity-ghost", ghost_name="atmospheric-anchor", position=pos, radius=2}
          for _, ghost in pairs(ghosts) do ghost.destroy() end
          
          trigger_radial_unfolding(surface, pos, force, nil, true)
          item_entity.destroy()
        end
      end
    end
  end
end)

local function on_anchor_built(event)
  local entity = event.entity
  if not entity or not entity.valid then return end
  
  if entity.name == "atmospheric-anchor" and entity.surface.name == "coriolis" then
    local player = event.player_index and game.players[event.player_index]
    trigger_radial_unfolding(entity.surface, entity.position, entity.force, player, false)
    entity.destroy()
  end
end

script.on_event(defines.events.on_built_entity, on_anchor_built)
script.on_event(defines.events.on_robot_built_entity, on_anchor_built)