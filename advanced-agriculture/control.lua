script.on_event(defines.events.on_chunk_generated, function(event)
    local surface = event.surface
    
    if surface.name ~= "gleba" then return end

    local stones = surface.find_entities_filtered{
        area = event.area,
        name = "stone"
    }

    if #stones > 0 then
        local spawned_count = 0
        
        for _, stone in pairs(stones) do
            if math.random() < 0.05 then
                local valid_pos = surface.find_non_colliding_position("stone-stromatolite", stone.position, 5, 0.5)
                
                if valid_pos then
                    surface.create_entity{
                        name = "stone-stromatolite", 
                        position = valid_pos,
                        force = "neutral"
                    }
                    spawned_count = spawned_count + 1
                end
            end
        end
    end
end)


-- ============================================================================
-- INITIALIZE GLOBAL STORAGE
-- ============================================================================
local function init_storage()
    storage.artillery_dots = storage.artillery_dots or {}
end

-- ============================================================================
-- 1. SETUP & DIPLOMACY
-- ============================================================================
local function setup_factions()
    local infected_force = game.forces["infected_swarm"]
    if not infected_force then
        infected_force = game.create_force("infected_swarm")
    end

    local player_force = game.forces["player"]
    local enemy_force = game.forces["enemy"]

    if infected_force and enemy_force then
        infected_force.set_cease_fire("enemy", false)
        infected_force.set_friend("enemy", false)
        
        enemy_force.set_cease_fire("infected_swarm", false)
        enemy_force.set_friend("infected_swarm", false)
    end

    if infected_force and player_force then
        infected_force.set_cease_fire("player", true)
    end

    storage.infected_entities = storage.infected_entities or {}
end

script.on_init(setup_factions)
script.on_configuration_changed(setup_factions)


-- ============================================================================
-- 2. THE PLAGUE WEAPONS IMPACT
-- ============================================================================
script.on_event(defines.events.on_script_trigger_effect, function(event)
    if event.effect_id == "plague-capsule-blast" or event.effect_id == "plague-missile-blast" then
        local surface = game.surfaces[event.surface_index]
        local position = event.target_position
        
        local blast_radius = 15
        if event.effect_id == "plague-missile-blast" then
            blast_radius = 8
        end
        
        local targets = surface.find_entities_filtered{
            position = position, 
            radius = blast_radius, 
            force = "enemy"
        }

        storage.infected_entities = storage.infected_entities or {}

        for _, entity in pairs(targets) do
            if entity.valid and (entity.type == "unit" or entity.type == "unit-spawner" or entity.type == "turret") then
                
                entity.force = game.forces["infected_swarm"]
                
                table.insert(storage.infected_entities, {
                    unit = entity,
                    ticks_left = 1200
                })

                if entity.type == "unit-spawner" then
                    local spawn_pos = entity.position
                    
                    for i = 1, 15 do
                        local pos = surface.find_non_colliding_position("small-wriggler-pentapod", spawn_pos, 10, 1)
                        if pos then
                            surface.create_entity{name = "small-wriggler-pentapod", position = pos, force = "infected_swarm"}
                        end
                    end

                    for i = 1, 5 do
                        local pos = surface.find_non_colliding_position("medium-wriggler-pentapod", spawn_pos, 10, 1)
                        if pos then
                            surface.create_entity{name = "medium-wriggler-pentapod", position = pos, force = "infected_swarm"}
                        end
                    end
                end

            end
        end
    end
end)


-- ============================================================================
-- 3. THE POISON DAMAGE-OVER-TIME (DOT)
-- ============================================================================
script.on_nth_tick(30, function(event)
    if not storage.infected_entities then return end

    for i = #storage.infected_entities, 1, -1 do
        local data = storage.infected_entities[i]
        local unit = data.unit
        if unit and unit.valid then
            unit.damage(42, game.forces.player, "poison")
            
            -- Subtract 30 to match the on_nth_tick(30) interval
            data.ticks_left = data.ticks_left - 30 
            
            if data.ticks_left <= 0 then
                table.remove(storage.infected_entities, i)
            end
        else
            table.remove(storage.infected_entities, i)
        end
    end
end)


-- ==============================================================================
-- 1. CONFIGURATION & CONSTANTS
-- ==============================================================================

local AGGRESSION_CHECK_INTERVAL = 600
local BIOMASS_AGGRESSION_THRESHOLD = 100000        
local SWARM_ATTACK_COOLDOWN = 32000              
local SPAWN_DISTANCE_MIN = 350                   
local SPAWN_DISTANCE_MAX = 600
local CLEARANCE_RADIUS = 100                     

local SWARM_CATEGORIES = {
    {base_name = "wriggler-pentapod", min = 100, max = 150},
    {base_name = "strafer-pentapod",  min = 20,  max = 25},
    {base_name = "stomper-pentapod",  min = 5,   max = 12}
}

-- ==============================================================================
-- 2. HELPER FUNCTIONS: SWARM LOGIC
-- ==============================================================================

local function trigger_biomass_swarm_attack(force, target_surface)
    local base_anchors = {}
    
    local entities = target_surface.find_entities_filtered({
        name = {"biochamber", "agricultural-tower", "bioincubator", "biochemical-reactor"}, 
        force = force
    })
    
    for _, entity in pairs(entities) do
        if entity.status == defines.entity_status.working then
            table.insert(base_anchors, entity)
        end
    end

    if #base_anchors == 0 then return end
    
    local anchor = base_anchors[math.random(#base_anchors)]
    local surface = anchor.surface

    local swarm_center = nil
    local max_attempts = 15

    for attempt = 1, max_attempts do
        local angle = math.random() * 2 * math.pi
        local distance = math.random(SPAWN_DISTANCE_MIN, SPAWN_DISTANCE_MAX) + (attempt * 30)
        
        local test_pos = {
            x = anchor.position.x + (math.cos(angle) * distance),
            y = anchor.position.y + (math.sin(angle) * distance)
        }

        local check_area = {
            {test_pos.x - CLEARANCE_RADIUS, test_pos.y - CLEARANCE_RADIUS},
            {test_pos.x + CLEARANCE_RADIUS, test_pos.y + CLEARANCE_RADIUS}
        }

        local player_entities_nearby = surface.count_entities_filtered({
            area = check_area,
            force = force,
            limit = 1
        })

        if player_entities_nearby == 0 then
            swarm_center = test_pos
            break
        end
    end

    if not swarm_center then
        local backup_angle = math.random() * 2 * math.pi
        local backup_dist = SPAWN_DISTANCE_MAX + 300
        swarm_center = {
            x = anchor.position.x + (math.cos(backup_angle) * backup_dist),
            y = anchor.position.y + (math.sin(backup_angle) * backup_dist)
        }
    end

    local units_spawned = 0

    for _, category in pairs(SWARM_CATEGORIES) do
        local count = math.random(category.min, category.max)
        
        for i = 1, count do
            local roll = math.random(1, 100)
            local prefix
            
            if roll <= 40 then
                prefix = "small-"        
            elseif roll <= 70 then
                prefix = "medium-"       
            else
                prefix = "big-"            
            end
            
            local unit_name = prefix .. category.base_name

            local search_pos = {
                x = swarm_center.x + math.random(-30, 30),
                y = swarm_center.y + math.random(-30, 30)
            }

            local spawn_pos = surface.find_non_colliding_position(unit_name, search_pos, 40, 2)
            
            if spawn_pos then
                local unit = surface.create_entity({
                    name = unit_name,
                    position = spawn_pos,
                    force = "enemy"
                })
                
                if unit then
                    local solo_group = surface.create_unit_group({
                        position = spawn_pos,
                        force = unit.force
                    })
                    
                    if solo_group then
                        solo_group.add_member(unit)
                        solo_group.set_command({
                            type = defines.command.attack_area,
                            destination = anchor.position,
                            radius = 32,
                            distraction = defines.distraction.by_enemy
                        })
                        solo_group.start_moving()
                        
                        units_spawned = units_spawned + 1
                    end
                end
            end
        end
    end

    -- ==========================================================
    -- RADAR REVEAL & WARNING MESSAGE
    -- ==========================================================
if units_spawned > 0 then
        local reveal_radius = 64 
        local chart_box = {
            left_top = {x = swarm_center.x - reveal_radius, y = swarm_center.y - reveal_radius},
            right_bottom = {x = swarm_center.x + reveal_radius, y = swarm_center.y + reveal_radius}
        }
        
        force.chart(surface, chart_box)
        
        game.forces["player"].print({"message.biomass-swarm-warning"})
    
        -- Play the spoken warning
        game.forces["player"].play_sound({path = "biomass-swarm-warning", volume_modifier = 1.0})
    
        -- Play the blaring alarm underneath it
        game.forces["player"].play_sound({path = "drone-alarm", volume_modifier = 0.85})
    
        return true
    end
end

-- ==============================================================================
-- 3. EVENT HANDLERS (BIOMASS TRACKER)
-- ==============================================================================

script.on_nth_tick(AGGRESSION_CHECK_INTERVAL, function(event)
    local gleba_surface = game.surfaces["gleba"]
    if not gleba_surface then return end 

    storage.biomass_baseline = storage.biomass_baseline or {}
    storage.swarm_cooldowns = storage.swarm_cooldowns or {}

    for _, force in pairs(game.forces) do
        local fluid_stats = force.get_fluid_production_statistics(gleba_surface)
        
        if fluid_stats then
            local biomass_total = fluid_stats.get_input_count("biomass")
            
            if not storage.biomass_baseline[force.name] then
                storage.biomass_baseline[force.name] = biomass_total
            end
            
            local generated_since_last_check = biomass_total - storage.biomass_baseline[force.name]
            
            if generated_since_last_check >= BIOMASS_AGGRESSION_THRESHOLD then
                storage.biomass_baseline[force.name] = biomass_total
                
                local last_attack_tick = storage.swarm_cooldowns[force.name] or 0
                
                if event.tick >= (last_attack_tick + SWARM_ATTACK_COOLDOWN) then
                    storage.swarm_cooldowns[force.name] = event.tick
                    trigger_biomass_swarm_attack(force, gleba_surface)
                end
            end
        end
    end
end)
-- ==============================================================================
-- 4. PENTAPOD HARVESTING (TICK-SPREADING & DECAY)
-- ==============================================================================

local stomper_shell_map = {
    ["small-stomper-pentapod"] = "small-stomper-shell",
    ["medium-stomper-pentapod"] = "medium-stomper-shell",
    ["big-stomper-pentapod"] = "big-stomper-shell"
}

local STOMPER_DEATH_FILTERS = {
    {filter = "name", name = "small-stomper-pentapod"},
    {filter = "name", name = "medium-stomper-pentapod"},
    {filter = "name", name = "big-stomper-pentapod"}
}

script.on_event(defines.events.on_entity_died, function(event)
    local entity = event.entity
    local shell_name = stomper_shell_map[entity.name]   
    
    if shell_name then
        local surface = entity.surface
        local position = entity.position
        local killer_force = event.force or game.forces["player"]

        local spawned_shell = surface.create_entity{
            name = shell_name,
            position = position,
            force = "neutral"
        }
        
        if spawned_shell and spawned_shell.valid then
            storage.decaying_shells = storage.decaying_shells or {}
            table.insert(storage.decaying_shells, {
                entity = spawned_shell,
                expire_tick = game.tick + 36000
            })
            
            storage.deconstruct_queue = storage.deconstruct_queue or {}
            table.insert(storage.deconstruct_queue, {
                entity = spawned_shell,
                force = killer_force
            })
        end
    end
end, STOMPER_DEATH_FILTERS)