local WAVE_CHECK_INTERVAL = 600
local GLOBAL_SCRAP_THRESHOLD = 25000
local PILLAGE_RADIUS = 60
local AI_FORCE_NAME = "rogue-ai"
local VAULT_NAME = "fulgoran-ruin-vault"
local SALVO_MIN = 30
local SALVO_MAX = 120
local CORE_DECAY_TICKS = 36000
local GRACE_SECONDS = 15

local CORE_DROP_RATES = {
    ["aem-rogue-defender"] = { min = 1, max = 2 },
    ["aem-rogue-distractor"] = { min = 2, max = 4 },
    ["aem-rogue-destroyer"] = { min = 3, max = 6 }
}

local EMERGE_PROJECTILES = {
    "aem-rogue-defender-emerge",
    "aem-rogue-distractor-emerge",
    "aem-rogue-destroyer-emerge"
}

local DYNAMIC_UNLOCKS = {
    ["battery-mk2-equipment"] = "cyber-battery-mk2-equipment",
    ["battery-mk3-equipment"] = "cyber-battery-mk3-equipment",
    ["personal-roboport-mk2-equipment"] = "cyber-personal-roboport-mk2",
    ["energy-shield-mk2-equipment"] = "cyber-energy-shield-mk2"
}

local PLASMA_FLUIDS = {
    ["plasma"]            = true,
	["fusion-plasma"]	  = true,
    ["raw-arc-plasma"]    = true,
    ["deposition-plasma"] = true,
    ["smelting-plasma"]   = true,
    ["coronal-plasma"]    = true,
    ["antiproton"]        = true,
    ["ion-beam"]          = true,
    ["positron"]          = true,
	["unbihexium-nuclei"] = true,
    ["antihydrogen"]      = true
}

local QUALITY_NAMES = {}
for q, _ in pairs(prototypes.quality) do
    if q ~= "quality-unknown" then
        QUALITY_NAMES[#QUALITY_NAMES + 1] = q
    end
end

local function register_existing_entities(candidates)
    local set = {}
    local list = {}
    for _, name in ipairs(candidates) do
        if prototypes.entity[name] and not set[name] then
            set[name] = true
            list[#list + 1] = name
        end
    end
    return set, list
end

local function build_name_filters(name_lists)
    local seen = {}
    local filters = {}
    for _, list in ipairs(name_lists) do
        for _, name in ipairs(list) do
            if prototypes.entity[name] and not seen[name] then
                seen[name] = true
                filters[#filters + 1] = { filter = "name", name = name }
            end
        end
    end
    return filters
end

local VANILLA_PIPES, VANILLA_PIPE_NAMES = register_existing_entities({
    "pipe",
    "pipe-to-ground",
    "storage-tank",
    "pump",
    "thruster",
    "beryllium-thruster",
    "cryo-pipe",
    "cryo-underground-pipe"
})

local DANGEROUS_SOURCES, DANGEROUS_SOURCE_NAMES = register_existing_entities({
    "plasma-duct",
    "toroidal-storage-tank",
    "plasma-incinerator"
})

local CHEMICAL_THRUSTERS, CHEMICAL_THRUSTER_NAMES = register_existing_entities({
    "thruster",
    "beryllium-thruster"
})

local CORE_DROP_NAMES = {}
for name, _ in pairs(CORE_DROP_RATES) do
    if prototypes.entity[name] then
        CORE_DROP_NAMES[#CORE_DROP_NAMES + 1] = name
    end
end

local BUILT_FILTERS = build_name_filters({
    VANILLA_PIPE_NAMES,
    DANGEROUS_SOURCE_NAMES,
    CHEMICAL_THRUSTER_NAMES,
    { "toroidal-storage-tank" }
})

local REMOVED_FILTERS = build_name_filters({
    CHEMICAL_THRUSTER_NAMES,
    { "toroidal-storage-tank" }
})

local DIED_FILTERS = build_name_filters({
    CORE_DROP_NAMES,
    CHEMICAL_THRUSTER_NAMES,
    { "toroidal-storage-tank" }
})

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

local function has_plasma_fluid(entity)
    if entity.get_fluid_count() == 0 then
        return false
    end

    for i = 1, entity.fluids_count do
        local fluid = entity.get_fluid(i)
        if fluid and fluid.amount > 0 and PLASMA_FLUIDS[fluid.name] then
            return true
        end
    end

    return false
end

local function ensure_ai_force()
    if not game.forces[AI_FORCE_NAME] then
        local ai_force = game.create_force(AI_FORCE_NAME)
        ai_force.set_friend("player", false)
        game.forces["player"].set_friend(AI_FORCE_NAME, false)
    end
end

local function scan_existing_vaults()
    local surface = game.surfaces["fulgora"]
    if not surface then return end

    storage.vaults = storage.vaults or {}
    for _, vault in pairs(surface.find_entities_filtered{ name = VAULT_NAME }) do
        local id = vault.unit_number or script.register_on_object_destroyed(vault)
        storage.vaults[id] = vault
    end
end

local function sync_cybernetic_recipes(force)
    if force.technologies["cybernetics"] and force.technologies["cybernetics"].researched then
        for vanilla_tech, cyber_recipe in pairs(DYNAMIC_UNLOCKS) do
            if force.technologies[vanilla_tech] and force.technologies[vanilla_tech].researched then
                if force.recipes[cyber_recipe] then
                    force.recipes[cyber_recipe].enabled = true
                end
            end
        end
    end
end

local function migrate_toroidal_tanks()
    local migrated = {}
    if storage.toroidal_tanks then
        for _, pair in pairs(storage.toroidal_tanks) do
            if type(pair) == "table" and pair.tank and pair.tank.valid then
                local unit_number = pair.tank.unit_number
                if unit_number then
                    migrated[unit_number] = pair
                end
            elseif type(pair) == "table" and pair.eei and pair.eei.valid then
                pair.eei.destroy()
            end
        end
    end
    storage.toroidal_tanks = migrated
    storage.toroidal_tanks_migrated = true
end

local function index_all_existing_thrusters()
    storage.chemical_thrusters = storage.chemical_thrusters or {}

    if #CHEMICAL_THRUSTER_NAMES > 0 then
        for _, surface in pairs(game.surfaces) do
            local found = surface.find_entities_filtered{ name = CHEMICAL_THRUSTER_NAMES }
            for _, entity in pairs(found) do
                if not storage.chemical_thrusters[entity.unit_number] then
                    storage.chemical_thrusters[entity.unit_number] = {
                        entity = entity,
                        next_breach_tick = nil
                    }
                end
            end
        end
    end

    storage.thrusters_auto_indexed = true
end

local function get_pillaged_vaults(surface)
    local pillaged = {}

    for k, v in pairs(storage.vaults) do
        if v.valid then
            if surface.count_entities_filtered{
                position = v.position,
                radius = PILLAGE_RADIUS,
                type = "mining-drill",
                force = "player",
                limit = 1
            } > 0 then
                pillaged[#pillaged + 1] = v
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
                candidate_vaults[#candidate_vaults + 1] = vault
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
            position = { p.x + offset_x, p.y + offset_y + 4 },
            target = { p.x + offset_x, p.y + offset_y },
            force = AI_FORCE_NAME,
            source = spawn_vault
        }
    end

    game.forces["player"].print({ "message.drone-swarm-warning" })
    game.forces["player"].play_sound({ path = "drone-swarm-warning", volume_modifier = 0.8 })
    game.forces["player"].play_sound({ path = "aem-drone-alarm", volume_modifier = 1.0 })

    return true
end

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

local function check_pipe_meltdown(entity)
    local is_vanilla = VANILLA_PIPES[entity.name]
    local is_dangerous = DANGEROUS_SOURCES[entity.name]

    if not is_vanilla and not is_dangerous then return end

    if is_vanilla and has_plasma_fluid(entity) then
        trigger_meltdown(entity.surface, entity.position, entity)
        return
    end

    local search_names = is_vanilla and DANGEROUS_SOURCE_NAMES or VANILLA_PIPE_NAMES
    if #search_names == 0 then return end

    local box = entity.bounding_box
    local search_area = {
        { box.left_top.x - 0.5, box.left_top.y - 0.5 },
        { box.right_bottom.x + 0.5, box.right_bottom.y + 0.5 }
    }

    local neighbors = entity.surface.find_entities_filtered{
        area = search_area,
        name = search_names
    }

    for _, neighbor in pairs(neighbors) do
        if neighbor.valid and neighbor.unit_number ~= entity.unit_number then
            if is_vanilla then
                trigger_meltdown(entity.surface, entity.position, entity)
                return
            else
                trigger_meltdown(neighbor.surface, neighbor.position, neighbor)
                return
            end
        end
    end
end

local function on_any_entity_built(event)
    local entity = event.entity or event.created_entity
    if not entity or not entity.valid then return end

    check_pipe_meltdown(entity)
    if not entity.valid then return end

    if entity.name == "toroidal-storage-tank" then
        if not storage.toroidal_tanks_migrated then
            migrate_toroidal_tanks()
        end

        local drain = entity.surface.create_entity{
            name = "toroidal-power-drain",
            position = entity.position,
            force = entity.force
        }
        if drain and drain.valid then
            drain.power_production = 0
            drain.power_usage = 0
            storage.toroidal_tanks[entity.unit_number] = { tank = entity, eei = drain }
        end
    end

    if CHEMICAL_THRUSTERS[entity.name] then
        storage.chemical_thrusters = storage.chemical_thrusters or {}
        storage.chemical_thrusters[entity.unit_number] = {
            entity = entity,
            next_breach_tick = nil
        }
    end
end

local function cleanup_tracked_entity(entity)
    if entity.name == "toroidal-storage-tank" then
        if not storage.toroidal_tanks_migrated then
            migrate_toroidal_tanks()
        end

        local pair = storage.toroidal_tanks[entity.unit_number]
        if pair then
            if pair.eei and pair.eei.valid then
                pair.eei.destroy()
            end
            storage.toroidal_tanks[entity.unit_number] = nil
        end
    end

    if CHEMICAL_THRUSTERS[entity.name] and storage.chemical_thrusters then
        storage.chemical_thrusters[entity.unit_number] = nil
    end
end

local function on_any_entity_removed(event)
    local entity = event.entity
    if not entity or not entity.valid then return end

    cleanup_tracked_entity(entity)
end

local function on_any_entity_died(event)
    local dead_entity = event.entity
    if not dead_entity or not dead_entity.valid then return end

    cleanup_tracked_entity(dead_entity)

    if dead_entity.force.name == AI_FORCE_NAME and CORE_DROP_RATES[dead_entity.name] then
        local rates = CORE_DROP_RATES[dead_entity.name]
        local amount = math.random(rates.min, rates.max)

        local dropped_core = dead_entity.surface.create_entity{
            name = "item-on-ground",
            position = dead_entity.position,
            stack = { name = "fulgoran-ai-core", count = amount },
            force = "neutral"
        }

        if dropped_core and dropped_core.valid then
            local target_force = (event.force and event.force.name ~= AI_FORCE_NAME and event.force.name ~= "neutral")
                and event.force
                or game.forces["player"]

            dropped_core.order_deconstruction(target_force)

            storage.decaying_cores = storage.decaying_cores or {}
            storage.decaying_cores[#storage.decaying_cores + 1] = {
                entity = dropped_core,
                expire_tick = game.tick + CORE_DECAY_TICKS
            }
        end
    end
end

local function update_toroidal_tanks()
    if not storage.toroidal_tanks_migrated then
        migrate_toroidal_tanks()
    end

    if not storage.toroidal_tanks then return end

    for unit_number, pair in pairs(storage.toroidal_tanks) do
        local tank = pair.tank
        local eei = pair.eei

        if tank and tank.valid and eei and eei.valid then
            local plasma_count = 0
            local has_contaminant = false

            if tank.get_fluid_count() > 0 then
                for i = 1, tank.fluids_count do
                    local fluid = tank.get_fluid(i)
                    if fluid and fluid.amount > 0 then
                        if not PLASMA_FLUIDS[fluid.name] then
                            tank.clear_fluid_inside()
                            show_flying_text(
                                tank.surface,
                                tank.position,
                                "Foreign fluid vaporized!",
                                { r = 1, g = 0.2, b = 0.2 }
                            )
                            has_contaminant = true
                            plasma_count = 0
                            break
                        else
                            plasma_count = plasma_count + fluid.amount
                        end
                    end
                end
            end

            local max_plasma = 100000
            local plasma_ratio = math.min(1, plasma_count / max_plasma)
            local current_drain_watts = 5000000 * (plasma_ratio * plasma_ratio)
            eei.power_usage = current_drain_watts / 60

            if eei.energy == 0 and plasma_count > 0 and not has_contaminant then
                pair.breach_timer = (pair.breach_timer or 0) + 1
                local remaining = GRACE_SECONDS - pair.breach_timer

                if remaining >= 0 then
                    show_flying_text(
                        tank.surface,
                        tank.position,
                        "CONTAINMENT FAILING: " .. (remaining + 1) .. "s",
                        { r = 1, g = 0.3, b = 0.1 }
                    )
                else
                    local surface = tank.surface
                    local position = tank.position

                    storage.toroidal_tanks[unit_number] = nil
                    eei.destroy()

                    surface.create_entity{
                        name = "plasma-containment-breach",
                        position = position,
                        target = position,
                        speed = 1
                    }

                    if tank.valid then
                        tank.die()
                    end
                end
            else
                pair.breach_timer = 0
            end

        elseif eei and eei.valid then
            eei.destroy()
            storage.toroidal_tanks[unit_number] = nil

        else
            storage.toroidal_tanks[unit_number] = nil
        end
    end
end

local function update_chemical_thrusters(tick)
    if not storage.thrusters_auto_indexed then
        index_all_existing_thrusters()
    end

    if not storage.chemical_thrusters then return end

    for unit_number, data in pairs(storage.chemical_thrusters) do
        local thruster = data.entity or data

        if thruster and thruster.valid then
            if has_plasma_fluid(thruster) then
                if not data.entity then
                    data = { entity = thruster, next_breach_tick = nil }
                    storage.chemical_thrusters[unit_number] = data
                end

                if not data.next_breach_tick then
                    data.next_breach_tick = tick + math.random(360, 1080)
                elseif tick >= data.next_breach_tick then
                    data.next_breach_tick = tick + math.random(360, 1080)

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
end

script.on_init(function()
    storage.vaults = storage.vaults or {}
    storage.toroidal_tanks = storage.toroidal_tanks or {}
    storage.toroidal_tanks_migrated = true
    storage.chemical_thrusters = storage.chemical_thrusters or {}
    storage.thrusters_auto_indexed = true
    storage.deconstruct_queue = nil

    ensure_ai_force()
    scan_existing_vaults()

    for _, force in pairs(game.forces) do
        sync_cybernetic_recipes(force)
    end
end)

script.on_configuration_changed(function()
    storage.vaults = storage.vaults or {}
    storage.deconstruct_queue = nil

    ensure_ai_force()
    scan_existing_vaults()
    migrate_toroidal_tanks()
    index_all_existing_thrusters()

    for _, force in pairs(game.forces) do
        sync_cybernetic_recipes(force)
    end
end)

script.on_event(defines.events.on_chunk_generated, function(event)
    if event.surface.name == "fulgora" then
        storage.vaults = storage.vaults or {}
        for _, vault in pairs(event.surface.find_entities_filtered{ name = VAULT_NAME, area = event.area }) do
            storage.vaults[vault.unit_number or script.register_on_object_destroyed(vault)] = vault
        end
    end
end)

script.on_event(defines.events.on_research_finished, function(event)
    sync_cybernetic_recipes(event.research.force)
end)

script.on_event(defines.events.on_trigger_created_entity, function(event)
    local bot = event.entity
    local vault = event.source

    if bot and bot.valid and bot.type == "combat-robot" then
        bot.force = AI_FORCE_NAME

        if vault and vault.valid then
            bot.combat_robot_owner = vault
        end
    end
end)

local build_events = {
    defines.events.on_built_entity,
    defines.events.on_robot_built_entity,
    defines.events.script_raised_built,
    defines.events.script_raised_revive
}

if defines.events.on_space_platform_built_entity then
    build_events[#build_events + 1] = defines.events.on_space_platform_built_entity
end

local built_event_filters = #BUILT_FILTERS > 0 and BUILT_FILTERS or nil
for _, e in ipairs(build_events) do
    script.on_event(e, on_any_entity_built, built_event_filters)
end

local remove_events = {
    defines.events.on_player_mined_entity,
    defines.events.on_robot_mined_entity,
    defines.events.script_raised_destroy
}

if defines.events.on_space_platform_mined_entity then
    remove_events[#remove_events + 1] = defines.events.on_space_platform_mined_entity
end

local removed_event_filters = #REMOVED_FILTERS > 0 and REMOVED_FILTERS or nil
for _, e in ipairs(remove_events) do
    script.on_event(e, on_any_entity_removed, removed_event_filters)
end

local died_event_filters = #DIED_FILTERS > 0 and DIED_FILTERS or nil
script.on_event(defines.events.on_entity_died, on_any_entity_died, died_event_filters)

script.on_nth_tick(60, function(event)
    update_toroidal_tanks()
    update_chemical_thrusters(event.tick)
end)

script.on_nth_tick(300, function(event)
    local cores = storage.decaying_cores
    if not cores then return end

    local i = 1
    local n = #cores
    while i <= n do
        local core_data = cores[i]
        local remove = false

        if core_data.entity and core_data.entity.valid then
            if event.tick >= core_data.expire_tick then
                core_data.entity.destroy()
                remove = true
            end
        else
            remove = true
        end

        if remove then
            cores[i] = cores[n]
            cores[n] = nil
            n = n - 1
        else
            i = i + 1
        end
    end
end)

script.on_nth_tick(WAVE_CHECK_INTERVAL, function()
    local surface = game.surfaces["fulgora"]
    if not surface or not storage.vaults then return end

    local stats = game.forces.player.get_item_production_statistics(surface)
    local total_scrap = 0

    for i = 1, #QUALITY_NAMES do
        total_scrap = total_scrap + stats.get_input_count({ name = "scrap", quality = QUALITY_NAMES[i] })
    end

    storage.last_scrap = storage.last_scrap or total_scrap
    local delta = total_scrap - storage.last_scrap

    if delta >= GLOBAL_SCRAP_THRESHOLD then
        storage.last_scrap = total_scrap
        spawn_drone_wave(surface)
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
        if player then player.print("A distant vault has been reinforced...", { r = 1, g = 0.2, b = 0.2 }) end
    end
end)