local steam_anim_a, steam_anim_b

if data.raw["trivial-smoke"] and data.raw["trivial-smoke"]["turbine-smoke"] then
  local base_smoke = data.raw["trivial-smoke"]["turbine-smoke"].animation

  steam_anim_a = table.deepcopy(base_smoke)
  steam_anim_a.scale = 1.2
  steam_anim_a.tint = {r = 0.75, g = 0.80, b = 0.82, a = 0.07} 
  steam_anim_a.blend_mode = "normal"                          
  steam_anim_a.animation_speed = 0.37
  steam_anim_a.shift = {-0.35, -1.3}

  steam_anim_b = table.deepcopy(base_smoke)
  steam_anim_b.scale = 1.05
  steam_anim_b.tint = {r = 0.75, g = 0.80, b = 0.82, a = 0.04}
  steam_anim_b.blend_mode = "normal"
  steam_anim_b.animation_speed = 0.53
  steam_anim_b.shift = {0.30, -1.6}
end

local working_visualisations = {}
if steam_anim_a and steam_anim_b then
  working_visualisations = {
    {
      fadeout = true,
      synced_fading_and_tint = false,
      render_layer = "higher-object-above",
      animation = steam_anim_a
    },
    {
      fadeout = true,
      synced_fading_and_tint = false,
      render_layer = "higher-object-above",
      animation = steam_anim_b
    }
  }
end

data:extend({
  {
    type = "assembling-machine",
    name = "atmospheric-turbine",
    icon = "__coriolis__/graphics/icons/atmospheric-turbine.png",
    icon_size = 64,
    flags = {"placeable-neutral", "placeable-player", "player-creation"},
    minable = {mining_time = 1, result = "atmospheric-turbine"},
    max_health = 300,

    collision_box = {{-1.2, -1.2}, {1.2, 1.2}},
    selection_box = {{-1.5, -1.5}, {1.5, 1.5}},

    crafting_categories = {"atmospheric-condensation"},
    crafting_speed = 1,
    energy_source = {
      type = "electric",
      usage_priority = "secondary-input"
    },
    energy_usage = "0.8MW",
    module_slots = 2,
    allowed_effects = {"consumption", "speed", "productivity", "pollution", "quality"},
	
    fluid_boxes_off_when_no_fluid_recipe = true,

    fluid_boxes = {
      {
        production_type = "output",
        volume = 1000,
        pipe_connections = {{
          flow_direction = "output",
          direction = defines.direction.south,
          position = {0, 1}
        }}
      }
    },

    graphics_set = {
      animation = {
        filename = "__coriolis__/graphics/entity/atmospheric-turbine/atmospheric-turbine.png",
        width = 512,
        height = 512,
        frame_count = 1,
        line_length = 1,
        scale = 0.20,
        shift = {0, 0}
      },
			working_visualisations = working_visualisations
    },

working_sound = {
      sound = {
        filename = "__base__/sound/storage-tank.ogg",
        volume = 0.8
      },
      idle_sound = {
        filename = "__base__/sound/storage-tank.ogg",
        volume = 0.45
      },
      fade_in_ticks = 10,
      fade_out_ticks = 20,
      max_sounds_per_type = 8
    }
  }
})

local util = require("util")

local function pipepictureelectrolyzer()
  return {
    east = {
      filename = "__coriolis__/graphics/entity/electrolysis-plant/pipe-h.png",
      width = 128,
      height = 128,
      shift = {-1, 0},
      scale = 0.5
    },
    north = {
      filename = "__coriolis__/graphics/entity/electrolysis-plant/pipe-n.png",
      width = 128,
      height = 128,
      shift = util.by_pixel(0, 24),
      scale = 0.5
    },
    south = {
      filename = "__coriolis__/graphics/entity/electrolysis-plant/pipe-s-talendar.png",
      width = 88,
      height = 61,
      shift = util.by_pixel(1, -33),
      scale = 0.5
    },
    west = {
      filename = "__coriolis__/graphics/entity/electrolysis-plant/pipe-h.png",
      width = 128,
      height = 128,
      shift = {1, 0},
      scale = 0.5
    },
  }
end

local electrolysis_plant = util.table.deepcopy(data.raw["assembling-machine"]["chemical-plant"])
electrolysis_plant.name = "electrolysis-plant"
electrolysis_plant.minable.result = "electrolysis-plant"
electrolysis_plant.icon = "__coriolis__/graphics/icons/electroylsis-plant.png"
electrolysis_plant.icon_size = 64

electrolysis_plant.collision_box = {{-1.4, -1.4}, {1.4, 1.4}}
electrolysis_plant.selection_box = {{-1.5, -1.5}, {1.5, 1.5}}
electrolysis_plant.drawing_box = {{-1.5, -1.5}, {1.5, 1.5}}

electrolysis_plant.crafting_categories = {"electrolysis"}

local ep_path = "__coriolis__/graphics/entity/electrolysis-plant/"

electrolysis_plant.graphics_set = {
  animation = {
    north = {
      layers = {
        {
          filename = ep_path .. "base-bot.png",
          width = 220, height = 292, repeat_count = 32, frame_count = 1, shift = util.by_pixel(5, -22), scale = 0.50, animation_speed = 0.5
        },
        {
          filename = ep_path .. "shadow.png",
          draw_as_shadow = true, width = 312, height = 130, repeat_count = 32, frame_count = 1, shift = util.by_pixel(35, 8), scale = 0.50, animation_speed = 0.5
        }
      }
    },
    west = {
      layers = {
        {
          filename = ep_path .. "base-bot.png",
          width = 220, height = 292, repeat_count = 32, frame_count = 1, shift = util.by_pixel(5, -22), scale = 0.50, animation_speed = 0.5
        },
        {
          filename = ep_path .. "shadow.png",
          draw_as_shadow = true, width = 312, height = 130, repeat_count = 32, frame_count = 1, shift = util.by_pixel(35, 8), scale = 0.50, animation_speed = 0.5
        }
      }
    },
    east = {
      layers = {
        {
          filename = ep_path .. "base-bot.png",
          width = 220, height = 292, repeat_count = 32, frame_count = 1, shift = util.by_pixel(5, -22), scale = 0.50, animation_speed = 0.5
        },
        {
          filename = ep_path .. "shadow.png",
          draw_as_shadow = true, width = 312, height = 130, repeat_count = 32, frame_count = 1, shift = util.by_pixel(35, 8), scale = 0.50, animation_speed = 0.5
        }
      }
    },
    south = {
      layers = {
        {
          filename = ep_path .. "base-bot-s.png",
          width = 220, height = 292, repeat_count = 32, frame_count = 1, shift = util.by_pixel(5, -22), scale = 0.50, animation_speed = 0.5
        },
        {
          filename = ep_path .. "shadow.png",
          draw_as_shadow = true, width = 312, height = 130, repeat_count = 32, frame_count = 1, shift = util.by_pixel(35, 8), scale = 0.50, animation_speed = 0.5
        }
      }
    },
  },
  working_visualisations = {
    {
      always_draw = true,
      animation = {
        filename = ep_path .. "bot-anim.png",
        width = 2640/12, height = 210/2, line_length = 12, frame_count = 24, shift = util.by_pixel(5, 33), animation_speed = 1, scale = 0.5,
      }
    },
    {
      always_draw = true,
      animation = {
        filename = ep_path .. "top-anim.png",
        width = 2640/12, height = 210/2, line_length = 12, frame_count = 24, shift = util.by_pixel(13, -22), animation_speed = 1, scale = 0.5,
      }
    },
    {
      animation = {
        filename = "__base__/graphics/entity/chemical-plant/chemical-plant-liquid-east.png",
        width = 420/6, height = 144/4, line_length = 6, frame_count = 24, shift = util.by_pixel(5, 17), animation_speed = 1, scale = 0.5,
      }
    },
    {
      animation = {
        filename = "__base__/graphics/entity/chemical-plant/chemical-plant-foam-east.png",
        width = 408/6, height = 144/4, line_length = 6, frame_count = 24, shift = util.by_pixel(5, 17), animation_speed = 1, scale = 0.5,
      }
    },
    {
      animation = {
        filename = "__base__/graphics/entity/chemical-plant/chemical-plant-liquid-west.png",
        width = 444/6, height = 144/4, line_length = 6, frame_count = 24, shift = util.by_pixel(5, -34), animation_speed = 1, scale = 0.5,
      }
    },
    {
      animation = {
        filename = "__base__/graphics/entity/chemical-plant/chemical-plant-foam-west.png",
        width = 408/6, height = 112/4, line_length = 6, frame_count = 24, shift = util.by_pixel(5, -34), animation_speed = 1, scale = 0.5,
      }
    },
    {
      always_draw = true,
      animation = {
        filename = ep_path .. "top-animation.png",
        width = 220, height = 292, repeat_count = 6, frame_count = 4, shift = util.by_pixel(5, -22), scale = 0.50, animation_speed = 1
      }
    },
    {
      always_draw = true,
      animation = {
        filename = "__base__/graphics/entity/cargo-hubs/hubs/planet-hub-turbine.png",
        width = 928/8, height = 312/4, line_length = 8, frame_count = 32, shift = util.by_pixel(2, -75), scale = 0.37, animation_speed = 1
      }
    },
    {
      always_draw = true,
      animation = {
        filename = ep_path .. "side-anim.png",
        width = 848/8, height = 558/3, line_length = 8, frame_count = 24, shift = util.by_pixel(-17, -22), animation_speed = 0.5, scale = 0.33,
      }
    },
    {
      animation = {
        filename = "__space-age__/graphics/entity/cryogenic-plant/cryogenic-plant-anim2-mask2.png",
        width = 54, height = 58, line_length = 8, frame_count = 24, shift = util.by_pixel(-20, -20), animation_speed = 0.5, scale = 0.25,
      }
    },
    {
      always_draw = true,
      animation = {
        filename = ep_path .. "side-glass.png",
        width = 81, height = 81, frame_count = 1, repeat_count = 24, shift = util.by_pixel(-20, -20), animation_speed = 0.5, scale = 0.33,
      }
    },
    {
      fadeout = true,
      constant_speed = true,
      animation = {
        filename = ep_path .. "cryogenic-plant-smoke-mask-1.png",
        width = 96,
        height = 140,
        frame_count = 64,
        line_length = 8,
        animation_speed = 0.5,
        scale = 0.5,
        shift = util.by_pixel(30.5, -64.5),
        tint = {r = 1.0, g = 1.0, b = 1.0, a = 0.75} 
      }
    },
    {
      fadeout = true,
      constant_speed = true,
      animation = {
        filename = ep_path .. "cryogenic-plant-smoke-mask-2.png",
        width = 94,
        height = 138,
        frame_count = 64,
        line_length = 8,
        animation_speed = 0.5,
        scale = 0.5,
        shift = util.by_pixel(30.5, -64.5),
        tint = {r = 1.0, g = 1.0, b = 1.0, a = 0.75} 
      }
    },
    {
      fadeout = true,
      constant_speed = true,
      animation = {
        layers = {
          {
            filename = ep_path .. "working.png",
            width = 220, height = 350, line_length = 1, repeat_count = 19, frame_count = 1, shift = util.by_pixel(5, -38), scale = 0.50, blend_mode = "additive", draw_as_glow = true, animation_speed = 1
          }
        }
      },
    },
    {
      light = { type = "basic", intensity = 2, size = 15 }
    }
  }
}

electrolysis_plant.working_visualisations_from_base = nil
electrolysis_plant.water_reflection = nil

local chem_plant = data.raw["assembling-machine"]["chemical-plant"]
local safe_pipe_covers = chem_plant.fluid_boxes[1].pipe_covers
local safe_pipe_picture = chem_plant.fluid_boxes[1].pipe_picture

electrolysis_plant.fluid_boxes = {
  {
    production_type = "output",
    pipe_picture = pipepictureelectrolyzer(),
    pipe_covers = safe_pipe_covers,
    volume = 300,
    pipe_connections = {{ flow_direction="output", direction = defines.direction.north, position = {-1, -1} }},
    secondary_draw_orders = { north = -1, west = -1, east = -1 }
  },
  {
    production_type = "output",
    pipe_picture = pipepictureelectrolyzer(),
    pipe_covers = safe_pipe_covers,
    volume = 300,
    pipe_connections = {{ flow_direction="output", direction = defines.direction.north, position = {1, -1} }},
    secondary_draw_orders = { north = -1, west = -1, east = -1 }
  },
  {
    production_type = "input",
    pipe_picture = pipepictureelectrolyzer(),
    pipe_covers = safe_pipe_covers,
    volume = 300,
    pipe_connections = {{ flow_direction="input", direction = defines.direction.south, position = {0, 1} }},
    secondary_draw_orders = { north = -1, west = -1, east = -1 }
  },
  {
    production_type = "input",
    pipe_picture = pipepictureelectrolyzer(),
    pipe_covers = safe_pipe_covers,
    volume = 300,
    pipe_connections = {{ flow_direction="input", direction = defines.direction.west, position = {-1, 0} }},
    secondary_draw_orders = { north = -1, west = -1, east = -1 }
  },
  {
    production_type = "input",
    pipe_picture = pipepictureelectrolyzer(),
    pipe_covers = safe_pipe_covers,
    volume = 300,
    pipe_connections = {{ flow_direction="input", direction = defines.direction.east, position = {1, 0} }},
    secondary_draw_orders = { north = -1, west = -1, east = -1 }
  }
}

electrolysis_plant.fluid_boxes_off_when_no_fluid_recipe = true

electrolysis_plant.working_sound = {
  sound = {
    filename = "__space-age__/sound/entity/electromagnetic-plant/electromagnetic-plant-loop.ogg",
    volume = 0.6,
    speed = 0.65 
  },
  activate_sound = {
    filename = "__space-age__/sound/entity/electromagnetic-plant/electromagnetic-plant-warmup.ogg",
    volume = 0.6,
    speed = 0.65 
  },
  deactivate_sound = {
    filename = "__space-age__/sound/entity/electromagnetic-plant/electromagnetic-plant-cooldown.ogg",
    volume = 0.6,
    speed = 0.65 
  },
  fade_in_ticks = 4,
  fade_out_ticks = 20,
  audible_distance_modifier = 0.5
}

data:extend({electrolysis_plant})

data:extend({
  {
	type = "simple-entity-with-owner",
    name = "atmospheric-anchor",
    icon = "__coriolis__/graphics/icons/atmospheric-anchor.png",
    icon_size = 256,
	flags = {"placeable-neutral", "placeable-player", "player-creation", "not-repairable"},
	collision_mask = {layers={}},
    collision_box = {{-0.5, -0.5}, {0.5, 0.5}},
    selection_box = {{-0.5, -0.5}, {0.5, 0.5}},
    picture = {
      filename = "__coriolis__/graphics/icons/atmospheric-anchor.png",
      width = 256,
      height = 256
    }
  }
})

local util = require("util")

local quantum_stabilizer = util.table.deepcopy(data.raw["assembling-machine"]["chemical-plant"])
quantum_stabilizer.energy_usage = "28MW"
quantum_stabilizer.energy_source =  {
  type = "electric",
  usage_priority = "secondary-input",
  drain = "300kW"					}
quantum_stabilizer.name = "quantum-stabilizer"
quantum_stabilizer.icon = "__coriolis__/graphics/icons/quantum-stabilizer-icon.png"
quantum_stabilizer.icon_size = 64
quantum_stabilizer.icon_mipmaps = nil
quantum_stabilizer.minable = {mining_time = 2.5,  result = "quantum-stabilizer"}
quantum_stabilizer.collision_box = {{-2.8, -2.8}, {2.8, 2.8}}
quantum_stabilizer.selection_box = {{-3, -3}, {3, 3}}

quantum_stabilizer.fluid_boxes = {
  {
    production_type = "input",
    volume = 1000, 
    pipe_connections = {{ 
      flow_direction = "input", 
      direction = defines.direction.west, 
      position = {-2.8, -1.5},
	  connection_category = {"default", "fusion-reactor", "fusion-generator"}
    }}
  },
  {
    production_type = "input",
    volume = 1000, 
    pipe_connections = {{ 
      flow_direction = "input", 
      direction = defines.direction.west, 
      position = {-2.8, 1.5},
	  connection_category = {"default", "fusion-reactor", "fusion-generator"}
    }}
  },
  {
    production_type = "output",
    volume = 1000,
    pipe_connections = {{ 
      flow_direction = "output", 
      direction = defines.direction.east, 
      position = {2.8, -1.5},
	  connection_category = {"default", "fusion-reactor", "fusion-generator"}
    }}
  },
  {
    production_type = "output",
    volume = 1000,
    pipe_connections = {{ 
      flow_direction = "output", 
      direction = defines.direction.east, 
      position = {2.8, 1.5},
	  connection_category = {"default", "fusion-reactor", "fusion-generator"}
    }}
  }
}
quantum_stabilizer.fluid_boxes_off_when_no_fluid_recipe = true
quantum_stabilizer.working_visualisations = nil
if quantum_stabilizer.graphics_set then
  quantum_stabilizer.graphics_set.working_visualisations = nil
end

quantum_stabilizer.crafting_categories = {"quantum-stabilization"}

quantum_stabilizer.graphics_set.idle_animation = nil
quantum_stabilizer.graphics_set.working_visualisations = nil

quantum_stabilizer.graphics_set.animation = {
  layers = {
    {
      filename = "__coriolis__/graphics/entity/quantum-stabilizer/quantum-stabilizer-hr-shadow.png",
      priority = "high",
      width = 900,
      height = 420,
      frame_count = 1,
      line_length = 1,
      repeat_count = 96, 
      animation_speed = 0.3,
      shift = util.by_pixel_hr(0, -16),
      draw_as_shadow = true,
      scale = 0.6
    },
    {
      priority = "high",
      width = 410,
      height = 410,
      frame_count = 96, 
      shift = util.by_pixel_hr(0, -16),
      animation_speed = 0.3,
      scale = 0.6,
      tint = stabilizer_tint,
      stripes = {
        {
          filename = "__coriolis__/graphics/entity/quantum-stabilizer/quantum-stabilizer-hr-animation-1.png",
          width_in_frames = 8,
          height_in_frames = 8
        },
        {
          filename = "__coriolis__/graphics/entity/quantum-stabilizer/quantum-stabilizer-hr-animation-2.png",
          width_in_frames = 8,
          height_in_frames = 5
        }
      }
    },
    {
      priority = "high",
      width = 410,
      height = 410,
      frame_count = 96, 
      shift = util.by_pixel_hr(0, -16),
      draw_as_glow = true,
      scale = 0.6,
      animation_speed = 0.3,
      blend_mode = "additive",
      tint = stabilizer_tint,
      stripes = {
        {
          filename = "__coriolis__/graphics/entity/quantum-stabilizer/quantum-stabilizer-hr-emission-1.png",
          width_in_frames = 8,
          height_in_frames = 8
        },
        {
          filename = "__coriolis__/graphics/entity/quantum-stabilizer/quantum-stabilizer-hr-emission-2.png",
          width_in_frames = 8,
          height_in_frames = 5
        }
      }
    }
  }
}

data:extend({quantum_stabilizer})