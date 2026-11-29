local WAVE_CHECK_INTERVAL = 600
local GLOBAL_SCRAP_THRESHOLD = 25000 
local PILLAGE_RADIUS = 60
local AI_FORCE_NAME = "rogue-ai"
local VAULT_NAME = "fulgoran-ruin-vault"
local SALVO_MIN = 30
local SALVO_MAX = 120
local CORE_DECAY_TICKS = 36000

local CORE_DROP_RATES = {
    ["aem-rogue-defender"] = { min = 1, max = 2 },
    ["aem-rogue-distractor"] = { min = 2, max = 4 },
    ["aem-rogue-destroyer"] = { min = 3, max = 6 }
}

local AI_DRONE_DEATH_FILTERS = {
    {filter = "name", name = "aem-rogue-defender"},
    {filter = "name", name = "aem-rogue-distractor"},
    {filter = "name", name = "aem-rogue-destroyer"}
}

local EMERGE_PROJECTILES = {
    "aem-rogue-defender-emerge",
    "aem-rogue-distractor-emerge",
    "aem-rogue-destroyer-emerge"
}

local function scan_existing_vaults()
    local surface = game.surfaces["fulgora"]
    if not surface then return end
    
    for _, vault in pairs(surface.find_entities_filtered{name=VAULT_NAME}) do
        local id = vault.unit_number or script.register_on_object_destroyed(vault)
        storage.vaults[id] = vault
    end
end

script.on_init(function()
    storage.vaults = storage.vaults or {}
    
    if not game.forces[AI_FORCE_NAME] then
        local ai_force = game.create_force(AI_FORCE_NAME)
        ai_force.set_friend("player", false)
        game.forces["player"].set_friend(AI_FORCE_NAME, false)
    end
    
    scan_existing_vaults()
end)

script.on_configuration_changed(function()
    storage.vaults = storage.vaults or {}
    scan_existing_vaults()
end)

script.on_event(defines.events.on_chunk_generated, function(event)
    if event.surface.name == "fulgora" then
        for _, vault in pairs(event.surface.find_entities_filtered{name=VAULT_NAME, area=event.area}) do
            storage.vaults[vault.unit_number or script.register_on_object_destroyed(vault)] = vault
        end
    end
end)

local function get_pillaged_vaults(surface)
    local pillaged = {}
    
    for k, v in pairs(storage.vaults) do 
        if v.valid then 
            local active_drills = surface.find_entities_filtered{
                position = v.position,
                radius = PILLAGE_RADIUS,
                type = "mining-drill",
                force = "player",
                limit = 1
            }
            
            if #active_drills > 0 then
                table.insert(pillaged, v)
            end
        else
            storage.vaults[k] = nil
        end 
    end
    
    return pillaged
end

local function spawn_drone_wave(surface)
    local target_vaults = get_pillaged_vaults(surface)
    
    if #target_vaults == 0 then return false end

    local candidate_vaults = {}
    if #target_vaults > 1 and storage.last_spawn_vault and storage.last_spawn_vault.valid then
        for _, vault in ipairs(target_vaults) do
            if vault ~= storage.last_spawn_vault then
                table.insert(candidate_vaults, vault)
            end
        end
    else
        candidate_vaults = target_vaults
    end

    local spawn_vault = candidate_vaults[math.random(#candidate_vaults)]
    storage.last_spawn_vault = spawn_vault
    local p = spawn_vault.position
    
    local wave_size = math.random(SALVO_MIN, SALVO_MAX)
    
    for i = 1, wave_size do
        local proj_name = EMERGE_PROJECTILES[math.random(#EMERGE_PROJECTILES)]
        local offset_x = (math.random() - 0.5) * 24
        local offset_y = (math.random() - 0.5) * 24
        
        surface.create_entity{
            name = proj_name, 
            position = {p.x + offset_x, p.y + offset_y + 4}, 
            target = {p.x + offset_x, p.y + offset_y}, 
            force = AI_FORCE_NAME,
            source = spawn_vault
        }
    end
    
    game.forces["player"].print({"message.drone-swarm-warning"})
    game.forces["player"].play_sound({path = "drone-swarm-warning", volume_modifier = 0.8})
    game.forces["player"].play_sound({path = "aem-drone-alarm", volume_modifier = 1.0})
    
    return true
end

script.on_nth_tick(WAVE_CHECK_INTERVAL, function()
    local surface = game.surfaces["fulgora"]
    if not surface or not storage.vaults then return end

    local stats = game.forces.player.get_item_production_statistics(surface)
    local total_scrap = 0
    
    for q, _ in pairs(prototypes.quality) do
        if q ~= "quality-unknown" then
            total_scrap = total_scrap + stats.get_input_count({name="scrap", quality=q})
        end
    end

    storage.last_scrap = storage.last_scrap or total_scrap
    local delta = total_scrap - storage.last_scrap

    if delta >= GLOBAL_SCRAP_THRESHOLD then
        storage.last_scrap = total_scrap
        spawn_drone_wave(surface)
    end
end)

script.on_event(defines.events.on_trigger_created_entity, function(event)
    local bot = event.entity
    local vault = event.source
    
    if bot.type == "combat-robot" then
        bot.force = AI_FORCE_NAME
        
        if vault and vault.valid then
            bot.combat_robot_owner = vault
        end
    end
end)

script.on_event(defines.events.on_entity_died, function(event)
    local dead_entity = event.entity

    if dead_entity.force.name == AI_FORCE_NAME and CORE_DROP_RATES[dead_entity.name] then
        local rates = CORE_DROP_RATES[dead_entity.name]
        local amount = math.random(rates.min, rates.max)
        
        local dropped_core = dead_entity.surface.create_entity{
            name = "item-on-ground",
            position = dead_entity.position,
            stack = {name = "fulgoran-ai-core", count = amount},
            force = "neutral"
        }
        
        if dropped_core and dropped_core.valid then
            local target_force = (event.force and event.force.name ~= AI_FORCE_NAME and event.force.name ~= "neutral") 
                                 and event.force 
                                 or game.forces["player"]

            dropped_core.order_deconstruction(target_force)

            storage.decaying_cores = storage.decaying_cores or {}
            table.insert(storage.decaying_cores, {
                entity = dropped_core,
                expire_tick = game.tick + CORE_DECAY_TICKS
            })
        end
    end
end, AI_DRONE_DEATH_FILTERS)

script.on_nth_tick(15, function()
    if not storage.deconstruct_queue or #storage.deconstruct_queue == 0 then return end
    
    for i = 1, 5 do
        if #storage.deconstruct_queue == 0 then break end
        local task = table.remove(storage.deconstruct_queue, 1)
        
        if task.entity and task.entity.valid then
            task.entity.order_deconstruction(task.force)
        end
    end
end)

script.on_nth_tick(300, function(event)
    if not storage.decaying_cores then return end

    for i = #storage.decaying_cores, 1, -1 do
        local core_data = storage.decaying_cores[i]

        if core_data.entity and core_data.entity.valid then
            if event.tick >= core_data.expire_tick then
                core_data.entity.destroy()
                table.remove(storage.decaying_cores, i)
            end
        else
            table.remove(storage.decaying_cores, i)
        end
    end
end)

commands.add_command("trigger-drone-wave", "Reinforce a random vault with a drone swarm.", function(command)
    local player = game.get_player(command.player_index)
    local surface = player and player.surface or game.surfaces["fulgora"]
    
    if surface.name ~= "fulgora" then
        if player then player.print("You must be on Fulgora to trigger a drone wave!") end
        return
    end
    
    if spawn_drone_wave(surface) then
        if player then player.print("A distant vault has been reinforced...", {r=1, g=0.2, b=0.2}) end
    end
end)

local dynamic_unlocks = {
    ["battery-mk2-equipment"] = "cyber-battery-mk2-equipment",
    ["battery-mk3-equipment"] = "cyber-battery-mk3-equipment",
    ["personal-roboport-mk2-equipment"] = "cyber-personal-roboport-mk2",
    ["energy-shield-mk2-equipment"] = "cyber-energy-shield-mk2"
}

local function sync_cybernetic_recipes(force)
    if force.technologies["cybernetics"] and force.technologies["cybernetics"].researched then
        for vanilla_tech, cyber_recipe in pairs(dynamic_unlocks) do
            if force.technologies[vanilla_tech] and force.technologies[vanilla_tech].researched then
                if force.recipes[cyber_recipe] then
                    force.recipes[cyber_recipe].enabled = true
                end
            end
        end
    end
end

script.on_event(defines.events.on_research_finished, function(event)
    sync_cybernetic_recipes(event.research.force)
end)

script.on_configuration_changed(function(data)
    for _, force in pairs(game.forces) do
        sync_cybernetic_recipes(force)
    end
end)

script.on_init(function()
    for _, force in pairs(game.forces) do
        sync_cybernetic_recipes(force)
    end
end)

script.on_init(function() storage.toroidal_tanks = storage.toroidal_tanks or {} end)

-- Handle placement
local function on_built(event)
    local entity = event.entity or event.created_entity
    if entity and entity.name == "toroidal-storage-tank" then
        local drain = entity.surface.create_entity{
            name = "toroidal-power-drain",
            position = entity.position,
            force = entity.force
        }
        drain.power_production = 0 
        drain.power_usage = 0 
        table.insert(storage.toroidal_tanks, {tank = entity, eei = drain})
    end
end

script.on_event({defines.events.on_built_entity, defines.events.on_robot_built_entity}, on_built)

local function on_removed(event)
    local entity = event.entity
    if entity and entity.name == "toroidal-storage-tank" then
        for i = #storage.toroidal_tanks, 1, -1 do
            local pair = storage.toroidal_tanks[i]
            if pair.tank == entity then
                if pair.eei and pair.eei.valid then
                    pair.eei.destroy()
                end
                table.remove(storage.toroidal_tanks, i)
                break
            end
        end
    end
end

script.on_event({
    defines.events.on_player_mined_entity,
    defines.events.on_robot_mined_entity,
    defines.events.on_entity_died
}, on_removed)

local VALID_PLASMAS = {
    ["plasma"]            = true,
    ["raw-arc-plasma"]    = true,
    ["deposition-plasma"] = true,
    ["smelting-plasma"]   = true,
	["coronal-plasma"]	  = true,
	["antiproton"]		  = true
}

local GRACE_SECONDS = 15

local function show_flying_text(surface, position, text, color)
    for _, player in pairs(game.connected_players) do
        if player.surface == surface then
            player.create_local_flying_text{
                text = text,
                position = position,
                color = color
            }
        end
    end
end

script.on_nth_tick(60, function()
    if not storage.toroidal_tanks then return end

    for i = #storage.toroidal_tanks, 1, -1 do
        local pair = storage.toroidal_tanks[i]

        if pair.tank and pair.tank.valid and pair.eei and pair.eei.valid then
            local contents = pair.tank.get_fluid_contents()
            local plasma_count = 0
            local has_contaminant = false

            for fluid_name, count in pairs(contents) do
                if not VALID_PLASMAS[fluid_name] then
                    pair.tank.clear_fluid_inside()
                    show_flying_text(
                        pair.tank.surface,
                        pair.tank.position,
                        "Foreign fluid vaporized!",
                        {r = 1, g = 0.2, b = 0.2}
                    )
                    has_contaminant = true
                    break
                else
                    plasma_count = plasma_count + count
                end
            end

            local max_plasma = 100000
            local plasma_ratio = math.min(1, plasma_count / max_plasma)
            local current_drain_watts = 5000000 * (plasma_ratio * plasma_ratio)
            pair.eei.power_usage = current_drain_watts / 60

            if pair.eei.energy == 0 and plasma_count > 0 and not has_contaminant then
                pair.breach_timer = (pair.breach_timer or 0) + 1
                local remaining = GRACE_SECONDS - pair.breach_timer

                if remaining >= 0 then
                    show_flying_text(
                        pair.tank.surface,
                        pair.tank.position,
                        "CONTAINMENT FAILING: " .. (remaining + 1) .. "s",
                        {r = 1, g = 0.3, b = 0.1}
                    )
                else
                    local surface = pair.tank.surface
                    local position = pair.tank.position

                    table.remove(storage.toroidal_tanks, i)
                    pair.eei.destroy()

                    surface.create_entity{
                        name = "plasma-containment-breach",
                        position = position,
                        target = position,
                        speed = 1
                    }

                    if pair.tank and pair.tank.valid then
                        pair.tank.die()
                    end
                end
            else
                pair.breach_timer = 0
            end

        elseif pair.eei and pair.eei.valid then
            pair.eei.destroy()
            table.remove(storage.toroidal_tanks, i)

        else
            table.remove(storage.toroidal_tanks, i)
        end
    end
end)

-- ==============================================================================
-- Zero-UPS Pipe Meltdown Intercept (Dynamic Fluid Check)
-- ==============================================================================
local VANILLA_PIPES = {
    ["pipe"] = true,
    ["pipe-to-ground"] = true,
    ["storage-tank"] = true,
    ["pump"] = true,
	["thruster"] = true,
    ["beryllium-thruster"] = true
}

if prototypes.entity["cryo-pipe"] then
    VANILLA_PIPES["cryo-pipe"] = true
end

if prototypes.entity["cryo-underground-pipe"] then
    VANILLA_PIPES["cryo-underground-pipe"] = true
end

local DANGEROUS_SOURCES = {
    ["plasma-duct"] = true,
    ["toroidal-storage-tank"] = true,
    ["plasma-incinerator"] = true
}

local DANGEROUS_FLUIDS = {
    ["plasma"]            = true,
    ["raw-arc-plasma"]    = true,
    ["deposition-plasma"] = true,
    ["smelting-plasma"]   = true,
	["coronal-plasma"]	  = true,
	["antiproton"]		  = true
}

local function trigger_meltdown(surface, position, offending_entity)
    surface.create_entity{
        name = "plasma-containment-breach",
        position = position,
        target = position,
        speed = 1
    }
    
    if offending_entity and offending_entity.valid then
        offending_entity.die()
    end
end

local function on_entity_built(event)
    local entity = event.entity or event.created_entity
    if not entity or not entity.valid then return end

    local is_vanilla = VANILLA_PIPES[entity.name]
    local is_dangerous = DANGEROUS_SOURCES[entity.name]

    if not is_vanilla and not is_dangerous then return end

    if is_vanilla then
        local contents = entity.get_fluid_contents()
        for fluid_name, _ in pairs(contents) do
            if DANGEROUS_FLUIDS[fluid_name] then
                trigger_meltdown(entity.surface, entity.position, entity)
                return
            end
        end
    end

    local box = entity.bounding_box
    local search_area = {
        {box.left_top.x - 0.5, box.left_top.y - 0.5}, 
        {box.right_bottom.x + 0.5, box.right_bottom.y + 0.5}
    }
    
    local neighbors = entity.surface.find_entities_filtered{area = search_area}

    for _, neighbor in pairs(neighbors) do
        if neighbor.valid and neighbor.unit_number ~= entity.unit_number then
            
            if is_vanilla and DANGEROUS_SOURCES[neighbor.name] then
                trigger_meltdown(entity.surface, entity.position, entity)
                return 
                
            elseif is_dangerous and VANILLA_PIPES[neighbor.name] then
                trigger_meltdown(neighbor.surface, neighbor.position, neighbor)
                return
            end
        end
    end
end

local build_events = {
    defines.events.on_built_entity,
    defines.events.on_robot_built_entity,
    defines.events.script_raised_built,
    defines.events.script_raised_revive
}

for _, e in ipairs(build_events) do
    script.on_event(e, on_entity_built)
end

-- ==============================================================================
-- Chemical Thruster "Redline" Plasma Meltdown Intercept
-- ==============================================================================

local CHEMICAL_THRUSTERS = {
    ["thruster"] = true,
    ["beryllium-thruster"] = true
}

local PLASMA_FLUIDS = {
    ["plasma"]            = true,
    ["raw-arc-plasma"]    = true,
    ["deposition-plasma"] = true,
    ["smelting-plasma"]   = true,
	["coronal-plasma"]	  = true,
	["antiproton"]		  = true
}

local function index_all_existing_thrusters()
    storage.chemical_thrusters = storage.chemical_thrusters or {}
    
    local names_to_find = {}
    for name in pairs(CHEMICAL_THRUSTERS) do
        table.insert(names_to_find, name)
    end

    for _, surface in pairs(game.surfaces) do
        local found = surface.find_entities_filtered{name = names_to_find}
        for _, entity in pairs(found) do
            storage.chemical_thrusters[entity.unit_number] = {
                entity = entity,
                next_breach_tick = nil
            }
        end
    end
    
    storage.thrusters_auto_indexed = true
end

script.on_init(function()
    storage.chemical_thrusters = storage.chemical_thrusters or {}
end)

script.on_configuration_changed(function()
    index_all_existing_thrusters()
end)

local function on_thruster_built(event)
    local entity = event.entity or event.created_entity
    if not entity or not entity.valid then return end

    if CHEMICAL_THRUSTERS[entity.name] then
        storage.chemical_thrusters = storage.chemical_thrusters or {}
        storage.chemical_thrusters[entity.unit_number] = {
            entity = entity,
            next_breach_tick = nil
        }
    end
end

local function on_thruster_removed(event)
    local entity = event.entity
    if not entity or not entity.valid then return end

    if CHEMICAL_THRUSTERS[entity.name] and storage.chemical_thrusters then
        storage.chemical_thrusters[entity.unit_number] = nil
    end
end

script.on_nth_tick(60, function(event)
    if not storage.thrusters_auto_indexed then
        index_all_existing_thrusters()
    end

    if not storage.chemical_thrusters then return end

    for unit_number, data in pairs(storage.chemical_thrusters) do
        local thruster = data.entity or data

        if thruster and thruster.valid then
            local contents = thruster.get_fluid_contents()
            local has_plasma = false

            for fluid_name, count in pairs(contents) do
                if PLASMA_FLUIDS[fluid_name] and count > 0 then
                    has_plasma = true
                    break
                end
            end

            if has_plasma then
                if not data.entity then
                    data = { entity = thruster, next_breach_tick = nil }
                    storage.chemical_thrusters[unit_number] = data
                end

                if not data.next_breach_tick then
                    data.next_breach_tick = event.tick + math.random(360, 1080)
                elseif event.tick >= data.next_breach_tick then
                    data.next_breach_tick = event.tick + math.random(360, 1080)

                    local surface = thruster.surface
                    local position = thruster.position

                    surface.create_entity{
                        name = "plasma-containment-breach",
                        position = position,
                        target = position,
                        speed = 1
                    }
                end
            else
                if data.entity then
                    data.next_breach_tick = nil
                end
            end
        else
            storage.chemical_thrusters[unit_number] = nil
        end
    end
end)

local build_events = {
    defines.events.on_built_entity,
    defines.events.on_robot_built_entity,
    defines.events.script_raised_built,
    defines.events.script_raised_revive
}

local remove_events = {
    defines.events.on_player_mined_entity,
    defines.events.on_robot_mined_entity,
    defines.events.on_entity_died,
    defines.events.script_raised_destroy
}

for _, e in ipairs(build_events) do
    script.on_event(e, on_thruster_built)
end

for _, e in ipairs(remove_events) do
    script.on_event(e, on_thruster_removed)
end