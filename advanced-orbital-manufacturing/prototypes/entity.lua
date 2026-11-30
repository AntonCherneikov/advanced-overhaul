local util = require("util")
local hit_effects = require("__base__.prototypes.entity.hit-effects")
local sounds = require("__base__.prototypes.entity.sounds")
require("circuit-connector-sprites")

local am3_fluid_box = data.raw["assembling-machine"]["assembling-machine-3"].fluid_boxes[1]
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

data:extend({
  -- =========================================================================
  -- 1. ORBITAL MANUFACTURER
  -- =========================================================================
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
      -- "advanced-crafting",
      "crafting-with-fluid",
      -- "cybernetics"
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

  -- =========================================================================
  -- 2. PARTICLE ACCELERATOR
  -- =========================================================================
  {
    type = "assembling-machine",
    name = "particle-accelerator",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/particle-accelerator.png",
    icon_size = 256,
    enabled = false,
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
    module_slots = 8,
    allowed_effects = {"consumption", "speed", "productivity", "pollution", "quality"},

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

  -- =========================================================================
  -- 3. FIELD PROJECTOR
  -- =========================================================================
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
  
-- =========================================================================
-- 4. PULSE-DISCHARGE ACCUMULATOR
-- =========================================================================
  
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
  }
})