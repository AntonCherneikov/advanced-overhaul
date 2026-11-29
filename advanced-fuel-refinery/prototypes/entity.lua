local anim_width = 340
local anim_height = 340
local anim_scale = 0.5
local anim_frames = 64
local anim_lines = 8

local refinery_layers = {
  {
    filename = "__advanced-fuel-refinery__/graphics/entity/fuel-refinery-animation.png",
    priority = "high",
    width = anim_width, height = anim_height,
    frame_count = anim_frames, line_length = anim_lines,
    scale = anim_scale, shift = {0, 0}
  },
  {
    filename = "__advanced-fuel-refinery__/graphics/entity/fuel-refinery-emission1.png",
    priority = "high",
    width = anim_width, height = anim_height,
    frame_count = anim_frames, line_length = anim_lines,
    scale = anim_scale, draw_as_glow = true, blend_mode = "additive", shift = {0, 0}
  },
  {
    filename = "__advanced-fuel-refinery__/graphics/entity/fuel-refinery-emission2.png",
    priority = "high",
    width = anim_width, height = anim_height,
    frame_count = anim_frames, line_length = anim_lines,
    scale = anim_scale, draw_as_glow = true, blend_mode = "additive", shift = {0, 0}
  }
}

local fuel_refinery = table.deepcopy(data.raw["assembling-machine"]["chemical-plant"])

fuel_refinery.name = "advanced-fuel-refinery"
fuel_refinery.icon = "__advanced-fuel-refinery__/graphics/icons/fuel-refinery-icon-big.png"
fuel_refinery.icon_size = 640
fuel_refinery.minable.result = "advanced-fuel-refinery"
fuel_refinery.max_health = 300
fuel_refinery.crafting_categories = {"fuel-refining"}

fuel_refinery.collision_box = {{-2.4, -2.4}, {2.4, 2.4}}
fuel_refinery.selection_box = {{-2.5, -2.5}, {2.5, 2.5}}
fuel_refinery.circuit_wire_max_distance = 9
fuel_refinery.module_slots = 4
fuel_refinery.effect_receiver = {
  base_effect = { productivity = 2.0 }
}
fuel_refinery.allowed_effects = {"consumption", "speed", "productivity", "pollution", "quality"}

fuel_refinery.fluid_boxes = {
  {
    production_type = "input", volume = 1000, pipe_covers = pipecoverspictures(),
    pipe_connections = {{ flow_direction = "input", direction = defines.direction.north, position = {-1, -2} }}
  },
  {
    production_type = "input", volume = 1000, pipe_covers = pipecoverspictures(),
    pipe_connections = {{ flow_direction = "input", direction = defines.direction.north, position = {1, -2} }}
  },
  {
    production_type = "output", volume = 1000, pipe_covers = pipecoverspictures(),
    pipe_connections = {{ flow_direction = "output", direction = defines.direction.south, position = {-1, 2} }}
  },
  {
    production_type = "output", volume = 1000, pipe_covers = pipecoverspictures(),
    pipe_connections = {{ flow_direction = "output", direction = defines.direction.south, position = {1, 2} }}
  }
}

fuel_refinery.working_visualisations = nil
fuel_refinery.water_reflection = nil
fuel_refinery.graphics_set = {
  animation = {
    north = { layers = refinery_layers },
    east = { layers = refinery_layers },
    south = { layers = refinery_layers },
    west = { layers = refinery_layers }
  },
  frozen_patch = {
    filename = "__advanced-fuel-refinery__/graphics/entity/fuel-refinery-frozen.png",
    priority = "high", width = anim_width, height = anim_height, scale = anim_scale, shift = {0, 0}
  }
}
fuel_refinery.working_sound = {
  sound = {
    filename = "__base__/sound/oil-refinery.ogg",
    volume = 0.8,
    speed = 0.9
  },
  fade_in_ticks = 10,
  fade_out_ticks = 20,
  apparent_volume = 1.5
}

data:extend({fuel_refinery})