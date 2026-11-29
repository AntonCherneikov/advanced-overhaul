-- ==============================================================================
-- INITIALIZATION & SETUP
-- ==============================================================================
local function init_storage()
    storage.pending_strikes = storage.pending_strikes or {}
    
    if not game.forces["plague_frenzy"] then
        game.create_force("plague_frenzy")
    end
    
    local frenzy = game.forces["plague_frenzy"]
    local enemy = game.forces["enemy"]
    
    frenzy.set_cease_fire("enemy", false)
    enemy.set_cease_fire("plague_frenzy", false)
    frenzy.set_friend("enemy", false)
    enemy.set_friend("plague_frenzy", false)
end

script.on_init(init_storage)
script.on_configuration_changed(init_storage)


-- ==============================================================================
-- HELPER FUNCTIONS
-- ==============================================================================
local function execute_emp_blackout(surface, pos, force, inner_r, outer_r, current_tick, full_emp_visuals)
    local targets = surface.find_entities_filtered({position = pos, radius = outer_r})
    local valid_enemies = {}
    local blackout_machines = {}

    for _, target in pairs(targets) do
        if target.valid and target.health then
            local dist_sq = (target.position.x - pos.x)^2 + (target.position.y - pos.y)^2
            
            if target.type == "logistic-robot" or target.type == "construction-robot" then
                target.die(force)
                
            elseif full_emp_visuals and (target.type == "unit" or target.type == "character") and target.force.name ~= force.name then
                if dist_sq <= (inner_r * inner_r) then
                    table.insert(valid_enemies, target)
                end
                
            elseif target.force.name ~= "neutral" and target.type ~= "unit" and target.type ~= "character" then
                target.active = false
                if target.energy then target.energy = 0 end
                table.insert(blackout_machines, target)
            end
        end
    end

    if full_emp_visuals then
        if #valid_enemies > 0 then
            local last_pos = {x = pos.x, y = pos.y - 15}
            for _, enemy in ipairs(valid_enemies) do
                surface.create_entity({name = "electric-beam", position = last_pos, source_position = last_pos, target_position = enemy.position, duration = 30})
                enemy.damage(2500, force, "electric")
                if enemy.valid and (enemy.type == "unit" or enemy.type == "character") then
                    surface.create_entity({name = "slowdown-sticker", position = enemy.position, target = enemy})
                end
                if enemy.valid then last_pos = enemy.position end
            end
        end

        local storm_duration = 720
        local num_strikes = math.floor(120 * (inner_r / 35)) 
        for j = 1, num_strikes do
            local delay = math.random(0, storm_duration)
            local r = math.random(0, inner_r)
            local theta = math.random() * 2 * math.pi
            table.insert(storage.pending_strikes, {
                tick_to_execute = current_tick + delay,
                strike_type = "storm_lightning",
                target = {x = pos.x + (r * math.cos(theta)), y = pos.y + (r * math.sin(theta))},
                surface = surface,
                force = force
            })
        end
    end

    if #blackout_machines > 0 then
        table.insert(storage.pending_strikes, {
            tick_to_execute = current_tick + 3600,
            strike_type = "end_blackout",
            machines = blackout_machines,
            surface = surface
        })
    end
end


-- ==============================================================================
-- REMOTE FIRING LOGIC
-- ==============================================================================
script.on_event(defines.events.on_player_selected_area, function(event)
    local item = event.item
    if not item or not string.find(item, "-remote") then return end
    
    local strike_type = string.gsub(item, "-remote", "")
    local player = game.players[event.player_index]
    local surface = event.surface 
    
    if surface.platform then
        player.print("Orbital strikes can only be called down on planetary surfaces.")
        return
    end

    local payload_name = strike_type .. "-payload"
    local payload_found = false
    local firing_platform_name = ""

    -- Search for the Space Platform orbiting this planet
    for _, platform in pairs(player.force.platforms) do
        if platform.space_location and platform.space_location.name == surface.name then
            local platform_surface = platform.surface
            if platform_surface then
                
                -- Find all Orbital Weapons Bays on this specific platform
                local bays = platform_surface.find_entities_filtered({
                    name = "orbital-weapons-bay",
                    force = player.force
                })

                -- Loop through the bays to see if any have the ammo we need
                for _, bay in pairs(bays) do
                    local inventory = bay.get_inventory(defines.inventory.chest)
                    if inventory and inventory.get_item_count(payload_name) > 0 then
                        -- Ammo found! Consume 1 payload
                        inventory.remove({name = payload_name, count = 1})
                        payload_found = true
                        firing_platform_name = platform.name
                        
                        -- QUEUE THE VISUAL LAUNCH (120 ticks = 2 seconds)
                        table.insert(storage.pending_strikes, {
                            tick_to_execute = game.tick + 120,
                            strike_type = "visual_launch",
                            target = bay.position, 
                            surface = platform_surface,
                            force = bay.force
                        })
                        
                        break -- Stop checking bays
                    end
                end
            end
            
            if payload_found then
                break -- We have our payload, stop checking platforms
            end
        end
    end

    if payload_found then
        local center_x = (event.area.left_top.x + event.area.right_bottom.x) / 2
        local center_y = (event.area.left_top.y + event.area.right_bottom.y) / 2
        
        local delay = settings.global["orbital-strike-standard-delay"].value * 60
        if strike_type == "tungsten" then 
            delay = settings.global["orbital-strike-kinetic-delay"].value * 60
        elseif strike_type == "orbital-laser" then
            delay = settings.global["orbital-strike-laser-delay"].value * 60
        end 

        table.insert(storage.pending_strikes, {
            tick_to_execute = game.tick + delay,
            strike_type = strike_type,
            target = {x = center_x, y = center_y},
            surface = surface,
            force = player.force
        })
        
        local display_name = strike_type:gsub("-", " "):gsub("^%l", string.upper)
        player.print({"orbital-message.strike-inbound", display_name, delay / 60, firing_platform_name})
    else
        local display_name = strike_type:gsub("-", " "):gsub("^%l", string.upper)
        player.print("Strike Aborted: No " .. display_name .. " payloads available in any Orbital Weapons Bay above " .. surface.name .. "!")
    end
end)


-- ==============================================================================
-- ORBITAL STRIKE EXECUTION LOOP
-- ==============================================================================
script.on_event(defines.events.on_tick, function(event)
    if #storage.pending_strikes == 0 then return end

    for i = #storage.pending_strikes, 1, -1 do
        local strike = storage.pending_strikes[i]
        
        if event.tick >= strike.tick_to_execute then
            local pos = strike.target
            local surface = strike.surface
            local s_type = strike.strike_type
            
            if surface and surface.valid then
                
                -- =======================================================
                -- VISUAL MISSILE LAUNCH (Platform Side)
                -- =======================================================
                if s_type == "visual_launch" then
                    local start_pos = strike.target
                    local space_target = {x = start_pos.x, y = start_pos.y - 150}

                    surface.create_entity({
                        name = "orbital-blast-off-missile",
                        position = start_pos,
                        target = space_target,
                        force = strike.force,
                        speed = 0.1 
                    })

                    surface.create_entity({name = "explosion", position = start_pos})
                    
                -- =======================================================
                -- ORBITAL LASER
                -- =======================================================
                elseif s_type == "orbital-laser" then
                    
                    if prototypes.entity["custom-ion-explosion"] then
                        surface.create_entity({name = "custom-ion-explosion", position = pos})
                        for w = 1, 12 do
                            local r = math.random(5, 20)
                            local theta = math.random() * 2 * math.pi
                            local blast_pos = {x = pos.x + (r * math.cos(theta)), y = pos.y + (r * math.sin(theta))}
                            surface.create_entity({name = "custom-ion-explosion", position = blast_pos})
                        end
                    end
                    
                    if prototypes.entity["huge-scorchmark"] then
                        surface.create_entity({name = "huge-scorchmark", position = pos})
                        for w = 1, 8 do
                            local r = math.random(5, 15)
                            local theta = math.random() * 2 * math.pi
                            surface.create_entity({name = "huge-scorchmark", position = {x = pos.x + (r * math.cos(theta)), y = pos.y + (r * math.sin(theta))}})
                        end
                    end
                    
                    if prototypes.entity["custom-ion-beam-visual"] then
                        surface.create_entity({name = "custom-ion-beam-visual", position = pos})
                        for w = 1, 8 do
                            local offset_pos = {x = pos.x + math.random(-4, 4), y = pos.y + math.random(-4, 4)}
                            surface.create_entity({name = "custom-ion-beam-visual", position = offset_pos})
                        end
                    end

                    local targets = surface.find_entities_filtered({position = pos, radius = 50})
                    for _, target in pairs(targets) do
                        if target.valid and target.health then
                            target.damage(100000, strike.force, "laser")
                        end
                    end
                    
                    table.insert(storage.pending_strikes, {
                        tick_to_execute = event.tick + 10,
                        strike_type = "trigger_emp_effect", target = pos, inner_r = 60, outer_r = 100, surface = surface, force = strike.force, full_emp_visuals = false
                    })

            -- =======================================================
                -- NUCLEAR STRIKE
                -- =======================================================
                elseif s_type == "nuclear" then
                    surface.create_entity({name = "atomic-rocket", position = {x = pos.x, y = pos.y - 80}, target = pos, force = strike.force, speed = 1})
                    
                    table.insert(storage.pending_strikes, {
                        tick_to_execute = event.tick + 80,
                        strike_type = "nuclear_impact", target = pos, surface = surface, force = strike.force
                    })

                elseif s_type == "nuclear_impact" then
                    local blast_radius = 45 -- Tightened from 70 to 45 tiles
                    local core_radius = 20  -- The absolute "ground zero" annihilation zone
                    local max_damage = 20000 -- Guaranteed 20k to easily clear 15k-health buffed worms
                    
                    local targets = surface.find_entities_filtered({position = pos, radius = blast_radius})
                    for _, target in pairs(targets) do
                        if target.valid and target.health and target.force.name ~= strike.force.name then
                            local dist = math.sqrt((target.position.x - pos.x)^2 + (target.position.y - pos.y)^2)
                            
                            local applied_damage = 0
                            if dist <= core_radius then
                                -- Inside the core? Take full damage.
                                applied_damage = max_damage
                            else
                                -- Outside the core? Scale down from 20,000 to 0 toward the edge.
                                local damage_mult = 1 - ((dist - core_radius) / (blast_radius - core_radius))
                                applied_damage = max_damage * damage_mult
                            end
                            
                            if applied_damage > 0 then
                                target.damage(applied_damage, strike.force, "explosion")
                            end
                        end
                    end
                    
                    -- Trigger the EMP effect scaled back down to the new 45-tile outer blast
                    execute_emp_blackout(surface, pos, strike.force, 22.5, 45, event.tick, false)
                
                -- =======================================================
                -- EMP STRIKE
                -- =======================================================
                elseif s_type == "emp" then
                    if prototypes.entity["emp-rocket"] then
                        surface.create_entity({name = "emp-rocket", position = {x = pos.x, y = pos.y - 80}, target = pos, force = strike.force, speed = 1})
                    end
                    table.insert(storage.pending_strikes, {
                        tick_to_execute = event.tick + 80,
                        strike_type = "emp_impact", target = pos, inner_r = 35, outer_r = 70, surface = surface, force = strike.force, full_emp_visuals = true
                    })
                    
                elseif s_type == "emp_impact" then
                    surface.create_entity({name = "huge-scorchmark", position = pos})
                    surface.create_entity({name = "big-artillery-explosion", position = pos})
                    surface.create_entity({name = "uranium-cannon-shell-explosion", position = pos})
                    execute_emp_blackout(surface, pos, strike.force, strike.inner_r, strike.outer_r, event.tick, strike.full_emp_visuals)

                -- =======================================================
                -- MIRV STRIKE
                -- =======================================================
                elseif s_type == "mirv" then
                    local count = math.random(6, 12)
                    for j = 1, count do
                        local r = math.random(0, 42) 
                        local theta = math.random() * 2 * math.pi
                        local target_pos = {x = pos.x + (r * math.cos(theta)), y = pos.y + (r * math.sin(theta))}
                        local speed = 0.8 + (math.random() * 0.4)
                        
                        surface.create_entity({name = "mirv-projectile", position = {x = pos.x, y = pos.y - 100}, target = target_pos, force = strike.force, speed = speed})
                        
                        local travel_ticks = math.floor(100 / speed)
                        table.insert(storage.pending_strikes, {
                            tick_to_execute = event.tick + travel_ticks,
                            strike_type = "trigger_emp_effect", target = target_pos, inner_r = 8.75, outer_r = 17.5, surface = surface, force = strike.force, full_emp_visuals = false
                        })
                    end

                elseif s_type == "trigger_emp_effect" then
                    execute_emp_blackout(surface, pos, strike.force, strike.inner_r, strike.outer_r, event.tick, strike.full_emp_visuals)

                -- =======================================================
                -- CLUSTER MUNITIONS
                -- =======================================================
                elseif s_type == "cluster-munition" then
                    for j = 1, 15 do
                        local delay = math.random(0, 30)
                        local r = math.random(0, 12)
                        local theta = math.random() * 2 * math.pi
                        local offset_x = r * math.cos(theta)
                        local offset_y = r * math.sin(theta)
                        table.insert(storage.pending_strikes, {tick_to_execute = event.tick + delay, strike_type = "spawn_rocket", target = {x = pos.x + offset_x, y = pos.y + offset_y}, origin = {x = pos.x + offset_x, y = pos.y - 100}, surface = surface, force = strike.force})
                    end
                    local count = math.random(30, 45)
                    for j = 1, count do
                        local delay = math.random(40, 60)
                        local r = math.random(0, 20)
                        local theta = math.random() * 2 * math.pi
                        local offset_x = r * math.cos(theta)
                        local offset_y = r * math.sin(theta)
                        table.insert(storage.pending_strikes, {tick_to_execute = event.tick + delay, strike_type = "spawn_cluster", target = {x = pos.x + offset_x, y = pos.y + offset_y}, origin = {x = pos.x, y = pos.y - 80}, surface = surface, force = strike.force})
                    end
                    
                elseif s_type == "spawn_rocket" then
                    surface.create_entity({name = "explosive-rocket", position = strike.origin, target = pos, force = strike.force, speed = 1})
                    table.insert(storage.pending_strikes, {
                        tick_to_execute = event.tick + 100, 
                        strike_type = "rocket_impact", target = pos, surface = surface, force = strike.force
                    })
                    
                elseif s_type == "rocket_impact" then
                    surface.create_entity({name = "big-artillery-explosion", position = pos})
                    local targets = surface.find_entities_filtered({position = pos, radius = 10})
                    for _, target in pairs(targets) do
                        if target.valid and target.health then
                            target.damage(1500, strike.force, "explosion")
                        end
                    end
                    
                elseif s_type == "spawn_cluster" then
                    local speed = 0.8 + (math.random() * 0.2)
                    for k = 1, 2 do
                        surface.create_entity({name = "cluster-grenade", position = strike.origin, target = pos, force = strike.force, speed = speed})
                    end
                    
                -- =======================================================
                -- CHEMICAL STRIKE
                -- =======================================================
                elseif s_type == "chemical" then
                    surface.create_entity({name = "explosive-rocket", position = {x = pos.x, y = pos.y - 80}, target = pos, force = strike.force, speed = 1})
                    
                    table.insert(storage.pending_strikes, {
                        tick_to_execute = event.tick + 80,
                        strike_type = "chemical_impact", target = pos, surface = surface, force = strike.force
                    })
                    
                elseif s_type == "chemical_impact" then
                    surface.create_entity({name = "big-artillery-explosion", position = pos}) 
                    
                    local num_clouds = 10
                    local spread = 20 
                    
                    for i = 1, num_clouds do
                        local offset_x = (math.random() * (spread * 2)) - spread
                        local offset_y = (math.random() * (spread * 2)) - spread
                        local delay = math.random(0, 200)
                        
                        table.insert(storage.pending_strikes, {
                            tick_to_execute = event.tick + delay, 
                            strike_type = "spawn_poison", 
                            target = {
                                x = pos.x + offset_x, 
                                y = pos.y + offset_y
                            }, 
                            surface = surface, 
                            force = strike.force
                        })
                    end
                    
                    local targets = surface.find_entities_filtered({position = pos, radius = 40, type = {"unit-spawner", "turret"}})
                    for _, target in pairs(targets) do
                        if target.valid and target.health then
                            target.damage(7500, strike.force, "acid") 
                        end
                    end
                    
                    for s = 1, 15 do
                        table.insert(storage.pending_strikes, {
                            tick_to_execute = event.tick + (s * 120),
                            strike_type = "chemical_decay", target = pos, surface = surface, force = strike.force
                        })
                    end
                
                elseif s_type == "spawn_poison" then
                    surface.create_entity({name = "poison-cloud", position = pos})
                    surface.create_entity({name = "poison-cloud", position = {x = pos.x + 2.5, y = pos.y + 2.5}})

                -- =======================================================
                -- PLAGUE STRIKE
                -- =======================================================
                elseif s_type == "plague" then
                    surface.create_entity({name = "explosive-rocket", position = {x = pos.x, y = pos.y - 80}, target = pos, force = strike.force, speed = 1})
                    
                    table.insert(storage.pending_strikes, {
                        tick_to_execute = event.tick + 80,
                        strike_type = "plague_impact", target = pos, surface = surface, force = strike.force
                    })

                elseif s_type == "plague_impact" then
                    local radius = 25 
                    if prototypes.entity["plague-scorchmark"] then surface.create_entity({name = "plague-scorchmark", position = pos}) end
                    surface.create_entity({name = "explosion", position = pos})
                    
                    for w = 1, 40 do
                        local r = math.random(0, radius)
                        local theta = math.random() * 2 * math.pi
                        surface.create_entity({name = "plague-cloud", position = {x = pos.x + (r * math.cos(theta)), y = pos.y + (r * math.sin(theta))}})
                    end
                    
                    local targets = surface.find_entities_filtered({position = pos, radius = radius, type = {"unit", "unit-spawner", "turret"}})
                    for _, entity in pairs(targets) do
                        if entity.valid and entity.force.name == "enemy" then
                            local roll = math.random()
                            local convert = false
                            if entity.type == "unit" and roll <= 0.66 then convert = true
                            elseif (entity.type == "unit-spawner" or entity.type == "turret") and roll <= 0.50 then convert = true end
                            
                            if convert then
                                entity.force = game.forces["plague_frenzy"]
                                table.insert(storage.pending_strikes, {tick_to_execute = event.tick + 3600, strike_type = "kill_infected", target_entity = entity, surface = surface})
                            end
                        end
                    end
                    
                    for s = 1, 60 do
                        table.insert(storage.pending_strikes, {tick_to_execute = event.tick + (s * 60), strike_type = "plague_decay", target = pos, radius = radius, surface = surface, force = strike.force})
                    end
                    
                elseif s_type == "plague_decay" then
                    local targets = surface.find_entities_filtered({position = strike.target, radius = strike.radius})
                    for _, t in pairs(targets) do
                        if t.valid and t.health then
                            if t.type == "unit" or t.type == "unit-spawner" or t.type == "turret" then
                                if t.force.name ~= strike.force.name then t.damage(100, strike.force, "acid") end
                            end
                        end
                    end

-- =======================================================
-- TUNGSTEN KINETIC STRIKE (VULCANUS UPGRADE)
-- =======================================================

                elseif s_type == "tungsten" then
                    local shockwave_radius = 12

                    -- 1. The Core Impact
                    surface.play_sound({path = "ash-cloud-explosion-sound", position = pos, volume = 5.0})
		    surface.create_entity({name = "huge-scorchmark", position = pos})
                    surface.create_entity({name = "big-demolisher-fissure", position = pos})
                    surface.create_entity({name = "big-demolisher-fissure-damage-explosion", position = pos})
                    surface.create_entity({name = "big-demolisher-fissure-explosion", position = pos})
                    
                    -- 2. Lava Explosions (Scattered Magma Effect inside the crater)
                    for i = 1, 15 do
                        local angle = math.random() * math.pi * 2
                        local dist = math.random() * (shockwave_radius - 2)
                        local splash_pos = {x = pos.x + (math.cos(angle) * dist), y = pos.y + (math.sin(angle) * dist)}
                        
                        surface.create_entity({name = "small-demolisher-fissure-damage-explosion", position = splash_pos})
                        surface.create_entity({name = "small-demolisher-fissure-explosion", position = splash_pos})
                    end

                    -- 3. The Damage
                    local targets = surface.find_entities_filtered({position = pos, radius = shockwave_radius})

                    for _, target in pairs(targets) do
                        if target.valid and target.health then
                            target.damage(10000, strike.force, "physical")
                        end
                    end
                    

                -- =======================================================
                -- MINOR EFFECT HANDLERS
                -- =======================================================
                elseif s_type == "storm_lightning" then
                    local sky_pos = {x = pos.x + math.random(-5, 5), y = pos.y - 30}
                    surface.create_entity({name = "electric-beam", position = sky_pos, source_position = sky_pos, target_position = pos, duration = math.random(10, 20)})
                    surface.create_entity({name = "explosion", position = pos})
                    local micro_targets = surface.find_entities_filtered({position = pos, radius = 3})
                    for _, t in pairs(micro_targets) do
                        if t.valid and t.health and t.force.name ~= strike.force.name then t.damage(250, strike.force, "electric") end
                    end
                
                elseif s_type == "end_blackout" then
                    if strike.machines then
                        for _, machine in ipairs(strike.machines) do
                            if machine.valid then machine.active = true end
                        end
                    end
                    
                elseif s_type == "kill_infected" then
                    if strike.target_entity and strike.target_entity.valid then
                        if prototypes.entity["plague-burst-cloud"] then
                            strike.surface.create_entity({name = "plague-burst-cloud", position = strike.target_entity.position})
                        end
                        strike.target_entity.die()
                    end
                end
            end
            
            table.remove(storage.pending_strikes, i)
        end
    end
end)