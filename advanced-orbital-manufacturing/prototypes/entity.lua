local util = require("util")
local hit_effects = require("__base__.prototypes.entity.hit-effects")
local sounds = require("__base__.prototypes.entity.sounds")
require("circuit-connector-sprites")

local am3 = data.raw["assembling-machine"] and data.raw["assembling-machine"]["assembling-machine-3"]
local am3_fluid_box = am3 and am3.fluid_boxes and am3.fluid_boxes[1] or nil
local pipe_pic = am3_fluid_box and am3_fluid_box.pipe_picture or nil
local pipe_cov = am3_fluid_box and am3_fluid_box.pipe_covers or nil

local function make_layer(filename, glow, blend)
  return {
    filename = filename,
    priority = "high",
    width = 320,
    height = 320,
    frame_count = 100,
    line_length = 10,
    scale = 0.5,
    draw_as_glow = glow or false,
    blend_mode = blend or "normal",
    shift = util.by_pixel(0, 0)
  }
end

local collider_connector_def = {
  variation = 26,
  main_offset = util.by_pixel(-960, -960),
  shadow_offset = util.by_pixel(-956, -956),
  show_shadow = true
}

local collider_circuit_connector = circuit_connector_definitions.create_vector(
  universal_connector_template,
  {
    collider_connector_def,
    collider_connector_def,
    collider_connector_def,
    collider_connector_def
  }
)

local compute_array_circuit_connector = circuit_connector_definitions.create_vector(
  universal_connector_template,
  {
    { variation = 26, main_offset = util.by_pixel(30, -14),  shadow_offset = util.by_pixel(34, -10), show_shadow = true }, -- North (3x2)
    { variation = 26, main_offset = util.by_pixel(16, -28),  shadow_offset = util.by_pixel(20, -24), show_shadow = true }, -- East  (2x3)
    { variation = 26, main_offset = util.by_pixel(30,  14),  shadow_offset = util.by_pixel(34,  18), show_shadow = true }, -- South (3x2)
    { variation = 26, main_offset = util.by_pixel(-16, 28),  shadow_offset = util.by_pixel(-12, 32), show_shadow = true }  -- West  (2x3)
  }
)

data:extend({
  {
    type = "assembling-machine",
    name = "orbital-manufacturer",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/orbital-manufacturer.png",
    icon_size = 64,
    flags = {"placeable-neutral", "placeable-player", "player-creation"},
    minable = {mining_time = 0.5, result = "orbital-manufacturer"},
    max_health = 600,
    corpse = "big-remnants",
    dying_explosion = "big-explosion",
    collision_box = {{-2.2, -2.2}, {2.2, 2.2}},
    selection_box = {{-2.5, -2.5}, {2.5, 2.5}},
    damaged_trigger_effect = hit_effects.entity(),
    circuit_wire_max_distance = assembling_machine_circuit_wire_max_distance,
    circuit_connector = circuit_connector_definitions["assembling-machine"],
    surface_conditions = {
      {
        property = "gravity",
        min = 0,
        max = 3
      }
    },
    crafting_categories = {
      "crafting",
      "crafting-with-fluid"
    },
    crafting_speed = 4.0,
    energy_source = {
      type = "electric",
      usage_priority = "secondary-input",
      emissions_per_minute = { pollution = 0 }
    },
    energy_usage = "2.5MW",
    module_slots = 8,
    allowed_effects = {"consumption", "speed", "productivity", "pollution", "quality"},
    heating_energy = "200kW",
    fluid_boxes = {
      {
        production_type = "input",
        pipe_picture = pipe_pic,
        pipe_covers = pipe_cov,
        volume = 1000,
        pipe_connections = {
          {
            flow_direction = "input",
            direction = defines.direction.north,
            position = {0, -2},
            connection_category = {"default", "fusion-reactor", "fusion-generator"}
          }
        },
        secondary_draw_orders = { north = -1 }
      },
      {
        production_type = "output",
        pipe_picture = pipe_pic,
        pipe_covers = pipe_cov,
        volume = 1000,
        pipe_connections = {
          {
            flow_direction = "output",
            direction = defines.direction.south,
            position = {0, 2},
            connection_category = {"default", "fusion-reactor", "fusion-generator"}
          }
        },
        secondary_draw_orders = { north = -1 }
      }
    },
    fluid_boxes_off_when_no_fluid_recipe = false,
    graphics_set = {
      animation = {
        layers = {
          make_layer("__advanced-orbital-manufacturing__/graphics/entity/orbital-manufacturer/gravity-assembler-animation.png", false, "normal"),
          make_layer("__advanced-orbital-manufacturing__/graphics/entity/orbital-manufacturer/gravity-assembler-color1.png", false, "normal"),
          make_layer("__advanced-orbital-manufacturing__/graphics/entity/orbital-manufacturer/gravity-assembler-color2.png", false, "normal"),
          make_layer("__advanced-orbital-manufacturing__/graphics/entity/orbital-manufacturer/gravity-assembler-color3.png", false, "normal")
        }
      },
      working_visualisations = {
        {
          fadeout = true,
          animation = make_layer("__advanced-orbital-manufacturing__/graphics/entity/orbital-manufacturer/gravity-assembler-emission1.png", true, "additive")
        },
        {
          fadeout = true,
          animation = make_layer("__advanced-orbital-manufacturing__/graphics/entity/orbital-manufacturer/gravity-assembler-emission2.png", true, "additive")
        },
        {
          fadeout = true,
          animation = make_layer("__advanced-orbital-manufacturing__/graphics/entity/orbital-manufacturer/gravity-assembler-emission3.png", true, "additive")
        }
      },
      frozen_patch = {
        filename = "__advanced-orbital-manufacturing__/graphics/entity/orbital-manufacturer/gravity-assembler-frozen.png",
        priority = "high",
        width = 320,
        height = 320,
        scale = 0.5,
        shift = util.by_pixel(0, 0)
      }
    },
    open_sound = sounds.machine_open,
    close_sound = sounds.machine_close,
    working_sound = {
      sound = { filename = "__base__/sound/assembling-machine-t3-1.ogg", volume = 0.5 },
      audible_distance_modifier = 0.5,
      fade_in_ticks = 4,
      fade_out_ticks = 20
    }
  },
  {
    type = "assembling-machine",
    name = "particle-accelerator",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/particle-accelerator.png",
    icon_size = 256,
    flags = {"placeable-neutral", "placeable-player", "player-creation"},
    minable = {mining_time = 2.0, result = "particle-accelerator"},
    max_health = 20000,
    corpse = "particle-accelerator-remnants",
    dying_explosion = "big-explosion",
    dying_trigger_effect = {
      {
        type = "create-entity",
        entity_name = "atomic-rocket",
        trigger_created_entity = false,
        offsets = {{0, 0}}
      }
    },
    collision_box = {{-32.0, -32.0}, {32.0, 32.0}},
    selection_box = {{-32.0, -32.0}, {32.0, 32.0}},
    damaged_trigger_effect = hit_effects.entity(),
    circuit_wire_max_distance = 16,
    circuit_connector = collider_circuit_connector,
    surface_conditions = {
      { property = "gravity", min = 3, max = 3 }
    },
    crafting_categories = {"particle-acceleration"},
    crafting_speed = 4.0,
    energy_source = {
      type = "electric",
      usage_priority = "secondary-input",
      emissions_per_minute = { pollution = 0 }
    },
    energy_usage = "1242MW",
    module_slots = 4,
    allowed_effects = {"consumption", "speed", "productivity"},
    allowed_module_categories = {"luminosity-optics", "speed", "efficiency"},
    effect_receiver = {
      uses_module_effects = true,
      uses_beacon_effects = true,
      uses_surface_effects = false
    },
    fluid_boxes = {
      {
        production_type = "input",
        pipe_picture = pipe_pic,
        pipe_covers = pipe_cov,
        volume = 2000,
        pipe_connections = {
          {
            flow_direction = "input",
            direction = defines.direction.north,
            position = {-22.5, -32},
            connection_category = {"fusion-reactor", "fusion-generator"}
          }
        },
        secondary_draw_orders = { north = -1 }
      },
      {
        production_type = "output",
        pipe_picture = pipe_pic,
        pipe_covers = pipe_cov,
        volume = 2000,
        pipe_connections = {
          {
            flow_direction = "output",
            direction = defines.direction.west,
            position = {-32, -22.5},
            connection_category = {"fusion-reactor", "fusion-generator"}
          }
        },
        secondary_draw_orders = { north = -1 }
      }
    },
    fluid_boxes_off_when_no_fluid_recipe = false,
    graphics_set = {
      animation = {
        layers = {
          {
            filename = "__advanced-orbital-manufacturing__/graphics/entity/particle-accelerator/particle-accelerator.png",
            priority = "high",
            width = 2048,
            height = 2048,
            frame_count = 1,
            line_length = 1,
            scale = 1.1,
            shift = util.by_pixel(0, 0)
          },
          {
            filename = "__advanced-orbital-manufacturing__/graphics/entity/particle-accelerator/particle-accelerator-shadow.png",
            priority = "high",
            width = 2048,
            height = 2048,
            frame_count = 1,
            line_length = 1,
            scale = 1.1,
            draw_as_shadow = true,
            shift = util.by_pixel(0, 0)
          }
        }
      }
    },
    open_sound = sounds.reactor_open,
    close_sound = sounds.reactor_close,
    working_sound = {
      activate_sound = {
        filename = "__space-age__/sound/entity/electromagnetic-plant/electromagnetic-plant-warmup.ogg",
        volume = 0.9,
        speed = 0.75
      },
      sound = {
        filename = "__space-age__/sound/entity/fusion/fusion-generator.ogg",
        volume = 0.75
      },
      audible_distance_modifier = 0.8,
      fade_in_ticks = 4,
      fade_out_ticks = 20
    }
  },
  {
    type = "electric-energy-interface",
    name = "field-projector",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/field-projector.png",
    icon_size = 256,
    flags = {"placeable-neutral", "placeable-player", "player-creation"},
    minable = {mining_time = 0.8, result = "field-projector"},
    max_health = 1500,
    corpse = "big-remnants",
    dying_explosion = "big-explosion",
    collision_box = {{-2.7, -2.7}, {2.7, 2.7}},
    selection_box = {{-3.0, -3.0}, {3.0, 3.0}},
    damaged_trigger_effect = hit_effects.entity(),
    gui_mode = "none",
    radius_visualisation_specification = {
      sprite = {
        filename = "__advanced-orbital-manufacturing__/graphics/entity/field-projector/field-projector-shield.png",
        width = 1024,
        height = 1024,
        blend_mode = "additive-soft",
        tint = {r = 0.35, g = 0.92, b = 1.0, a = 0.75}
      },
      distance = 32 * 1.08,
      draw_in_cursor = true,
      draw_on_selection = true
    },
    energy_source = {
      type = "electric",
      buffer_capacity = "600MJ",
      usage_priority = "secondary-input",
      input_flow_limit = "260MW",
      output_flow_limit = "0W",
      drain = "0W"
    },
    energy_production = "0W",
    energy_usage = "10MW",
    picture = {
      layers = {
        {
          filename = "__advanced-orbital-manufacturing__/graphics/entity/field-projector/field-projector.png",
          priority = "high",
          width = 1024,
          height = 1024,
          scale = 0.22,
          shift = util.by_pixel(0, -4)
        },
        {
          filename = "__advanced-orbital-manufacturing__/graphics/entity/field-projector/field-projector-shadow.png",
          priority = "high",
          width = 1326,
          height = 1326,
          scale = 0.22,
          draw_as_shadow = true,
          shift = util.by_pixel(36, 0)
        }
      }
    },
    open_sound = sounds.machine_open,
    close_sound = sounds.machine_close,
    working_sound = {
      sound = {
        filename = "__advanced-orbital-manufacturing__/sound/field-projector/field-projector.ogg",
        volume = 0.65
      },
      audible_distance_modifier = 0.7,
      fade_in_ticks = 10,
      fade_out_ticks = 20
    }
  },
  {
    type = "accumulator",
    name = "pulse-discharge-accumulator",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/pulse-discharge-accumulator.png",
    icon_size = 256,
    flags = {"placeable-neutral", "player-creation"},
    minable = {mining_time = 0.6, result = "pulse-discharge-accumulator"},
    max_health = 600,
    corpse = "pulse-discharge-accumulator-remnants",
    dying_explosion = "big-explosion",
    damaged_trigger_effect = hit_effects.entity(),
    collision_box = {{-1.8, -1.8}, {1.8, 1.8}},
    selection_box = {{-2.0, -2.0}, {2.0, 2.0}},
    energy_source = {
      type = "electric",
      buffer_capacity = "1GJ",
      usage_priority = "tertiary",
      input_flow_limit = "50MW",
      output_flow_limit = "250MW"
    },
    heating_energy = "100kW",
    chargable_graphics = {
      charge_cooldown = 30,
      discharge_cooldown = 60,
      picture = {
        layers = {
          {
            filename = "__advanced-orbital-manufacturing__/graphics/entity/pulse-discharge-accumulator/pulse-discharge-accumulator.png",
            priority = "extra-high",
            width = 512,
            height = 512,
            scale = 0.3125,
            shift = util.by_pixel(0, -12)
          },
          {
            filename = "__advanced-orbital-manufacturing__/graphics/entity/pulse-discharge-accumulator/pulse-discharge-accumulator-shadow.png",
            priority = "extra-high",
            width = 512,
            height = 512,
            scale = 0.3,
            draw_as_shadow = true,
            shift = util.by_pixel(36, 12)
          }
        }
      },
      charge_animation = {
        layers = {
          {
            filename = "__advanced-orbital-manufacturing__/graphics/entity/pulse-discharge-accumulator/pulse-discharge-accumulator.png",
            priority = "extra-high",
            width = 512,
            height = 512,
            repeat_count = 24,
            scale = 0.3125,
            shift = util.by_pixel(0, -12)
          },
          {
            filename = "__advanced-orbital-manufacturing__/graphics/entity/pulse-discharge-accumulator/pulse-discharge-accumulator-shadow.png",
            priority = "extra-high",
            width = 512,
            height = 512,
            repeat_count = 24,
            scale = 0.3,
            draw_as_shadow = true,
            shift = util.by_pixel(36, 12)
          },
          {
            filename = "__advanced-orbital-manufacturing__/graphics/entity/pulse-discharge-accumulator/pulse-discharge-accumulator-charge.png",
            priority = "extra-high",
            width = 512,
            height = 512,
            frame_count = 24,
            line_length = 6,
            scale = 0.3125,
            animation_speed = 0.5,
            draw_as_glow = true,
            blend_mode = "additive",
            shift = util.by_pixel(0, -12)
          }
        }
      },
      charge_light = {
        intensity = 0.35,
        size = 10,
        color = {r = 1.0, g = 0.95, b = 0.85}
      },
      discharge_animation = {
        layers = {
          {
            filename = "__advanced-orbital-manufacturing__/graphics/entity/pulse-discharge-accumulator/pulse-discharge-accumulator.png",
            priority = "extra-high",
            width = 512,
            height = 512,
            repeat_count = 24,
            scale = 0.3125,
            shift = util.by_pixel(0, -12)
          },
          {
            filename = "__advanced-orbital-manufacturing__/graphics/entity/pulse-discharge-accumulator/pulse-discharge-accumulator-shadow.png",
            priority = "extra-high",
            width = 512,
            height = 512,
            repeat_count = 24,
            scale = 0.3,
            draw_as_shadow = true,
            shift = util.by_pixel(36, 12)
          },
          {
            filename = "__advanced-orbital-manufacturing__/graphics/entity/pulse-discharge-accumulator/pulse-discharge-accumulator-discharge.png",
            priority = "extra-high",
            width = 512,
            height = 512,
            frame_count = 24,
            line_length = 6,
            scale = 0.3125,
            animation_speed = 0.5,
            draw_as_glow = true,
            blend_mode = "additive",
            shift = util.by_pixel(0, -12)
          }
        }
      },
      discharge_light = {
        intensity = 0.55,
        size = 10,
        color = {r = 0.35, g = 0.85, b = 1.0}
      }
    },
    circuit_connector = circuit_connector_definitions["accumulator"],
    circuit_wire_max_distance = default_circuit_wire_max_distance,
    default_output_signal = {type = "virtual", name = "signal-A"},
    open_sound = sounds.electric_large_open,
    close_sound = sounds.electric_large_close,
    working_sound = {
      main_sounds = {
        {
          sound = {
            filename = "__base__/sound/accumulator-working.ogg",
            volume = 0.45,
            modifiers = volume_multiplier("main-menu", 1.44)
          },
          match_volume_to_activity = true,
          activity_to_volume_modifiers = {offset = 2, inverted = true},
          fade_in_ticks = 4,
          fade_out_ticks = 20
        },
        {
          sound = {
            filename = "__base__/sound/accumulator-discharging.ogg",
            volume = 0.6,
            modifiers = volume_multiplier("main-menu", 1.44)
          },
          match_volume_to_activity = true,
          activity_to_volume_modifiers = {offset = 1},
          fade_in_ticks = 4,
          fade_out_ticks = 20
        }
      },
      idle_sound = {filename = "__base__/sound/accumulator-idle.ogg", volume = 0.35},
      max_sounds_per_prototype = 3
    }
  },
  {
    type = "trigger-target-type",
    name = "planetary-shield-no-target"
  },
  {
    type = "electric-turret",
    name = "planetary-field-projector",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/planetary-field-projector.png",
    icon_size = 256,
    flags = {"placeable-neutral", "placeable-player", "player-creation"},
    minable = {mining_time = 0.6, result = "planetary-field-projector"},
    max_health = 4000,
	resistances = {
      {type = "fire", percent = 100},
      {type = "physical", percent = 50},
      {type = "explosion", percent = 50}
    },
    corpse = "big-remnants",
    dying_explosion = "big-explosion",
    damaged_trigger_effect = hit_effects.entity(),
    collision_box = {{-1.8, -2.8}, {1.8, 2.8}},
    selection_box = {{-2.0, -3.0}, {2.0, 3.0}},
    turret_base_has_direction = true,
    call_for_help_radius = 0,
    attack_target_mask = {"planetary-shield-no-target"},
    surface_conditions = {
      {
        property = "gravity",
        min = 3
      }
    },
    energy_source = {
      type = "electric",
      usage_priority = "secondary-input",
      buffer_capacity = "150MJ",
      input_flow_limit = "30MW",
      drain = "500kW"
    },
    attack_parameters = {
      type = "beam",
      cooldown = 60,
      min_range = 16.5,
      range = 17.5,
      turn_range = 56 / 360,
      source_direction_count = 1,
      ammo_category = "electric",
      ammo_type = {
        energy_consumption = "30J",
        action = {
          type = "direct",
          action_delivery = {
            type = "instant",
            target_effects = {
              type = "damage",
              damage = {amount = 0, type = "electric"}
            }
          }
        }
      }
    },
    graphics_set = {},
    folded_animation = {
      north = {
        layers = {
          {
            filename = "__advanced-orbital-manufacturing__/graphics/entity/planetary-field-projector/planetary-field-projector-north.png",
            priority = "high",
            width = 512,
            height = 512,
            frame_count = 1,
            direction_count = 1,
            scale = 0.42,
            shift = util.by_pixel(0, -6)
          }
        }
      },
      east = {
        layers = {
          {
            filename = "__advanced-orbital-manufacturing__/graphics/entity/planetary-field-projector/planetary-field-projector-east.png",
            priority = "high",
            width = 512,
            height = 512,
            frame_count = 1,
            direction_count = 1,
            scale = 0.42,
            shift = util.by_pixel(0, -6)
          }
        }
      },
      south = {
        layers = {
          {
            filename = "__advanced-orbital-manufacturing__/graphics/entity/planetary-field-projector/planetary-field-projector-south.png",
            priority = "high",
            width = 512,
            height = 512,
            frame_count = 1,
            direction_count = 1,
            scale = 0.42,
            shift = util.by_pixel(0, -6)
          }
        }
      },
      west = {
        layers = {
          {
            filename = "__advanced-orbital-manufacturing__/graphics/entity/planetary-field-projector/planetary-field-projector-west.png",
            priority = "high",
            width = 512,
            height = 512,
            frame_count = 1,
            direction_count = 1,
            scale = 0.42,
            shift = util.by_pixel(0, -6)
          }
        }
      }
    },
    open_sound = sounds.machine_open,
    close_sound = sounds.machine_close
  },
  {
    type = "wall",
    name = "planetary-field-projector-segment",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/planetary-field-projector.png",
    icon_size = 256,
    flags = {
      "placeable-off-grid",
      "not-on-map",
      "not-blueprintable",
      "not-deconstructable",
      "not-flammable",
      "not-repairable",
      "no-automated-item-removal",
      "no-automated-item-insertion"
    },
    hidden = true,
    hidden_in_factoriopedia = true,
    selectable_in_game = false,
    is_military_target = true,
    max_health = 1500,
    collision_box = {{-0.5, -0.5}, {0.5, 0.5}},
    selection_box = {{-0.5, -0.5}, {0.5, 0.5}},
    damaged_trigger_effect = hit_effects.entity(),
    resistances = {
      {type = "fire", percent = 100},
      {type = "explosion", percent = 20}
    },
    pictures = {
      single = util.empty_sprite(),
      straight_vertical = util.empty_sprite(),
      straight_horizontal = util.empty_sprite(),
      corner_right_down = util.empty_sprite(),
      corner_left_down = util.empty_sprite(),
      t_up = util.empty_sprite(),
      ending_right = util.empty_sprite(),
      ending_left = util.empty_sprite()
    }
  },
  -- Invisible 3x3 proxy ring segment spawned around AI planetary field-projector domes (68 segments = 360° r=32 rim)
  {
    type = "wall",
    name = "field-projector-dome-segment",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/field-projector.png",
    icon_size = 256,
    flags = {
      "placeable-off-grid",
      "not-on-map",
      "not-blueprintable",
      "not-deconstructable",
      "not-flammable",
      "not-repairable",
      "no-automated-item-removal",
      "no-automated-item-insertion"
    },
    hidden = true,
    hidden_in_factoriopedia = true,
    selectable_in_game = false,
   is_military_target = true,
    max_health = 50000,
    overkill_fraction = 1e6,
    collision_box = {{-1.45, -1.45}, {1.45, 1.45}},
    selection_box = {{-1.45, -1.45}, {1.45, 1.45}},
	collision_mask = { layers = {} },
    damaged_trigger_effect = hit_effects.entity(),
    resistances = {
      {type = "fire", percent = 100},
      {type = "physical", percent = 50},
      {type = "explosion", percent = 50}
    },
    pictures = {
      single = util.empty_sprite(),
      straight_vertical = util.empty_sprite(),
      straight_horizontal = util.empty_sprite(),
      corner_right_down = util.empty_sprite(),
      corner_left_down = util.empty_sprite(),
      t_up = util.empty_sprite(),
      ending_right = util.empty_sprite(),
      ending_left = util.empty_sprite()
    }
  },
  {
    type = "assembling-machine",
    name = "radiative-thermal-manifold",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/radiative-thermal-manifold.png",
    icon_size = 256,
    flags = {"placeable-neutral", "placeable-player", "player-creation"},
    minable = {mining_time = 1.0, result = "radiative-thermal-manifold"},
    max_health = 2000,
    corpse = "big-remnants",
    dying_explosion = "big-explosion",
    damaged_trigger_effect = hit_effects.entity(),
    collision_box = {{-2.2, -2.2}, {2.2, 2.2}},
    selection_box = {{-2.5, -2.5}, {2.5, 2.5}},
    surface_conditions = {
      {
        property = "gravity",
        min = 0,
        max = 3
      }
    },
    crafting_categories = {"radiative-heat-rejection"},
    fixed_recipe = "radiative-heat-rejection",
    crafting_speed = 1.0,
    show_recipe_icon = false,
    show_recipe_icon_on_map = false,
    module_slots = 2,
    allowed_effects = {"consumption"},
    allowed_module_categories = {"blackbody-harmonic"},
    effect_receiver = {
      uses_module_effects = true,
      uses_beacon_effects = false,
      uses_surface_effects = false
    },
    energy_usage = "42MW",
    energy_source = {
      type = "heat",
      max_temperature = 2000,
      specific_heat = "12MJ",
      max_transfer = "20GW",
      min_working_temperature = 180,
      minimum_glow_temperature = 700,
      connections = {
        { position = {-2, 0}, direction = defines.direction.west },
        { position = { 2, 0}, direction = defines.direction.east }
      }
    },
    graphics_set = {
      integration_patch_render_layer = "floor-mechanics",
      integration_patch = {
        north = {
          filename = "__advanced-orbital-manufacturing__/graphics/entity/radiative-thermal-manifold/radiative-thermal-manifold-north-connectors.png",
          priority = "high",
          width = 1024,
          height = 1024,
          scale = 0.19,
          shift = util.by_pixel(0, 0)
        },
        east = {
          filename = "__advanced-orbital-manufacturing__/graphics/entity/radiative-thermal-manifold/radiative-thermal-manifold-east-connectors.png",
          priority = "high",
          width = 1024,
          height = 1024,
          scale = 0.19,
          shift = util.by_pixel(0, 0)
        },
        south = {
          filename = "__advanced-orbital-manufacturing__/graphics/entity/radiative-thermal-manifold/radiative-thermal-manifold-north-connectors.png",
          priority = "high",
          width = 1024,
          height = 1024,
          scale = 0.19,
          shift = util.by_pixel(0, 0)
        },
        west = {
          filename = "__advanced-orbital-manufacturing__/graphics/entity/radiative-thermal-manifold/radiative-thermal-manifold-east-connectors.png",
          priority = "high",
          width = 1024,
          height = 1024,
          scale = 0.19,
          shift = util.by_pixel(0, 0)
        }
      },
      animation = {
        north = {
          layers = {
            {
              filename = "__advanced-orbital-manufacturing__/graphics/entity/radiative-thermal-manifold/radiative-thermal-manifold-north.png",
              priority = "high",
              width = 1024,
              height = 1024,
              frame_count = 1,
              line_length = 1,
              scale = 0.19,
              shift = util.by_pixel(0, 0)
            }
          }
        },
        east = {
          layers = {
            {
              filename = "__advanced-orbital-manufacturing__/graphics/entity/radiative-thermal-manifold/radiative-thermal-manifold-east.png",
              priority = "high",
              width = 1024,
              height = 1024,
              frame_count = 1,
              line_length = 1,
              scale = 0.19,
              shift = util.by_pixel(0, 0)
            }
          }
        },
        south = {
          layers = {
            {
              filename = "__advanced-orbital-manufacturing__/graphics/entity/radiative-thermal-manifold/radiative-thermal-manifold-north.png",
              priority = "high",
              width = 1024,
              height = 1024,
              frame_count = 1,
              line_length = 1,
              scale = 0.19,
              shift = util.by_pixel(0, 0)
            }
          }
        },
        west = {
          layers = {
            {
              filename = "__advanced-orbital-manufacturing__/graphics/entity/radiative-thermal-manifold/radiative-thermal-manifold-east.png",
              priority = "high",
              width = 1024,
              height = 1024,
              frame_count = 1,
              line_length = 1,
              scale = 0.19,
              shift = util.by_pixel(0, 0)
            }
          }
        }
      },
      working_visualisations = {
        {
          fadeout = true,
		  effect = "flicker",
          north_animation = {
            filename = "__advanced-orbital-manufacturing__/graphics/entity/radiative-thermal-manifold/radiative-thermal-manifold-north-glow.png",
            priority = "high",
            width = 1024,
            height = 1024,
            frame_count = 1,
            line_length = 1,
            scale = 0.19,
            shift = util.by_pixel(0, 0),
            draw_as_glow = true,
            blend_mode = "additive"
          },
          east_animation = {
            filename = "__advanced-orbital-manufacturing__/graphics/entity/radiative-thermal-manifold/radiative-thermal-manifold-east-glow.png",
            priority = "high",
            width = 1024,
            height = 1024,
            frame_count = 1,
            line_length = 1,
            scale = 0.19,
            shift = util.by_pixel(0, 0),
            draw_as_glow = true,
            blend_mode = "additive"
          },
          south_animation = {
            filename = "__advanced-orbital-manufacturing__/graphics/entity/radiative-thermal-manifold/radiative-thermal-manifold-north-glow.png",
            priority = "high",
            width = 1024,
            height = 1024,
            frame_count = 1,
            line_length = 1,
            scale = 0.19,
            shift = util.by_pixel(0, 0),
            draw_as_glow = true,
            blend_mode = "additive"
          },
          west_animation = {
            filename = "__advanced-orbital-manufacturing__/graphics/entity/radiative-thermal-manifold/radiative-thermal-manifold-east-glow.png",
            priority = "high",
            width = 1024,
            height = 1024,
            frame_count = 1,
            line_length = 1,
            scale = 0.19,
            shift = util.by_pixel(0, 0),
            draw_as_glow = true,
            blend_mode = "additive"
          }
        }
      }
    },
    open_sound = sounds.machine_open,
    close_sound = sounds.machine_close,
    working_sound = {
      sound = { filename = "__base__/sound/heat-exchanger.ogg", volume = 0.45 },
      audible_distance_modifier = 0.5,
      fade_in_ticks = 10,
      fade_out_ticks = 20
    }
  },
  -- =========================================================================
  -- COMPUTE ARRAY (3x2 North/South, 2x3 East/West — Electric + Waste Heat)
  -- =========================================================================
  {
    type = "assembling-machine",
    name = "compute-array",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/compute-array.png",
    icon_size = 256,
    flags = {"placeable-neutral", "placeable-player", "player-creation"},
    minable = {mining_time = 0.5, result = "compute-array"},
    max_health = 500,
    corpse = "medium-remnants",
    dying_explosion = "medium-explosion",
    damaged_trigger_effect = hit_effects.entity(),

    -- 3x2 when facing North/South; rotates cleanly to 2x3 for East/West
    collision_box = {{-1.29, -0.79}, {1.29, 0.79}},
    selection_box = {{-1.5, -1.0}, {1.5, 1.0}},

    circuit_wire_max_distance = assembling_machine_circuit_wire_max_distance,
    circuit_connector = compute_array_circuit_connector,

    crafting_categories = {"compute"},
    crafting_speed = 1.0,
    module_slots = 1,
    allowed_module_categories = {"ai-agent"},
    allowed_effects = {"consumption", "speed"},
    effect_receiver = {
      uses_module_effects = true,
      uses_beacon_effects = false,
      uses_surface_effects = true
    },

    energy_usage = "10MW",
    energy_source = {
      type = "electric",
      usage_priority = "secondary-input",
      emissions_per_minute = { pollution = 0 }
    },

    -- Single pass-through fluid box: East & West lower-half ports chain directly side-by-side
    fluid_boxes = {
      {
        production_type = "input",
        pipe_picture = nil,
        pipe_covers = pipe_cov,
        volume = 1000,
        pipe_connections = {
          {
            flow_direction = "input-output",
            direction = defines.direction.west,
            position = {-1, 0.5}
          },
          {
            flow_direction = "input-output",
            direction = defines.direction.east,
            position = {1, 0.5}
          }
        },
        secondary_draw_orders = { north = -1 }
      }
    },
    fluid_boxes_off_when_no_fluid_recipe = true,

    graphics_set = {
      animation = {
        north = {
          layers = {
            {
              filename = "__advanced-orbital-manufacturing__/graphics/entity/compute-array/compute-array-north.png",
              priority = "high",
              width = 260,
              height = 202,
              frame_count = 1,
              line_length = 1,
              scale = 0.4,
              shift = util.by_pixel(4, 6)    
            }
          }
        },
        east = {
          layers = {
            {
              filename = "__advanced-orbital-manufacturing__/graphics/entity/compute-array/compute-array-east.png",
              priority = "high",
              width = 212,
              height = 270,
              frame_count = 1,
              line_length = 1,
              scale = 0.4,
              shift = util.by_pixel(-4, 0)
            }
          }
        },
        south = {
          layers = {
            {
              filename = "__advanced-orbital-manufacturing__/graphics/entity/compute-array/compute-array-south.png",
              priority = "high",
              width = 260,
              height = 202,
              frame_count = 1,
              line_length = 1,
              scale = 0.4,
              shift = util.by_pixel(-2, -6)   
            }
          }
        },
        west = {
          layers = {
            {
              filename = "__advanced-orbital-manufacturing__/graphics/entity/compute-array/compute-array-west.png",
              priority = "high",
              width = 212,
              height = 270,
              frame_count = 1,
              line_length = 1,
              scale = 0.4,
              shift = util.by_pixel(4, -2)
            }
          }
        }
      }
    },

    open_sound = sounds.machine_open,
    close_sound = sounds.machine_close,
    working_sound = {
      sound = {
        filename = "__advanced-orbital-manufacturing__/sound/compute-array/compute-drone.ogg",
        volume = 0.55
      },
      idle_sound = {
        filename = "__advanced-orbital-manufacturing__/sound/compute-array/compute-drone.ogg",
        volume = 0.2,
        speed = 0.85
      },
      audible_distance_modifier = 0.5,
      fade_in_ticks = 10,
      fade_out_ticks = 20,
      max_sounds_per_prototype = 3
    }
  },

  -- =========================================================================
  -- COMPUTE ARRAY HIDDEN THERMAL SHUNT (1x1 South Dead-Center Heat Output)
  -- =========================================================================
  {
    type = "heat-pipe",
    name = "compute-array-heat-sink",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/compute-array.png",
    icon_size = 256,
    flags = {
      "not-on-map",
      "not-blueprintable",
      "not-deconstructable",
      "not-flammable",
      "not-repairable",
      "not-rotatable"
    },
    hidden = true,
    hidden_in_factoriopedia = true,
    selectable_in_game = false,
    max_health = 100,
    collision_mask = { layers = {} },
    collision_box = {{-0.3, -0.3}, {0.3, 0.3}},
    heat_buffer = {
      max_temperature = 1000,
      specific_heat = "5MJ",
      max_transfer = "1GW",
      default_temperature = 15,
      min_working_temperature = 15,
      minimum_glow_temperature = 350,
      connections = {
        { position = {0, 0}, direction = defines.direction.north },
        { position = {0, 0}, direction = defines.direction.east },
        { position = {0, 0}, direction = defines.direction.south },
        { position = {0, 0}, direction = defines.direction.west }
      }
    }
  },

-- =========================================================================
  -- ORBITAL RESEARCH LABORATORY (6x6, Low-G, 2x Speed, 80% Drain, 6 Modules)
  -- =========================================================================
  {
    type = "lab",
    name = "orbital-research-laboratory",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/orbital-research-laboratory-icon.png",
    icon_size = 256,
    flags = {"placeable-neutral", "placeable-player", "player-creation"},
    minable = {mining_time = 0.8, result = "orbital-research-laboratory"},
    max_health = 1000,
    corpse = "big-remnants",
    dying_explosion = "big-explosion",
    damaged_trigger_effect = hit_effects.entity(),
    collision_box = {{-2.7, -2.7}, {2.7, 2.7}},
    selection_box = {{-3.0, -3.0}, {3.0, 3.0}},
    surface_conditions = {
      {
        property = "gravity",
        min = 0,
        max = 3
      }
    },
    researching_speed = 2,
    science_pack_drain_rate_percent = 80,
    uses_quality_drain_modifier = true,
    module_slots = 6,
    allowed_effects = {"consumption", "speed", "productivity", "pollution", "quality"},
    energy_usage = "20MW",
    energy_source = {
      type = "electric",
      usage_priority = "secondary-input",
      emissions_per_minute = { pollution = 0 }
    },
    heating_energy = "200kW",
    inputs = {
      "heuristic-dataset",
      "metric-stability-dataset",
      "beam-coherence-dataset",
      "thermal-emissivity-dataset",
      "decoherence-model-dataset",
      "field-topology-dataset",
	  "plasma-dynamics-dataset",
	  "neutron-flux-dataset"
    },
    on_animation = {
      layers = {
        {
          filename = "__advanced-orbital-manufacturing__/graphics/entity/orbital-research-laboratory/orbital-research-laboratory.png",
          priority = "high",
          width = 1024,
          height = 1024,
          frame_count = 1,
          line_length = 1,
          scale = 0.22,
          shift = util.by_pixel(0, 0)
        }
      }
    },
    off_animation = {
      layers = {
        {
          filename = "__advanced-orbital-manufacturing__/graphics/entity/orbital-research-laboratory/orbital-research-laboratory.png",
          priority = "high",
          width = 1024,
          height = 1024,
          frame_count = 1,
          line_length = 1,
          scale = 0.22,
          shift = util.by_pixel(0, 0)
        }
      }
    },
    open_sound = sounds.machine_open,
    close_sound = sounds.machine_close,
    working_sound = {
      sound = { filename = "__base__/sound/lab.ogg", volume = 0.7 },
      audible_distance_modifier = 0.7,
      fade_in_ticks = 4,
      fade_out_ticks = 20
    }
  },

  -- =========================================================================
  -- ORBITAL RESEARCH LABORATORY HIDDEN THERMAL SHUNT (6x6, 4 Dual-Axis Corners)
  -- =========================================================================
  {
    type = "heat-pipe",
    name = "orbital-research-laboratory-heat-sink",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/orbital-research-laboratory-icon.png",
    icon_size = 256,
    flags = {
      "not-on-map",
      "not-blueprintable",
      "not-deconstructable",
      "not-flammable",
      "not-repairable",
      "not-rotatable"
    },
    hidden = true,
    hidden_in_factoriopedia = true,
    selectable_in_game = false,
    max_health = 100,
    collision_mask = { layers = {} },
    -- 6x6 collision box encloses all four corner ports (±2.5) and centers cleanly on the lab
    collision_box = {{-2.7, -2.7}, {2.7, 2.7}},
    heat_buffer = {
      max_temperature = 1000,
      specific_heat = "10MJ",
      max_transfer = "2GW",
      default_temperature = 15,
      min_working_temperature = 15,
      minimum_glow_temperature = 350,
      connections = {
        -- NW corner
        { position = {-2.5, -2.5}, direction = defines.direction.north },
        { position = {-2.5, -2.5}, direction = defines.direction.west },
        -- NE corner
        { position = { 2.5, -2.5}, direction = defines.direction.north },
        { position = { 2.5, -2.5}, direction = defines.direction.east },
        -- SE corner
        { position = { 2.5,  2.5}, direction = defines.direction.south },
        { position = { 2.5,  2.5}, direction = defines.direction.east },
        -- SW corner
        { position = {-2.5,  2.5}, direction = defines.direction.south },
        { position = {-2.5,  2.5}, direction = defines.direction.west }
      }
    }
  }
})

