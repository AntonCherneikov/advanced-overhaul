local util = require("util")

-- ==========================================
-- 1. DYNAMIC FALLBACKS & PAYLOADS
-- ==========================================
local breach_blast = util.table.deepcopy(data.raw["explosion"]["massive-explosion"])
breach_blast.name = "plasma-containment-breach"

breach_blast.created_effect = {
    type = "direct",
    action_delivery = {
        type = "instant",
        target_effects = {
            { type = "damage", damage = {amount = 500, type = "explosion"} },
            {
                type = "nested-result",
                action = { 
                    type = "area", radius = 4, 
                    action_delivery = { 
                        type = "instant", target_effects = { { type = "damage", damage = {amount = 500, type = "explosion"} } } 
                    } 
                }
            },
            {
                type = "nested-result",
                action = {
                    type = "area", radius = 12,
                    action_delivery = {
                        type = "instant", target_effects = { { type = "damage", damage = {amount = 100, type = "explosion"} } }
                    }
                }
            }
        } 
    }
}

data:extend({breach_blast})

-- ==========================================
-- 2. SUPERCONDUCTING ACCUMULATOR
-- ==========================================
data:extend({
    {
        type = "accumulator",
        name = "superconducting-accumulator",
        icon = "__advanced-electromagnetism__/graphics/entity/superconducting-accumulator/superconducting-accumulator.png",
        icon_size = 512,
        flags = {"placeable-neutral", "player-creation"},
        minable = {mining_time = 0.5, result = "superconducting-accumulator"},
        max_health = 240,
        corpse = "accumulator-remnants",
        
        collision_box = {{-1.9, -0.9}, {1.9, 0.9}},
        selection_box = {{-2.0, -1.0}, {2.0, 1.0}},
        
        energy_source = {
            type = "electric",
            buffer_capacity = "18MJ",
            usage_priority = "tertiary",
            input_flow_limit = "600kW",
            output_flow_limit = "600kW"
        },
        
        chargable_graphics = {
            charge_cooldown = 30,
            discharge_cooldown = 60,
            picture = {
                layers = {
                    {
                        filename = "__advanced-electromagnetism__/graphics/entity/superconducting-accumulator/updated-superconducting-accumulator.png",
                        priority = "extra-high",
                        width = 256,
                        height = 150,
                        shift = {0, -0.25}, 
                        scale = 0.5
                    },
                    {
                        filename = "__advanced-electromagnetism__/graphics/entity/superconducting-accumulator/superconducting-accumulator-shadow.png",
                        priority = "extra-high",
                        width = 234, 
                        height = 106,
                        shift = {1, 0.2},
                        draw_as_shadow = true,
                        scale = 0.5
                    }
                }
            },
            charge_animation = {
                layers = {
                    {
                        filename = "__advanced-electromagnetism__/graphics/entity/superconducting-accumulator/superconducting-accumulator-charge.png",
                        width = 356,  
                        height = 210, 
                        line_length = 3,
                        frame_count = 12, 
                        shift = {0, -0.4},
                        animation_speed = 0.3,
                        scale = 0.4
                    }
                }
            },
            discharge_animation = {
                layers = {
                    {
                        filename = "__advanced-electromagnetism__/graphics/entity/superconducting-accumulator/superconducting-accumulator-discharge.png",
                        width = 348,  
                        height = 214, 
                        line_length = 3,
                        frame_count = 12, 
                        shift = {0, -0.4},
                        animation_speed = 0.3,
                        scale = 0.4
                    }
                }
            }
        }
    }
})

-- ==========================================
-- 4. PLASMA INCINERATOR
-- ==========================================
local incin_path = "__advanced-electromagnetism__/graphics/entity/plasma-incinerator/"
local incinerator = util.table.deepcopy(data.raw["furnace"]["stone-furnace"])

incinerator.name = "plasma-incinerator"
incinerator.flippable = true
incinerator.icon = "__advanced-electromagnetism__/graphics/icons/plasma-incinerator.png"
incinerator.icon_size = 320

incinerator.working_sound = {
    sound = { filename = "__base__/sound/steel-furnace.ogg", volume = 0.60 },
    idle_sound = { filename = "__base__/sound/substation.ogg", volume = 0.75 },
    apparent_volume = 2.0, 
    fade_in_ticks = 10, 
    fade_out_ticks = 30
}

incinerator.minable = { mining_time = 0.2, result = "plasma-incinerator" }
incinerator.max_health = 250
incinerator.corpse = "big-remnants"
incinerator.dying_explosion = "medium-explosion"
incinerator.next_upgrade = nil

incinerator.collision_box = { { -0.8, -0.8 }, { 0.8, 0.8 } }
incinerator.selection_box = { { -1.0, -1.0 }, { 1.0, 1.0 } }

incinerator.crafting_categories = { "plasma-incineration" }
incinerator.crafting_speed = 2
incinerator.energy_usage = "10MW"

incinerator.energy_source = {
    type = "fluid",
    effectivity = 1,
    burns_fluid = true,
    scale_fluid_usage = true,
    fluid_box = {
        production_type = "input",
        pipe_covers = pipecoverspictures(),
        volume = 1000,
        -- filter = "raw-arc-plasma",
        pipe_connections = {
			{ 
                flow_direction = "input", 
                direction = defines.direction.south, 
                position = { 0.5, 0.5 },
                connection_category = {"fusion-reactor", "fusion-generator"} 
            }
		}
    },
    emissions_per_minute = { pollution = 20 },
}

incinerator.source_inventory_size = 1
incinerator.result_inventory_size = 1

incinerator.graphics_set = {
    animation = {
        layers = {
            { 
                filename = incin_path .. "plasma-incinerator.png", 
                priority = "high", 
                width = 320, 
                height = 320, 
                scale = 0.7, 
                frame_count = 1, 
                shift = { 1.8, -1.9 } 
            },
            { 
                filename = incin_path .. "plasma-incinerator-shadow.png", 
                priority = "high", 
                width = 320, 
                height = 320, 
                scale = 0.6, 
                frame_count = 1, 
                shift = { 2.5, 0 }, 
                draw_as_shadow = true 
            },
        },
    },
    working_visualisations = {
        {
            animation = { 
                filename = incin_path .. "plasma-incinerator-fire.png", 
                priority = "extra-high", 
                frame_count = 29, 
                line_length = 29, 
                width = 48, 
                height = 200, 
                scale = 0.6, 
                shift = { 0.1, -6.45 }, 
                draw_as_glow = true 
            },
            constant_speed = true,
        },
        {
            animation = { 
                filename = incin_path .. "flare-stack-glow-furnace.png", 
                priority = "high", 
                repeat_count = 29, 
                width = 320, 
                height = 320, 
                scale = 0.6, 
                shift = { 1.4, -1.65 }, 
                draw_as_glow = true 
            },
            constant_speed = true,
        },
    },
}

data:extend({
    { type = "recipe-category", name = "plasma-incineration" },
    incinerator
})

-- ==========================================================
-- 5. MASS DRIVER SILO & PROJECTILE
-- ==========================================================
data:extend({
    {
        type = "recipe",
        name = "mass-driver-energy-charge",
        categories = {"rocket-building"},
        enabled = false, 
        energy_required = 50,
        ingredients = {},     
        results = { {type = "item", name = "rocket-part", amount = 1} }
    }
})

local mass_driver_pod = util.table.deepcopy(data.raw["rocket-silo-rocket"]["rocket-silo-rocket"])
mass_driver_pod.name = "mass-driver-pod"

mass_driver_pod.rocket_sprite = util.sprite_load("__advanced-electromagnetism__/graphics/entity/massdriver-rocket-silo/rocket-static-pod", { scale = 0.45 })
mass_driver_pod.rocket_shadow_overlay_sprite = util.sprite_load("__advanced-electromagnetism__/graphics/entity/massdriver-rocket-silo/rocket-static-pod-shadow", { scale = 0.5 })
mass_driver_pod.rocket_glow_overlay_sprite = util.sprite_load("__advanced-electromagnetism__/graphics/entity/massdriver-rocket-silo/rocket-static-emission", { scale = 0.5, blend_mode = "additive" })
mass_driver_pod.rocket_flame_animation = util.sprite_load("__advanced-electromagnetism__/graphics/entity/massdriver-rocket-silo/rocket-jet", { draw_as_glow = true, blend_mode = "additive", scale = 0.5, animation_speed = 0.5, frame_count = 8, shift = util.by_pixel( 2.5, 41.5) })

mass_driver_pod.rocket_flame_left_rotation = 0.0611
mass_driver_pod.rocket_flame_right_rotation = 0.952
mass_driver_pod.rocket_initial_offset = {0, 3.5}
mass_driver_pod.rocket_rise_offset = {0, -2.8}
mass_driver_pod.rocket_launch_offset = {0, -256}
mass_driver_pod.cargo_attachment_offset = util.by_pixel(0, -63.4)

mass_driver_pod.rocket_render_layer_switch_distance = 9.5
mass_driver_pod.full_render_layer_switch_distance = 11
mass_driver_pod.effects_fade_in_start_distance = 4.5
mass_driver_pod.effects_fade_in_end_distance = 7.5
mass_driver_pod.shadow_fade_out_start_ratio = 0.25
mass_driver_pod.shadow_fade_out_end_ratio = 0.75
mass_driver_pod.rocket_visible_distance_from_center = 2.75
mass_driver_pod.rocket_above_wires_slice_offset_from_center = -3
mass_driver_pod.rocket_air_object_slice_offset_from_center = -6

local mass_driver = util.table.deepcopy(data.raw["rocket-silo"]["rocket-silo"])
mass_driver.name = "mass-driver-silo"
mass_driver.minable.result = "mass-driver-silo"

mass_driver.door_opening_speed = 0.0104 
mass_driver.light_blinking_speed = 0.03125 
mass_driver.launch_wait_time = 1
mass_driver_pod.engine_starting_speed = 0.05
mass_driver_pod.flying_acceleration = 0.02

mass_driver.rocket_entity = "mass-driver-pod"
mass_driver.fixed_recipe = "mass-driver-energy-charge" 
mass_driver.rocket_parts_required = 5 
mass_driver.energy_usage = "5MW"
mass_driver.surface_conditions = {
    {
        property = "gravity",
        max = 3
    }
}

local function redirect_silo_graphics(node)
    for k, v in pairs(node) do
        if type(v) == "string" then
            if string.find(v, "__base__/graphics/entity/rocket%-silo") or 
               string.find(v, "__space%-age__/graphics/entity/rocket%-silo") or
               string.find(v, "__space%-age__/graphics/entity/cargo%-hub") then 
                local file = string.match(v, "([^/]+)$") or ""
                node[k] = "__advanced-electromagnetism__/graphics/entity/massdriver-rocket-silo/" .. file
            end
        elseif type(v) == "table" then
            redirect_silo_graphics(v)
        end
    end
end
redirect_silo_graphics(mass_driver)

data:extend({mass_driver_pod, mass_driver})

-- ==========================================
-- 6. TOROIDAL STORAGE TANK & POWER DRAIN
-- ==========================================
local toroidal_tank = util.table.deepcopy(data.raw["storage-tank"]["storage-tank"])
toroidal_tank.name = "toroidal-storage-tank"
toroidal_tank.minable.result = "toroidal-storage-tank"
toroidal_tank.icon = "__advanced-electromagnetism__/graphics/icons/toroidal-storage-tank.png"
toroidal_tank.icon_size = 64
toroidal_tank.fluid_box.volume = 100000

toroidal_tank.collision_box = {{-2.2, -2.2}, {2.2, 2.2}}
toroidal_tank.selection_box = {{-2.5, -2.5}, {2.5, 2.5}}
toroidal_tank.window_bounding_box = {{-0.125, 0.9}, {0.1875, 2.0}}

toroidal_tank.fluid_box.pipe_connections = {
    { direction = defines.direction.north, position = {-2,-2}, connection_category = {"default", "fusion-reactor", "fusion-generator"} },
    { direction = defines.direction.north, position = { 2,-2}, connection_category = {"default", "fusion-reactor", "fusion-generator"} },
    { direction = defines.direction.east,  position = { 2,-2}, connection_category = {"default", "fusion-reactor", "fusion-generator"} },
    { direction = defines.direction.east,  position = { 2, 2}, connection_category = {"default", "fusion-reactor", "fusion-generator"} },
    { direction = defines.direction.south, position = { 2, 2}, connection_category = {"default", "fusion-reactor", "fusion-generator"} },
    { direction = defines.direction.south, position = {-2, 2}, connection_category = {"default", "fusion-reactor", "fusion-generator"} },
    { direction = defines.direction.west,  position = {-2, 2}, connection_category = {"default", "fusion-reactor", "fusion-generator"} },
    { direction = defines.direction.west,  position = {-2,-2}, connection_category = {"default", "fusion-reactor", "fusion-generator"} }
}

toroidal_tank.pictures = {
    picture = {
        layers = {
            { 
                filename = "__advanced-electromagnetism__/graphics/entity/toroidal-storage-tank/toroidal-storage-tank.png", 
                priority = "extra-high", 
                frames = 1, 
                width = 320, 
                height = 384, 
                x = 0, y = 0, 
                shift = {0.0, -0.5}, 
                scale = 0.5 
            },
            { 
                filename = "__advanced-electromagnetism__/graphics/entity/toroidal-storage-tank/toroidal-storage-tank.png", 
                priority = "extra-high", 
                frames = 1, 
                width = 384, 
                height = 352, 
                x = 0, y = 384, 
                draw_as_shadow = true, 
                shift = {0.5, 0.25}, 
                scale = 0.5 
            }
        }
    },
    window_background = { 
        filename = "__advanced-electromagnetism__/graphics/entity/toroidal-storage-tank/window-background.png", 
        priority = "extra-high", 
        width = 20, 
        height = 42, 
        scale = 2, 
        shift = {0, -0.5} 
    },
    fluid_background = { 
        filename = "__base__/graphics/entity/storage-tank/fluid-background.png", 
        priority = "extra-high", 
        width = 32, 
        height = 15, 
        scale = 1.0 
    },
    flow_sprite = { 
        filename = "__advanced-electromagnetism__/graphics/entity/toroidal-storage-tank/fluid-flow-low-temperature-extended.png", 
        priority = "extra-high", 
        width = 160, 
        height = 20, 
        scale = 1.0 
    },
    gas_flow = { 
        filename = "__advanced-electromagnetism__/graphics/entity/toroidal-storage-tank/steam-narrowed-cropped.png", 
        priority = "extra-high", 
        line_length = 10, 
        width = 24, 
        height = 28, 
        frame_count = 60, 
        axially_symmetrical = false, 
        animation_speed = 0.25, 
        direction_count = 1, 
        scale = 1.0 
    }
}

local power_drain = util.table.deepcopy(data.raw["electric-energy-interface"]["electric-energy-interface"])
power_drain.name = "toroidal-power-drain"
power_drain.localised_name = {"entity-name.toroidal-storage-tank"}
power_drain.icon = "__advanced-electromagnetism__/graphics/icons/toroidal-storage-tank.png"
power_drain.icon_size = 64
power_drain.icons = nil 

power_drain.picture = toroidal_tank.pictures.picture
power_drain.pictures = nil
power_drain.animation = nil
power_drain.animations = nil

power_drain.gui_mode = "none" 
power_drain.operable = false 
power_drain.selectable_in_game = true 
power_drain.hidden = true 

power_drain.flags = {"placeable-off-grid", "not-on-map", "not-blueprintable", "not-deconstructable"}
power_drain.surface_conditions = toroidal_tank.surface_conditions
power_drain.collision_mask = {layers = {}}
power_drain.collision_box = {{-0.9, -0.9}, {0.9, 0.9}}
power_drain.selection_box = {{-1.0, -1.0}, {1.0, 1.0}}

power_drain.energy_source = { 
    type = "electric", 
    buffer_capacity = "5MJ", 
    usage_priority = "secondary-input", 
    input_flow_limit = "6MW", 
    output_flow_limit = "0W" 
}

power_drain.working_sound = {
    sound = { 
        filename = "__space-age__/sound/entity/electromagnetic-plant/electromagnetic-plant-loop.ogg", 
        volume = 0.7, 
        speed = 0.6 
    },
    idle_sound = { 
        filename = "__base__/sound/substation.ogg", 
        volume = 0.4 
    },
    apparent_volume = 1.5, 
    fade_in_ticks = 30, 
    fade_out_ticks = 40
}

data:extend({toroidal_tank, power_drain})

-- ==========================================
-- 7. CYBERNETICS FACILITY
-- ==========================================

local cyber_path = "__advanced-electromagnetism__/graphics/entity/cybernetics-facility/"
local cybernetics_facility = {
    type = "assembling-machine",
    name = "cybernetics-facility",
    icon = cyber_path .. "cybernetics-facility-icon.png",
    icon_size = 64,
    flags = {"placeable-neutral", "placeable-player", "player-creation"},
    minable = {mining_time = 0.2, result = "cybernetics-facility"},
    max_health = 500, 
    corpse = "big-remnants", 
    dying_explosion = "medium-explosion",
    
    collision_box = {{-1.8, -1.8}, {1.8, 1.8}},
    selection_box = {{-2.0, -2.0}, {2.0, 2.0}},
    
    crafting_categories = {"cybernetics"}, 
    crafting_speed = 2.0,
    base_productivity = 2.0,
    module_slots = 4,
    allowed_effects = {"consumption", "speed", "productivity", "pollution", "quality"},
    
    energy_source = { 
        type = "electric", 
        usage_priority = "secondary-input", 
        emissions_per_minute = { pollution = 10 } 
    },
    energy_usage = "2MW", 
    
    circuit_wire_max_distance = 9,
    circuit_wire_connection_points = circuit_connector_definitions["assembling-machine"].points,
    circuit_connector_sprites = circuit_connector_definitions["assembling-machine"].sprites,
    
    fluid_boxes = {
        { 
            production_type = "input", 
            pipe_covers = pipecoverspictures(), 
            volume = 1000, 
            pipe_connections = {{ flow_direction = "input", direction = defines.direction.north, position = {0.5, -1.5}, connection_category = {"default", "fusion-reactor", "fusion-generator"} }} 
        },
        { 
            production_type = "output", 
            pipe_covers = pipecoverspictures(), 
            volume = 1000, 
            pipe_connections = {{ flow_direction = "output", direction = defines.direction.south, position = {0.5, 1.5}, connection_category = {"default", "fusion-reactor", "fusion-generator"} }} 
        }
    },
    fluid_boxes_off_when_no_fluid_recipe = true,
    
    working_sound = {
        sound = {
            filename = "__space-age__/sound/entity/tesla-turret/tesla-turret-rotation-loop.ogg",
            volume = 0.7
        },
        apparent_volume = 1.5,
        fade_in_ticks = 10,
        fade_out_ticks = 30
    },
    
    graphics_set = {
        animation = {
            layers = {
                { 
                    filename = cyber_path .. "cybernetics-facility-hr-animation-1.png", 
                    priority = "high", 
                    width = 270, 
                    height = 310, 
                    frame_count = 64, 
                    line_length = 8, 
                    shift = {0, 0}, 
                    scale = 0.5 
                },
                { 
                    filename = cyber_path .. "cybernetics-facility-hr-shadow.png", 
                    priority = "high", 
                    width = 500, 
                    height = 350, 
                    frame_count = 1, 
                    repeat_count = 64, 
                    draw_as_shadow = true, 
                    shift = {0, 0}, 
                    scale = 0.5 
                }
            }
        },
        working_visualisations = {
            { 
                animation = { 
                    filename = cyber_path .. "cybernetics-facility-hr-emission-1.png", 
                    priority = "high", 
                    width = 270, 
                    height = 310, 
                    frame_count = 64, 
                    line_length = 8, 
                    draw_as_glow = true, 
                    blend_mode = "additive", 
                    shift = {0, 0}, 
                    scale = 0.5 
                } 
            }
        }
    }
}

data:extend({ 
    { type = "recipe-category", name = "cybernetics" }, 
    cybernetics_facility 
})

-- ==========================================
-- 8. MAGNETOHYDRODYNAMIC GENERATOR
-- ==========================================
local mhd_path = "__advanced-electromagnetism__/graphics/entity/magnetohydrodynamic-generator/"

local mhd_base_sprite = {
    layers = {
        {
            filename = mhd_path .. "research-center-animation.png",
            priority = "high",
            width = 590,
            height = 640,
            frame_count = 80,
            line_length = 10,
            shift = {0, 0},
            scale = 0.5
        },
        {
            filename = mhd_path .. "research-center-hr-shadow.png",
            priority = "high",
            width = 1200,
            height = 700,
            frame_count = 1,
            repeat_count = 80,
            draw_as_shadow = true,
            shift = {0, 0},
            scale = 0.5
        }
    }
}

local mhd_working_vis = {
    {
        animation = {
            layers = {
                {
                    filename = mhd_path .. "research-center-emission1.png",
                    priority = "high",
                    width = 590,
                    height = 640,
                    frame_count = 80,
                    line_length = 10,
                    draw_as_glow = true,
                    blend_mode = "additive",
                    shift = {0, 0},
                    scale = 0.5
                },
                {
                    filename = mhd_path .. "research-center-emission2.png",
                    priority = "high",
                    width = 590,
                    height = 640,
                    frame_count = 80,
                    line_length = 10,
                    draw_as_glow = true,
                    blend_mode = "additive",
                    shift = {0, 0},
                    scale = 0.5
                }
            }
        }
    }
}

local mhd_generator = {
    type = "assembling-machine",
    name = "magnetohydrodynamic-generator",
    icon = mhd_path .. "research-center-icon.png",
    icon_size = 64,
    flags = {"placeable-neutral", "player-creation"},
    minable = {mining_time = 0.5, result = "magnetohydrodynamic-generator"},
    max_health = 1500,
    corpse = "big-remnants",
    dying_explosion = "plasma-containment-breach",

    collision_box = {{-4.2, -4.2}, {4.2, 4.2}},
    selection_box = {{-4.5, -4.5}, {4.5, 4.5}},

    crafting_categories = {"magnetohydrodynamics"},
    fixed_recipe = "mhd-supercritical-steam",
    crafting_speed = 1,
    energy_usage = "10MW",

    energy_source = {
        type = "burner",
        fuel_inventory_size = 1,
        burnt_inventory_size = 1,
        effectivity = 1,
        fuel_categories = {"plasma-cell"},
        emissions_per_minute = { pollution = 10 }
    },

    fluid_boxes = {
        {
            production_type = "input",
            pipe_covers = pipecoverspictures(),
            volume = 1000,
            filter = "water",
            pipe_connections = {
                { flow_direction = "input", direction = defines.direction.north, position = {0, -4} }
            }
        },
        {
            production_type = "output",
            pipe_covers = pipecoverspictures(),
            volume = 1000,
            filter = "supercritical-steam",
            pipe_connections = {
                { flow_direction = "output", direction = defines.direction.south, position = {0, 4} }
            }
        }
    },

    working_sound = {
        sound = {
            filename = "__space-age__/sound/entity/fusion/fusion-reactor.ogg",
            volume = 0.8
        },
        apparent_volume = 2.0,
        fade_in_ticks = 10,
        fade_out_ticks = 30
    },

    graphics_set = {
        animation = mhd_base_sprite,
        working_visualisations = mhd_working_vis
    }
}

data:extend({
    { type = "fuel-category", name = "plasma-cell" },
    { type = "recipe-category", name = "magnetohydrodynamics" },
    mhd_generator
})

-- ==========================================
-- 9. ADVANCED ROBOPORT
-- ==========================================

data:extend({
    {
        type = "roboport",
        name = "advanced-roboport",
        icon = "__advanced-electromagnetism__/graphics/icons/advanced-roboport-icon.png",
        icon_size = 256,
        flags = {"placeable-neutral", "player-creation"},
        minable = {mining_time = 0.5, result = "advanced-roboport"},
        max_health = 2500,
        corpse = "big-remnants",
        dying_explosion = "medium-explosion",
        
        collision_box = {{-2.3, -2.3}, {2.3, 2.3}},
        selection_box = {{-2.5, -2.5}, {2.5, 2.5}},
        
        logistics_radius = 10,
		logistics_connection_distance = 100,
        construction_radius = 100,
        
        robot_slots_count = 0,
        material_slots_count = 0,
        
       energy_source = {
            type = "electric",
            usage_priority = "secondary-input",
            input_flow_limit = "1GW",
            buffer_capacity = "2GJ"
        },
        recharge_minimum = "50MJ",
        energy_usage = "200kW",
        charging_energy = "10MW",
        
        station_size = 1,
        charge_approach_distance = 5,
        spawn_and_station_height = -0.1,
		request_to_open_door_timeout = 15,
		working_sound = {
        sound = {
            filename = "__space-age__/sound/entity/tesla-turret/tesla-turret-base.ogg",
            volume = 0.2
        },
        apparent_volume = 1.5,
        fade_in_ticks = 10,
        fade_out_ticks = 30
    },
        
        charging_offsets = {
            {-2.5, -2.5}, {-1.5, -2.5}, {-0.5, -2.5}, {0.5, -2.5}, {1.5, -2.5}, {2.5, -2.5},
            {-2.5, -1.5}, {-1.5, -1.5}, {-0.5, -1.5}, {0.5, -1.5}, {1.5, -1.5}, {2.5, -1.5},
            {-2.5, -0.5}, {-1.5, -0.5}, {-0.5, -0.5}, {0.5, -0.5}, {1.5, -0.5}, {2.5, -0.5},
            {-2.5,  0.5}, {-1.5,  0.5}, {-0.5,  0.5}, {0.5,  0.5}, {1.5,  0.5}, {2.5,  0.5},
            {-2.5,  1.5}, {-1.5,  1.5}, {-0.5,  1.5}, {0.5,  1.5}, {1.5,  1.5}, {2.5,  1.5},
            {-2.5,  2.5}, {-1.5,  2.5}, {-0.5,  2.5}, {0.5,  2.5}, {1.5,  2.5}, {2.5,  2.5}
        },
        
		base = {
            layers = {
                {
                    filename = "__advanced-electromagnetism__/graphics/entity/advanced-roboport/advanced-roboport.png",
                    priority = "high",
                    width = 512,
                    height = 512,
                    scale = 0.375,
                    shift = {0.0, -0.4}
                },
                {
                    filename = "__advanced-electromagnetism__/graphics/entity/advanced-roboport/advanced-roboport-shadow.png",
                    priority = "high",
                    width = 512,
                    height = 512,
                    scale = 0.375,
                    shift = {0.75, -0.25},
                    draw_as_shadow = true
                }
            }
        },
        
        base_patch = {
            filename = "__core__/graphics/empty.png",
            width = 1, height = 1, frame_count = 1, priority = "low"
        },
        base_animation = {
            filename = "__core__/graphics/empty.png",
            width = 1, height = 1, frame_count = 1, priority = "low"
        },
        door_animation_up = {
            filename = "__core__/graphics/empty.png",
            width = 1, height = 1, frame_count = 1, priority = "low"
        },
        door_animation_down = {
            filename = "__core__/graphics/empty.png",
            width = 1, height = 1, frame_count = 1, priority = "low"
        },
        recharging_animation = {
            filename = "__core__/graphics/empty.png",
            width = 1, height = 1, frame_count = 1, priority = "low"
        }
    }
})

-- ==========================================
-- 9. SUPERCONDUCTING PYLON
-- ==========================================

local superconducting_pylon = table.deepcopy(data.raw["electric-pole"]["substation"])
superconducting_pylon.name = "superconducting-pylon"
superconducting_pylon.minable = {mining_time = 0.2, result = "superconducting-pylon"}
superconducting_pylon.max_health = 400
superconducting_pylon.maximum_wire_distance = 64
superconducting_pylon.supply_area_distance = 3 

superconducting_pylon.pictures.layers[1].filename = "__advanced-electromagnetism__/graphics/entity/superconducting-pylon/superconducting-pylon.png"
superconducting_pylon.pictures.layers[2].filename = "__advanced-electromagnetism__/graphics/entity/superconducting-pylon/superconducting-pylon-shadow.png"

 superconducting_pylon.icon = "__advanced-electromagnetism__/graphics/icons/superconducting-pylon.png"
 superconducting_pylon.icon_size = 256

data:extend({superconducting_pylon})