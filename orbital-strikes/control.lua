-- ==============================================================================
-- CONSTANTS & LOCALIZED FUNCTIONS (ZERO PER-TICK TABLE ALLOCATIONS)
-- ==============================================================================
local m_random = math.random
local m_cos = math.cos
local m_sin = math.sin
local m_atan2 = math.atan2
local m_sqrt = math.sqrt
local m_floor = math.floor
local m_max = math.max
local TWO_PI = math.pi * 2

local DESIGNATOR_NAME = "orbital-strike-designator"
local HUD_FRAME_NAME = "orbital_strike_hud"
local ION_BAY_NAME = "ion-beam-bay"
local ION_FLUID_NAME = "ion-beam"
local ION_COST_PER_SHOT = 1000
local ION_BEACON_LAND_TICKS = 180 -- 3s from click until beacon lands on planet
local ION_CHARGE_TICKS = 540      -- 9s ion bay beam charge time until ground impact

local ORBIT_BAY_NAMES = {
    "orbital-weapons-bay",
    ION_BAY_NAME
}

local PAYLOAD_LIST = {
    {strike = "tungsten",         payload = "tungsten-payload",         label = "Tungsten Rod"},
    {strike = "cluster-munition", payload = "cluster-munition-payload", label = "Cluster Munition"},
    {strike = "chemical",         payload = "chemical-payload",         label = "Chemical Missile"},
    {strike = "plague",           payload = "plague-payload",           label = "Plague Missile"},
    {strike = "emp",              payload = "emp-payload",              label = "EMP Missile"},
    {strike = "nuclear",          payload = "nuclear-payload",          label = "Nuclear Missile"},
    {strike = "mirv",             payload = "mirv-payload",             label = "MIRV"},
    {strike = "orbital-laser",    payload = "orbital-laser-payload",    label = "Orbital Laser"}
}

local PAYLOAD_TO_STRIKE = {}
local STRIKE_TO_INFO = {}
for i = 1, #PAYLOAD_LIST do
    local entry = PAYLOAD_LIST[i]
    PAYLOAD_TO_STRIKE[entry.payload] = entry.strike
    STRIKE_TO_INFO[entry.strike] = entry
end

local EMP_ELECTRIC_TYPES = {
    "accumulator", "assembling-machine", "beacon", "electric-turret",
    "furnace", "inserter", "lab", "lamp", "mining-drill", "pump",
    "radar", "roboport", "rocket-silo", "agricultural-tower"
}

local EMP_ROBOT_TYPES = {
    "logistic-robot", "construction-robot"
}

local BIO_TARGET_TYPES = {
    "unit", "unit-spawner", "turret"
}

local SPAWNER_TURRET_TYPES = {
    "unit-spawner", "turret"
}

local DELAY_SETTINGS = {
    ["tungsten"] = "orbital-strike-kinetic-delay",
    ["orbital-laser"] = "orbital-strike-laser-delay"
}

-- ==============================================================================
-- ORBITAL POINT-DEFENSE CONSTANTS (TUNING KNOBS)
-- ==============================================================================
local PD_TURRET_NAMES = {
    "orbital-ram-turret",
    "orbital-laser-defense-turret",
    "orbital-ciws-turret"
}

local PD_MAX_SEARCH_RADIUS = 96
local PD_LASER_TRACK_INTERVAL = 2 -- 30 Hz smooth beam & turret tracking
local PD_CIWS_SHOT_INTERVAL = 2   -- 15 rounds/sec tracer stream (50% fewer tracer entities)
local PD_CIWS_MAX_SHOTS = 65      -- Sustains tracers across the full ~2.5s descent
local PD_CIWS_TRACER_SPEED = 2.8
local PD_RAM_TRACK_INTERVAL = 2   -- 30 Hz launcher tracking
local PD_RAM_BASE_SPEED = 1.20    -- Slower, more dramatic rising smoke arc
local MAX_PLAGUE_BURST_CLOUDS = 20

local PD_SPECS = {
    ["orbital-ciws-turret"] = {
        tier = "ciws",
        range_sq = 48 * 48,
        cooldown = 120,
        ammo_category = "bullet",
        default_damage = 250,
        turn_speed = 0.18,        -- Snappy rotary mount (~3 ticks for 180°)
        muzzle_dist = 0.75,
        muzzle_y_offset = -0.55
    },
    ["orbital-ram-turret"] = {
        tier = "ram",
        range_sq = 96 * 96,
        cooldown = 240,
        ammo_category = "rocket",
        default_damage = 750,
        turn_speed = 0.12,        -- Fast hydraulic launcher (~4 ticks for 180°)
        muzzle_dist = 0.90,
        muzzle_y_offset = -0.65
    },
    ["orbital-laser-defense-turret"] = {
        tier = "laser",
        range_sq = 72 * 72,
        cooldown = 90,
        energy_cost = 60e6,       -- 60 MJ per intercept pulse
        base_damage = 1200,
        turn_speed = 0.18,        -- High-speed optical gimbal (~3 ticks for 180°)
        muzzle_dist = 0.65,
        muzzle_y_offset = -0.70
    }
}

local PD_AMMO_DAMAGE = {
    -- Bullet magazines (yellow -> red -> uranium -> modded tungsten/plutonium)
    ["firearm-magazine"]                 = 150,
    ["piercing-rounds-magazine"]         = 280,
    ["uranium-rounds-magazine"]          = 550,
    ["tungsten-carbide-rounds-magazine"] = 650,
    ["plutonium-rounds-magazine"]        = 850,
    -- Rockets
    ["rocket"]                           = 750,
    ["explosive-rocket"]                 = 1050
}

-- Prevent RAM turrets from accidentally wasting nuclear/antimatter rockets
local PD_FORBIDDEN_AMMO = {
    ["atomic-bomb"]         = true,
    ["thermonuclear-bomb"]  = true,
    ["antimatter-bomb"]     = true
}

-- Warhead EHP & descent profiles (lower descent_speed = longer intercept window)
local WARHEAD_PROFILES = {
    ["chemical"]         = {ehp = 600,  ballistic_mult = 1.0, descent_speed = 0.62},
    ["plague"]           = {ehp = 600,  ballistic_mult = 1.0, descent_speed = 0.62},
    ["cluster-munition"] = {ehp = 800,  ballistic_mult = 1.0, descent_speed = 0.62},
    ["emp"]              = {ehp = 1200, ballistic_mult = 1.0, descent_speed = 0.62},
    ["nuclear"]          = {ehp = 1500, ballistic_mult = 1.0, descent_speed = 0.62},
    ["mirv_warhead"]     = {ehp = 400,  ballistic_mult = 1.0, descent_speed = 0.62},
    ["tungsten"]         = {ehp = 2500, ballistic_mult = 0.5, descent_speed = 1.35}
}

-- Lazily cached runtime check (avoids calling helpers.is_valid_sound_path in hot loops)
local cached_ciws_sound_valid = nil

-- Forward declaration for dynamic on_tick registration
local on_strike_tick


-- ==============================================================================
-- SHARED HELPERS
-- ==============================================================================
local function resolve_safe_force(force)
    if force and force.valid then
        return force
    end
    return game.forces.player
end


-- ==============================================================================
-- TICK-BUCKETED TASK SCHEDULER (ZERO IDLE UPS)
-- ==============================================================================
local function ensure_tick_registered()
    if storage.pending_task_count and storage.pending_task_count > 0 then
        script.on_event(defines.events.on_tick, on_strike_tick)
    else
        script.on_event(defines.events.on_tick, nil)
    end
end

local function schedule_task(target_tick, task)
    local now = game.tick
    if target_tick <= now then
        target_tick = now + 1
    end

    local buckets = storage.tasks_by_tick
    if not buckets then
        buckets = {}
        storage.tasks_by_tick = buckets
    end

    local bucket = buckets[target_tick]
    if not bucket then
        bucket = {}
        buckets[target_tick] = bucket
    end
    bucket[#bucket + 1] = task

    local prev = storage.pending_task_count or 0
    storage.pending_task_count = prev + 1
    if prev == 0 then
        script.on_event(defines.events.on_tick, on_strike_tick)
    end
end


-- ==============================================================================
-- DESIGNATOR & FLOATING TARGETING HOTBAR (EVENT-DRIVEN, ZERO IDLE UPS)
-- ==============================================================================
local function is_holding_designator(player)
    local stack = player.cursor_stack
    if stack and stack.valid_for_read and stack.name == DESIGNATOR_NAME then
        return true
    end
    local ghost = player.cursor_ghost
    if ghost and ghost.name then
        local gname = type(ghost.name) == "string" and ghost.name or ghost.name.name
        if gname == DESIGNATOR_NAME then
            return true
        end
    end
    return false
end

-- Single-pass platform scan for both payloads and ion-beam charge
local function tally_orbit_assets(force, surface_name)
    local counts = {}
    local ion_total = 0
    for _, platform in pairs(force.platforms) do
        if platform.space_location and platform.space_location.name == surface_name then
            local p_surf = platform.surface
            if p_surf and p_surf.valid then
                local entities = p_surf.find_entities_filtered({
                    name = ORBIT_BAY_NAMES,
                    force = force
                })
                for i = 1, #entities do
                    local ent = entities[i]
                    if ent.name == ION_BAY_NAME then
                        ion_total = ion_total + ent.get_fluid_count(ION_FLUID_NAME)
                    else
                        local inv = ent.get_inventory(defines.inventory.chest)
                        if inv then
                            local contents = inv.get_contents()
                            for j = 1, #contents do
                                local item = contents[j]
                                local s_type = PAYLOAD_TO_STRIKE[item.name]
                                if s_type then
                                    counts[s_type] = (counts[s_type] or 0) + item.count
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return counts, m_floor(ion_total)
end

local function destroy_hud(player)
    local old_top = player.gui.top[HUD_FRAME_NAME]
    if old_top and old_top.valid then
        old_top.destroy()
    end
    local old_screen = player.gui.screen[HUD_FRAME_NAME]
    if old_screen and old_screen.valid then
        old_screen.destroy()
    end
    if storage.hud_open then
        storage.hud_open[player.index] = nil
    end
end

local function refresh_hud(player)
    if not player or not player.valid then return end

    local hud_open = storage.hud_open
    if not is_holding_designator(player) then
        if hud_open and hud_open[player.index] then
            destroy_hud(player)
        end
        return
    end

    local prev_loc = nil
    local existing = player.gui.screen[HUD_FRAME_NAME]
    if existing and existing.valid then
        prev_loc = existing.location
    end

    destroy_hud(player)

    local surface = player.surface
    local frame = player.gui.screen.add({
        type = "frame",
        name = HUD_FRAME_NAME,
        direction = "vertical"
    })
    if not hud_open then
        hud_open = {}
        storage.hud_open = hud_open
    end
    hud_open[player.index] = true

    local titlebar = frame.add({
        type = "flow",
        direction = "horizontal"
    })
    titlebar.drag_target = frame

    if not surface or not surface.valid or surface.platform then
        local msg = titlebar.add({
            type = "label",
            style = "frame_title",
            caption = "Orbital Strike — Switch to a planet view to target"
        })
        msg.drag_target = frame

        local res = player.display_resolution
        local scale = player.display_scale or 1
        if prev_loc then
            frame.location = prev_loc
        elseif res and res.width > 0 and res.height > 0 then
            frame.location = {
                x = m_floor((res.width - 360 * scale) * 0.5),
                y = m_floor(res.height - 215 * scale)
            }
        end
        return
    end

    local counts, ion_fluid_total = tally_orbit_assets(player.force, surface.name)
    local selected_map = storage.selected_payload
    if not selected_map then
        selected_map = {}
        storage.selected_payload = selected_map
    end

    local selected = selected_map[player.index]
    if not selected or not STRIKE_TO_INFO[selected] then
        for i = 1, #PAYLOAD_LIST do
            local s_type = PAYLOAD_LIST[i].strike
            if (counts[s_type] or 0) > 0 then
                selected = s_type
                selected_map[player.index] = selected
                break
            end
        end
    end

    local selected_info = selected and STRIKE_TO_INFO[selected]
    local header_text = "Orbital Strike (" .. surface.name .. ")"
    if selected_info then
        header_text = header_text .. " — " .. selected_info.label
    end

    local title_label = titlebar.add({
        type = "label",
        style = "frame_title",
        caption = header_text
    })
    title_label.drag_target = frame

    local dragger = titlebar.add({
        type = "empty-widget",
        style = "draggable_space_header"
    })
    dragger.style.horizontally_stretchable = true
    dragger.style.height = 24
    dragger.drag_target = frame

    local inner = frame.add({
        type = "frame",
        style = "inside_shallow_frame_with_padding",
        direction = "horizontal"
    })

    local row = inner.add({
        type = "flow",
        direction = "horizontal"
    })

    local recipes = player.force.recipes
    local shown = 0

    for i = 1, #PAYLOAD_LIST do
        local entry = PAYLOAD_LIST[i]
        local count = counts[entry.strike] or 0
        local recipe = recipes[entry.payload]
        local unlocked = recipe and recipe.enabled

        if count > 0 or unlocked or selected == entry.strike then
            shown = shown + 1

            local tip = entry.label .. " (" .. count .. " in orbit above " .. surface.name .. ")"
            if entry.strike == "orbital-laser" then
                tip = tip .. "\nIon Beam Charge: " .. ion_fluid_total .. " / " .. ION_COST_PER_SHOT .. " per shot"
            end
            tip = tip .. "\nClick to arm  |  Shift + O to cycle"

            row.add({
                type = "sprite-button",
                sprite = "item/" .. entry.payload,
                style = "slot_button",
                toggled = (selected == entry.strike),
                number = count,
                tooltip = tip,
                tags = {orbital_strike_type = entry.strike}
            })
        end
    end

    if shown == 0 then
        row.add({
            type = "label",
            caption = "No orbital payloads unlocked or loaded above " .. surface.name
        })
    end

    if prev_loc then
        frame.location = prev_loc
    else
        local res = player.display_resolution
        local scale = player.display_scale or 1
        if res and res.width > 0 and res.height > 0 then
            local approx_w = m_max(280, shown * 44 + 48)
            frame.location = {
                x = m_floor((res.width - approx_w * scale) * 0.5),
                y = m_floor(res.height - 220 * scale)
            }
        end
    end
end


-- ==============================================================================
-- INITIALIZATION, SAVE MIGRATION & LOAD
-- ==============================================================================
local function init_storage()
    storage.tasks_by_tick = storage.tasks_by_tick or {}
    storage.pending_task_count = storage.pending_task_count or 0
    storage.emp_reboot_ticks = storage.emp_reboot_ticks or {}
    storage.selected_payload = storage.selected_payload or {}
    storage.hud_open = storage.hud_open or {}
    storage.pd_cooldowns = storage.pd_cooldowns or {}
    storage.mirv_emp_pending = storage.mirv_emp_pending or {}
    storage.next_mirv_id = storage.next_mirv_id or 1
    storage.ion_impact_forces = storage.ion_impact_forces or {}

    for uid, ready_tick in pairs(storage.pd_cooldowns) do
        if ready_tick <= game.tick then
            storage.pd_cooldowns[uid] = nil
        end
    end

    if not game.forces["plague_frenzy"] then
        game.create_force("plague_frenzy")
    end

    local frenzy = game.forces["plague_frenzy"]
    local enemy = game.forces["enemy"]

    if frenzy and frenzy.valid and enemy and enemy.valid then
        frenzy.set_cease_fire("enemy", false)
        enemy.set_cease_fire("plague_frenzy", false)
        frenzy.set_friend("enemy", false)
        enemy.set_friend("plague_frenzy", false)
    end

    if storage.pending_strikes then
        for i = 1, #storage.pending_strikes do
            local legacy = storage.pending_strikes[i]
            if legacy and legacy.strike_type then
                local due = m_max(game.tick + 1, legacy.tick_to_execute or (game.tick + 1))
                schedule_task(due, legacy)
            end
        end
        storage.pending_strikes = nil
    end

    local recount = 0
    local overdue = {}
    for tick, bucket in pairs(storage.tasks_by_tick) do
        if tick <= game.tick then
            overdue[#overdue + 1] = tick
        else
            recount = recount + #bucket
        end
    end
    storage.pending_task_count = recount

    for i = 1, #overdue do
        local old_tick = overdue[i]
        local bucket = storage.tasks_by_tick[old_tick]
        storage.tasks_by_tick[old_tick] = nil
        if bucket then
            for j = 1, #bucket do
                schedule_task(game.tick + 1, bucket[j])
            end
        end
    end

    for _, player in pairs(game.players) do
        destroy_hud(player)
        refresh_hud(player)
    end

    ensure_tick_registered()
end

script.on_init(init_storage)
script.on_configuration_changed(init_storage)

script.on_load(function()
    if storage.pending_task_count and storage.pending_task_count > 0 then
        script.on_event(defines.events.on_tick, on_strike_tick)
    end
end)


-- ==============================================================================
-- HUD & HOTKEY EVENTS
-- ==============================================================================
local function on_player_view_or_cursor_changed(event)
    local player = game.get_player(event.player_index)
    if player then
        refresh_hud(player)
    end
end

script.on_event(defines.events.on_player_cursor_stack_changed, on_player_view_or_cursor_changed)
script.on_event(defines.events.on_player_changed_surface, on_player_view_or_cursor_changed)
script.on_event(defines.events.on_player_controller_changed, on_player_view_or_cursor_changed)

script.on_event(defines.events.on_player_removed, function(event)
    if storage.selected_payload then
        storage.selected_payload[event.player_index] = nil
    end
    if storage.hud_open then
        storage.hud_open[event.player_index] = nil
    end
end)

script.on_event(defines.events.on_gui_click, function(event)
    local elem = event.element
    if not elem or not elem.valid then return end
    local tags = elem.tags
    if not tags or not tags.orbital_strike_type then return end

    local player = game.get_player(event.player_index)
    if not player then return end

    storage.selected_payload = storage.selected_payload or {}
    storage.selected_payload[player.index] = tags.orbital_strike_type
    refresh_hud(player)
end)

script.on_event("cycle-orbital-strike-payload", function(event)
    local player = game.get_player(event.player_index)
    if not player or not is_holding_designator(player) then return end

    local surface = player.surface
    if not surface or not surface.valid or surface.platform then return end

    local counts = tally_orbit_assets(player.force, surface.name)
    local loaded = {}
    for i = 1, #PAYLOAD_LIST do
        local s_type = PAYLOAD_LIST[i].strike
        if (counts[s_type] or 0) > 0 then
            loaded[#loaded + 1] = s_type
        end
    end

    if #loaded == 0 then
        player.print("No orbital payloads loaded above " .. surface.name .. ".")
        return
    end

    storage.selected_payload = storage.selected_payload or {}
    local current = storage.selected_payload[player.index]
    local next_strike = loaded[1]

    for i = 1, #loaded do
        if loaded[i] == current then
            next_strike = loaded[(i % #loaded) + 1]
            break
        end
    end

    storage.selected_payload[player.index] = next_strike
    refresh_hud(player)
end)


-- ==============================================================================
-- ORBITAL POINT-DEFENSE INTERCEPT ENGINE (SNAPPY TRACKING, ZERO IDLE UPS)
-- ==============================================================================
local function calc_accel_travel_ticks(dist, speed, accel)
    if not accel or accel <= 0 then
        return m_max(1, m_floor(dist / m_max(0.05, speed)))
    end
    return m_max(1, m_floor((-speed + m_sqrt((speed * speed) + (2 * accel * dist))) / accel))
end

local function slew_turret_toward(turret, target_pos, max_step)
    if not turret or not turret.valid then return 0 end
    local t_pos = turret.position
    local dx = target_pos.x - t_pos.x
    local dy = target_pos.y - t_pos.y
    if dx == 0 and dy == 0 then return turret.orientation end

    -- RealOrientation: 0 = North, 0.25 = East, 0.5 = South, 0.75 = West
    local desired = (m_atan2(dy, dx) / TWO_PI + 0.25) % 1
    local current = turret.orientation
    local diff = ((desired - current + 0.5) % 1) - 0.5

    if max_step then
        if diff > max_step then
            diff = max_step
        elseif diff < -max_step then
            diff = -max_step
        end
    end

    local next_ori = (current + diff) % 1
    turret.orientation = next_ori
    return next_ori
end

local function get_turret_muzzle(t_pos, ori, dist, y_offset)
    local theta = ori * TWO_PI
    return {
        x = t_pos.x + (m_sin(theta) * dist),
        y = t_pos.y + y_offset - (m_cos(theta) * dist * 0.7) -- 0.7 = isometric Y foreshortening
    }
end

local function is_defending_force(turret_force, attacker_force, allow_friendly)
    if not turret_force or not turret_force.valid then return false end
    if turret_force.name == "neutral" then return false end
    if allow_friendly then return true end
    if not attacker_force or not attacker_force.valid then return true end
    if turret_force.index == attacker_force.index then return false end
    if turret_force.get_friend(attacker_force) or turret_force.get_cease_fire(attacker_force) then
        return false
    end
    return true
end

local function find_best_pd_ammo(inv, default_damage)
    local best_slot = nil
    local best_damage = -1
    local size = #inv
    for s = 1, size do
        local stack = inv[s]
        if stack and stack.valid_for_read and not PD_FORBIDDEN_AMMO[stack.name] then
            local base_dmg = PD_AMMO_DAMAGE[stack.name] or default_damage
            local q_mult = 1 + ((stack.quality and stack.quality.level or 0) * 0.25)
            local eff_dmg = base_dmg * q_mult
            if eff_dmg > best_damage then
                best_damage = eff_dmg
                best_slot = stack
            end
        end
    end
    return best_slot, best_damage
end

local function start_pd_engagement_visuals(surface, engagement, warhead, start_pos, end_pos, tick, duration_ticks, is_intercept)
    if not engagement or not engagement.engaged then return end

    local engaged = engagement.engaged
    local dur = m_max(12, duration_ticks or 100)
    local end_tick = tick + dur
    local beam_name = prototypes.entity["orbital-pd-laser-beam"] and "orbital-pd-laser-beam" or "electric-beam"
    local has_ciws_tracer = prototypes.entity["orbital-ciws-tracer"] ~= nil
    local has_ram_missile = prototypes.entity["orbital-ram-interceptor"] ~= nil
    local has_warhead = (warhead ~= nil and warhead.valid)

    for i = 1, #engaged do
        local entry = engaged[i]
        local turret = entry.turret
        local t_pos = entry.pos
        local spec = entry.spec
        local tier = entry.tier

        if tier == "laser" then
            local initial_target = has_warhead and warhead.position or start_pos
            local ori = slew_turret_toward(turret, initial_target, spec.turn_speed * 2)
            local src_pos = get_turret_muzzle(t_pos, ori, spec.muzzle_dist, spec.muzzle_y_offset)

            local beam = surface.create_entity({
                name = beam_name,
                position = src_pos,
                source_position = src_pos,
                target_position = initial_target,
                duration = dur + 5
            })
            if beam and beam.valid then
                schedule_task(tick + PD_LASER_TRACK_INTERVAL, {
                    strike_type = "pd_track_laser",
                    surface = surface,
                    turret = turret,
                    turret_pos = t_pos,
                    turn_step = spec.turn_speed * PD_LASER_TRACK_INTERVAL,
                    muzzle_dist = spec.muzzle_dist,
                    muzzle_y_offset = spec.muzzle_y_offset,
                    beam = beam,
                    warhead = warhead,
                    start_pos = start_pos,
                    end_pos = end_pos,
                    start_tick = tick,
                    end_tick = end_tick
                })
            end

        elseif tier == "ciws" and has_ciws_tracer then
            local initial_target = has_warhead and warhead.position or start_pos
            slew_turret_toward(turret, initial_target, spec.turn_speed * 2)

            schedule_task(tick + 1, {
                strike_type = "pd_track_ciws",
                surface = surface,
                turret = turret,
                turret_pos = t_pos,
                force = entry.force,
                turn_step = spec.turn_speed * PD_CIWS_SHOT_INTERVAL,
                muzzle_dist = spec.muzzle_dist,
                muzzle_y_offset = spec.muzzle_y_offset,
                warhead = warhead,
                start_pos = start_pos,
                end_pos = end_pos,
                start_tick = tick,
                end_tick = end_tick,
                prev_pos = nil,
                prev_tick = nil,
                shots_left = PD_CIWS_MAX_SHOTS,
                max_y = end_pos.y
            })

        elseif tier == "ram" and has_ram_missile then
            local aim_pos = is_intercept and end_pos or {
                x = start_pos.x + (end_pos.x - start_pos.x) * 0.72,
                y = start_pos.y + (end_pos.y - start_pos.y) * 0.72
            }
            local dx = aim_pos.x - t_pos.x
            local dy = aim_pos.y - t_pos.y
            local dist = m_sqrt(dx * dx + dy * dy)
            local base_speed = PD_RAM_BASE_SPEED
            local flight_ticks = m_floor(dist / base_speed)
            local target_hit_ticks = is_intercept and dur or m_floor(dur * 0.72)
            local launch_delay = target_hit_ticks - flight_ticks

            local launched = false
            local launch_speed = base_speed
            if launch_delay <= 1 then
                local ori = slew_turret_toward(turret, aim_pos, nil)
                local src_pos = get_turret_muzzle(t_pos, ori, spec.muzzle_dist, spec.muzzle_y_offset)
                launch_speed = m_max(base_speed, dist / m_max(8, target_hit_ticks))
                surface.create_entity({
                    name = "orbital-ram-interceptor",
                    position = src_pos,
                    target = aim_pos,
                    force = resolve_safe_force(entry.force),
                    speed = launch_speed
                })
                launched = true
            else
                local initial_target = has_warhead and warhead.position or start_pos
                slew_turret_toward(turret, initial_target, spec.turn_speed * 2)
            end

            schedule_task(tick + PD_RAM_TRACK_INTERVAL, {
                strike_type = "pd_track_ram",
                surface = surface,
                turret = turret,
                turret_pos = t_pos,
                force = entry.force,
                turn_step = spec.turn_speed * PD_RAM_TRACK_INTERVAL,
                muzzle_dist = spec.muzzle_dist,
                muzzle_y_offset = spec.muzzle_y_offset,
                warhead = warhead,
                start_pos = start_pos,
                end_pos = end_pos,
                aim_pos = aim_pos,
                start_tick = tick,
                end_tick = end_tick,
                launch_tick = tick + m_max(1, launch_delay),
                launch_speed = launch_speed,
                launched = launched
            })
        end
    end

    if not is_intercept and engagement.remaining_ehp and engagement.remaining_ehp > 0 then
        local text_pos = {
            x = start_pos.x + (end_pos.x - start_pos.x) * 0.65,
            y = start_pos.y + (end_pos.y - start_pos.y) * 0.65
        }
        schedule_task(tick + m_max(10, m_floor(dur * 0.55)), {
            strike_type = "pd_breach_text",
            surface = surface,
            target = text_pos,
            remaining_ehp = m_floor(engagement.remaining_ehp)
        })
    end
end

-- Returns: intercepted (bool), pd_engagement (table or nil if no turrets engaged)
local function evaluate_orbital_intercept(surface, target_pos, attacker_force, profile_key, tick, custom_spawn_pos)
    local profile = WARHEAD_PROFILES[profile_key]
    if not profile then return false, nil end

    local turrets = surface.find_entities_filtered({
        position = target_pos,
        radius = PD_MAX_SEARCH_RADIUS,
        name = PD_TURRET_NAMES
    })
    if #turrets == 0 then return false, nil end

    local allow_friendly = settings.global["orbital-strike-pd-intercept-friendly"].value
    local cooldowns = storage.pd_cooldowns
    if not cooldowns then
        cooldowns = {}
        storage.pd_cooldowns = cooldowns
    end

    -- Priority: RAM (long) -> Laser (mid) -> CIWS (close)
    local ram_ready = {}
    local laser_ready = {}
    local ciws_ready = {}

    for i = 1, #turrets do
        local turret = turrets[i]
        if turret.valid and not turret.disabled_by_script then
            local spec = PD_SPECS[turret.name]
            if spec and is_defending_force(turret.force, attacker_force, allow_friendly) then
                local dx = turret.position.x - target_pos.x
                local dy = turret.position.y - target_pos.y
                if (dx * dx + dy * dy) <= spec.range_sq then
                    local uid = turret.unit_number
                    local ready_at = uid and cooldowns[uid] or nil
                    if not ready_at or tick >= ready_at then
                        if ready_at then
                            cooldowns[uid] = nil -- Prune expired entry
                        end
                        if spec.tier == "ram" then
                            ram_ready[#ram_ready + 1] = turret
                        elseif spec.tier == "laser" then
                            laser_ready[#laser_ready + 1] = turret
                        else
                            ciws_ready[#ciws_ready + 1] = turret
                        end
                    end
                end
            end
        end
    end

    if (#ram_ready + #laser_ready + #ciws_ready) == 0 then return false, nil end

    local remaining_ehp = profile.ehp
    local engaged = {}

    local ordered_groups = {ram_ready, laser_ready, ciws_ready}
    for g = 1, 3 do
        local group = ordered_groups[g]
        for i = 1, #group do
            if remaining_ehp <= 0 then break end
            local turret = group[i]
            local spec = PD_SPECS[turret.name]
            local dealt_damage = 0

            local turret_q_mult = 1 + ((turret.quality and turret.quality.level or 0) * 0.20)

            if spec.tier == "laser" then
                if turret.energy >= spec.energy_cost then
                    turret.energy = turret.energy - spec.energy_cost
                    local research_mult = 1 + (turret.force.get_ammo_damage_modifier("laser") or 0) * 0.25
                    dealt_damage = spec.base_damage * research_mult * turret_q_mult
                end
            else
                local inv = turret.get_inventory(defines.inventory.turret_ammo)
                if inv then
                    local best_stack, ammo_dmg = find_best_pd_ammo(inv, spec.default_damage)
                    if best_stack then
                        inv.remove({name = best_stack.name, quality = best_stack.quality, count = 1})
                        local research_mult = 1 + (turret.force.get_ammo_damage_modifier(spec.ammo_category) or 0) * 0.25
                        dealt_damage = ammo_dmg * research_mult * turret_q_mult * profile.ballistic_mult
                    end
                end
            end

            if dealt_damage > 0 then
                remaining_ehp = remaining_ehp - dealt_damage
                if turret.unit_number then
                    cooldowns[turret.unit_number] = tick + spec.cooldown
                end
                engaged[#engaged + 1] = {
                    turret = turret,
                    pos = {x = turret.position.x, y = turret.position.y},
                    force = turret.force,
                    tier = spec.tier,
                    spec = spec
                }
            end
        end
        if remaining_ehp <= 0 then break end
    end

    if #engaged == 0 then return false, nil end

    local engagement = {
        engaged = engaged,
        remaining_ehp = remaining_ehp
    }

    if remaining_ehp <= 0 then
        local spawn_pos = custom_spawn_pos or {x = target_pos.x, y = target_pos.y - 115}
        local frac = 0.72
        local intercept_pos = {
            x = spawn_pos.x + (target_pos.x - spawn_pos.x) * frac,
            y = spawn_pos.y + (target_pos.y - spawn_pos.y) * frac
        }
        local speed = profile.descent_speed or 0.62
        local dx = intercept_pos.x - spawn_pos.x
        local dy = intercept_pos.y - spawn_pos.y
        local arrival_ticks = m_max(12, m_floor(m_sqrt(dx * dx + dy * dy) / speed))

        local decoy = nil
        if prototypes.entity["orbital-intercepted-warhead"] then
            decoy = surface.create_entity({
                name = "orbital-intercepted-warhead",
                position = spawn_pos,
                target = intercept_pos,
                force = resolve_safe_force(attacker_force),
                speed = speed
            })
        end

        start_pd_engagement_visuals(surface, engagement, decoy, spawn_pos, intercept_pos, tick, arrival_ticks, true)

        schedule_task(tick + arrival_ticks, {
            strike_type = "pd_intercept_boom",
            target = intercept_pos,
            warhead = decoy,
            surface = surface
        })
        return true, nil
    end

    return false, engagement
end


-- ==============================================================================
-- EMP HELPER FUNCTION
-- ==============================================================================
local function execute_emp_blackout(surface, pos, force, inner_r, outer_r, current_tick, full_emp_visuals, drain_ticks)
    local reboot_ticks = storage.emp_reboot_ticks
    if not reboot_ticks then
        reboot_ticks = {}
        storage.emp_reboot_ticks = reboot_ticks
    end

    local machine_wake_tick = current_tick + 3600 -- 60s local machine blackout
    local unit_wake_tick    = current_tick + 1800 -- 30s biological EMP paralysis
    local safe_force = resolve_safe_force(force)
    local force_name = safe_force.name

    local blackout_machines = {}
    local blackout_uids = {}
    local stunned_units = {}
    local stunned_uids = {}

    -- 1. Destroy robots across outer_r
    local robots = surface.find_entities_filtered({
        position = pos,
        radius = outer_r,
        type = EMP_ROBOT_TYPES
    })
    for i = 1, #robots do
        local bot = robots[i]
        if bot.valid and bot.health then
            bot.die(safe_force)
        end
    end

    -- 2. Full EMP: crater-to-enemy lightning arcs + biological unit stun (C++ force filtered)
    if full_emp_visuals and inner_r and inner_r > 0 then
        local enemies = surface.find_entities_filtered({
            position = pos,
            radius = inner_r,
            force = force_name ~= "" and {force_name, "neutral"} or "neutral",
            invert = true
        })
        local beams_drawn = 0
        for i = 1, #enemies do
            local target = enemies[i]
            if target.valid and target.health and target.health > 0 then
                if beams_drawn < 40 then
                    beams_drawn = beams_drawn + 1
                    surface.create_entity({
                        name = "electric-beam",
                        position = pos,
                        source_position = pos,
                        target = target,
                        duration = 35
                    })
                end

                target.damage(2500, safe_force, "electric")

                if target.valid and target.health > 0 then
                    local t_type = target.type
                    if t_type == "unit" or t_type == "character" then
                        surface.create_entity({
                            name = "slowdown-sticker",
                            position = target.position,
                            target = target
                        })
                    end
                    if t_type == "unit" and target.is_updatable then
                        target.disabled_by_script = true
                        local uid = target.unit_number
                        if uid then reboot_ticks[uid] = unit_wake_tick end
                        local idx = #stunned_units + 1
                        stunned_units[idx] = target
                        stunned_uids[idx] = uid or false
                    end
                end
            end
        end
    end

    -- 3. Local EMP blackout & capacitor/buffer wipe across outer_r (also disables Aegis Laser PD!)
    local electric_targets = surface.find_entities_filtered({
        position = pos,
        radius = outer_r,
        type = EMP_ELECTRIC_TYPES
    })
    for i = 1, #electric_targets do
        local machine = electric_targets[i]
        if machine.valid and machine.force.name ~= "neutral" then
            local buf = machine.electric_buffer_size
            if buf and buf > 0 then
                machine.energy = 0
            end
            if machine.is_updatable then
                machine.disabled_by_script = true
                local uid = machine.unit_number
                if uid then
                    reboot_ticks[uid] = machine_wake_tick
                end
                local idx = #blackout_machines + 1
                blackout_machines[idx] = machine
                blackout_uids[idx] = uid or false
            end
        end
    end

    if #stunned_units > 0 then
        schedule_task(unit_wake_tick, {
            strike_type = "end_blackout",
            machines = stunned_units,
            uids = stunned_uids,
            surface = surface
        })
    end

    if #blackout_machines > 0 then
        schedule_task(machine_wake_tick, {
            strike_type = "end_blackout",
            machines = blackout_machines,
            uids = blackout_uids,
            surface = surface
        })
    end

    -- 4. Connected grid surge drain (1 hidden 250GW C++ sink per unique electric network)
    local surge_ticks = drain_ticks or 0
    if surge_ticks > 0 and prototypes.entity["orbital-emp-grid-drain"] then
        local poles = surface.find_entities_filtered({
            position = pos,
            radius = outer_r,
            type = "electric-pole"
        })
        local drained_networks = {}
        for i = 1, #poles do
            local pole = poles[i]
            if pole.valid then
                local net_id = pole.electric_network_id
                if net_id and not drained_networks[net_id] then
                    drained_networks[net_id] = true
                    local drain = surface.create_entity({
                        name = "orbital-emp-grid-drain",
                        position = pole.position,
                        force = pole.force
                    })
                    if drain and drain.valid then
                        schedule_task(current_tick + surge_ticks, {
                            strike_type = "destroy_entity",
                            entity = drain,
                            surface = surface
                        })
                    end
                end
            end
        end
    end
end


-- ==============================================================================
-- DESIGNATOR FIRING LOGIC
-- ==============================================================================
script.on_event(defines.events.on_player_selected_area, function(event)
    if event.item ~= DESIGNATOR_NAME then return end

    local player = game.get_player(event.player_index)
    if not player then return end

    local surface = event.surface
    if not surface or not surface.valid then return end

    if surface.platform then
        player.print("Orbital strikes can only be called down on planetary surfaces.")
        return
    end

    local selected_map = storage.selected_payload
    local strike_type = selected_map and selected_map[player.index]

    if not strike_type or not STRIKE_TO_INFO[strike_type] then
        player.print("Strike Aborted: Select a payload in the Orbital Strike bar first.")
        refresh_hud(player)
        return
    end

    local info = STRIKE_TO_INFO[strike_type]
    local payload_name = info.payload
    local needs_ion_fluid = (strike_type == "orbital-laser")

    local found_bay = nil
    local found_inv = nil
    local found_quality = nil
    local found_platform_surface = nil
    local firing_platform_name = ""

    local orbit_ion_bays = {}
    local total_ion_fluid = 0
    local primary_ion_bay = nil
    local primary_ion_amount = -1

    for _, platform in pairs(player.force.platforms) do
        if platform.space_location and platform.space_location.name == surface.name then
            local platform_surface = platform.surface
            if platform_surface and platform_surface.valid then
                if not found_bay then
                    local bays = platform_surface.find_entities_filtered({
                        name = "orbital-weapons-bay",
                        force = player.force
                    })
                    for i = 1, #bays do
                        local bay = bays[i]
                        local inv = bay.get_inventory(defines.inventory.chest)
                        if inv then
                            local stack = inv.find_item_stack(payload_name)
                            if stack and stack.valid_for_read then
                                found_bay = bay
                                found_inv = inv
                                found_quality = stack.quality
                                found_platform_surface = platform_surface
                                firing_platform_name = platform.name
                                break
                            end
                        end
                    end
                end

                if needs_ion_fluid then
                    local ion_bays = platform_surface.find_entities_filtered({
                        name = ION_BAY_NAME,
                        force = player.force
                    })
                    for i = 1, #ion_bays do
                        local ib = ion_bays[i]
                        local amt = ib.get_fluid_count(ION_FLUID_NAME)
                        if amt > 0 then
                            orbit_ion_bays[#orbit_ion_bays + 1] = ib
                            total_ion_fluid = total_ion_fluid + amt
                            if amt > primary_ion_amount then
                                primary_ion_amount = amt
                                primary_ion_bay = ib
                            end
                        end
                    end
                end
            end
        end
    end

    if not found_bay then
        player.print("Strike Aborted: No " .. info.label .. " payloads available in any Orbital Weapons Bay above " .. surface.name .. "!")
        refresh_hud(player)
        return
    end

    if needs_ion_fluid and total_ion_fluid < ION_COST_PER_SHOT then
        player.print(
            "Strike Aborted: Orbital Ion-Beam Bay needs " .. ION_COST_PER_SHOT ..
            " Ion Beam charge above " .. surface.name ..
            " (currently " .. m_floor(total_ion_fluid) .. ")."
        )
        refresh_hud(player)
        return
    end

    found_inv.remove({name = payload_name, quality = found_quality, count = 1})

    local center_x = (event.area.left_top.x + event.area.right_bottom.x) * 0.5
    local center_y = (event.area.left_top.y + event.area.right_bottom.y) * 0.5

    if needs_ion_fluid then
        -- 1. Deduct 1,000 Ion Beam fluid (Factorio 2.1 extract_fluid safe)
        local remaining = ION_COST_PER_SHOT
        for i = 1, #orbit_ion_bays do
            if remaining <= 0 then break end
            local ib = orbit_ion_bays[i]
            if ib.valid then
                local removed = ib.extract_fluid
                    and ib.extract_fluid({name = ION_FLUID_NAME, amount = remaining})
                    or ib.remove_fluid({name = ION_FLUID_NAME, amount = remaining})
                remaining = remaining - removed
            end
        end

        local delay = ION_CHARGE_TICKS -- 9.0s total
        local descend_ticks = 120      -- 2.0s descent (spawns at t=1.0s, lands at t=3.0s)
        if descend_ticks >= ION_BEACON_LAND_TICKS then
            descend_ticks = ION_BEACON_LAND_TICKS - 1
        end
        local descend_start = game.tick + (ION_BEACON_LAND_TICKS - descend_ticks)

        -- 2. Launch targeting beacon off the Weapons Bay (t = 0.0s)
        schedule_task(game.tick + 1, {
            strike_type = "visual_launch",
            target = found_bay.position,
            surface = found_platform_surface,
            force = found_bay.force
        })

        -- 3. Start 9.0s continuous beam + ion-bay-fire.ogg on the Ion-Beam Bay (t = 0.0s)
        if primary_ion_bay and primary_ion_bay.valid then
            schedule_task(game.tick + 1, {
                strike_type = "visual_ion_launch",
                target = primary_ion_bay.position,
                surface = primary_ion_bay.surface,
                force = primary_ion_bay.force
            })
        end

        -- 4. Descend beacon onto planet (t = 1.0s -> lands t = 3.0s -> C++ strike at t = 9.0s)
        schedule_task(descend_start, {
            strike_type = "ion_beacon_descend",
            target = {x = center_x, y = center_y},
            descend_ticks = descend_ticks,
            surface = surface,
            force = player.force
        })

        player.print({"orbital-message.strike-inbound", info.label, delay / 60, firing_platform_name})
    else
        local setting_name = DELAY_SETTINGS[strike_type] or "orbital-strike-standard-delay"
        local delay = settings.global[setting_name].value * 60

        schedule_task(game.tick + 120, {
            strike_type = "visual_launch",
            target = found_bay.position,
            surface = found_platform_surface,
            force = found_bay.force
        })

        schedule_task(game.tick + delay, {
            strike_type = strike_type,
            target = {x = center_x, y = center_y},
            surface = surface,
            force = player.force
        })

        player.print({"orbital-message.strike-inbound", info.label, delay / 60, firing_platform_name})
    end

    refresh_hud(player)
end)


-- ==============================================================================
-- ORBITAL STRIKE EXECUTION LOOP (TICK-BUCKETED DISPATCHER)
-- ==============================================================================
on_strike_tick = function(event)
    local buckets = storage.tasks_by_tick
    if not buckets then
        storage.pending_task_count = 0
        script.on_event(defines.events.on_tick, nil)
        return
    end

    local tick = event.tick
    local bucket = buckets[tick]
    if not bucket then return end

    buckets[tick] = nil
    local count = #bucket

    for i = 1, count do
        local strike = bucket[i]
        local pos = strike.target
        local surface = strike.surface
        local s_type = strike.strike_type

        if surface and surface.valid then

            -- ===========================================================
            -- POINT-DEFENSE LOCK-ON TRACKING & TURRET ORIENTATION SLEW
            -- ===========================================================
            if s_type == "pd_track_laser" then
                local beam = strike.beam
                if beam and beam.valid then
                    local warhead = strike.warhead
                    local turret = strike.turret
                    local active = (tick < strike.end_tick)
                        and (not turret or turret.valid)
                        and (not warhead or warhead.valid)

                    if active then
                        local cur_pos
                        if warhead and warhead.valid then
                            cur_pos = warhead.position
                        else
                            local frac = (tick - strike.start_tick) / m_max(1, strike.end_tick - strike.start_tick)
                            cur_pos = {
                                x = strike.start_pos.x + (strike.end_pos.x - strike.start_pos.x) * frac,
                                y = strike.start_pos.y + (strike.end_pos.y - strike.start_pos.y) * frac
                            }
                        end

                        if turret and turret.valid then
                            local ori = slew_turret_toward(turret, cur_pos, strike.turn_step)
                            local src = get_turret_muzzle(strike.turret_pos, ori, strike.muzzle_dist, strike.muzzle_y_offset)
                            beam.set_beam_source(src)
                        end
                        beam.set_beam_target(cur_pos)
                        schedule_task(tick + PD_LASER_TRACK_INTERVAL, strike)
                    else
                        beam.destroy()
                    end
                end

            elseif s_type == "pd_track_ciws" then
                local warhead = strike.warhead
                local turret = strike.turret
                local active = (strike.shots_left > 0)
                    and (tick < strike.end_tick)
                    and (not turret or turret.valid)
                    and (not warhead or warhead.valid)

                if active then
                    local cur_pos
                    if warhead and warhead.valid then
                        cur_pos = warhead.position
                    else
                        local frac = (tick - strike.start_tick) / m_max(1, strike.end_tick - strike.start_tick)
                        cur_pos = {
                            x = strike.start_pos.x + (strike.end_pos.x - strike.start_pos.x) * frac,
                            y = strike.start_pos.y + (strike.end_pos.y - strike.start_pos.y) * frac
                        }
                    end

                    local vx, vy = 0, 0
                    local dt = strike.prev_tick and (tick - strike.prev_tick) or PD_CIWS_SHOT_INTERVAL
                    if strike.prev_pos and dt > 0 then
                        vx = (cur_pos.x - strike.prev_pos.x) / dt
                        vy = (cur_pos.y - strike.prev_pos.y) / dt
                    end

                    local t_pos = strike.turret_pos
                    local dx = cur_pos.x - t_pos.x
                    local dy = cur_pos.y - t_pos.y
                    local flight_ticks = m_sqrt(dx * dx + dy * dy) / PD_CIWS_TRACER_SPEED

                    local aim_x = cur_pos.x + (vx * flight_ticks) + (m_random() * 2.4 - 1.2)
                    local aim_y = cur_pos.y + (vy * flight_ticks) + (m_random() * 2.4 - 1.2)
                    if strike.max_y and aim_y > strike.max_y then
                        aim_y = strike.max_y
                    end
                    local aim_pos = {x = aim_x, y = aim_y}

                    local ori = slew_turret_toward(turret, aim_pos, strike.turn_step)
                    local src = get_turret_muzzle(t_pos, ori, strike.muzzle_dist, strike.muzzle_y_offset)

                    surface.create_entity({
                        name = "orbital-ciws-tracer",
                        position = src,
                        target = aim_pos,
                        force = resolve_safe_force(strike.force),
                        speed = PD_CIWS_TRACER_SPEED
                    })

                    if cached_ciws_sound_valid == nil then
                        cached_ciws_sound_valid = (helpers and helpers.is_valid_sound_path("orbital-ciws-shot-sound")) or false
                    end
                    if cached_ciws_sound_valid then
                        surface.play_sound({path = "orbital-ciws-shot-sound", position = src})
                    end

                    if strike.prev_pos then
                        strike.prev_pos.x = cur_pos.x
                        strike.prev_pos.y = cur_pos.y
                    else
                        strike.prev_pos = {x = cur_pos.x, y = cur_pos.y}
                    end
                    strike.prev_tick = tick
                    strike.shots_left = strike.shots_left - 1
                    schedule_task(tick + PD_CIWS_SHOT_INTERVAL, strike)
                end

            elseif s_type == "pd_track_ram" then
                local warhead = strike.warhead
                local turret = strike.turret
                local active = (tick <= strike.end_tick)
                    and (not turret or turret.valid)
                    and (not warhead or warhead.valid or not strike.launched)

                if active then
                    local track_pos
                    if not strike.launched and tick >= (strike.launch_tick - 6) then
                        track_pos = strike.aim_pos
                    elseif warhead and warhead.valid then
                        track_pos = warhead.position
                    else
                        local frac = (tick - strike.start_tick) / m_max(1, strike.end_tick - strike.start_tick)
                        track_pos = {
                            x = strike.start_pos.x + (strike.end_pos.x - strike.start_pos.x) * frac,
                            y = strike.start_pos.y + (strike.end_pos.y - strike.start_pos.y) * frac
                        }
                    end

                    local ori = slew_turret_toward(turret, track_pos, strike.turn_step)

                    if not strike.launched and tick >= strike.launch_tick then
                        strike.launched = true
                        local src = get_turret_muzzle(strike.turret_pos, ori, strike.muzzle_dist, strike.muzzle_y_offset)
                        surface.create_entity({
                            name = "orbital-ram-interceptor",
                            position = src,
                            target = strike.aim_pos,
                            force = resolve_safe_force(strike.force),
                            speed = strike.launch_speed or PD_RAM_BASE_SPEED
                        })
                    end

                    if tick < strike.end_tick then
                        schedule_task(tick + PD_RAM_TRACK_INTERVAL, strike)
                    end
                end

            elseif s_type == "pd_intercept_boom" then
                local boom_pos = pos
                if strike.warhead and strike.warhead.valid then
                    boom_pos = strike.warhead.position
                    strike.warhead.destroy()
                end
                surface.create_entity({name = "big-artillery-explosion", position = boom_pos})
                surface.create_entity({name = "explosion", position = boom_pos})
                rendering.draw_text({
                    text = "INTERCEPTED!",
                    surface = surface,
                    target = boom_pos,
                    color = {r = 0.2, g = 1.0, b = 0.55},
                    time_to_live = 90,
                    alignment = "center",
                    scale = 1.6
                })

            elseif s_type == "pd_breach_text" then
                rendering.draw_text({
                    text = "BREACHED (" .. (strike.remaining_ehp or 0) .. " EHP left)",
                    surface = surface,
                    target = pos,
                    color = {r = 1.0, g = 0.45, b = 0.15},
                    time_to_live = 75,
                    alignment = "center",
                    scale = 1.3
                })

            elseif s_type == "clear_mirv_id" then
                if storage.mirv_emp_pending and strike.mirv_id then
                    storage.mirv_emp_pending[strike.mirv_id] = nil
                end

            -- ===========================================================
            -- VISUAL MISSILE LAUNCH (Platform Side)
            -- ===========================================================
            elseif s_type == "visual_launch" then
                local space_target = {x = pos.x, y = pos.y - 150}
                surface.create_entity({
                    name = "orbital-blast-off-missile",
                    position = pos,
                    target = space_target,
                    force = resolve_safe_force(strike.force),
                    speed = 0.1
                })
                surface.create_entity({name = "explosion", position = pos})

            -- ===========================================================
            -- VISUAL ION BEAM DISCHARGE (Platform Side)
            -- ===========================================================
            elseif s_type == "visual_ion_launch" then
                if prototypes.entity["orbital-ion-bay-beam-visual"] then
                    surface.create_entity({
                        name = "orbital-ion-bay-beam-visual",
                        position = pos
                    })
                end

            -- ===========================================================
            -- ION TARGETING BEACON DESCENT (Planet Side -> C++ Strike Chain)
            -- ===========================================================
            elseif s_type == "ion_beacon_descend" then
                if prototypes.entity["orbital-beacon-missile"] then
                    local safe_force = resolve_safe_force(strike.force)
                    storage.ion_impact_forces = storage.ion_impact_forces or {}
                    local q = storage.ion_impact_forces[surface.index]
                    if not q then
                        q = {}
                        storage.ion_impact_forces[surface.index] = q
                    end
                    q[#q + 1] = safe_force.name

                    local drop_height = 120
                    local speed = drop_height / m_max(1, strike.descend_ticks or 120)
                    surface.create_entity({
                        name = "orbital-beacon-missile",
                        position = {x = pos.x, y = pos.y - drop_height},
                        target = pos,
                        force = safe_force,
                        speed = speed
                    })
                end

            -- ===========================================================
            -- NUCLEAR STRIKE (1,500 EHP)
            -- ===========================================================
            elseif s_type == "nuclear" then
                local safe_force = resolve_safe_force(strike.force)
                local spawn_pos = {x = pos.x, y = pos.y - 115}
                local intercepted, pd_eng = evaluate_orbital_intercept(surface, pos, safe_force, "nuclear", tick, spawn_pos)
                if not intercepted then
                    local speed = 0.50
                    local travel = calc_accel_travel_ticks(115, speed, 0.005)
                    local warhead = surface.create_entity({
                        name = "atomic-rocket",
                        position = spawn_pos,
                        target = pos,
                        force = safe_force,
                        speed = speed
                    })
                    if pd_eng then
                        start_pd_engagement_visuals(surface, pd_eng, warhead, spawn_pos, pos, tick, travel, false)
                    end
                    schedule_task(tick + travel, {
                        strike_type = "nuclear_impact",
                        target = pos,
                        surface = surface,
                        force = safe_force
                    })
                end

            elseif s_type == "nuclear_impact" then
                local blast_radius = 45
                local core_radius = 20
                local core_r_sq = core_radius * core_radius
                local falloff_span = blast_radius - core_radius
                local max_damage = 20000
                local safe_force = resolve_safe_force(strike.force)
                local force_name = safe_force.name

                local filter = {position = pos, radius = blast_radius}
                if force_name ~= "" then
                    filter.force = force_name
                    filter.invert = true
                end
                local targets = surface.find_entities_filtered(filter)
                for j = 1, #targets do
                    local target = targets[j]
                    if target.valid and target.health then
                        local dx = target.position.x - pos.x
                        local dy = target.position.y - pos.y
                        local dist_sq = dx * dx + dy * dy

                        local applied_damage
                        if dist_sq <= core_r_sq then
                            applied_damage = max_damage
                        else
                            local dist = m_sqrt(dist_sq)
                            local damage_mult = 1 - ((dist - core_radius) / falloff_span)
                            applied_damage = max_damage * damage_mult
                        end

                        if applied_damage > 0 then
                            target.damage(applied_damage, safe_force, "explosion")
                        end
                    end
                end

                execute_emp_blackout(surface, pos, safe_force, 22.5, 45, tick, false, 180)

            -- ===========================================================
            -- EMP STRIKE (1,200 EHP)
            -- ===========================================================
            elseif s_type == "emp" then
                local safe_force = resolve_safe_force(strike.force)
                local spawn_pos = {x = pos.x, y = pos.y - 115}
                local intercepted, pd_eng = evaluate_orbital_intercept(surface, pos, safe_force, "emp", tick, spawn_pos)
                if not intercepted then
                    local speed = 0.62
                    local travel = calc_accel_travel_ticks(115, speed, 0)
                    local warhead = nil
                    if prototypes.entity["emp-rocket"] then
                        warhead = surface.create_entity({
                            name = "emp-rocket",
                            position = spawn_pos,
                            target = pos,
                            force = safe_force,
                            speed = speed
                        })
                    end
                    if pd_eng then
                        start_pd_engagement_visuals(surface, pd_eng, warhead, spawn_pos, pos, tick, travel, false)
                    end
                    schedule_task(tick + travel, {
                        strike_type = "emp_impact",
                        target = pos,
                        inner_r = 45,
                        outer_r = 150,
                        drain_ticks = 600,
                        surface = surface,
                        force = safe_force,
                        full_emp_visuals = true
                    })
                end

            elseif s_type == "emp_impact" then
                execute_emp_blackout(
                    surface, pos, resolve_safe_force(strike.force),
                    strike.inner_r, strike.outer_r, tick,
                    strike.full_emp_visuals, strike.drain_ticks
                )

            -- ===========================================================
            -- MIRV STRIKE (400 EHP PER WARHEAD — INDIVIDUAL INTERCEPTS)
            -- ===========================================================
            elseif s_type == "mirv" then
                local warheads = m_random(6, 12)
                local spread_radius = 20
                local bus_origin = {x = pos.x, y = pos.y - 135}
                local safe_force = resolve_safe_force(strike.force)

                storage.mirv_emp_pending = storage.mirv_emp_pending or {}
                local mirv_id = storage.next_mirv_id or 1
                storage.next_mirv_id = mirv_id + 1
                storage.mirv_emp_pending[mirv_id] = true

                for w = 1, warheads do
                    local r = (m_random() ^ 0.75) * spread_radius
                    local theta = m_random() * TWO_PI
                    local target_pos = {x = pos.x + (r * m_cos(theta)), y = pos.y + (r * m_sin(theta))}
                    local speed = 0.55 + (m_random() * 0.20)
                    local launch_delay = (w - 1) * 7 + m_random(1, 3)

                    schedule_task(tick + launch_delay, {
                        strike_type = "spawn_mirv_warhead",
                        target = target_pos,
                        center = pos,
                        origin = bus_origin,
                        speed = speed,
                        mirv_id = mirv_id,
                        surface = surface,
                        force = safe_force
                    })
                end

                schedule_task(tick + 420, {
                    strike_type = "clear_mirv_id",
                    mirv_id = mirv_id,
                    surface = surface
                })

            elseif s_type == "spawn_mirv_warhead" then
                local safe_force = resolve_safe_force(strike.force)
                local intercepted, pd_eng = evaluate_orbital_intercept(surface, pos, safe_force, "mirv_warhead", tick, strike.origin)
                if not intercepted then
                    local speed = strike.speed or 0.60
                    local dx = pos.x - strike.origin.x
                    local dy = pos.y - strike.origin.y
                    local dist = m_sqrt(dx * dx + dy * dy)
                    local travel = calc_accel_travel_ticks(dist, speed, 0.005)

                    local warhead = surface.create_entity({
                        name = "mirv-projectile",
                        position = strike.origin,
                        target = pos,
                        force = safe_force,
                        speed = speed
                    })
                    if pd_eng then
                        start_pd_engagement_visuals(surface, pd_eng, warhead, strike.origin, pos, tick, travel, false)
                    end

                    local mid = strike.mirv_id
                    if mid and storage.mirv_emp_pending and storage.mirv_emp_pending[mid] then
                        storage.mirv_emp_pending[mid] = nil
                        schedule_task(tick + travel, {
                            strike_type = "trigger_emp_effect",
                            target = strike.center or pos,
                            inner_r = 20,
                            outer_r = 45,
                            drain_ticks = 180,
                            surface = surface,
                            force = safe_force,
                            full_emp_visuals = false
                        })
                    end
                end

            elseif s_type == "trigger_emp_effect" then
                execute_emp_blackout(
                    surface, pos, resolve_safe_force(strike.force),
                    strike.inner_r, strike.outer_r, tick,
                    strike.full_emp_visuals, strike.drain_ticks or 180
                )

            -- ===========================================================
            -- CLUSTER MUNITIONS (800 EHP)
            -- ===========================================================
            elseif s_type == "cluster-munition" then
                local safe_force = resolve_safe_force(strike.force)
                local spawn_pos = {x = pos.x, y = pos.y - 115}
                local intercepted, pd_eng = evaluate_orbital_intercept(surface, pos, safe_force, "cluster-munition", tick, spawn_pos)
                if not intercepted then
                    if pd_eng then
                        start_pd_engagement_visuals(surface, pd_eng, nil, spawn_pos, pos, tick, 85, false)
                    end
                    for j = 1, 8 do
                        local delay = (j - 1) * 4 + m_random(1, 3)
                        local r = (m_random() ^ 0.7) * 14
                        local theta = m_random() * TWO_PI
                        local target_x = pos.x + (r * m_cos(theta))
                        local target_y = pos.y + (r * m_sin(theta))
                        schedule_task(tick + delay, {
                            strike_type = "spawn_rocket",
                            target = {x = target_x, y = target_y},
                            origin = {x = target_x, y = target_y - 100},
                            surface = surface,
                            force = safe_force
                        })
                    end

                    local cluster_count = m_random(12, 16)
                    for j = 1, cluster_count do
                        local delay = 25 + (j - 1) * 5 + m_random(1, 3)
                        local r = (m_random() ^ 0.6) * 20
                        local theta = m_random() * TWO_PI
                        local target_x = pos.x + (r * m_cos(theta))
                        local target_y = pos.y + (r * m_sin(theta))
                        schedule_task(tick + delay, {
                            strike_type = "spawn_cluster",
                            target = {x = target_x, y = target_y},
                            origin = {x = pos.x, y = pos.y - 80},
                            surface = surface,
                            force = safe_force
                        })
                    end

                    schedule_task(tick + 135, {
                        strike_type = "cluster_saturation",
                        target = pos,
                        radius = 22,
                        surface = surface,
                        force = safe_force
                    })
                end

            elseif s_type == "spawn_rocket" then
                local safe_force = resolve_safe_force(strike.force)
                surface.create_entity({
                    name = "explosive-rocket",
                    position = strike.origin,
                    target = pos,
                    force = safe_force,
                    speed = 1
                })
                schedule_task(tick + 100, {
                    strike_type = "rocket_impact",
                    target = pos,
                    surface = surface,
                    force = safe_force
                })

            elseif s_type == "rocket_impact" then
                local safe_force = resolve_safe_force(strike.force)
                surface.create_entity({name = "big-artillery-explosion", position = pos})
                local targets = surface.find_entities_filtered({position = pos, radius = 12})
                for j = 1, #targets do
                    local target = targets[j]
                    if target.valid and target.health then
                        target.damage(2500, safe_force, "explosion")
                    end
                end

            elseif s_type == "spawn_cluster" then
                local speed = 0.85 + (m_random() * 0.25)
                surface.create_entity({
                    name = "cluster-grenade",
                    position = strike.origin,
                    target = pos,
                    force = resolve_safe_force(strike.force),
                    speed = speed
                })

            elseif s_type == "cluster_saturation" then
                local safe_force = resolve_safe_force(strike.force)
                local targets = surface.find_entities_filtered({position = pos, radius = strike.radius or 22})
                for j = 1, #targets do
                    local target = targets[j]
                    if target.valid and target.health then
                        target.damage(1500, safe_force, "explosion")
                    end
                end

            -- ===========================================================
            -- CHEMICAL STRIKE (600 EHP)
            -- ===========================================================
            elseif s_type == "chemical" then
                local safe_force = resolve_safe_force(strike.force)
                local spawn_pos = {x = pos.x, y = pos.y - 115}
                local intercepted, pd_eng = evaluate_orbital_intercept(surface, pos, safe_force, "chemical", tick, spawn_pos)
                if not intercepted then
                    local speed = 0.45
                    local travel = calc_accel_travel_ticks(115, speed, 0.01)
                    local warhead = surface.create_entity({
                        name = "explosive-rocket",
                        position = spawn_pos,
                        target = pos,
                        force = safe_force,
                        speed = speed
                    })
                    if pd_eng then
                        start_pd_engagement_visuals(surface, pd_eng, warhead, spawn_pos, pos, tick, travel, false)
                    end
                    schedule_task(tick + travel, {
                        strike_type = "chemical_impact",
                        target = pos,
                        surface = surface,
                        force = safe_force
                    })
                end

            elseif s_type == "chemical_impact" then
                local safe_force = resolve_safe_force(strike.force)
                surface.create_entity({name = "big-artillery-explosion", position = pos})

                local spread = 20
                for _ = 1, 10 do
                    local offset_x = (m_random() * (spread * 2)) - spread
                    local offset_y = (m_random() * (spread * 2)) - spread
                    local delay = m_random(1, 200)
                    schedule_task(tick + delay, {
                        strike_type = "spawn_poison",
                        target = {x = pos.x + offset_x, y = pos.y + offset_y},
                        surface = surface,
                        force = safe_force
                    })
                end

                local targets = surface.find_entities_filtered({
                    position = pos,
                    radius = 40,
                    type = SPAWNER_TURRET_TYPES
                })
                for j = 1, #targets do
                    local target = targets[j]
                    if target.valid and target.health then
                        target.damage(7500, safe_force, "acid")
                    end
                end

                for s = 1, 15 do
                    schedule_task(tick + (s * 120), {
                        strike_type = "chemical_decay",
                        target = pos,
                        radius = 25,
                        surface = surface,
                        force = safe_force
                    })
                end

            elseif s_type == "spawn_poison" then
                surface.create_entity({name = "poison-cloud", position = pos})
                surface.create_entity({name = "poison-cloud", position = {x = pos.x + 2.5, y = pos.y + 2.5}})

            elseif s_type == "chemical_decay" then
                local safe_force = resolve_safe_force(strike.force)
                local force_name = safe_force.name
                local targets = surface.find_entities_filtered({
                    position = pos,
                    radius = strike.radius or 25,
                    type = BIO_TARGET_TYPES
                })
                for j = 1, #targets do
                    local t = targets[j]
                    if t.valid and t.health and t.force.name ~= force_name then
                        t.damage(250, safe_force, "acid")
                    end
                end

            -- ===========================================================
            -- PLAGUE STRIKE (600 EHP)
            -- ===========================================================
            elseif s_type == "plague" then
                local safe_force = resolve_safe_force(strike.force)
                local spawn_pos = {x = pos.x, y = pos.y - 115}
                local intercepted, pd_eng = evaluate_orbital_intercept(surface, pos, safe_force, "plague", tick, spawn_pos)
                if not intercepted then
                    local speed = 0.45
                    local travel = calc_accel_travel_ticks(115, speed, 0.01)
                    local warhead = surface.create_entity({
                        name = "explosive-rocket",
                        position = spawn_pos,
                        target = pos,
                        force = safe_force,
                        speed = speed
                    })
                    if pd_eng then
                        start_pd_engagement_visuals(surface, pd_eng, warhead, spawn_pos, pos, tick, travel, false)
                    end
                    schedule_task(tick + travel, {
                        strike_type = "plague_impact",
                        target = pos,
                        surface = surface,
                        force = safe_force
                    })
                end

            elseif s_type == "plague_impact" then
                local safe_force = resolve_safe_force(strike.force)
                local radius = 25
                if prototypes.entity["plague-scorchmark"] then
                    surface.create_entity({name = "plague-scorchmark", position = pos})
                end
                surface.create_entity({name = "explosion", position = pos})

                for _ = 1, 40 do
                    local r = m_random() * radius
                    local theta = m_random() * TWO_PI
                    surface.create_entity({
                        name = "plague-cloud",
                        position = {x = pos.x + (r * m_cos(theta)), y = pos.y + (r * m_sin(theta))}
                    })
                end

                local infected_batch = {}
                local frenzy_force = game.forces["plague_frenzy"]
                if frenzy_force and frenzy_force.valid then
                    local targets = surface.find_entities_filtered({
                        position = pos,
                        radius = radius,
                        type = BIO_TARGET_TYPES,
                        force = "enemy"
                    })
                    for j = 1, #targets do
                        local entity = targets[j]
                        if entity.valid then
                            local roll = m_random()
                            local convert = (entity.type == "unit" and roll <= 0.66)
                                or ((entity.type == "unit-spawner" or entity.type == "turret") and roll <= 0.50)

                            if convert then
                                entity.force = frenzy_force
                                infected_batch[#infected_batch + 1] = entity
                            end
                        end
                    end
                end

                if #infected_batch > 0 then
                    schedule_task(tick + 3600, {
                        strike_type = "kill_infected_batch",
                        entities = infected_batch,
                        surface = surface
                    })
                end

                for s = 1, 60 do
                    schedule_task(tick + (s * 60), {
                        strike_type = "plague_decay",
                        target = pos,
                        radius = radius,
                        surface = surface,
                        force = safe_force
                    })
                end

            elseif s_type == "plague_decay" then
                local safe_force = resolve_safe_force(strike.force)
                local force_name = safe_force.name
                local targets = surface.find_entities_filtered({
                    position = pos,
                    radius = strike.radius,
                    type = BIO_TARGET_TYPES
                })
                for j = 1, #targets do
                    local t = targets[j]
                    if t.valid and t.health and t.force.name ~= force_name then
                        t.damage(100, safe_force, "acid")
                    end
                end

            -- ===========================================================
            -- TUNGSTEN KINETIC STRIKE (2,500 EHP, 50% BALLISTIC RESIST)
            -- ===========================================================
            elseif s_type == "tungsten" then
                local safe_force = resolve_safe_force(strike.force)
                local spawn_pos = {x = pos.x, y = pos.y - 115}
                local intercepted, pd_eng = evaluate_orbital_intercept(surface, pos, safe_force, "tungsten", tick, spawn_pos)
                if not intercepted then
                    if pd_eng then
                        start_pd_engagement_visuals(surface, pd_eng, nil, spawn_pos, pos, tick, 45, false)
                    end
                    local shockwave_radius = 12

                    surface.play_sound({path = "ash-cloud-explosion-sound", position = pos, volume = 5.0})
                    surface.create_entity({name = "huge-scorchmark", position = pos})
                    surface.create_entity({name = "big-demolisher-fissure", position = pos})
                    surface.create_entity({name = "big-demolisher-fissure-damage-explosion", position = pos})
                    surface.create_entity({name = "big-demolisher-fissure-explosion", position = pos})

                    for _ = 1, 15 do
                        local angle = m_random() * TWO_PI
                        local dist = m_random() * (shockwave_radius - 2)
                        local splash_pos = {
                            x = pos.x + (m_cos(angle) * dist),
                            y = pos.y + (m_sin(angle) * dist)
                        }
                        surface.create_entity({name = "small-demolisher-fissure-damage-explosion", position = splash_pos})
                        surface.create_entity({name = "small-demolisher-fissure-explosion", position = splash_pos})
                    end

                    local targets = surface.find_entities_filtered({position = pos, radius = shockwave_radius})
                    for j = 1, #targets do
                        local target = targets[j]
                        if target.valid and target.health then
                            target.damage(10000, safe_force, "physical")
                        end
                    end
                end

            -- ===========================================================
            -- CLEANUP & REBOOT HANDLERS
            -- ===========================================================
            elseif s_type == "end_blackout" then
                local reboot_ticks = storage.emp_reboot_ticks
                local machines = strike.machines
                local uids = strike.uids
                if machines then
                    for j = 1, #machines do
                        local machine = machines[j]
                        local uid = uids and uids[j] or nil
                        if uid and reboot_ticks then
                            if reboot_ticks[uid] == tick then
                                reboot_ticks[uid] = nil
                                if machine and machine.valid and machine.is_updatable then
                                    machine.disabled_by_script = false
                                end
                            end
                        elseif machine and machine.valid and machine.is_updatable then
                            machine.disabled_by_script = false
                        end
                    end
                end

            elseif s_type == "destroy_entity" then
                local entity = strike.entity
                if entity and entity.valid then
                    entity.destroy()
                end

            elseif s_type == "kill_infected_batch" then
                local entities = strike.entities
                local has_burst = prototypes.entity["plague-burst-cloud"] ~= nil
                local bursts_spawned = 0
                if entities then
                    for j = 1, #entities do
                        local entity = entities[j]
                        if entity and entity.valid then
                            if has_burst and bursts_spawned < MAX_PLAGUE_BURST_CLOUDS then
                                bursts_spawned = bursts_spawned + 1
                                surface.create_entity({name = "plague-burst-cloud", position = entity.position})
                            end
                            entity.die()
                        end
                    end
                end
            end
        end
    end

    local remaining = (storage.pending_task_count or count) - count
    if remaining <= 0 then
        storage.pending_task_count = 0
        script.on_event(defines.events.on_tick, nil)
    else
        storage.pending_task_count = remaining
    end
end


-- ==============================================================================
-- MISSILE-DRIVEN ION STRIKE (t = 9.0s: 2s BEAM CLUSTER + EMP; AoE DAMAGE IN C++)
-- ==============================================================================
script.on_event(defines.events.on_script_trigger_effect, function(event)
    if event.effect_id ~= "orbital-ion-strike" then return end

    local surface = game.surfaces[event.surface_index]
    if not surface or not surface.valid then return end

    local pos = event.target_position or event.source_position
    if not pos then return end

    local force = game.forces["player"]
    local by_surf = storage.ion_impact_forces
    local q = by_surf and by_surf[event.surface_index]
    if q and #q > 0 then
        local fname = table.remove(q, 1)
        if #q == 0 then
            by_surf[event.surface_index] = nil
        end
        if fname and game.forces[fname] and game.forces[fname].valid then
            force = game.forces[fname]
        end
    end

    -- 8 offset 2.0s Ion Beams around the center beam spawned by the C++ trigger
    if prototypes.entity["custom-ion-beam-visual"] then
        for _ = 1, 8 do
            surface.create_entity({
                name = "custom-ion-beam-visual",
                position = {x = pos.x + m_random(-4, 4), y = pos.y + m_random(-4, 4)}
            })
        end
    end

    if prototypes.entity["custom-ion-explosion"] then
        for _ = 1, 12 do
            local r = m_random(5, 20)
            local theta = m_random() * TWO_PI
            surface.create_entity({
                name = "custom-ion-explosion",
                position = {x = pos.x + (r * m_cos(theta)), y = pos.y + (r * m_sin(theta))}
            })
        end
    end

    if prototypes.entity["huge-scorchmark"] then
        for _ = 1, 8 do
            local r = m_random(5, 15)
            local theta = m_random() * TWO_PI
            surface.create_entity({
                name = "huge-scorchmark",
                position = {x = pos.x + (r * m_cos(theta)), y = pos.y + (r * m_sin(theta))}
            })
        end
    end

    schedule_task(event.tick + 10, {
        strike_type = "trigger_emp_effect",
        target = pos,
        inner_r = 60,
        outer_r = 100,
        drain_ticks = 180,
        surface = surface,
        force = force,
        full_emp_visuals = false
    })
end)