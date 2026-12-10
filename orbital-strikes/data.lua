local IMAGE_SIZE = 256

data:extend({
    {
        type = "item-subgroup",
        name = "orbital-payloads",
        group = "space", -- Places the row in the Space tab (use "combat" for the Combat tab)
        order = "z[orbital-payloads]"
    }
})

-- ==========================================
-- HELPER FUNCTIONS
-- ==========================================

local function make_payload(name, icon_path, belt_path, order)
    return {
        type = "item",
        name = name .. "-payload",
        icon = icon_path,
        icon_size = IMAGE_SIZE,
        icon_mipmaps = 1,
        pictures = {
            {
                filename = belt_path,
                size = IMAGE_SIZE,
                scale = 0.125
            }
        },
        subgroup = "orbital-payloads",
        order = "a[" .. order .. "-" .. name .. "]",
        stack_size = 1,
        weight = 100000
    }
end

local function make_custom_sound(filename)
    return {
        aggregation = { max_count = 1, remove = true, progress_threshold = 0.8 },
        audible_distance_modifier = 20,
        variations = { { filename = "__orbital-strikes__/sounds/" .. filename, volume = 4.0 } }
    }
end

local function apply_tint(node, tint)
    if type(node) == "table" then
        if node.filename or node.stripes then node.tint = tint end
        for _, v in pairs(node) do apply_tint(v, tint) end
    end
end

data:extend({
    {
        type = "sound",
        name = "ash-cloud-explosion-sound",
        category = "explosion",
        variations = {
            {
                filename = "__space-age__/sound/explosions/ash-cloud-explosion.ogg",
                volume = 3.0
            }
        },
        audible_distance_modifier = 3.0
    },
    {
        type = "sound",
        name = "orbital-ion-impact-sound",
        category = "explosion",
        aggregation = { max_count = 1, remove = true, count_already_playing = true },
        audible_distance_modifier = 20,
        variations = {
            {
                filename = "__orbital-strikes__/sounds/mushroom-nuke.ogg",
                volume = 4.0
            }
        }
    }
})

-- ==========================================
-- 1. DEFINE THE ORBITAL WEAPONS BAY (Launch Tube)
-- ==========================================

local weapons_bay = table.deepcopy(data.raw["container"]["steel-chest"])
weapons_bay.name = "orbital-weapons-bay"

-- Strip away any planetary gravity/pressure restrictions
weapons_bay.surface_conditions = nil

-- UI & INVENTORY ICON
weapons_bay.icon = "__orbital-strikes__/graphics/entity/orbital-weapons-bay.png"
weapons_bay.icon_size = 256
weapons_bay.icon_mipmaps = 1

weapons_bay.minable = {mining_time = 0.5, result = "orbital-weapons-bay"}
weapons_bay.max_health = 2000
weapons_bay.inventory_size = 6

-- 4x4 Footprint coordinates
weapons_bay.collision_box = {{-1.9, -1.9}, {1.9, 1.9}}
weapons_bay.selection_box = {{-2.0, -2.0}, {2.0, 2.0}}

-- THE IN-WORLD GRAPHIC
weapons_bay.picture = {
    layers = {
        {
            filename = "__orbital-strikes__/graphics/entity/orbital-weapons-bay.png",
            priority = "extra-high",
            width = 256,
            height = 256,
            shift = {0, 0},
            scale = 0.55 -- Exactly 4 tiles wide
        }
    }
}

-- Define the Item for the Bay
local weapons_bay_item = table.deepcopy(data.raw["item"]["steel-chest"])
weapons_bay_item.name = "orbital-weapons-bay"
weapons_bay_item.place_result = "orbital-weapons-bay"
weapons_bay_item.icon = "__orbital-strikes__/graphics/entity/orbital-weapons-bay.png"
weapons_bay_item.icon_size = 256
weapons_bay_item.subgroup = "space-related"
weapons_bay_item.order = "a[items]-a[orbital-weapons-bay]"
weapons_bay_item.stack_size = 10
weapons_bay_item.weight = 100000 -- 10 per rocket

data:extend({weapons_bay, weapons_bay_item})

-- ==========================================
-- 1B. DEFINE THE ORBITAL ION-BEAM BAY (6,000 Fluid Storage Tank)
-- ==========================================
local ION_FLUID_NAME = "ion-beam" -- Change if using another fluid (e.g. "fusion-plasma")

local empty_sprite = {
    filename = "__core__/graphics/empty.png",
    priority = "extra-high",
    width = 1,
    height = 1
}

local ion_bay_sprite = {
    layers = {
        {
            filename = "__orbital-strikes__/graphics/entity/ion-beam-bay.png",
            priority = "extra-high",
            width = 256,
            height = 256,
            shift = {0, 0},
            scale = 0.55 -- Matches orbital-weapons-bay 4x4 footprint
        }
    }
}

local ion_bay = table.deepcopy(data.raw["storage-tank"]["storage-tank"])
ion_bay.name = "ion-beam-bay"
ion_bay.surface_conditions = nil -- Allow placement on Space Platforms
ion_bay.icons = nil
ion_bay.icon = "__orbital-strikes__/graphics/entity/ion-beam-bay.png"
ion_bay.icon_size = 256
ion_bay.icon_mipmaps = 1
ion_bay.minable = {mining_time = 0.5, result = "ion-beam-bay"}
ion_bay.max_health = 2000

-- Capped to 3 simultaneous voices so rows of bays never starve other game sounds
ion_bay.working_sound = {
    sound = {
        filename = "__space-age__/sound/entity/electromagnetic-plant/electromagnetic-plant-loop.ogg",
        volume = 0.55,
        speed = 0.65
    },
    idle_sound = {
        filename = "__base__/sound/substation.ogg",
        volume = 0.35
    },
    match_volume_to_activity = true,
    max_sounds_per_prototype = 3,
    audible_distance_modifier = 0.6,
    fade_in_ticks = 15,
    fade_out_ticks = 20
}

-- 4x4 Footprint (matches orbital-weapons-bay)
ion_bay.collision_box = {{-1.9, -1.9}, {1.9, 1.9}}
ion_bay.selection_box = {{-2.0, -2.0}, {2.0, 2.0}}
ion_bay.two_direction_only = false

-- 6,000-unit Ion Beam fluid box (aligned pass-through pairs; R/H/V shifts alignment)
ion_bay.fluid_box = {
    volume = 6000,
    filter = ION_FLUID_NAME,
    pipe_covers = pipecoverspictures(),
    pipe_connections = {
        {flow_direction = "input-output", direction = defines.direction.north, position = {-0.5, -1.5}},
        {flow_direction = "input-output", direction = defines.direction.south, position = {-0.5,  1.5}},
        {flow_direction = "input-output", direction = defines.direction.east,  position = { 1.5, -0.5}},
        {flow_direction = "input-output", direction = defines.direction.west,  position = {-1.5, -0.5}}
    }
}

-- Hide vanilla tank window/fluid overlays and use custom 256x256 sprite in all orientations
ion_bay.window_bounding_box = {{0, 0}, {0, 0}}
ion_bay.pictures = {
    picture = {
        north = ion_bay_sprite,
        east  = ion_bay_sprite,
        south = ion_bay_sprite,
        west  = ion_bay_sprite
    },
    window_background = table.deepcopy(empty_sprite),
    fluid_background  = table.deepcopy(empty_sprite),
    flow_sprite       = table.deepcopy(empty_sprite),
    gas_flow = {
        filename = "__core__/graphics/empty.png",
        priority = "extra-high",
        width = 1,
        height = 1,
        frame_count = 1,
        line_length = 1
    }
}

-- Compact Alt-mode fluid badge tucked below the glowing bore
ion_bay.icon_draw_specification = {
    scale = 0.45,
    shift = {0, 0.9}
}

-- Item definition
local ion_bay_item = table.deepcopy(data.raw["item"]["storage-tank"])
ion_bay_item.name = "ion-beam-bay"
ion_bay_item.place_result = "ion-beam-bay"
ion_bay_item.icons = nil
ion_bay_item.icon = "__orbital-strikes__/graphics/entity/ion-beam-bay.png"
ion_bay_item.icon_size = 256
ion_bay_item.icon_mipmaps = 1
ion_bay_item.subgroup = "space-related"
ion_bay_item.order = "a[items]-b[ion-beam-bay]"
ion_bay_item.stack_size = 10
ion_bay_item.weight = 100000 -- 10 per rocket, matches orbital-weapons-bay

data:extend({ion_bay, ion_bay_item})

-- ==========================================
-- 2. PAYLOADS & SINGLE SPAWNABLE DESIGNATOR
-- ==========================================

data:extend({
    make_payload("nuclear",          "__orbital-strikes__/graphics/technology/nuclear-missile-icon.png",  "__orbital-strikes__/graphics/technology/nuclear-missile.png",  "a"),
    make_payload("cluster-munition", "__orbital-strikes__/graphics/technology/cluster-munition-icon.png", "__orbital-strikes__/graphics/technology/cluster-munition.png", "b"),
    make_payload("chemical",         "__orbital-strikes__/graphics/technology/chemical-missile-icon.png", "__orbital-strikes__/graphics/technology/chemical-missile.png", "c"),
    make_payload("emp",              "__orbital-strikes__/graphics/technology/emp-missile-icon.png",      "__orbital-strikes__/graphics/technology/emp-missile.png",      "d"),
    make_payload("tungsten",         "__orbital-strikes__/graphics/technology/tungsten-rod-icon.png",     "__orbital-strikes__/graphics/technology/tungsten-rod.png",     "e"),
    make_payload("mirv",             "__orbital-strikes__/graphics/technology/mirv-icon.png",             "__orbital-strikes__/graphics/technology/mirv.png",             "f"),
    make_payload("plague",           "__orbital-strikes__/graphics/technology/plague-missile-icon.png",   "__orbital-strikes__/graphics/technology/plague-missile.png",   "g"),
    make_payload("orbital-laser",    "__orbital-strikes__/graphics/technology/orbital-laser-payload-icon.png", "__orbital-strikes__/graphics/technology/orbital-laser-payload.png", "h"),

    -- Virtual targeting tool: zero inventory clutter, works in Remote View, zero entity-collection lag
    {
        type = "selection-tool",
        name = "orbital-strike-designator",
        icon = "__orbital-strikes__/graphics/technology/nuclear-remote.png",
        icon_size = IMAGE_SIZE,
        icon_mipmaps = 1,
        subgroup = "tool",
        order = "c[orbital-strike-designator]",
        stack_size = 1,
        hidden = true,
        flags = {"only-in-cursor", "not-stackable", "spawnable"},
        select = {
            mode = {"nothing"},
            cursor_box_type = "entity",
            border_color = {r = 1, g = 0.15, b = 0.1, a = 1}
        },
        alt_select = {
            mode = {"nothing"},
            cursor_box_type = "entity",
            border_color = {r = 1, g = 0.15, b = 0.1, a = 1}
        }
    },

    -- Shortcut bar button (always available; HUD shows unlocked/loaded payloads)
    {
        type = "shortcut",
        name = "give-orbital-strike-designator",
        order = "z[orbital-strikes]-a[designator]",
        action = "spawn-item",
        item_to_spawn = "orbital-strike-designator",
        associated_control_input = "give-orbital-strike-designator",
        style = "red",
        icon = "__orbital-strikes__/graphics/technology/nuclear-remote.png",
        icon_size = IMAGE_SIZE,
        small_icon = "__orbital-strikes__/graphics/technology/nuclear-remote.png",
        small_icon_size = IMAGE_SIZE
    },

    -- Hotkey: Alt + O spawns the designator directly into your cursor
    {
        type = "custom-input",
        name = "give-orbital-strike-designator",
        key_sequence = "ALT + O",
        action = "spawn-item",
        item_to_spawn = "orbital-strike-designator",
        consuming = "none"
    },

    -- Hotkey: Shift + O cycles to the next loaded payload while holding the designator
    {
        type = "custom-input",
        name = "cycle-orbital-strike-payload",
        key_sequence = "SHIFT + O",
        action = "lua",
        consuming = "none"
    }
})

-- ==========================================
-- 3. PROJECTILES, VISUALS & ION CANNON
-- ==========================================

-- Helper to safely scale explosion animations without touching stripes or sounds
local function scale_explosion_animations(node, factor)
    if type(node) ~= "table" then return end
    if node.filename or node.filenames or (node.width and node.height) then
        node.scale = (node.scale or 1) * factor
        if type(node.shift) == "table" then
            local sx = node.shift[1] or node.shift.x or 0
            local sy = node.shift[2] or node.shift.y or 0
            node.shift = {sx * factor, sy * factor}
        end
    end
    for k, v in pairs(node) do
        if type(v) == "table" and k ~= "shift" and k ~= "tint" and k ~= "stripes" then
            if not (v[1] and type(v[1]) ~= "table") then
                scale_explosion_animations(v, factor)
            end
        end
    end
end

-- Dedicated lightweight mushroom cloud for MIRV warheads
if data.raw["explosion"]["nuke-explosion"] then
    local mirv_nuke = table.deepcopy(data.raw["explosion"]["nuke-explosion"])
    mirv_nuke.name = "mirv-nuke-explosion"
    mirv_nuke.created_effect = nil
    if mirv_nuke.animations then
        scale_explosion_animations(mirv_nuke.animations, 0.65)
    end
    data:extend({mirv_nuke})
end

-- Pull vanilla nuclear boom, aftershock, and screen-shake off atomic-rocket
-- (keeps the thunderous audio while still skipping all 2,000+ shockwave projectiles)
local mirv_target_effects = {
    {
        type = "create-entity",
        entity_name = data.raw["explosion"]["nuke-explosion"] and "mirv-nuke-explosion" or "big-artillery-explosion"
    },
    {
        type = "create-entity",
        entity_name = "big-artillery-explosion"
    },
    {
        type = "create-entity",
        entity_name = "huge-scorchmark",
        check_buildability = true
    },
    {
        type = "destroy-cliffs",
        radius = 10,
        explosion_at_trigger = "explosion"
    },
    {
        type = "nested-result",
        action = {
            type = "area",
            radius = 12,
            action_delivery = {
                type = "instant",
                target_effects = {
                    {
                        type = "damage",
                        damage = {amount = 8000, type = "explosion"}
                    }
                }
            }
        }
    },
    {
        type = "nested-result",
        action = {
            type = "area",
            radius = 24,
            action_delivery = {
                type = "instant",
                target_effects = {
                    {
                        type = "damage",
                        damage = {amount = 2000, type = "explosion"}
                    }
                }
            }
        }
    }
}

local found_nuke_sound = false
local base_atomic = data.raw["projectile"]["atomic-rocket"]
if base_atomic and base_atomic.action then
    local actions = base_atomic.action.type and {base_atomic.action} or base_atomic.action
    for _, act in pairs(actions) do
        local effects = act.action_delivery and act.action_delivery.target_effects
        if effects then
            if effects.type then effects = {effects} end
            for _, eff in pairs(effects) do
                if eff.type == "play-sound" then
                    local snd_eff = table.deepcopy(eff)
                    if type(snd_eff.sound) == "table" and not snd_eff.sound[1] then
                        snd_eff.sound.aggregation = {
                            max_count = 3,
                            remove = true,
                            count_already_playing = true
                        }
                        snd_eff.sound.audible_distance_modifier = math.max(snd_eff.sound.audible_distance_modifier or 1, 5)
                    end
                    table.insert(mirv_target_effects, snd_eff)
                    found_nuke_sound = true
                elseif eff.type == "camera-effect" then
                    local cam_eff = table.deepcopy(eff)
                    cam_eff.strength = (cam_eff.strength or 6) * 0.55
                    cam_eff.duration = math.min(cam_eff.duration or 40, 35)
                    table.insert(mirv_target_effects, cam_eff)
                end
            end
        end
    end
end

-- Fallback if another mod removed play-sound from atomic-rocket
if not found_nuke_sound and data.raw["explosion"]["mirv-nuke-explosion"] then
    local fallback = make_custom_sound("mushroom-nuke.ogg")
    fallback.aggregation = { max_count = 3, remove = true, count_already_playing = true }
    data.raw["explosion"]["mirv-nuke-explosion"].sound = fallback
end

local mirv_projectile = table.deepcopy(base_atomic)
mirv_projectile.name = "mirv-projectile"
mirv_projectile.final_action = nil
mirv_projectile.action = {
    type = "direct",
    action_delivery = {
        type = "instant",
        target_effects = mirv_target_effects
    }
}
data:extend({mirv_projectile})

-- ==========================================
-- ORBITAL EMP: GRITTY CYAN NUKE, LAYERED SHOCKWAVE & 250GW GRID DRAIN
-- ==========================================
local EMP_NUKE_TINT = {r = 0.28, g = 0.68, b = 0.80, a = 1.0} -- Gritty cyan (normal blend)
local EMP_WAVE_TINT = {r = 0.56, g = 0.44, b = 0.34, a = 0.82} -- Dusty grubby brown
local EMP_WAKE_TINT = {r = 0.48, g = 0.38, b = 0.28, a = 0.65}
local EMP_WAVE_RADIUS = 45
local EMP_WAVE_SPEED  = 0.50 -- ~1.5s to reach 45 tiles

local function style_emp_animations(node, tint_color, scale_mult, force_normal_blend)
    if type(node) ~= "table" then return end
    if node.filename or node.filenames or (node.width and node.height) then
        if tint_color then node.tint = tint_color end
        if force_normal_blend then node.blend_mode = "normal" end
        if scale_mult and scale_mult ~= 1 then
            node.scale = (node.scale or 1) * scale_mult
            if type(node.shift) == "table" then
                local sx = node.shift[1] or node.shift.x or 0
                local sy = node.shift[2] or node.shift.y or 0
                node.shift = {sx * scale_mult, sy * scale_mult}
            end
        end
    end
    for k, v in pairs(node) do
        if type(v) == "table" and k ~= "shift" and k ~= "tint" and k ~= "stripes" then
            if not (v[1] and type(v[1]) ~= "table") then
                style_emp_animations(v, tint_color, scale_mult, force_normal_blend)
            end
        end
    end
end

-- A. Hidden 250GW C++ Grid Surge Drain (1 spawned per connected power network)
local base_eei = data.raw["electric-energy-interface"]["electric-energy-interface"]
if base_eei then
    local orbital_emp_drain = table.deepcopy(base_eei)
    orbital_emp_drain.name = "orbital-emp-grid-drain"
    orbital_emp_drain.flags = {
        "not-on-map", "not-blueprintable", "not-deconstructable",
        "placeable-off-grid", "not-flammable", "not-in-kill-statistics"
    }
    orbital_emp_drain.hidden = true
    orbital_emp_drain.selectable_in_game = false
    orbital_emp_drain.minable = nil
    orbital_emp_drain.corpse = nil
    orbital_emp_drain.picture = nil
    orbital_emp_drain.pictures = nil
    orbital_emp_drain.animation = nil
    orbital_emp_drain.collision_mask = {layers = {}}
    orbital_emp_drain.collision_box = {{0, 0}, {0, 0}}
    orbital_emp_drain.gui_mode = "none"
    orbital_emp_drain.energy_source = {
        type = "electric",
        buffer_capacity = "250GJ",
        usage_priority = "primary-input",
        input_flow_limit = "250GW",
        output_flow_limit = "0W"
    }
    orbital_emp_drain.energy_usage = "250GW"
    orbital_emp_drain.energy_production = "0W"
    data:extend({orbital_emp_drain})
end

-- B. Full-Size Gritty Cyan EMP Mushroom Cloud
if data.raw["explosion"]["nuke-explosion"] then
    local emp_nuke = table.deepcopy(data.raw["explosion"]["nuke-explosion"])
    emp_nuke.name = "emp-nuke-explosion"
    emp_nuke.created_effect = nil
    if emp_nuke.animations then
        style_emp_animations(emp_nuke.animations, EMP_NUKE_TINT, 1.0, true)
    end
    emp_nuke.sound = make_custom_sound("emp-missile-explosion.ogg")
    data:extend({emp_nuke})
end

-- C. Layered Dusty-Brown Expanding Shockwave (Cloned Demolisher Smoke + Trailing Wake)
local emp_wave_protos = {}
local emp_rocket_effects = {
    {
        type = "create-entity",
        entity_name = data.raw["explosion"]["emp-nuke-explosion"] and "emp-nuke-explosion" or "big-artillery-explosion"
    },
    {
        type = "create-entity",
        entity_name = "big-artillery-explosion"
    },
    {
        type = "create-entity",
        entity_name = "huge-scorchmark",
        check_buildability = true
    },
    {
        type = "destroy-cliffs",
        radius = 14,
        explosion_at_trigger = "explosion"
    },
    -- Ground-zero core detonation
    {
        type = "nested-result",
        action = {
            type = "area",
            radius = 12,
            action_delivery = {
                type = "instant",
                target_effects = {
                    {
                        type = "damage",
                        damage = {amount = 10000, type = "explosion"}
                    }
                }
            }
        }
    }
}

-- Trailing dust wake (trivial-smoke, 100% C++)
local base_wake = data.raw["trivial-smoke"]["ash-cloud-smoke"]
    or data.raw["trivial-smoke"]["nuclear-smoke"]
    or data.raw["trivial-smoke"]["fire-smoke"]
if base_wake then
    local emp_wake = table.deepcopy(base_wake)
    emp_wake.name = "orbital-emp-shockwave-wake"
    emp_wake.color = EMP_WAKE_TINT
    emp_wake.duration = 80
    emp_wake.fade_away_duration = 50
    emp_wake.start_scale = 0.9
    emp_wake.end_scale = 2.4
    emp_wake.affected_by_wind = false
    emp_wake.show_when_smoke_off = true
    table.insert(emp_wave_protos, emp_wake)
end

-- Dynamic lookup for Space Age demolisher ash cloud (safe vanilla fallback)
local base_cloud = nil
if data.raw["smoke-with-trigger"] then
    for name, proto in pairs(data.raw["smoke-with-trigger"]) do
        if string.find(name, "demolisher") and string.find(name, "ash%-cloud") then
            base_cloud = proto
            break
        end
    end
    base_cloud = base_cloud
        or data.raw["smoke-with-trigger"]["poison-cloud-visual-dummy"]
        or data.raw["smoke-with-trigger"]["poison-cloud"]
end

if base_cloud then
    -- Dissolving edge cloud spawned when each ring wavelet reaches tile 45
    local emp_fade = table.deepcopy(base_cloud)
    emp_fade.name = "orbital-emp-shockwave-fade"
    emp_fade.action = nil
    emp_fade.created_effect = nil
    emp_fade.color = EMP_WAVE_TINT
    emp_fade.duration = 45
    emp_fade.fade_away_duration = 35
    emp_fade.affected_by_wind = false
    emp_fade.show_when_smoke_off = true
    table.insert(emp_wave_protos, emp_fade)

    local wavelet_anim = table.deepcopy(base_cloud.animation)
    style_emp_animations(wavelet_anim, EMP_WAVE_TINT, 1.7, false)

    -- Main traveling ring wavelet
    local emp_wavelet = {
        type = "projectile",
        name = "orbital-emp-shockwave-wavelet",
        flags = {"not-on-map"},
        acceleration = 0,
        rotatable = false,
        collision_box = {{0, 0}, {0, 0}},
        animation = wavelet_anim,
        action = {
            type = "direct",
            action_delivery = {
                type = "instant",
                target_effects = {
                    {type = "create-entity", entity_name = "orbital-emp-shockwave-fade"}
                }
            }
        }
    }
    if base_wake then
        emp_wavelet.smoke = {
            {
                name = "orbital-emp-shockwave-wake",
                deviation = {1.8, 1.8},
                frequency = 0.16,
                position = {0, 0},
                starting_frame = 0,
                starting_frame_deviation = 10
            }
        }
    end
    table.insert(emp_wave_protos, emp_wavelet)

    -- Interior rolling dust pockets behind the main wall
    local emp_gust = table.deepcopy(emp_wavelet)
    emp_gust.name = "orbital-emp-shockwave-gust"
    emp_gust.smoke = nil
    table.insert(emp_wave_protos, emp_gust)

    -- Two overlapping speed bands (1.0x & 0.86x) fused into one thick wall of dust
    local bands = {
        {mult = 1.00, count = 88},
        {mult = 0.86, count = 88}
    }
    for _, band in ipairs(bands) do
        table.insert(emp_rocket_effects, {
            type = "nested-result",
            action = {
                type = "cluster",
                cluster_count = band.count,
                distance = EMP_WAVE_RADIUS,
                distance_deviation = 3.0,
                action_delivery = {
                    type = "projectile",
                    projectile = "orbital-emp-shockwave-wavelet",
                    direction_deviation = 0.15,
                    starting_speed = EMP_WAVE_SPEED * band.mult,
                    starting_speed_deviation = 0.04
                }
            }
        })
    end

    -- Clumpy interior dust gusts behind the ring
    table.insert(emp_rocket_effects, {
        type = "nested-result",
        action = {
            type = "cluster",
            cluster_count = 55,
            distance = EMP_WAVE_RADIUS * 0.55,
            distance_deviation = EMP_WAVE_RADIUS * 0.35,
            action_delivery = {
                type = "projectile",
                projectile = "orbital-emp-shockwave-gust",
                direction_deviation = 0.4,
                starting_speed = EMP_WAVE_SPEED * 0.65,
                starting_speed_deviation = 0.12
            }
        }
    })
end

-- D. 5-Step Rolling C++ Damage Wave (5,000 total cumulative explosion damage synced to the 45-tile dust wall)
local emp_travel_ticks = EMP_WAVE_RADIUS / EMP_WAVE_SPEED
for s = 1, 5 do
    local step_name = "orbital-emp-dmg-step-" .. s
    table.insert(emp_wave_protos, {
        type = "delayed-active-trigger",
        name = step_name,
        delay = math.max(1, math.floor(emp_travel_ticks * (s / 5))),
        action = {
            type = "area",
            radius = EMP_WAVE_RADIUS * (s / 5),
            action_delivery = {
                type = "instant",
                target_effects = {
                    {
                        type = "damage",
                        damage = {amount = 1000, type = "explosion"}
                    }
                }
            }
        }
    })
    table.insert(emp_rocket_effects, {
        type = "nested-result",
        action = {
            type = "direct",
            action_delivery = {
                type = "delayed",
                delayed_trigger = step_name
            }
        }
    })
end

data:extend(emp_wave_protos)

-- E. Orbital EMP Delivery Rocket (constant speed so impact syncs to tick +80)
if data.raw["projectile"]["atomic-rocket"] then
    local emp_rocket = table.deepcopy(data.raw["projectile"]["atomic-rocket"])
    emp_rocket.name = "emp-rocket"
    emp_rocket.acceleration = 0
    emp_rocket.turning_speed_increases_exponentially_with_projectile_speed = false
    emp_rocket.final_action = nil
    emp_rocket.action = {
        type = "direct",
        action_delivery = {
            type = "instant",
            target_effects = emp_rocket_effects
        }
    }
    data:extend({emp_rocket})
end

local tungsten_explosion = table.deepcopy(data.raw["explosion"]["uranium-cannon-shell-explosion"])
tungsten_explosion.name = "tungsten-explosion"
apply_tint(tungsten_explosion, {r = 0.5, g = 0.45, b = 0.4, a = 1})
data:extend({tungsten_explosion})

if data.raw["trivial-smoke"]["poison-capsule-smoke"] then
    local plague_smoke = table.deepcopy(data.raw["trivial-smoke"]["poison-capsule-smoke"])
    plague_smoke.name = "plague-smoke"
    plague_smoke.color = {r = 0.8, g = 1.0, b = 0.1, a = 0.7}
    data:extend({plague_smoke})
end

if data.raw["smoke-with-trigger"]["poison-cloud"] then
    local plague_cloud = table.deepcopy(data.raw["smoke-with-trigger"]["poison-cloud"])
    plague_cloud.name = "plague-cloud"
    plague_cloud.action = nil -- Damage is handled by plague_decay in control.lua (avoids 40x redundant C++ area scans)
    if plague_cloud.created_smoke then plague_cloud.created_smoke.smoke_name = "plague-smoke" end
    apply_tint(plague_cloud, {r = 0.8, g = 1.0, b = 0.1, a = 0.8})
    data:extend({plague_cloud})

    local plague_burst = table.deepcopy(data.raw["smoke-with-trigger"]["poison-cloud"])
    plague_burst.name = "plague-burst-cloud"
    plague_burst.action = nil
    if plague_burst.created_smoke then plague_burst.created_smoke.smoke_name = "plague-smoke" end
    apply_tint(plague_burst, {r = 0.8, g = 1.0, b = 0.1, a = 0.8})
    data:extend({plague_burst})
end

if data.raw["corpse"]["huge-scorchmark"] then
    local plague_scorch = table.deepcopy(data.raw["corpse"]["huge-scorchmark"])
    plague_scorch.name = "plague-scorchmark"
    apply_tint(plague_scorch, {r = 0.6, g = 0.8, b = 0.1, a = 0.8})
    data:extend({plague_scorch})
end

data:extend({
    {
        type = "explosion",
        name = "custom-ion-explosion",
        flags = {"not-on-map"},
        animations = {{
            filename = "__orbital-strikes__/graphics/entity/explosion.png",
            priority = "extra-high",
            width = 192,
            height = 192,
            frame_count = 25,
            line_length = 5,
            animation_speed = 0.5,
            blend_mode = "additive",
            scale = 3
        }},
        light = {intensity = 2, size = 50, color = {r = 0.2, g = 0.5, b = 1.0}}
    },
    {
        type = "explosion",
        name = "custom-ion-beam-visual",
        flags = {"not-on-map"},
        animations = {{
            filename = "__orbital-strikes__/graphics/entity/IonBeam.png",
            priority = "extra-high",
            width = 110,
            height = 1871,
            frame_count = 1,
            repeat_count = 60,     -- 60 / 0.5 = 120 ticks (2.0s ground burn)
            animation_speed = 0.5,
            blend_mode = "additive",
            scale = 2,
            shift = {0, -58.5}
        }},
        light = {intensity = 3, size = 30, color = {r = 0.2, g = 0.5, b = 1.0}},
        working_sound = {
            sound = {
                filename = "__base__/sound/fight/laser-beam.ogg",
                volume = 1.0,
                speed = 0.55,
                audible_distance_modifier = 3.0
            },
            fade_in_ticks = 4,
            fade_out_ticks = 12,
            max_sounds_per_prototype = 2
        }
    },
    {
        type = "explosion",
        name = "orbital-ion-bay-beam-visual",
        flags = {"not-on-map"},
        animations = {{
            filename = "__orbital-strikes__/graphics/entity/IonBeam.png",
            priority = "extra-high",
            width = 110,
            height = 1871,
            frame_count = 1,
            repeat_count = 54,     -- 54 / 0.1 = 540 ticks (9.0s continuous beam in orbit)
            animation_speed = 0.1,
            blend_mode = "additive",
            scale = 0.9,
            shift = {0, -24.5}
        }},
        light = {intensity = 3, size = 24, color = {r = 0.2, g = 0.8, b = 1.0}},
        working_sound = {
            sound = {
                filename = "__orbital-strikes__/sounds/ion-bay-fire.ogg",
                volume = 1.5,
                audible_distance_modifier = 3.0
            },
            fade_in_ticks = 5,
            fade_out_ticks = 15,
            max_sounds_per_prototype = 3
        }
    },
    {
        type = "delayed-active-trigger",
        name = "orbital-ion-strike-trigger",
        delay = 360, -- 6.0s after beacon lands at t=3.0s -> impacts at exact t=9.0s
        action = {
            type = "direct",
            action_delivery = {
                type = "instant",
                target_effects = {
                    {
                        type = "play-sound",
                        play_on_target_position = true,
                        sound = make_custom_sound("mushroom-nuke.ogg")
                    },
                    { type = "create-entity", entity_name = "custom-ion-beam-visual" },
                    { type = "create-entity", entity_name = "custom-ion-explosion" },
                    { type = "create-entity", entity_name = "huge-scorchmark", check_buildability = true },
                    -- Native C++ 50-tile laser AoE damage (replaces unfiltered Lua entity scan)
                    {
                        type = "nested-result",
                        action = {
                            type = "area",
                            radius = 50,
                            action_delivery = {
                                type = "instant",
                                target_effects = {
                                    {
                                        type = "damage",
                                        damage = {amount = 100000, type = "laser"}
                                    }
                                }
                            }
                        }
                    },
                    { type = "script", effect_id = "orbital-ion-strike" }
                }
            }
        }
    }
})

-- ==========================================
-- 4. RECIPES
-- ==========================================

data:extend({
    {
        type = "recipe",
        name = "orbital-weapons-bay",
        energy_required = 30,
        enabled = false,
        ingredients = {
            {type = "item", name = "steel-plate", amount = 250},
            {type = "item", name = "concrete", amount = 250},
            {type = "item", name = "pipe", amount = 25},
            {type = "item", name = "processing-unit", amount = 50},
            {type = "item", name = "electric-engine-unit", amount = 50}
        },
        results = {
            {type = "item", name = "orbital-weapons-bay", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "ion-beam-bay",
        energy_required = 45,
        enabled = false,
        ingredients = {
            {type = "item", name = "orbital-weapons-bay", amount = 1},
            {type = "item", name = "tungsten-plate", amount = 100},
            {type = "item", name = "supercapacitor", amount = 50},
            {type = "item", name = "superconductor", amount = 50},
            {type = "item", name = "quantum-processor", amount = 25}
        },
        results = {
            {type = "item", name = "ion-beam-bay", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "chemical-payload",
        energy_required = 30,
        enabled = false,
        ingredients = {
            {type = "item", name = "poison-capsule", amount = 42},
            {type = "item", name = "processing-unit", amount = 20},
            {type = "item", name = "low-density-structure", amount = 6}
        },
        results = {
            {type = "item", name = "chemical-payload", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "plague-payload",
        energy_required = 45,
        enabled = false,
        ingredients = {
            {type = "item", name = "biter-egg", amount = 42},
            {type = "item", name = "processing-unit", amount = 20},
            {type = "item", name = "low-density-structure", amount = 6}
        },
        results = {
            {type = "item", name = "plague-payload", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "cluster-munition-payload",
        energy_required = 40,
        enabled = false,
        ingredients = {
            {type = "item", name = "cluster-grenade", amount = 24},
            {type = "item", name = "processing-unit", amount = 20},
            {type = "item", name = "low-density-structure", amount = 12}
        },
        results = {
            {type = "item", name = "cluster-munition-payload", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "emp-payload",
        energy_required = 45,
        enabled = false,
        ingredients = {
            {type = "item", name = "atomic-bomb", amount = 1},
            {type = "item", name = "supercapacitor", amount = 42},
            {type = "item", name = "processing-unit", amount = 20},
            {type = "item", name = "low-density-structure", amount = 12}
        },
        results = {
            {type = "item", name = "emp-payload", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "tungsten-payload",
        energy_required = 20,
        enabled = false,
        ingredients = {
            {type = "item", name = "tungsten-plate", amount = 42},
            {type = "item", name = "processing-unit", amount = 24},
            {type = "item", name = "low-density-structure", amount = 12}
        },
        results = {
            {type = "item", name = "tungsten-payload", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "nuclear-payload",
        energy_required = 60,
        enabled = false,
        ingredients = {
            {type = "item", name = "atomic-bomb", amount = 1},
            {type = "item", name = "processing-unit", amount = 32},
            {type = "item", name = "low-density-structure", amount = 12}
        },
        results = {
            {type = "item", name = "nuclear-payload", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "mirv-payload",
        energy_required = 120,
        enabled = false,
        ingredients = {
            {type = "item", name = "atomic-bomb", amount = 10},
            {type = "item", name = "processing-unit", amount = 60},
            {type = "item", name = "low-density-structure", amount = 12}
        },
        results = {
            {type = "item", name = "mirv-payload", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "orbital-laser-payload",
        energy_required = 60,
        enabled = false,
        ingredients = {
            {type = "item", name = "supercapacitor", amount = 100},
            {type = "item", name = "quantum-processor", amount = 50},
            {type = "item", name = "low-density-structure", amount = 12},
            {type = "item", name = "d-t-fuel-cell", amount = 5}
        },
        results = {
            {type = "item", name = "orbital-laser-payload", amount = 1}
        }
    }
})

-- ==========================================
-- 5. TECHNOLOGY TREE
-- ==========================================

data:extend({
    {
        type = "technology",
        name = "ballistic-missile-platform",
        icon = "__orbital-strikes__/graphics/entity/orbital-weapons-bay.png",
        icon_size = IMAGE_SIZE,
        icon_mipmaps = 1,
        prerequisites = {"military-3", "rocketry"},
        effects = {
            {type = "unlock-recipe", recipe = "orbital-weapons-bay"}
        },
        unit = {
            count = 500,
            time = 45,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"military-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1}
            }
        }
    },
    {
        type = "technology",
        name = "tech-chemical-missile",
        icon = "__orbital-strikes__/graphics/technology/chemical-missile-icon.png",
        icon_size = IMAGE_SIZE,
        icon_mipmaps = 1,
        prerequisites = {"ballistic-missile-platform", "military-3", "rocketry"},
        effects = {
            {type = "unlock-recipe", recipe = "chemical-payload"}
        },
        unit = {
            count = 1000,
            time = 60,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"military-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1}
            }
        }
    },
    {
        type = "technology",
        name = "tech-plague-missile",
        icon = "__orbital-strikes__/graphics/technology/plague-missile-icon.png",
        icon_size = IMAGE_SIZE,
        icon_mipmaps = 1,
        prerequisites = {"ballistic-missile-platform", "military-4", "agricultural-science-pack"},
        effects = {
            {type = "unlock-recipe", recipe = "plague-payload"}
        },
        unit = {
            count = 2500,
            time = 60,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"military-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1},
                {"agricultural-science-pack", 1}
            }
        }
    },
    {
        type = "technology",
        name = "tech-cluster-munitions",
        icon = "__orbital-strikes__/graphics/technology/cluster-munition-icon.png",
        icon_size = IMAGE_SIZE,
        icon_mipmaps = 1,
        prerequisites = {"ballistic-missile-platform", "military-4"},
        effects = {
            {type = "unlock-recipe", recipe = "cluster-munition-payload"}
        },
        unit = {
            count = 2500,
            time = 60,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"military-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1}
            }
        }
    },
    {
        type = "technology",
        name = "tech-emp-missile",
        icon = "__orbital-strikes__/graphics/technology/emp-missile-icon.png",
        icon_size = IMAGE_SIZE,
        icon_mipmaps = 1,
        prerequisites = {"ballistic-missile-platform", "military-4", "electromagnetic-science-pack", "atomic-bomb-tech"},
        effects = {
            {type = "unlock-recipe", recipe = "emp-payload"}
        },
        unit = {
            count = 5000,
            time = 60,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"military-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1},
                {"electromagnetic-science-pack", 1}
            }
        }
    },
    {
        type = "technology",
        name = "tech-nuclear-missile",
        icon = "__orbital-strikes__/graphics/technology/nuclear-missile-icon.png",
        icon_size = IMAGE_SIZE,
        icon_mipmaps = 1,
        prerequisites = {"ballistic-missile-platform", "military-4"},
        effects = {
            {type = "unlock-recipe", recipe = "nuclear-payload"}
        },
        unit = {
            count = 5000,
            time = 60,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"military-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1}
            }
        }
    },
    {
        type = "technology",
        name = "tech-tungsten-rod",
        icon = "__orbital-strikes__/graphics/technology/tungsten-rod-icon.png",
        icon_size = IMAGE_SIZE,
        icon_mipmaps = 1,
        prerequisites = {"ballistic-missile-platform", "military-4", "tungsten-carbide"},
        effects = {
            {type = "unlock-recipe", recipe = "tungsten-payload"}
        },
        unit = {
            count = 5000,
            time = 60,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"military-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1},
                {"metallurgic-science-pack", 1}
            }
        }
    },
    {
        type = "technology",
        name = "tech-mirv",
        icon = "__orbital-strikes__/graphics/technology/mirv-icon.png",
        icon_size = IMAGE_SIZE,
        icon_mipmaps = 1,
        prerequisites = {"ballistic-missile-platform", "military-4", "tech-nuclear-missile"},
        effects = {
            {type = "unlock-recipe", recipe = "mirv-payload"}
        },
        unit = {
            count = 7500,
            time = 60,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"military-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1}
            }
        }
    },
    {
        type = "technology",
        name = "tech-orbital-laser",
		icon = "__orbital-strikes__/graphics/technology/orbital-laser-payload-icon.png",
        icon_size = IMAGE_SIZE,
        icon_mipmaps = 1,
        prerequisites = {"tech-emp-missile", "quantum-processor", "fusion-reactor"},
        effects = {
            {type = "unlock-recipe", recipe = "orbital-laser-payload"},
            {type = "unlock-recipe", recipe = "ion-beam-bay"}
        },
        unit = {
            count = 10000,
            time = 60,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"military-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1},
                {"metallurgic-science-pack", 1},
                {"electromagnetic-science-pack", 1},
                {"agricultural-science-pack", 1},
                {"cryogenic-science-pack", 1}
            }
        }
    }
})

-- ==========================================
-- LAUNCH VISUALS
-- ==========================================

local launch_smoke = table.deepcopy(data.raw["trivial-smoke"]["fire-smoke"])
launch_smoke.name = "orbital-launch-smoke"
launch_smoke.color = {r = 0.9, g = 0.9, b = 0.9, a = 0.8}
launch_smoke.start_scale = 0.8
launch_smoke.end_scale = 2.0
launch_smoke.duration = 180

local blast_missile = table.deepcopy(data.raw["projectile"]["atomic-rocket"])
blast_missile.name = "orbital-blast-off-missile"
blast_missile.acceleration = 0.05
blast_missile.action = nil
blast_missile.final_action = nil

blast_missile.smoke = {
    {
        name = "orbital-launch-smoke",
        deviation = {0.25, 0.25},
        frequency = 2,
        position = {0, 1},
        starting_frame = 0,
        starting_frame_deviation = 5
    }
}

data:extend({launch_smoke, blast_missile})

-- ==========================================
-- 6. MOD COMPATIBILITY
-- ==========================================

if mods["advanced-agriculture"] then
    local plague_recipe = data.raw.recipe["plague-payload"]

    if plague_recipe then
        for i = #plague_recipe.ingredients, 1, -1 do
            local ingredient = plague_recipe.ingredients[i]
            local ingredient_name = ingredient.name or ingredient[1]
            if ingredient_name == "biter-egg" then
                table.remove(plague_recipe.ingredients, i)
            end
        end
        table.insert(plague_recipe.ingredients, {type = "item", name = "biomass-container", amount = 42})
    end
end

-- ==========================================
-- 7. ORBITAL POINT-DEFENSE TURRETS (CIWS, RAM, AEGIS LASER)
-- ==========================================

-- Dummy target mask so PD turrets show range rings & accept ammo/power,
-- but never waste shots on ground biters.
data:extend({
    {
        type = "trigger-target-type",
        name = "orbital-warhead-only"
    }
})

local PD_CIWS_TINT  = {r = 0.42, g = 0.42, b = 0.44, a = 1.0}
local PD_RAM_TINT   = {r = 0.36, g = 0.39, b = 0.43, a = 1.0}
local PD_LASER_TINT = {r = 0.34, g = 0.40, b = 0.46, a = 1.0}

local function tint_pd_graphics(node, tint, visited)
    if type(node) ~= "table" then return end
    visited = visited or {}
    if visited[node] then return end
    visited[node] = true
    if node.draw_as_shadow then return end

    if node.filename or node.filenames or node.stripes then
        node.tint = tint
    end
    for k, v in pairs(node) do
        if type(v) == "table" and k ~= "tint" and k ~= "shift" then
            tint_pd_graphics(v, tint, visited)
        end
    end
end

local function set_tinted_icon(proto, source_proto, tint)
    if source_proto.icons then
        proto.icons = table.deepcopy(source_proto.icons)
        for _, layer in pairs(proto.icons) do
            layer.tint = tint
        end
        proto.icon = nil
    else
        proto.icons = {{
            icon = source_proto.icon,
            icon_size = source_proto.icon_size or 64,
            tint = tint
        }}
        proto.icon = nil
    end
end

-- A. TIER 1: CIWS POINT-DEFENSE TURRET (Bullet Magazines, 48-tile radius)
local base_gun = data.raw["ammo-turret"]["gun-turret"]
local base_gun_item = data.raw["item"]["gun-turret"]
if base_gun and base_gun_item then
    local ciws = table.deepcopy(base_gun)
    ciws.name = "orbital-ciws-turret"
    ciws.minable = {mining_time = 0.5, result = "orbital-ciws-turret"}
    ciws.max_health = 800
    ciws.automated_ammo_count = 20
    ciws.attack_target_mask = {"orbital-warhead-only"}
    ciws.prepare_range = 48
    if ciws.attack_parameters then
        ciws.attack_parameters.range = 48
        ciws.attack_parameters.min_range = 0
    end

    -- Deploy 64-direction head into folded state for smooth 360° orientation tracking
    local ciws_deployed = ciws.prepared_animation or ciws.attacking_animation
    if ciws_deployed then
        ciws.folded_animation = table.deepcopy(ciws_deployed)
    end

    -- Tint ONLY the rotating turret head (leaves custom base art 1:1 true color)
    set_tinted_icon(ciws, base_gun, PD_CIWS_TINT)
    tint_pd_graphics(ciws.folded_animation, PD_CIWS_TINT)
    tint_pd_graphics(ciws.preparing_animation, PD_CIWS_TINT)
    tint_pd_graphics(ciws.prepared_animation, PD_CIWS_TINT)
    tint_pd_graphics(ciws.attacking_animation, PD_CIWS_TINT)
    tint_pd_graphics(ciws.folding_animation, PD_CIWS_TINT)

    ciws.graphics_set = {
        base_visualisation = {
            animation = {
                layers = {
                    {
                        filename = "__orbital-strikes__/graphics/entity/orbital-ciws-base.png",
                        priority = "high",
                        width = 300,
                        height = 236,
                        frame_count = 1,
                        line_length = 1,
                        direction_count = 1,
                        shift = {0.015625, -0.03125},
                        scale = 0.25
                    }
                }
            }
        }
    }

    local ciws_item = table.deepcopy(base_gun_item)
    ciws_item.name = "orbital-ciws-turret"
    ciws_item.place_result = "orbital-ciws-turret"
    ciws_item.subgroup = "defensive-structure"
    ciws_item.order = "b[turret]-z[orbital-ciws-turret]"
    set_tinted_icon(ciws_item, base_gun_item, PD_CIWS_TINT)

    data:extend({ciws, ciws_item})
end

-- B. TIER 2: RAM INTERCEPTOR BATTERY (Rockets, 96-tile radius)
local base_ram = data.raw["ammo-turret"]["rocket-turret"] or base_gun
local base_ram_item = data.raw["item"]["rocket-turret"] or base_gun_item
if base_ram and base_ram_item then
    local ram = table.deepcopy(base_ram)
    ram.name = "orbital-ram-turret"
    ram.minable = {mining_time = 0.8, result = "orbital-ram-turret"}
    ram.max_health = 1500
    ram.automated_ammo_count = 10
    ram.attack_target_mask = {"orbital-warhead-only"}
    ram.prepare_range = 96
    if ram.attack_parameters then
        ram.attack_parameters.range = 96
        ram.attack_parameters.min_range = 0
        ram.attack_parameters.ammo_category = "rocket"
        ram.attack_parameters.ammo_categories = nil
    end

    local ram_deployed = ram.prepared_animation or ram.attacking_animation
    if ram_deployed then
        ram.folded_animation = table.deepcopy(ram_deployed)
    end
    set_tinted_icon(ram, base_ram, PD_RAM_TINT)
    tint_pd_graphics(ram.folded_animation, PD_RAM_TINT)
    tint_pd_graphics(ram.preparing_animation, PD_RAM_TINT)
    tint_pd_graphics(ram.prepared_animation, PD_RAM_TINT)
    tint_pd_graphics(ram.attacking_animation, PD_RAM_TINT)
    tint_pd_graphics(ram.folding_animation, PD_RAM_TINT)

    local ram_shift = {0, 0}
    local orig_vis = base_ram.graphics_set and base_ram.graphics_set.base_visualisation
    if orig_vis then
        local first_vis = orig_vis[1] or orig_vis
        local anim = first_vis and first_vis.animation
        local first_layer = anim and ((anim.layers and anim.layers[1]) or anim)
        if first_layer and first_layer.shift then
            ram_shift = table.deepcopy(first_layer.shift)
        end
    end

    ram.graphics_set = {
        base_visualisation = {
            animation = {
                layers = {
                    {
                        filename = "__orbital-strikes__/graphics/entity/orbital-ram-base.png",
                        priority = "high",
                        width = 416,
                        height = 336,
                        frame_count = 1,
                        line_length = 1,
                        direction_count = 1,
                        shift = ram_shift,
                        scale = 0.25
                    }
                }
            }
        }
    }

    local ram_item = table.deepcopy(base_ram_item)
    ram_item.name = "orbital-ram-turret"
    ram_item.place_result = "orbital-ram-turret"
    ram_item.subgroup = "defensive-structure"
    ram_item.order = "b[turret]-z[orbital-ram-turret]"
    set_tinted_icon(ram_item, base_ram_item, PD_RAM_TINT)

    data:extend({ram, ram_item})
end

-- C. TIER 3: AEGIS LASER DEFENSE (60 MJ/shot, 72-tile radius)
local base_laser = data.raw["electric-turret"]["laser-turret"]
local base_laser_item = data.raw["item"]["laser-turret"]
if base_laser and base_laser_item then
    local aegis = table.deepcopy(base_laser)
    aegis.name = "orbital-laser-defense-turret"
    aegis.minable = {mining_time = 0.8, result = "orbital-laser-defense-turret"}
    aegis.max_health = 2000
    aegis.attack_target_mask = {"orbital-warhead-only"}
    aegis.prepare_range = 72
    aegis.energy_source = {
        type = "electric",
        buffer_capacity = "100MJ",
        input_flow_limit = "40MW",
        drain = "2MW",
        usage_priority = "primary-input"
    }
    if aegis.attack_parameters then
        aegis.attack_parameters.range = 72
        aegis.attack_parameters.min_range = 0
    end

    local aegis_deployed = aegis.prepared_animation or aegis.attacking_animation
    if aegis_deployed then
        aegis.folded_animation = table.deepcopy(aegis_deployed)
    end
    set_tinted_icon(aegis, base_laser, PD_LASER_TINT)
    tint_pd_graphics(aegis.folded_animation, PD_LASER_TINT)
    tint_pd_graphics(aegis.preparing_animation, PD_LASER_TINT)
    tint_pd_graphics(aegis.prepared_animation, PD_LASER_TINT)
    tint_pd_graphics(aegis.attacking_animation, PD_LASER_TINT)
    tint_pd_graphics(aegis.folding_animation, PD_LASER_TINT)
    aegis.graphics_set = {
        base_visualisation = {
            animation = {
                layers = {
                    {
                        filename = "__orbital-strikes__/graphics/entity/orbital-laser-defense-base.png",
                        priority = "high",
                        width = 276,
                        height = 208,
                        frame_count = 1,
                        line_length = 1,
                        direction_count = 1,
                        shift = {-0.015625, 0.0625},
                        scale = 0.25
                    }
                }
            }
        }
    }

    local aegis_item = table.deepcopy(base_laser_item)
    aegis_item.name = "orbital-laser-defense-turret"
    aegis_item.place_result = "orbital-laser-defense-turret"
    aegis_item.subgroup = "defensive-structure"
    aegis_item.order = "b[turret]-z[orbital-laser-defense-turret]"
    set_tinted_icon(aegis_item, base_laser_item, PD_LASER_TINT)

    data:extend({aegis, aegis_item})
end

-- D. INTERCEPT VISUAL PROJECTILES, TARGETING BEACON, RAM SMOKE, TRACKING BEAM & PD AUDIO
local base_ram_smoke = data.raw["trivial-smoke"]
    and (data.raw["trivial-smoke"]["light-smoke"] or data.raw["trivial-smoke"]["smoke-fast"])
if base_ram_smoke then
    local ram_smoke = table.deepcopy(base_ram_smoke)
    ram_smoke.name = "orbital-ram-smoke"
    ram_smoke.color = {r = 0.88, g = 0.90, b = 0.92, a = 0.42}
    ram_smoke.affected_by_wind = true
    ram_smoke.show_when_smoke_off = true
    ram_smoke.duration = 69
    ram_smoke.fade_in_duration = 3
    ram_smoke.fade_away_duration = 30
    ram_smoke.spread_duration = 30
    ram_smoke.start_scale = 0.32
    ram_smoke.end_scale = 0.60
    ram_smoke.movement_slow_down_factor = 0.95
    if ram_smoke.animation then
        ram_smoke.animation.tint = nil
        if ram_smoke.animation.layers then
            for _, layer in pairs(ram_smoke.animation.layers) do
                layer.tint = nil
            end
        end
    end
    data:extend({ram_smoke})
end

local base_rocket = data.raw["projectile"]["rocket"]
if base_rocket then
    local ciws_tracer = table.deepcopy(base_rocket)
    ciws_tracer.name = "orbital-ciws-tracer"
    ciws_tracer.acceleration = 0
    ciws_tracer.turning_speed_increases_exponentially_with_projectile_speed = false
    ciws_tracer.rotatable = true
    ciws_tracer.collision_box = {{0, 0}, {0, 0}}
    ciws_tracer.action = nil
    ciws_tracer.final_action = nil
    ciws_tracer.smoke = nil
    ciws_tracer.shadow = nil
    ciws_tracer.animation = {
        filename = "__orbital-strikes__/graphics/entity/orbital-ciws-tracer.png",
        priority = "high",
        width = 32,
        height = 128,
        frame_count = 1,
        line_length = 1,
        direction_count = 1,
        scale = 0.45,
        blend_mode = "additive",
        draw_as_glow = true
    }
    ciws_tracer.light = {intensity = 0.5, size = 3, color = {r = 1.0, g = 0.78, b = 0.2}}

    local ram_missile = table.deepcopy(base_rocket)
    ram_missile.name = "orbital-ram-interceptor"
    ram_missile.acceleration = 0
    ram_missile.turning_speed_increases_exponentially_with_projectile_speed = false
    ram_missile.collision_box = {{0, 0}, {0, 0}}
    ram_missile.action = nil
    ram_missile.final_action = nil
    ram_missile.smoke = {
        {
            name = "orbital-ram-smoke",
            deviation = {0.12, 0.12},
            frequency = 0.9,
            position = {0, 0.4},
            starting_frame = 0,
            starting_frame_deviation = 5
        }
    }

    -- Descending Ion Targeting Beacon Missile (lands on planet at t=3s)
    local beacon_missile = table.deepcopy(base_rocket)
    beacon_missile.name = "orbital-beacon-missile"
    beacon_missile.acceleration = 0
    beacon_missile.turning_speed_increases_exponentially_with_projectile_speed = false
    beacon_missile.collision_box = {{0, 0}, {0, 0}}
    beacon_missile.action = {
        type = "direct",
        action_delivery = {
            type = "instant",
            target_effects = {
                -- Bigger tactile landing puff at t = 3.0s (no damage)
                {
                    type = "create-entity",
                    entity_name = "big-artillery-explosion"
                },
                -- Queue the full t = 9.0s beam + impact + damage + EMP on this surface
                {
                    type = "nested-result",
                    action = {
                        type = "direct",
                        action_delivery = {
                            type = "delayed",
                            delayed_trigger = "orbital-ion-strike-trigger"
                        }
                    }
                }
            }
        }
    }

    local decoy_warhead = table.deepcopy(data.raw["projectile"]["atomic-rocket"] or base_rocket)
    decoy_warhead.name = "orbital-intercepted-warhead"
    decoy_warhead.acceleration = 0
    decoy_warhead.turning_speed_increases_exponentially_with_projectile_speed = false
    decoy_warhead.collision_box = {{0, 0}, {0, 0}}
    decoy_warhead.action = nil
    decoy_warhead.final_action = nil

    data:extend({ciws_tracer, ram_missile, beacon_missile, decoy_warhead})
end

local PD_BEAM_THICKNESS  = 1.2
local PD_BEAM_OUTER_TINT = {r = 0.10, g = 0.85, b = 1.0, a = 1.0}
local PD_BEAM_CORE_TINT  = {r = 0.78, g = 0.98, b = 1.0, a = 1.0}

local function scale_pd_beam(node, factor, visited)
    if type(node) ~= "table" then return end
    visited = visited or {}
    if visited[node] then return end
    visited[node] = true

    if node.filename or node.filenames or node.stripes then
        node.scale = (node.scale or 1) * factor
        if node.shift then
            if node.shift[1] and node.shift[2] then
                node.shift = {node.shift[1] * factor, node.shift[2] * factor}
            elseif node.shift.x and node.shift.y then
                node.shift = {x = node.shift.x * factor, y = node.shift.y * factor}
            end
        end
    end

    for k, v in pairs(node) do
        if type(v) == "table" and k ~= "tint" and k ~= "shift" then
            scale_pd_beam(v, factor, visited)
        end
    end
end

local function boost_pd_beam_core(anim, core_tint)
    if type(anim) ~= "table" or not anim.layers then return end
    local src_layer = anim.layers[2] or anim.layers[1]
    if src_layer then
        local core = table.deepcopy(src_layer)
        core.tint = core_tint
        core.blend_mode = "additive"
        core.draw_as_glow = true
        table.insert(anim.layers, core)
    end
end

local base_beam = data.raw["beam"]["laser-beam"]
if base_beam then
    local pd_beam = table.deepcopy(base_beam)
    pd_beam.name = "orbital-pd-laser-beam"
    pd_beam.action = nil
    pd_beam.damage_interval = 60
    pd_beam.random_target_offset = false
    pd_beam.target_offset = {0, 0}
    pd_beam.width = (pd_beam.width or 0.5) * PD_BEAM_THICKNESS
    pd_beam.working_sound = {
        sound = {
            filename = "__base__/sound/fight/laser-beam.ogg",
            volume = 0.85,
            speed = 0.85,
            audible_distance_modifier = 2.0
        },
        fade_in_ticks = 2,
        fade_out_ticks = 6,
        max_sounds_per_prototype = 3
    }

    tint_pd_graphics(pd_beam.graphics_set, PD_BEAM_OUTER_TINT)
    scale_pd_beam(pd_beam.graphics_set, PD_BEAM_THICKNESS)

    local b_gs = pd_beam.graphics_set and pd_beam.graphics_set.beam
    if b_gs then
        boost_pd_beam_core(b_gs.head, PD_BEAM_CORE_TINT)
        boost_pd_beam_core(b_gs.tail, PD_BEAM_CORE_TINT)
        if b_gs.body then
            if b_gs.body.layers then
                boost_pd_beam_core(b_gs.body, PD_BEAM_CORE_TINT)
            else
                for _, seg in ipairs(b_gs.body) do
                    boost_pd_beam_core(seg, PD_BEAM_CORE_TINT)
                end
            end
        end
    end

    data:extend({pd_beam})
end

data:extend({
    {
        type = "sound",
        name = "orbital-ciws-shot-sound",
        aggregation = { max_count = 6, remove = true, count_already_playing = true },
        audible_distance_modifier = 1.8,
        variations = {
            { filename = "__base__/sound/fight/heavy-gunshot-1.ogg", volume = 0.42, speed = 2.15 },
            { filename = "__base__/sound/fight/heavy-gunshot-2.ogg", volume = 0.40, speed = 2.35 },
            { filename = "__base__/sound/fight/heavy-gunshot-3.ogg", volume = 0.44, speed = 2.05 },
            { filename = "__base__/sound/fight/heavy-gunshot-4.ogg", volume = 0.41, speed = 2.45 }
        }
    }
})

-- E. POINT-DEFENSE RECIPES
data:extend({
    {
        type = "recipe",
        name = "orbital-ciws-turret",
        energy_required = 15,
        enabled = false,
        ingredients = {
            {type = "item", name = "gun-turret", amount = 2},
            {type = "item", name = "radar", amount = 1},
            {type = "item", name = "advanced-circuit", amount = 15},
            {type = "item", name = "steel-plate", amount = 40}
        },
        results = {{type = "item", name = "orbital-ciws-turret", amount = 1}}
    },
    {
        type = "recipe",
        name = "orbital-ram-turret",
        energy_required = 25,
        enabled = false,
        ingredients = {
            {type = "item", name = "rocket-turret", amount = 1},
            {type = "item", name = "radar", amount = 2},
            {type = "item", name = "processing-unit", amount = 20},
            {type = "item", name = "low-density-structure", amount = 20}
        },
        results = {{type = "item", name = "orbital-ram-turret", amount = 1}}
    },
    {
        type = "recipe",
        name = "orbital-laser-defense-turret",
        energy_required = 30,
        enabled = false,
        ingredients = {
            {type = "item", name = "laser-turret", amount = 4},
            {type = "item", name = "supercapacitor", amount = 20},
            {type = "item", name = "processing-unit", amount = 30},
            {type = "item", name = "low-density-structure", amount = 25}
        },
        results = {{type = "item", name = "orbital-laser-defense-turret", amount = 1}}
    }
})

-- F. POINT-DEFENSE TECHNOLOGIES
local tech_ciws_icons = base_gun_item and {{icon = base_gun_item.icon, icon_size = base_gun_item.icon_size or 64, tint = PD_CIWS_TINT}} or nil
local tech_ram_icons  = base_ram_item and {{icon = base_ram_item.icon, icon_size = base_ram_item.icon_size or 64, tint = PD_RAM_TINT}} or nil
local tech_aegis_icons = base_laser_item and {{icon = base_laser_item.icon, icon_size = base_laser_item.icon_size or 64, tint = PD_LASER_TINT}} or nil

data:extend({
    {
        type = "technology",
        name = "tech-orbital-ciws",
        icons = tech_ciws_icons,
        prerequisites = {"military-3", "gun-turret"},
        effects = {{type = "unlock-recipe", recipe = "orbital-ciws-turret"}},
        unit = {
            count = 500,
            time = 30,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"military-science-pack", 1},
                {"chemical-science-pack", 1}
            }
        }
    },
    {
        type = "technology",
        name = "tech-orbital-ram",
        icons = tech_ram_icons,
        prerequisites = {"tech-orbital-ciws", "rocket-turret", "military-4"},
        effects = {{type = "unlock-recipe", recipe = "orbital-ram-turret"}},
        unit = {
            count = 1500,
            time = 45,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"military-science-pack", 1},
                {"chemical-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1},
                {"agricultural-science-pack", 1}
            }
        }
    },
    {
        type = "technology",
        name = "tech-orbital-laser-defense",
        icons = tech_aegis_icons,
        prerequisites = {"tech-orbital-ram", "laser-turret", "electromagnetic-science-pack"},
        effects = {{type = "unlock-recipe", recipe = "orbital-laser-defense-turret"}},
        unit = {
            count = 3000,
            time = 60,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"military-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1},
                {"electromagnetic-science-pack", 1}
            }
        }
    }
})