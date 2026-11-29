local util = require("util")
local hit_effects = require("__base__.prototypes.entity.hit-effects")
local sounds = require("__base__.prototypes.entity.sounds")

local gfx_path = "__advanced-orbital-manufacturing__/graphics/entity/orbital-manufacturer/"

local am3_fluid_box = data.raw["assembling-machine"]["assembling-machine-3"].fluid_boxes[1]
local pipe_pic = am3_fluid_box and am3_fluid_box.pipe_picture or nil
local pipe_cov = am3_fluid_box and am3_fluid_box.pipe_covers or nil

local function make_layer(filename, glow, blend)
  return {
    filename = gfx_path .. filename,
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
          make_layer("gravity-assembler-animation.png", false, "normal"),
          make_layer("gravity-assembler-color1.png", false, "normal"),
          make_layer("gravity-assembler-color2.png", false, "normal"),
          make_layer("gravity-assembler-color3.png", false, "normal")
        }
      },
      working_visualisations = {
        {
          fadeout = true,
          animation = make_layer("gravity-assembler-emission1.png", true, "additive")
        },
        {
          fadeout = true,
          animation = make_layer("gravity-assembler-emission2.png", true, "additive")
        },
        {
          fadeout = true,
          animation = make_layer("gravity-assembler-emission3.png", true, "additive")
        }
      },
      frozen_patch = {
        filename = gfx_path .. "gravity-assembler-frozen.png",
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
  }
})
local util = require("util")
local hit_effects = require("__base__.prototypes.entity.hit-effects")
local sounds = require("__base__.prototypes.entity.sounds")
require("circuit-connector-sprites")

local gfx_path = "__advanced-orbital-manufacturing__/graphics/entity/particle-accelerator/"

local am3_fluid_box = data.raw["assembling-machine"]["assembling-machine-3"].fluid_boxes[1]
local pipe_pic = am3_fluid_box and am3_fluid_box.pipe_picture or nil
local pipe_cov = am3_fluid_box and am3_fluid_box.pipe_covers or nil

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
        offsets = {{0, 0}},
      }
    },
    collision_box = {{-32.0, -32.0}, {32.0, 32.0}},
    selection_box = {{-32.0, -32.0}, {32.0, 32.0}},
    damaged_trigger_effect = hit_effects.entity(),
    circuit_wire_max_distance = 16,
    circuit_connector = collider_circuit_connector,
    surface_conditions = {
      {property = "gravity", min = 3, max = 3}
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
          { flow_direction = "input", direction = defines.direction.north, position = {-22.5, -32}, connection_category = {"fusion-reactor", "fusion-generator"}}
        },
        secondary_draw_orders = { north = -1 }
      },
      {
        production_type = "output",
        pipe_picture = pipe_pic,
        pipe_covers = pipe_cov,
        volume = 2000,
        pipe_connections = {
          { flow_direction = "output", direction = defines.direction.west, position = {-32, -22.5}, connection_category = {"fusion-reactor", "fusion-generator"}}
        },
        secondary_draw_orders = { north = -1 }
      }
    },
    fluid_boxes_off_when_no_fluid_recipe = false,

    graphics_set = {
      animation = {
        layers = {
          {
            filename = gfx_path .. "particle-accelerator.png",
            priority = "high",
            width = 2048,
            height = 2048,
            frame_count = 1,
            line_length = 1,
            scale = 1.1,
            shift = util.by_pixel(0, 0)
          },
          {
            filename = gfx_path .. "particle-accelerator-shadow.png",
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
  }
})

local util = require("util")
local hit_effects = require("__base__.prototypes.entity.hit-effects")
local sounds = require("__base__.prototypes.entity.sounds")

local gfx_path = "__advanced-orbital-manufacturing__/graphics/entity/field-projector/"

data:extend({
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
        filename = gfx_path .. "field-projector-shield.png",
        width = 1024,
        height = 1024,
        blend_mode = "additive-soft",
        tint = {r = 0.35, g = 0.92, b = 1.0, a = 0.75}
      },
      distance = 32, -- Match CONFIG.radius in control.lua
      draw_in_cursor = true,
      draw_on_selection = true
    },

    -- Uncomment if you want to restrict placement strictly to space platforms / low gravity:
    --[[
    surface_conditions = {
      {
        property = "gravity",
        min = 0,
        max = 0
      }
    },
    ]]

	energy_source = {
      type = "electric",
      buffer_capacity = "2GJ",
      usage_priority = "secondary-input",
      input_flow_limit = "250MW",
      output_flow_limit = "0W",
      drain = "0W"
    },
    energy_production = "0W",
    energy_usage = "5MW",

    picture = {
      layers = {
        {
          filename = gfx_path .. "field-projector.png",
          priority = "high",
          width = 1024,
          height = 1024,
          scale = 0.22,
          shift = util.by_pixel(0, -4)
        },
        {
          filename = gfx_path .. "field-projector-shadow.png",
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
  }
})