local util = require("util")

local coriolis = {
  type = "planet",
  name = "coriolis",
  icon = "__coriolis__/graphics/icons/coriolis.png",
  icon_size = 64,
  starmap_icon = "__coriolis__/graphics/planet/coriolis-map-gen.png",
  starmap_icon_size = 512,
  magnitude = 4.0,
  subgroup = "planets",
  distance = 35, 
  orientation = 0.25,
  platform_surface_render_parameters = util.table.deepcopy(data.raw.planet["nauvis"].platform_surface_render_parameters),
map_gen_settings = {
    terrain_segmentation = 1,
    water = 10,
    autoplace_controls = {},
    default_enable_all_autoplace_controls = false,
    autoplace_settings = {
      tile = {
        settings = {
          ["coriolis-hydrogen"] = {},
          ["coriolis-helium"] = {},
          ["coriolis-atmosphere"] = {},
          ["coriolis-carbon-dioxide"] = {}
        }
      },
      entity = { settings = {} },
      decorative = { settings = {} }
    },
    property_expression_names = {
      elevation = "-1000" 
    }
  },  surface_properties = {
    ["day-night-cycle"] = 20 * 60 * 60,
    ["gravity"] = 50,
	["pressure"] = 8000,
    ["magnetic-field"] = 10,
  }
}

coriolis.platform_surface_render_parameters.platform_backdrop = {
  emission_scales_with_shadow = false,
  radius = 1800,
  rotation_seconds = 1000,
  light_radius = data.raw.planet["nauvis"].platform_surface_render_parameters.platform_backdrop.light_radius * 0.6,
  cloudiness = 0.35,
  surface_vertical_offset = 0.08,
  cloud_vertical_offset = 0.01,
  atmosphere_color = {0.075, 0.065, 0.133, 0.1},
  specular_color = {0.55, 0.43, 0.62, 1.0},
  specular_intensity = 1,
  atmosphere_ray_light_color_1 = {0.2, 0.25665, 0.3, 1.0},
  atmosphere_ray_light_color_2 = {0.1, 0.08431, 0.05059, 1.0},
  cloud_flow_intensity = 0.5,
  cloud_panning_rate = 0.8,
  light_intensity_contrast = 0.74,
  planet_axis = {15.0, 43.0},
  planet_axis_deviation_amplitude = {10.0, 10.0},
  planet_axis_deviation_seconds = {890.5/0.45, 753.7/0.45},
  position = {-380, 601},
  parallax_strength = {0.55, 0.55},
  light_direction = {-0.42, 0.23, 0.67},
  planet_surface = {
    filename = "__coriolis__/graphics/planet/coriolis-sprite.png",
    width = 2048,
    height = 1024
  },
  planet_normal = {
    filename = "__coriolis__/graphics/planet/coriolis-sprite-normal.png",
    width = 2048,
    height = 1024
  },
  planet_reflectivity = {
    filename = "__coriolis__/graphics/planet/coriolis-sprite-reflectivity.png",
    width = 2048,
    height = 1024
  },
  global_cloud = {
    filename = "__space-age__/graphics/space/gleba-cloud.png",
    width = 2048,
    height = 1024
  },
  global_cloud_normal = {
    filename = "__space-age__/graphics/space/gleba-cloud-normal.png",
    width = 2048,
    height = 1024
  },
  global_cloud_flow = {
    filename = "__space-age__/graphics/space/gleba-cloud-flow.png",
    width = 2048,
    height = 1024
  }
}
coriolis.cloud_graphics = {
  sheet = {
    filename = "__space-age__/graphics/terrain/gleba/clouds.png",
    priority = "extra-high-no-scale",
    width = 2048,
    height = 2048,
    scale = 1.0,
    blend_mode = "additive", -- or "normal"
    opacity = 0.65 -- Crank this up (0.6 - 0.85) for heavy overcast
  },
  movement_speed = {0.001, 0.0005}
}

coriolis.asteroid_spawn_definitions = {
  { type = "asteroid-chunk", asteroid = "oxide-asteroid-chunk",    probability = 0.060, speed = 0.01 },
  { type = "asteroid-chunk", asteroid = "metallic-asteroid-chunk", probability = 0.005, speed = 0.01 },
  { type = "asteroid-chunk", asteroid = "carbonic-asteroid-chunk", probability = 0.005, speed = 0.01 },
  
  { type = "entity", asteroid = "small-oxide-asteroid",  probability = 0.015, speed = 0.1 },
  { type = "entity", asteroid = "medium-oxide-asteroid", probability = 0.008, speed = 0.1 },
  { type = "entity", asteroid = "big-oxide-asteroid",    probability = 0.002, speed = 0.05 },
  
  { type = "entity", asteroid = "small-metallic-asteroid",  probability = 0.003, speed = 0.1 },
  { type = "entity", asteroid = "medium-metallic-asteroid", probability = 0.0008, speed = 0.1 },
  
  { type = "entity", asteroid = "small-carbonic-asteroid",  probability = 0.003, speed = 0.1 },
  { type = "entity", asteroid = "medium-carbonic-asteroid", probability = 0.0008, speed = 0.1 }
}

coriolis.platform_procession_set = util.table.deepcopy(data.raw.planet["nauvis"].platform_procession_set)
coriolis.planet_procession_set = util.table.deepcopy(data.raw.planet["nauvis"].planet_procession_set)
coriolis.procession_graphic_catalogue = util.table.deepcopy(data.raw.planet["nauvis"].procession_graphic_catalogue)
coriolis.procession_audio_catalogue = util.table.deepcopy(data.raw.planet["nauvis"].procession_audio_catalogue)

data:extend({coriolis})

data:extend({
  {
    type = "ambient-sound",
    name = "coriolis-track-equinox",
    track_type = "main-track", 
    planets = {"coriolis"},
	weight = 2,	
    sound = {
      filename = "__coriolis__/sound/ambient/equinox.ogg",
      volume = 0.8 
    }
  },
  {
    type = "ambient-sound",
    name = "coriolis-track-space-wind-1",
    track_type = "main-track", 
	weight = 3,	
    planets = {"coriolis"}, 
    sound = {
      filename = "__coriolis__/sound/ambient/space-wind-1.ogg",
      volume = 0.8 
    }
  },
  {
    type = "ambient-sound",
    name = "coriolis-track-space-wind-2",
    track_type = "main-track", 
    planets = {"coriolis"}, 
	weight = 3,	
    sound = {
      filename = "__coriolis__/sound/ambient/space-wind-2.ogg",
      volume = 0.8 
    }
  },
  {
    type = "ambient-sound",
    name = "coriolis-track-rift",
    track_type = "main-track", 
    planets = {"coriolis"}, 
	weight = 2,	
    sound = {
      filename = "__coriolis__/sound/ambient/rift.ogg",
      volume = 0.8 
    }
  }
})