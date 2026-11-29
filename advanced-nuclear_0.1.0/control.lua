-- ==============================================================================
-- TOXIC WASTE CONSEQUENCES: Per-Surface Pollution
-- ==============================================================================

-- CONFIGURATION: Punishment per surface
-- 1.0 = Normal, 0.1 = Junkyard, 2.0 = Eco-Sanctuary 
local SURFACE_MULTIPLIERS = {
    ["nauvis"] = 1.0,      
    ["fulgora"] = 0.05,    
    ["gleba"] = 1.5,       
    ["vulcanus"] = 0.8,    
    ["aquilo"] = 0.5       
}

local FLUID_POLLUTION_MULTIPLIER = 0.5

local function get_surface_multiplier(surface_name)
    return SURFACE_MULTIPLIERS[surface_name] or 1.0
end

-- 1. FLUID FLUSHING ONLY (Recycler triggers are too heavy for Factorio API)
script.on_event(defines.events.on_player_flushed_fluid, function(event)
    local entity = event.entity
    local surface = entity.surface
    local multiplier = get_surface_multiplier(surface.name)
    
    if event.fluid == "liquid-nuclear-waste" or event.fluid == "spent-thorium-salt" or event.fluid == "liquid-thorium-salt" then
        local pollution_to_add = (event.amount * FLUID_POLLUTION_MULTIPLIER) * multiplier
        surface.pollute(entity.position, pollution_to_add)
        
        for _, player in pairs(game.players) do
            if player.surface == surface then
                player.create_local_flying_text{
                    text = "Venting Toxic Waste: " .. math.floor(pollution_to_add) .. " Pollution",
                    position = entity.position,
                    color = {r = 0.5, g = 1.0, b = 0.2}
                }
            end
        end
    end
end)

-- ==============================================================================
-- OFFSHORE SLURRY GENERATION (Factorio 2.0 / Space Age)
-- ==============================================================================
script.on_event(defines.events.on_chunk_generated, function(event)
    -- 1 in 42 chance to spawn a cluster in a generated chunk
    if math.random(1, 42) > 1 then return end 

    local surface = event.surface
    if surface.name ~= "nauvis" then return end 

    -- Find all valid water tiles in this chunk
    local water_names = {"water", "deepwater", "water-green", "deepwater-green", "water-shallow", "water-mud"}
    local water_tiles = surface.find_tiles_filtered{area = event.area, name = water_names}
    
    -- If there is no water in this chunk, abort.
    if #water_tiles == 0 then return end

    -- Convert the LuaTiles into a simple table of coordinates
    local available_water = {}
    for _, tile in pairs(water_tiles) do
        table.insert(available_water, {x = tile.position.x, y = tile.position.y})
    end

    -- If we have water, spawn the deep-sea cluster!
    if #available_water > 0 then
        -- Determine how many nodes to spawn (5 to 7)
        local num_nodes = math.random(5, 7)
        local minimum_spacing = 4 -- Requires 4 tiles of distance between each node
        
        for i = 1, num_nodes do
            -- Failsafe: If we run out of valid spaced water tiles, stop spawning
            if #available_water == 0 then break end
            
            -- Pick a random tile in the water
            local index = math.random(#available_water)
            local candidate = available_water[index]
            
            -- Base yield is consistently 15k - 25k per node
            local final_yield = math.random(15000, 25000)

            -- Spawn the entity directly on the water
            surface.create_entity({
                name = "mineral-slurry-patch",
                position = {candidate.x, candidate.y},
                amount = final_yield
            })
            
            -- SPACE THEM OUT: 
            -- Rebuild the available list, throwing away any water tile too close to the one we just placed
            local spaced_water = {}
            for _, pos in pairs(available_water) do
                -- Pythagorean distance calculation (a^2 + b^2 = c^2)
                local dist_sq = (pos.x - candidate.x)^2 + (pos.y - candidate.y)^2
                if dist_sq >= (minimum_spacing * minimum_spacing) then
                    table.insert(spaced_water, pos)
                end
            end
            available_water = spaced_water
        end
    end
end)

-- ==============================================================================
-- OFFSHORE CONCRETE ENFORCEMENT
-- ==============================================================================
-- The "Safe List" of allowed entity types
local ALLOWED_TYPES = {
    ["pipe"] = true,
    ["pipe-to-ground"] = true,
    ["storage-tank"] = true,
    ["pump"] = true,
    ["electric-pole"] = true,
    ["lamp"] = true
}

local function enforce_water_concrete(event)
    local entity = event.entity or event.created_entity
    if not (entity and entity.valid) then return end

    -- We only care about placeable objects; skip tiles and dropped items
    if entity.type == "tile-ghost" or entity.type == "item-entity" then return end

    local surface = entity.surface
    
    -- Check if the entity's footprint touches our custom tile
    local tiles = surface.find_tiles_filtered{
        area = entity.bounding_box,
        name = "oil-derrick-foundation",
        limit = 1
    }

    if #tiles > 0 then
        local e_type = entity.type
        -- Handle blueprint ghosts properly so players can't spam illegal ghosts
        local actual_type = (e_type == "entity-ghost") and entity.ghost_type or e_type
        local is_allowed = ALLOWED_TYPES[actual_type]

        -- Specifically allow Pumpjacks (or any fluid-based mining drill)
        if actual_type == "mining-drill" then
            local proto = (e_type == "entity-ghost") and entity.ghost_prototype or entity.prototype
            if proto.resource_categories and proto.resource_categories["basic-fluid"] then
                is_allowed = true
            end
        end

        -- If it is an illegal building, reject it
        if not is_allowed then
            local position = entity.position
            
            -- Refund the item if a player or robot actually placed it (not a ghost)
            if e_type ~= "entity-ghost" then
                local refund_item = entity.name
                -- Safely get the exact inventory item name for the entity
                if entity.prototype.items_to_place_this and #entity.prototype.items_to_place_this > 0 then
                    refund_item = entity.prototype.items_to_place_this[1].name
                end
                
                if event.player_index then
                    local player = game.get_player(event.player_index)
                    if player then player.insert({name = refund_item, count = 1}) end
                elseif event.robot then
                    local inv = event.robot.get_inventory(defines.inventory.robot_cargo)
                    if inv then inv.insert({name = refund_item, count = 1}) end
                end
            end
            
            -- Only show flying text if a player physically placed it
            if event.player_index then
                local player = game.get_player(event.player_index)
                if player then
                    player.create_local_flying_text{
                        text = "Invalid! Only fluid & power logistics allowed on oil derrick foundations", 
                        position = position,
                        color = {r=1, g=0.2, b=0.2}
                    }
                end
            end

            -- CRITICAL: Destroy the illegal entity so it doesn't stay on the map!
            entity.destroy()
        end
    end
end

-- Listen for both manual placement and robot network placement
script.on_event(defines.events.on_built_entity, enforce_water_concrete)
script.on_event(defines.events.on_robot_built_entity, enforce_water_concrete)

-- =======================================================
-- FLUID MINING
-- =======================================================

local function enable_fluid_mining()
  for _, force in pairs(game.forces) do
    force.mining_with_fluid = true
  end
end

script.on_init(enable_fluid_mining)
script.on_configuration_changed(enable_fluid_mining)

-- ==============================================================================
-- ANTIMATTER MICRONUKE BARRAGE (48–96 blasts over ~100-tile swath + Thermonuclear center)
-- ==============================================================================
script.on_event(defines.events.on_script_trigger_effect, function(event)
  if event.effect_id ~= "antimatter-micronuke-barrage" then return end

  local surface = game.surfaces[event.surface_index]
  if not surface then return end

  local origin = event.target_position
    or (event.target_entity and event.target_entity.valid and event.target_entity.position)
  if not origin then return end

  local source_entity = (event.source_entity and event.source_entity.valid) and event.source_entity or nil
  local force = source_entity and source_entity.force or "player"

  -- 1. Drop a full Thermonuclear explosion (+ Mushroom Cloud) dead center
  if prototypes.entity["thermonuclear-rocket"] then
    surface.create_entity({
      name = "thermonuclear-rocket",
      position = {x = origin.x, y = origin.y - 0.1}, 
      force = force,
      source = source_entity,
      target = origin,
      speed = 10
    })
  end

  -- 2. Carpet a ~100-tile overall swath with 48–96 randomized micronukes
  local count = math.random(24, 48)
  local base_radius = 40 
  local swath_angle = math.random() * 2 * math.pi
  local stretch_x = 0.85 + math.random() * 0.35 
  local stretch_y = 0.65 + math.random() * 0.35 
  local cos_s, sin_s = math.cos(swath_angle), math.sin(swath_angle)

  for _ = 1, count do
    local angle = math.random() * 2 * math.pi
    local dist = 6 + math.sqrt(math.random()) * (base_radius - 6)

    local local_x = math.cos(angle) * dist * stretch_x
    local local_y = math.sin(angle) * dist * stretch_y

    local target_pos = {
      x = origin.x + (local_x * cos_s - local_y * sin_s),
      y = origin.y + (local_x * sin_s + local_y * cos_s)
    }

    surface.create_entity({
      name = "antimatter-micronuke-projectile",
      position = origin,
      force = force,
      source = source_entity,
      target = target_pos,
      speed = 0.82 + math.random() * 0.75 -- Staggered rolling ripple across the tighter swath
    })
  end
end)