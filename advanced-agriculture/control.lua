-- ============================================================================
-- CONFIGURATION & CONSTANTS
-- ============================================================================

local AGGRESSION_CHECK_INTERVAL    = 600
local BIOMASS_AGGRESSION_THRESHOLD = 100000
local SWARM_ATTACK_COOLDOWN        = 32000
local SPAWN_DISTANCE_MIN           = 350
local SPAWN_DISTANCE_MAX           = 600
local CLEARANCE_RADIUS             = 100
local SHELL_DECAY_TICKS            = 36000

local PLAGUE_TARGET_TYPES = {
    "unit",
    "spider-unit",
    "unit-spawner",
    "turret"
}

local ANCHOR_ENTITY_NAMES = {
    "biochamber",
    "agricultural-tower",
    "bioincubator",
    "biochemical-reactor"
}

local SWARM_CATEGORIES = {
    {base_name = "wriggler-pentapod", min = 100, max = 150},
    {base_name = "strafer-pentapod",  min = 20,  max = 25},
    {base_name = "stomper-pentapod",  min = 5,   max = 12}
}

local STOMPER_SHELL_MAP = {
    ["small-stomper-pentapod"]  = "small-stomper-shell",
    ["medium-stomper-pentapod"] = "medium-stomper-shell",
    ["big-stomper-pentapod"]    = "big-stomper-shell"
}

local STOMPER_DEATH_FILTERS = {}
for entity_name in pairs(STOMPER_SHELL_MAP) do
    STOMPER_DEATH_FILTERS[#STOMPER_DEATH_FILTERS + 1] = {filter = "name", name = entity_name}
end


-- ============================================================================
-- 1. GLEBA CHUNK GENERATION (STONE STROMATOLITES)
-- ============================================================================

script.on_event(defines.events.on_chunk_generated, function(event)
    local surface = event.surface
    if surface.name ~= "gleba" then return end

    local stones = surface.find_entities_filtered({
        area = event.area,
        name = "stone"
    })

    for i = 1, #stones do
        if math.random() < 0.05 then
            local valid_pos = surface.find_non_colliding_position("stone-stromatolite", stones[i].position, 5, 0.5)
            if valid_pos then
                surface.create_entity({
                    name = "stone-stromatolite",
                    position = valid_pos,
                    force = "neutral"
                })
            end
        end
    end
end)


-- ============================================================================
-- 2. SETUP, STORAGE & DIPLOMACY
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
    storage.biomass_baseline  = storage.biomass_baseline or {}
    storage.swarm_cooldowns   = storage.swarm_cooldowns or {}
    storage.decaying_shells   = storage.decaying_shells or {}

    -- Clean up legacy unused tables from earlier versions
    storage.deconstruct_queue = nil
    storage.artillery_dots    = nil
end

script.on_init(setup_factions)
script.on_configuration_changed(setup_factions)


-- ============================================================================
-- 3. PLAGUE WEAPONS IMPACT
-- ============================================================================

script.on_event(defines.events.on_script_trigger_effect, function(event)
    local effect_id = event.effect_id
    if effect_id ~= "plague-capsule-blast" and effect_id ~= "plague-missile-blast" then
        return
    end

    local surface = game.surfaces[event.surface_index]
    local position = event.target_position or (event.target_entity and event.target_entity.position)
    local infected_force = game.forces["infected_swarm"]
    if not (surface and position and infected_force) then return end

    local blast_radius = (effect_id == "plague-missile-blast") and 8 or 15

    -- C++-level filtering by type and force
    local targets = surface.find_entities_filtered({
        position = position,
        radius = blast_radius,
        force = "enemy",
        type = PLAGUE_TARGET_TYPES
    })

    local infected = storage.infected_entities
    if not infected then
        infected = {}
        storage.infected_entities = infected
    end
    local infected_count = #infected

    for i = 1, #targets do
        local entity = targets[i]
        if entity.valid then
            entity.force = infected_force

            infected_count = infected_count + 1
            infected[infected_count] = {
                unit = entity,
                ticks_left = 1200
            }

            if entity.type == "unit-spawner" then
                local spawn_pos = entity.position

                for _ = 1, 15 do
                    local pos = surface.find_non_colliding_position("small-wriggler-pentapod", spawn_pos, 10, 1)
                    if pos then
                        surface.create_entity({
                            name = "small-wriggler-pentapod",
                            position = pos,
                            force = infected_force
                        })
                    end
                end

                for _ = 1, 5 do
                    local pos = surface.find_non_colliding_position("medium-wriggler-pentapod", spawn_pos, 10, 1)
                    if pos then
                        surface.create_entity({
                            name = "medium-wriggler-pentapod",
                            position = pos,
                            force = infected_force
                        })
                    end
                end
            end
        end
    end
end)


-- ============================================================================
-- 4. POISON DAMAGE-OVER-TIME (SWAP-AND-POP)
-- ============================================================================

script.on_nth_tick(30, function()
    local infected = storage.infected_entities
    if not infected then return end

    local count = #infected
    if count == 0 then return end

    local player_force = game.forces.player
    if not player_force then return end

    local i = 1
    while i <= count do
        local data = infected[i]
        local unit = data.unit

        if unit and unit.valid then
            unit.damage(42, player_force, "poison")
            data.ticks_left = data.ticks_left - 30

            if data.ticks_left <= 0 or not unit.valid then
                infected[i] = infected[count]
                infected[count] = nil
                count = count - 1
            else
                i = i + 1
            end
        else
            infected[i] = infected[count]
            infected[count] = nil
            count = count - 1
        end
    end
end)


-- ============================================================================
-- 5. BIOMASS SWARM LOGIC (DIRECT COMMANDABLE — NO UNIT GROUPS)
-- ============================================================================

local function trigger_biomass_swarm_attack(force, target_surface)
    local entities = target_surface.find_entities_filtered({
        name = ANCHOR_ENTITY_NAMES,
        force = force
    })

    local base_anchors = {}
    local anchor_count = 0
    for i = 1, #entities do
        local entity = entities[i]
        if entity.status == defines.entity_status.working then
            anchor_count = anchor_count + 1
            base_anchors[anchor_count] = entity
        end
    end

    if anchor_count == 0 then return false end

    local anchor = base_anchors[math.random(anchor_count)]
    local anchor_pos = anchor.position
    local surface = anchor.surface

    local swarm_center = nil
    local max_attempts = 15

    for attempt = 1, max_attempts do
        local angle = math.random() * 2 * math.pi
        local distance = math.random(SPAWN_DISTANCE_MIN, SPAWN_DISTANCE_MAX) + (attempt * 30)

        local test_pos = {
            x = anchor_pos.x + (math.cos(angle) * distance),
            y = anchor_pos.y + (math.sin(angle) * distance)
        }

        local player_entities_nearby = surface.count_entities_filtered({
            area = {
                {test_pos.x - CLEARANCE_RADIUS, test_pos.y - CLEARANCE_RADIUS},
                {test_pos.x + CLEARANCE_RADIUS, test_pos.y + CLEARANCE_RADIUS}
            },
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
            x = anchor_pos.x + (math.cos(backup_angle) * backup_dist),
            y = anchor_pos.y + (math.sin(backup_angle) * backup_dist)
        }
    end

    local attack_command = {
        type = defines.command.attack_area,
        destination = anchor_pos,
        radius = 32,
        distraction = defines.distraction.by_enemy
    }

    local units_spawned = 0

    for c = 1, #SWARM_CATEGORIES do
        local category = SWARM_CATEGORIES[c]
        local count = math.random(category.min, category.max)

        for _ = 1, count do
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

                if unit and unit.valid and unit.commandable then
                    unit.commandable.set_command(attack_command)
                    units_spawned = units_spawned + 1
                end
            end
        end
    end

    if units_spawned > 0 then
        local reveal_radius = 64
        force.chart(surface, {
            left_top     = {x = swarm_center.x - reveal_radius, y = swarm_center.y - reveal_radius},
            right_bottom = {x = swarm_center.x + reveal_radius, y = swarm_center.y + reveal_radius}
        })

        force.print({"message.biomass-swarm-warning"})
        force.play_sound({path = "biomass-swarm-warning", volume_modifier = 1.0})
        force.play_sound({path = "drone-alarm", volume_modifier = 0.85})

        return true
    end

    return false
end


-- ============================================================================
-- 6. PERIODIC MAINTENANCE (BIOMASS TRACKER & STOMPER SHELL DECAY)
-- ============================================================================

local function process_decaying_shells(current_tick)
    local shells = storage.decaying_shells
    if not shells then return end

    local count = #shells
    if count == 0 then return end

    local i = 1
    while i <= count do
        local entry = shells[i]
        local shell = entry.entity

        if not (shell and shell.valid) then
            shells[i] = shells[count]
            shells[count] = nil
            count = count - 1
        elseif current_tick >= entry.expire_tick then
            shell.destroy()
            shells[i] = shells[count]
            shells[count] = nil
            count = count - 1
        else
            i = i + 1
        end
    end
end

script.on_nth_tick(AGGRESSION_CHECK_INTERVAL, function(event)
    -- 1. Clean up expired or already-mined stomper shells
    process_decaying_shells(event.tick)

    -- 2. Check biomass production for active player forces only
    local gleba_surface = game.surfaces["gleba"]
    if not gleba_surface then return end

    local baselines = storage.biomass_baseline
    if not baselines then
        baselines = {}
        storage.biomass_baseline = baselines
    end

    local cooldowns = storage.swarm_cooldowns
    if not cooldowns then
        cooldowns = {}
        storage.swarm_cooldowns = cooldowns
    end

    local checked_forces = {}
    for _, player in pairs(game.players) do
        local force = player.force
        if not checked_forces[force.index] then
            checked_forces[force.index] = true

            local fluid_stats = force.get_fluid_production_statistics(gleba_surface)
            if fluid_stats then
                local biomass_total = fluid_stats.get_input_count("biomass")
                local force_name = force.name

                if not baselines[force_name] then
                    baselines[force_name] = biomass_total
                end

                if (biomass_total - baselines[force_name]) >= BIOMASS_AGGRESSION_THRESHOLD then
                    baselines[force_name] = biomass_total

                    local last_attack_tick = cooldowns[force_name] or 0
                    if event.tick >= (last_attack_tick + SWARM_ATTACK_COOLDOWN) then
                        cooldowns[force_name] = event.tick
                        trigger_biomass_swarm_attack(force, gleba_surface)
                    end
                end
            end
        end
    end
end)


-- ============================================================================
-- 7. PENTAPOD HARVESTING (NATIVE DECONSTRUCTION & DECAY REGISTRATION)
-- ============================================================================

local function on_stomper_died(event)
    local entity = event.entity
    local shell_name = STOMPER_SHELL_MAP[entity.name]
    if not shell_name then return end

    local spawned_shell = entity.surface.create_entity({
        name = shell_name,
        position = entity.position,
        force = "neutral"
    })

    if spawned_shell and spawned_shell.valid then
        local decon_force = (event.force and #event.force.players > 0) and event.force or game.forces["player"]
        if decon_force then
            spawned_shell.order_deconstruction(decon_force)
        end

        local shells = storage.decaying_shells
        if not shells then
            shells = {}
            storage.decaying_shells = shells
        end
        shells[#shells + 1] = {
            entity = spawned_shell,
            expire_tick = event.tick + SHELL_DECAY_TICKS
        }
    end
end

script.on_event(defines.events.on_entity_died, on_stomper_died, STOMPER_DEATH_FILTERS)

-- ============================================================================
-- 8. CONSOLE COMMAND: MANUAL SWARM TRIGGER (/trigger_swarm)
-- ============================================================================

commands.add_command(
    "trigger_swarm",
    "Spawns a biomass pentapod swarm wave targeting an active bio-building on your current surface.",
    function(command)
        local player = command.player_index and game.get_player(command.player_index)
        if player and not player.admin then
            player.print("Only admins can run /trigger_swarm.")
            return
        end

        local force = player and player.force or game.forces["player"]
        local surface = player and player.surface or game.surfaces["gleba"]
        if not (force and surface) then return end

        local spawned = trigger_biomass_swarm_attack(force, surface)
        if not spawned then
            local msg = "Swarm aborted: no active Biochamber, Agricultural Tower, Bioincubator, or Biochemical Reactor found on " .. surface.name .. "."
            if player then
                player.print(msg)
            else
                game.print(msg)
            end
        end
    end
)