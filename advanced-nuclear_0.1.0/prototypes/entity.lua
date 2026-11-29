-- ==============================================================================
-- ADVANCED BREEDER REACTOR (24/7 SPIN)
-- ==============================================================================
do
  local anim_width = 400
  local anim_height = 480
  local anim_scale = 0.5
  local anim_frames = 80
  local anim_line = 10

  local breeder_reactor = {
    type = "reactor",
    name = "advanced-breeder-reactor",
    icon = "__advanced-nuclear__/graphics/icons/breeder-reactor-icon.png",
    icon_size = 256,
    flags = {"placeable-neutral", "player-creation"},
    minable = {mining_time = 0.5, result = "advanced-breeder-reactor"},
    max_health = 1200,
    corpse = "nuclear-reactor-remnants",
    
    -- The 6x6 Footprint
    collision_box = {{-2.9, -2.9}, {2.9, 2.9}},
    selection_box = {{-3.0, -3.0}, {3.0, 3.0}},

    -- 1.2GW Thermodynamics
    consumption = "1.2GW",
    
    energy_source = {
      type = "burner",
	  fuel_categories = {"nuclear", "fast-neutron-fuel"},
      effectivity = 1,
      fuel_inventory_size = 2,
      burnt_inventory_size = 2
    },
    
    heat_buffer = {
      max_temperature = 1800,
      specific_heat = "30MJ",
      max_transfer = "30GW",
      minimum_glow_temperature = 350,
      connections = {}
    },
    
    working_sound = {
      sound = {
        { filename = "__base__/sound/nuclear-reactor-1.ogg", volume = 0.55 },
        { filename = "__base__/sound/nuclear-reactor-2.ogg", volume = 0.55 }
      },
      max_sounds_per_type = 3,
      idle_sound = { filename = "__base__/sound/idle1.ogg", volume = 0.3 },
      fade_in_ticks = 4,
      fade_out_ticks = 20
    },

-- ============================================================
    -- 1. THE STATIC BASE (Idle State)
    -- ============================================================
    picture = {
      layers = {
        {
          filename = "__advanced-nuclear__/graphics/entity/breeder-reactor/breeder-reactor-animation.png",
          priority = "high",
          width = anim_width,
          height = anim_height,
          frame_count = 1, 
          line_length = 1,
          scale = anim_scale,
          shift = util.by_pixel(0, 0)
        },
        {
          filename = "__advanced-nuclear__/graphics/entity/breeder-reactor/breeder-reactor-shadow.png",
          priority = "high",
          width = 900,
          height = 500,
          frame_count = 1, 
          line_length = 1,
          scale = anim_scale,
          draw_as_shadow = true,
          shift = util.by_pixel(20, 10) 
        }
      }
    },

    -- ============================================================
    -- 2. THE RUNNING METAL (Spins, but ignores fuel color)
    -- ============================================================
    working_visualisations = {
      {
        fadeout = true,
        animation = {
          filename = "__advanced-nuclear__/graphics/entity/breeder-reactor/breeder-reactor-animation.png",
          priority = "high",
          width = anim_width,
          height = anim_height,
          frame_count = anim_frames,
          line_length = anim_line,
          scale = anim_scale,
          shift = util.by_pixel(0, 0)
        }
      },
      {
        fadeout = true,
        animation = {
          filename = "__advanced-nuclear__/graphics/entity/breeder-reactor/breeder-reactor-color1.png",
          priority = "high",
          width = anim_width,
          height = anim_height,
          frame_count = anim_frames,
          line_length = anim_line,
          scale = anim_scale,
          shift = util.by_pixel(0, 0)
        }
      }
    },
    
    -- ============================================================
    -- 3. THE FUEL GLOW (Automatically tinted by the engine)
    -- ============================================================
	use_fuel_glow_color = true,
    working_light_picture = {
      layers = {
        {
          filename = "__advanced-nuclear__/graphics/entity/breeder-reactor/breeder-reactor-emission1.png",
          priority = "high",
          width = anim_width,
          height = anim_height,
          frame_count = anim_frames,
          line_length = anim_line,
          scale = anim_scale,
          draw_as_glow = true,      
          blend_mode = "additive",  
          shift = util.by_pixel(0, 0)
        },
        {
          filename = "__advanced-nuclear__/graphics/entity/breeder-reactor/breeder-reactor-emission2.png",
          priority = "high",
          width = anim_width,
          height = anim_height,
          frame_count = anim_frames,
          line_length = anim_line,
          scale = anim_scale,
          draw_as_glow = true,
          blend_mode = "additive",
          shift = util.by_pixel(0, 0)
        }
      }
    }
  }

  data:extend({breeder_reactor})
end

data:extend({
  {
    type = "reactor",
    name = "radioisotope-thermoelectric-generator-outpost",
    icon = "__advanced-nuclear__/graphics/entity/rtg/rtg.png",
    icon_size = 512,
    flags = {"placeable-neutral", "player-creation"},
    minable = {mining_time = 0.5, result = "radioisotope-thermoelectric-generator-outpost"},
    max_health = 1500,
    corpse = "big-remnants",
    collision_box = {{-1.9, -1.9}, {1.9, 1.9}},
    selection_box = {{-2.0, -2.0}, {2.0, 2.0}},
    drawing_box = {{-2.0, -12.0}, {2.0, 2.0}},
    use_accurate_layering = true,
    continuous_animation = true, 
    energy_source = {
      type = "void" 
    },
    consumption = "50MW", 
    heat_buffer = {
      max_temperature = 1000,
      specific_heat = "5MJ",
      max_transfer = "2GW",
      minimum_glow_temperature = 100,
      connections = {
        {position = {0.5, -1.5}, direction = defines.direction.north},
        {position = {1.5, 0.5}, direction = defines.direction.east},
        {position = {-0.5, 1.5}, direction = defines.direction.south},
        {position = {-1.5, -0.5}, direction = defines.direction.west}
      }
    },
    picture = {
      layers = {
        {
          filename = "__advanced-nuclear__/graphics/entity/rtg/rtg.png",
          width = 512,
          height = 512,
          scale = 0.65,
          shift = {-0.2, -2.3}
        },
        {
          filename = "__advanced-nuclear__/graphics/entity/rtg/rtg-shadow.png",
          width = 512,
          height = 512,
          scale = 0.65,
          shift = {2.4, -2.3}, 
          draw_as_shadow = true 
        }
      }
    }
  }
})

local liquid_centrifuge = table.deepcopy(data.raw["assembling-machine"]["centrifuge"])
liquid_centrifuge.name = "liquid-centrifuge"
liquid_centrifuge.collision_box = {{-1.2, -1.2}, {1.2, 1.2}}
liquid_centrifuge.selection_box = {{-1.5, -1.5}, {1.5, 1.5}}
liquid_centrifuge.minable.result = "liquid-centrifuge"
liquid_centrifuge.icons = nil
liquid_centrifuge.icon = "__advanced-nuclear__/graphics/icons/liquid-centrifuge.png"
liquid_centrifuge.icon_size = 64
liquid_centrifuge.crafting_categories = {"centrifuging", "chemistry"} 

liquid_centrifuge.fluid_boxes = {
  {
    production_type = "input",
    volume = 1000,
    pipe_connections = {{ flow_direction = "input", direction = defines.direction.north, position = {-1, -1} }}
  },
  {
    production_type = "input",
    volume = 1000,
    pipe_connections = {{ flow_direction = "input", direction = defines.direction.north, position = {1, -1} }}
  },
  {
    production_type = "output",
    volume = 1000,
    pipe_connections = {{ flow_direction = "output", direction = defines.direction.south, position = {-1, 1} }}
  },
  {
    production_type = "output",
    volume = 1000,
    pipe_connections = {{ flow_direction = "output", direction = defines.direction.south, position = {1, 1} }}
  }
}

liquid_centrifuge.graphics_set = {
  animation = {
    layers = {
      {
        filename = "__advanced-nuclear__/graphics/entity/liquid-centrifuge/liquid-centrifuge-animation.png",
        priority = "high",
        width = 280,
        height = 320,
        frame_count = 60,
        line_length = 8,
        shift = util.by_pixel(0, -10),
        animation_speed = 0.5,
        scale = 0.35
      },
      {
        filename = "__advanced-nuclear__/graphics/entity/liquid-centrifuge/liquid-centrifuge-emission.png",
        priority = "high",
        width = 280,
        height = 320,
        frame_count = 60,
        line_length = 8,
        shift = util.by_pixel(0, -10),
        animation_speed = 0.5,
        scale = 0.35,
        draw_as_glow = true,
        blend_mode = "additive"
      },
      {
        filename = "__advanced-nuclear__/graphics/entity/liquid-centrifuge/liquid-centrifuge-shadow.png",
        priority = "high",
        width = 700,        
        height = 500,       
        frame_count = 1,   
        line_length = 1,
        repeat_count = 60, 
        shift = util.by_pixel(15, 5),
        animation_speed = 0.5,
        scale = 0.35,
        draw_as_shadow = true
      }
    }
  }
}
data:extend({liquid_centrifuge})

local thermo_artillery_proj = table.deepcopy(data.raw["artillery-projectile"]["artillery-projectile"])
thermo_artillery_proj.name = "thermonuclear-artillery-projectile"

local custom_action = table.deepcopy(data.raw["projectile"]["atomic-rocket"].action)

if custom_action.type then
  custom_action = {custom_action}
end

table.insert(custom_action, {
  type = "direct",
  action_delivery = {
    type = "instant",
    target_effects = {
      {
        type = "nested-result",
        action = {
          type = "area",
          radius = 45,
          action_delivery = {
            type = "instant",
            target_effects = {
              {
                type = "damage",
                damage = {amount = 3000, type = "explosion"}
              }
            }
          }
        }
      }
    }
  }
})

thermo_artillery_proj.action = custom_action
data:extend({thermo_artillery_proj})

-- 1. Define the exclusive category for Advanced Cryogenics vents
data:extend({
  {
    type = "resource-category",
    name = "hydrothermal-dredging"
  }
})

-- 2. Update the Dredge Pump to accept both categories
local dredge_pump = table.deepcopy(data.raw["mining-drill"]["pumpjack"])
dredge_pump.name = "industrial-dredge-pump"
dredge_pump.minable.result = "industrial-dredge-pump"
dredge_pump.resource_categories = {"basic-fluid", "hydrothermal-dredging"} -- Mines both patches

dredge_pump.collision_mask = {
  layers = {
    item = true,
    object = true,
    player = true
  }
}

dredge_pump.working_visualizations = nil
dredge_pump.water_reflection = nil

dredge_pump.collision_box = {{-1.4, -1.4}, {1.4, 1.4}}
dredge_pump.selection_box = {{-1.5, -1.5}, {1.5, 1.5}}

dredge_pump.output_fluid_box = {
  volume = 1000, 
  pipe_covers = pipecoverspictures(),
  pipe_connections = {
    { 
      flow_direction = "output",
      direction = defines.direction.north,
      positions = {
        { 1.0, -1.2}, 
        { 1.2, -1.0}, 
        {-1.0,  1.2}, 
        {-1.2,  1.0}  
      }
    }
  }
}

dredge_pump.energy_source = {type = "electric", usage_priority = "secondary-input"}
dredge_pump.energy_usage = "500kW"
dredge_pump.mining_speed = 5.0 

local function inject_custom_graphics(node)
  if type(node) == "table" then
    for k, v in pairs(node) do
      if type(v) == "string" then
        if v:find("pumpjack%-base%.png") then
          node[k] = "__advanced-nuclear__/graphics/entity/industrial-offshore-dredge/industrial-offshore-dredge-base.png"
          node.width = 261
          node.height = 273
          node.size = nil 
        elseif v:find("pumpjack%-base%-shadow%.png") then
          node[k] = "__advanced-nuclear__/graphics/entity/industrial-offshore-dredge/industrial-offshore-dredge-base-shadow.png"
          node.width = 220
          node.height = 220
          node.size = nil 
          if node.x then
            node.x = (node.x / 261) * 220
          end
        elseif v:find("pumpjack%-horsehead%-shadow%.png") then
          node[k] = "__advanced-nuclear__/graphics/entity/industrial-offshore-dredge/industrial-offshore-dredge-shadow.png"
          node.width = 309
          node.height = 82
          node.size = nil 
          if node.x and node.x > 0 then node.x = 0 end
        elseif v:find("pumpjack%-horsehead%.png") then
          node[k] = "__advanced-nuclear__/graphics/entity/industrial-offshore-dredge/industrial-offshore-dredge.png"
          node.width = 206
          node.height = 202
          node.size = nil 
          if node.x and node.x > 0 then node.x = 0 end
        end
      elseif type(v) == "table" then
        inject_custom_graphics(v)
      end
    end
  end
end

inject_custom_graphics(dredge_pump.base_picture)
inject_custom_graphics(dredge_pump.graphics_set)

-- 3. Extend the pump and the UNCHANGED Mineral Slurry Patch
data:extend({
  dredge_pump,
  {
    type = "resource",
    name = "mineral-slurry-patch",
    icon = "__advanced-nuclear__/graphics/icons/mineral-rich-slurry.png",
    icon_size = 256,
    flags = {"placeable-neutral"},
    category = "basic-fluid", -- Unchanged: keeps its original compatibility
    order = "a-b-a",
    highlight = true,
    infinite = true,
    normal = 500,
    minimum = 500, 
    infinite_depletion_amount = 5,
    resource_patch_search_radius = 12,
    tree_removal_probability = 0.7,
    tree_removal_max_distance = 32 * 32,
    collision_mask = {
      layers = {}
    },
    minable = {
      mining_time = 1,
      results = {
        {
          type = "fluid",
          name = "mineral-rich-slurry",
          amount_min = 40,
          amount_max = 50,
          independent_probability = 1
        }
      }
    },
    collision_box = {{-1.4, -1.4}, {1.4, 1.4}},
    selection_box = {{-1.5, -1.5}, {1.5, 1.5}},
    stages = data.raw.resource["crude-oil"].stages,
    stage_counts = data.raw.resource["crude-oil"].stage_counts,
    stages_effect = data.raw.resource["crude-oil"].stages_effect,
    effect_animation_period = 5,
    effect_animation_period_deviation = 1,
    effect_darkness_multiplier = 3.6,
    min_effect_alpha = 0.2,
    max_effect_alpha = 0.3,
    map_color = {r = 0.25, g = 0.16, b = 0.08}
  }
})

local cooling_tower = table.deepcopy(data.raw["assembling-machine"]["chemical-plant"])

cooling_tower.name = "nuclear-cooling-tower"
cooling_tower.minable = {mining_time = 0.5, result = "nuclear-cooling-tower"}

cooling_tower.selection_box = {{-2.5, -2.5}, {2.5, 2.5}}
cooling_tower.collision_box = {{-2.4, -2.4}, {2.4, 2.4}} 

cooling_tower.crafting_categories = {"cooling"} 
cooling_tower.energy_usage = "2MW" 
cooling_tower.crafting_speed = 1

cooling_tower.icon = "__advanced-nuclear__/graphics/entity/nuclear-cooling-tower/cooling-tower-tech.png"
cooling_tower.icon_size = 256

cooling_tower.fluid_boxes = {
  {
    production_type = "input", 
    volume = 2000,             
    pipe_covers = pipecoverspictures(),
    pipe_picture = {
      north = {
        filename = "__core__/graphics/empty.png",
        priority = "extra-high", width = 1, height = 1
      },
      east = {
        layers = {
          {
            scale = 0.5,
            filename = "__advanced-nuclear__/graphics/entity/nuclear-cooling-tower/pipe-E.png", 
            blend_mode = "normal",
            width = 64,
            height = 128,
            shift = util.by_pixel_hr(-64, -12),
          },
        },
      },
      south = {filename = "__core__/graphics/empty.png", priority = "extra-high", width = 1, height = 1},
      west = {filename = "__core__/graphics/empty.png", priority = "extra-high", width = 1, height = 1}
    },
    pipe_connections = {
      {flow_direction = "input", direction = defines.direction.north, position = {0, -2}},
      {flow_direction = "input", direction = defines.direction.east, position = {2, 0}},
    },
    secondary_draw_orders = {
      north = -1,
    },
  },
  {
    production_type = "output", 
    volume = 2000,             
    pipe_covers = pipecoverspictures(),
    pipe_picture = {
      north = {filename = "__core__/graphics/empty.png", priority = "extra-high", width = 1, height = 1},
      east = {filename = "__core__/graphics/empty.png", priority = "extra-high", width = 1, height = 1},
      south = {
        layers = {
          {
            scale = 0.5,
            filename = "__advanced-nuclear__/graphics/entity/nuclear-cooling-tower/pipe-S.png", 
            blend_mode = "normal",
            width = 128,
            height = 128,
            shift = util.by_pixel_hr(16, -68),
          },
        },
      },
      west = {
        layers = {
          {
            scale = 0.5,
            filename = "__advanced-nuclear__/graphics/entity/nuclear-cooling-tower/pipe-W.png", 
            blend_mode = "normal",
            width = 96,
            height = 96,
            shift = util.by_pixel_hr(64, -12),
          },
        },
      },
    },
    pipe_connections = {
      {flow_direction = "output", direction = defines.direction.south, position = {0, 2}},
      {flow_direction = "output", direction = defines.direction.west, position = {-2, 0}},
    }
  },
}

local base_steam = {filename = "__core__/graphics/empty.png", width = 1, height = 1, frame_count = 1}

if data.raw["trivial-smoke"]["turbine-smoke"] then
  base_steam = table.deepcopy(data.raw["trivial-smoke"]["turbine-smoke"].animation)
  base_steam.scale = (base_steam.scale or 1) * 1.5
  base_steam.tint = {r = 1.0, g = 1.0, b = 1.0, a = 0.95} 
end

local steam_bottom = table.deepcopy(base_steam)
steam_bottom.shift = {0, -2.5} 
steam_bottom.animation_speed = 1.0

local steam_middle = table.deepcopy(base_steam)
steam_middle.shift = {0, -4.0}
steam_middle.animation_speed = 0.85

local steam_top = table.deepcopy(base_steam)
steam_top.shift = {0, -5.5}
steam_top.animation_speed = 0.7
steam_top.tint = {r = 1.0, g = 1.0, b = 1.0, a = 0.6}

cooling_tower.graphics_set = {
  animation = {
    layers = {
      {
        animation_speed = 0.3,
        scale = 0.5,
        filenames = {"__advanced-nuclear__/graphics/entity/nuclear-cooling-tower/integration-patch.png"},
        blend_mode = "normal",
        width = 384,
        height = 448,
        line_length = 1,
        lines_per_file = 1,
        frame_count = 1,
        repeat_count = 16,
        shift = util.by_pixel_hr(-32, -12),
      },
      {
        animation_speed = 0.3,
        scale = 0.5,
        filenames = {"__advanced-nuclear__/graphics/entity/nuclear-cooling-tower/cooling-tower-base.png"},
        blend_mode = "normal",
        width = 384,
        height = 448,
        line_length = 1,
        lines_per_file = 1,
        frame_count = 1,
        repeat_count = 16,
        shift = util.by_pixel_hr(0, -12),
      },
      {
        animation_speed = 0.3,
        scale = 0.5,
        filenames = {"__advanced-nuclear__/graphics/entity/nuclear-cooling-tower/central-fan.png"},
        blend_mode = "normal",
        width = 96,
        height = 64,
        line_length = 8,
        lines_per_file = 2,
        frame_count = 16,
        shift = util.by_pixel_hr(0, -57),
      },
      {
        animation_speed = 0.3,
        scale = 0.5,
        filenames = {"__advanced-nuclear__/graphics/entity/nuclear-cooling-tower/small-fan.png"},
        blend_mode = "normal",
        width = 38,
        height = 32,
        line_length = 8,
        lines_per_file = 2,
        frame_count = 16,
        shift = util.by_pixel_hr(134, -141),
      },
      {
        animation_speed = 0.3,
        scale = 0.5,
        filenames = {"__advanced-nuclear__/graphics/entity/nuclear-cooling-tower/shadow.png"},
        blend_mode = "normal",
        width = 640,
        height = 384,
        line_length = 1,
        lines_per_file = 1,
        frame_count = 1,
        repeat_count = 16,
        shift = util.by_pixel_hr(128, 0),
        draw_as_shadow = true,
      },
    },
  },
  working_visualisations = {
    {
      fadeout = true, 
      animation = steam_bottom
    },
    {
      fadeout = true,
      animation = steam_middle
    },
    {
      fadeout = true,
      animation = steam_top
    }
  }
}

data:extend({cooling_tower})

data:extend({
  {
    type = "recipe-category",
    name = "growing"
  }
})

local greenhouse = table.deepcopy(data.raw["assembling-machine"]["assembling-machine-2"])
greenhouse.name = "greenhouse"
greenhouse.minable = {mining_time = 0.5, result = "greenhouse"}
greenhouse.module_specification = {module_slots = 2}
greenhouse.next_upgrade = nil
greenhouse.crafting_categories = {"growing"}

greenhouse.collision_box = {{-2.4, -2.4}, {2.4, 2.4}}
greenhouse.selection_box = {{-2.5, -2.5}, {2.5, 2.5}}
greenhouse.fluid_boxes = {
  {
    production_type = "input",
    pipe_covers = pipecoverspictures(),
    volume = 1000,
    pipe_connections = {
      {flow_direction = "input", direction = defines.direction.north, position = {0, -2}}
    }
  },
  {
    production_type = "output",
    pipe_covers = pipecoverspictures(),
    volume = 1000,
    pipe_connections = {
      {flow_direction = "output", direction = defines.direction.south, position = {0, 2}}
    }
  }
}

greenhouse.graphics_set = {
  animation = {
    layers = {
      {
        width = 340,
        height = 355,
        frame_count = 128,
        shift = {0, -0.5},
        scale = 0.5,
        stripes = {
          {
            filename = "__advanced-nuclear__/graphics/entity/greenhouse/greenhouse-hr-animation-1.png",
            width_in_frames = 8,
            height_in_frames = 8
          },
          {
            filename = "__advanced-nuclear__/graphics/entity/greenhouse/greenhouse-hr-animation-2.png",
            width_in_frames = 8,
            height_in_frames = 8
          }
        }
      },
      {
        width = 340,
        height = 355,
        frame_count = 128,
        shift = {0, 0},
        scale = 0.5,
        draw_as_glow = true,
        blend_mode = "additive",
        stripes = {
          {
            filename = "__advanced-nuclear__/graphics/entity/greenhouse/greenhouse-hr-emission-1.png",
            width_in_frames = 8,
            height_in_frames = 8
          },
          {
            filename = "__advanced-nuclear__/graphics/entity/greenhouse/greenhouse-hr-emission-2.png",
            width_in_frames = 8,
            height_in_frames = 8
          }
        }
      },
      {
        filename = "__advanced-nuclear__/graphics/entity/greenhouse/greenhouse-hr-shadow.png",
        width = 700,
        height = 500,
        frame_count = 1,
        repeat_count = 128,
        draw_as_shadow = true,
        shift = {0, 0},
        scale = 0.5
      }
    }
  }
}

data:extend({greenhouse})

-- ============================================================================
-- CONDENSER TURBINE (Entity with Explicit Sprite Dimensions)
-- ============================================================================
local util = require("util")
local base_turbine = data.raw["generator"]["steam-turbine"]
local fusion_base = data.raw["fusion-generator"]["fusion-generator"]

if base_turbine and fusion_base then
  local condenser_turbine = table.deepcopy(fusion_base)
  local condenser_tint = {r = 0.80, g = 0.88, b = 0.98, a = 1.0}

  condenser_turbine.name = "condenser-turbine"
  condenser_turbine.minable = { mining_time = 0.5, result = "condenser-turbine" }
  condenser_turbine.max_health = base_turbine.max_health or 300
  condenser_turbine.corpse = base_turbine.corpse
  condenser_turbine.dying_explosion = base_turbine.dying_explosion
  condenser_turbine.collision_box = table.deepcopy(base_turbine.collision_box)
  condenser_turbine.selection_box = table.deepcopy(base_turbine.selection_box)
  condenser_turbine.fast_replaceable_group = "steam-engine"
  condenser_turbine.working_sound = table.deepcopy(base_turbine.working_sound)

  condenser_turbine.icon = nil
  condenser_turbine.icons = {
    {
      icon = base_turbine.icon,
      icon_size = base_turbine.icon_size or 64,
      tint = condenser_tint
    }
  }

  condenser_turbine.max_fluid_usage = 2
  condenser_turbine.effectivity = 1
  condenser_turbine.energy_source.output_flow_limit = "6.1MW"

  condenser_turbine.input_fluid_box = {
    filter = "high-pressure-steam",
    volume = 200,
    production_type = "input",
    pipe_covers = pipecoverspictures(),
    pipe_connections = {
      { flow_direction = "input", direction = defines.direction.south, position = {0, 2} }
    }
  }

  condenser_turbine.output_fluid_box = {
    filter = "low-pressure-steam",
    volume = 100,
    production_type = "output",
    pipe_covers = pipecoverspictures(),
    pipe_connections = {
      { flow_direction = "output", direction = defines.direction.north, position = {0, -2} }
    }
  }

  local v_anim = {
    layers = {
      {
        filename = "__base__/graphics/entity/steam-turbine/steam-turbine-V.png",
        width = 217,
        height = 374,
        frame_count = 8,
        line_length = 4,
        shift = util.by_pixel(4.75, 6.75),
        run_mode = "backward",
        scale = 0.5,
        tint = condenser_tint
      },
      {
        filename = "__base__/graphics/entity/steam-turbine/steam-turbine-V-shadow.png",
        width = 302,
        height = 260,
        repeat_count = 8,
        frame_count = 1,
        line_length = 1,
        draw_as_shadow = true,
        shift = util.by_pixel(39.5, 24.5),
        run_mode = "backward",
        scale = 0.5
      }
    }
  }

  local h_anim = {
    layers = {
      {
        filename = "__base__/graphics/entity/steam-turbine/steam-turbine-H.png",
        width = 320,
        height = 245,
        frame_count = 8,
        line_length = 4,
        shift = util.by_pixel(0, -2.5),
        run_mode = "backward",
        scale = 0.5,
        tint = condenser_tint
      },
      {
        filename = "__base__/graphics/entity/steam-turbine/steam-turbine-H-shadow.png",
        width = 435,
        height = 150,
        repeat_count = 8,
        frame_count = 1,
        line_length = 1,
        draw_as_shadow = true,
        shift = util.by_pixel(28.5, 18),
        run_mode = "backward",
        scale = 0.5
      }
    }
  }

  local empty_input_graphics = { {} }

  condenser_turbine.graphics_set = {
    north_graphics_set = {
      animation = v_anim,
      idle_animation = v_anim,
      fluid_input_graphics = empty_input_graphics
    },
    south_graphics_set = {
      animation = v_anim,
      idle_animation = v_anim,
      fluid_input_graphics = empty_input_graphics
    },
    east_graphics_set = {
      animation = h_anim,
      idle_animation = h_anim,
      fluid_input_graphics = empty_input_graphics
    },
    west_graphics_set = {
      animation = h_anim,
      idle_animation = h_anim,
      fluid_input_graphics = empty_input_graphics
    }
  }

  condenser_turbine.water_reflection = table.deepcopy(base_turbine.water_reflection)

  data:extend({condenser_turbine})
end