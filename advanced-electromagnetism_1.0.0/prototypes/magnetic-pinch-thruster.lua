local util = require("util")

local entity_shift = util.by_pixel(0, 114)
local entity_path = "__advanced-electromagnetism__/graphics/entity/magnetic-pinch-thruster/"
local icon_path   = "__advanced-electromagnetism__/graphics/icons/"
local sound_path  = "__advanced-electromagnetism__/sound/entity/platform-thruster/"

-- ==============================================================================
-- 1. CORPSE / REMNANTS
-- ==============================================================================
local pinch_thruster_corpse = table.deepcopy(data.raw["corpse"]["thruster-remnants"])
pinch_thruster_corpse.name = "magnetic-pinch-thruster-remnants"
pinch_thruster_corpse.icon = icon_path .. "fusion-thruster.png"
pinch_thruster_corpse.selection_box = {{-1.4, -0.5}, {1.4, 2.2}}
pinch_thruster_corpse.collision_box = {{-1.5, -0.5}, {1.5, 5.5}}
pinch_thruster_corpse.tile_width = 3
pinch_thruster_corpse.tile_height = 4
pinch_thruster_corpse.animation = util.sprite_load(entity_path .. "thruster-remnants", {
  scale = 0.5,
  direction_count = 1,
  line_length = 1,
  shift = entity_shift
})

-- ==============================================================================
-- 2. THRUSTER ENTITY PROTOTYPE
-- ==============================================================================
local pinch_thruster = table.deepcopy(data.raw["thruster"]["thruster"])
pinch_thruster.name = "magnetic-pinch-thruster"
pinch_thruster.corpse = "magnetic-pinch-thruster-remnants"
pinch_thruster.icon = icon_path .. "fusion-thruster.png"
pinch_thruster.icon_size = 64
pinch_thruster.icon_mipmaps = 1
pinch_thruster.icons = nil

pinch_thruster.collision_box = {{-1.4, -0.5}, {1.4, 2.2}}
pinch_thruster.selection_box = {{-1.5, -0.5}, {1.5, 5.5}}
pinch_thruster.tile_buildability_rules = {
  {area = {{-1.3, -0.5}, {1.3, 2.2}}, required_tiles = {layers={ground_tile=true}}, colliding_tiles = {layers={empty_space=true}}, remove_on_collision = true},
  {area = {{-1.3, 2.7}, {1.3, 90.3}}, required_tiles = {layers={empty_space=true}}, remove_on_collision = true},
}
pinch_thruster.dying_explosion = "plasma-containment-breach"
pinch_thruster.max_health = 1500

-- Audio Configuration
pinch_thruster.working_sound = {
  main_sounds = {
    {
      sound = {
        filename = sound_path .. "thruster-burner.ogg",
        volume = 0.45,
        speed_smoothing_window_size = 60,
        advanced_volume_control = {attenuation = "exponential"},
        audible_distance_modifier = 0.8
      },
      match_volume_to_activity = true,
      activity_to_volume_modifiers = {multiplier = 2.0},
      match_speed_to_activity = true,
      activity_to_speed_modifiers = {multiplier = 1.2},
    },
  },
  max_sounds_per_prototype = 2,
  use_doppler_shift = false,
  extra_sounds_ignore_limit = true,
  activate_sound = {
    variations = {
      {
        filename = sound_path .. "thruster-engine-activate-1.ogg",
        volume = 0.4
      }
    }
  },
  deactivate_sound = {
    variations = {
      {
        filename = sound_path .. "thruster-engine-deactivate-1.ogg",
        volume = 0.4
      }
    }
  }
}

pinch_thruster.minable = {mining_time = 0.5, result = "magnetic-pinch-thruster"}

pinch_thruster.graphics_set = {
  animation = {
    layers = {
      util.sprite_load(entity_path .. "thruster", {
        animation_speed = 0.7,
        frame_count = 64,
        scale = 0.5,
        shift = entity_shift,
      }),
      util.sprite_load(entity_path .. "thruster-foreground", {
        animation_speed = 0.7,
        repeat_count = 64,
        scale = 0.5,
        shift = entity_shift,
      }),
    }
  },
  integration_patch_render_layer = "floor",
  integration_patch = util.sprite_load(entity_path .. "thruster-bckg", {
    scale = 0.5,
    shift = entity_shift,
  }),
  working_visualisations = {
    {
      effect = "flicker",
      fadeout = true,
      animation = util.sprite_load(entity_path .. "thruster-light", {
        animation_speed = 0.7,
        frame_count = 64,
        blend_mode = "additive",
        draw_as_glow = true,
        scale = 0.5,
        shift = entity_shift,
      }),
    },
  },
  flame_effect = {
    filename = entity_path .. "fusion-thruster-flame.png",
    width = 384,
    height = 832
  },
  flame_position = {0, 7},
  flame_half_height = 0,
  flame_effect_height = 1000 / 32,
  flame_effect_width = 384 / 64,
  flame_effect_offset = 50 / 32,
}

pinch_thruster.plumes = {
  min_probability = 0.01,
  max_probability = 0.03,
  min_y_offset = -4,
  max_y_offset = 0,
  stateless_visualisations = {
    {
      offset_x = { -0.1, 0.1 },
      offset_y = { 10.5, 10.5 },
      offset_z = { 0.0 , 0.0 },
      speed_x = { -0.014, 0.014 },
      speed_y = { 0.5, 0.7 },
      speed_z = { -0.014, 0.014 },
      probability = 0.3,
      count = 3,
      age_discrimination = -10,
      period = 200,
      fade_in_progress_duration = 0.25,
      fade_out_progress_duration = 0.6,
      spread_progress_duration = 0.375,
      begin_scale = 0.25,
      end_scale = 1.25,
      affected_by_wind = false,
      render_layer = "smoke",
      can_lay_on_the_ground = false,
      animation = {
        width = 253,
        height = 210,
        scale = 0.5,
        line_length = 8,
        frame_count = 60,
        shift = {0, 0},
        priority = "high",
        animation_speed = 0.25,
        tint = {r = 0.8, b = 1.0, g = 0.9, a = 0.5},
        filename = entity_path .. "fusion-thruster-smoke.png",
        flags = { "smoke" }
      }
    },
    {
      offset_x = { -0.2, 0.2 },
      offset_y = { 14.5, 14.5 },
      offset_z = { 0.0 , 0.0 },
      speed_x = { -0.014, 0.014 },
      speed_y = { 0.55, 0.65 },
      speed_z = { -0.014, 0.014 },
      probability = 0.5,
      period = 60,
      age_discrimination = -6,
      fade_in_progress_duration = 0.5,
      fade_out_progress_duration = 0.5,
      begin_scale = 0.5,
      end_scale = 1.25,
      affected_by_wind = false,
      render_layer = "smoke",
      can_lay_on_the_ground = false,
      animation = {
        width = 2024 / 8,
        height = 1216 / 8,
        line_length = 8,
        frame_count = 60,
        shift = {0, 0},
        priority = "high",
        animation_speed = 0.25,
        tint = {r = 0.75, b = 0.75, g = 0.75, a = 1},
        filename = entity_path .. "fusion-thruster-smoke-glow.png",
        flags = { "smoke" },
        draw_as_glow = true
      }
    }
  }
}

pinch_thruster.min_performance = {
  fluid_volume = 0.05,
  fluid_usage = 0.06,
  effectivity = 0.018
}
pinch_thruster.max_performance = {
  fluid_volume = 0.9,
  fluid_usage = 0.66,
  effectivity = 0.018
}

pinch_thruster.fuel_fluid_box.filter = nil
pinch_thruster.fuel_fluid_box.volume = 10
pinch_thruster.fuel_fluid_box.pipe_connections = {
  {
    flow_direction = "input",
    direction = defines.direction.north,
    position = {0, 0}, 
    connection_category = {"fusion-reactor", "fusion-generator"}
  }
}

pinch_thruster.oxidizer_fluid_box.filter = "reaction-mass"
pinch_thruster.oxidizer_fluid_box.volume = 200
pinch_thruster.oxidizer_fluid_box.pipe_connections = {
  {
    flow_direction = "input-output",
    direction = defines.direction.west,
    position = {-1, 2},
    connection_category = {"default"}
  },
  {
    flow_direction = "input-output",
    direction = defines.direction.east,
    position = {1, 2},
    connection_category = {"default"}
  }
}

-- ==============================================================================
-- 3. ITEM PROTOTYPE
-- ==============================================================================
local pinch_thruster_item = table.deepcopy(data.raw.item["thruster"])
pinch_thruster_item.name = "magnetic-pinch-thruster"
pinch_thruster_item.place_result = "magnetic-pinch-thruster"
pinch_thruster_item.order = "z[thruster]-m[magnetic-pinch]"
pinch_thruster_item.subgroup = "space-platform"
pinch_thruster_item.icon = icon_path .. "fusion-thruster.png"
pinch_thruster_item.icon_size = 64
pinch_thruster_item.icons = nil
pinch_thruster_item.pictures = nil

-- ==============================================================================
-- 4. RECIPE PROTOTYPE
-- ==============================================================================
local pinch_thruster_recipe = {
  type = "recipe",
  name = "magnetic-pinch-thruster",
  categories = {"electromagnetics"},
  enabled = false,
  energy_required = 30,
  ingredients = {
    {type = "item", name = "thruster", amount = 1},
    {type = "item", name = "magnetic-field-coil", amount = 20},
    {type = "item", name = "holmium-wire", amount = 50},
    {type = "item", name = "iridium-clad-plating", amount = 50},
    {type = "item", name = "quantum-processor", amount = 20}
  },
  results = {{type = "item", name = "magnetic-pinch-thruster", amount = 1}}
}

-- ==============================================================================
-- 5. TECHNOLOGY PROTOTYPE
-- ==============================================================================
local pinch_thruster_tech = {
  type = "technology",
  name = "magnetic-pinch-thruster",
  icon = icon_path .. "fusion-thruster-reasearch.png",
  icon_size = 256,
  prerequisites = {"beryllium-thruster-tech", "plasma-generation", "magnetic-energy-storage"},
  effects = {
    {
      type = "unlock-recipe",
      recipe = "magnetic-pinch-thruster"
    }
  },
  unit = {
    count = 1500,
    ingredients = {
      {"automation-science-pack", 1},
      {"logistic-science-pack", 1},
      {"chemical-science-pack", 1},
      {"production-science-pack", 1},
      {"utility-science-pack", 1},
      {"space-science-pack", 1},
      {"electromagnetic-science-pack", 1}
    },
    time = 60
  },
  order = "e-a-d"
}

-- ==============================================================================
-- 6. REGISTER PROTOTYPES
-- ==============================================================================
data:extend({
  pinch_thruster_corpse,
  pinch_thruster,
  pinch_thruster_item,
  pinch_thruster_recipe,
  pinch_thruster_tech
})