local util = require("util")
local hit_effects = require("__base__.prototypes.entity.hit-effects")
local sounds = require("__base__.prototypes.entity.sounds")

-- ============================================================================
-- HELPER FUNCTIONS & SHARED VARIABLES
-- ============================================================================
local graphics = "__advanced-metallurgy__/graphics"
local reactor_cover_tint = {r = 0.52, g = 0.56, b = 0.62, a = 1.0}

local sic_tint = {r = 0.52, g = 0.56, b = 0.62, a = 1.0}

local function apply_recursive_tint(table_to_tint, tint)
  if type(table_to_tint) == "table" then
    if table_to_tint.filename or table_to_tint.filenames then
      table_to_tint.tint = tint
    end
    
    for _, sub_table in pairs(table_to_tint) do
      if type(sub_table) == "table" then
        apply_recursive_tint(sub_table, tint)
      end
    end
  end
end
-- ============================================================================
-- 1. RESOURCES
-- ============================================================================
data:extend({
  {
    type = "resource-category",
    name = "hard-vitrified-solid"
  }
})

if data.raw.resource["iron-ore"] then
  local pegmatite = table.deepcopy(data.raw.resource["iron-ore"])
  pegmatite.name = "vitrified-pegmatite"
  pegmatite.icon = graphics .. "/icons/vitrified-pegmatite.png"
  pegmatite.icon_size = 64
  pegmatite.category = "hard-vitrified-solid"

  pegmatite.minable = {
    mining_particle = "stone-particle",
    mining_time = 3,
    result = "vitrified-pegmatite"
  }

  pegmatite.map_color = {r = 0.12, g = 0.12, b = 0.14}
  pegmatite.autoplace = nil

  pegmatite.stages = {
    sheet = {
      filename = graphics .. "/entity/vitrified-pegmatite/vitrified-pegmatite.png",
      priority = "extra-high",
      width = 128,
      height = 128,
      frame_count = 8,
      variation_count = 8,
      scale = 0.5
    }
  }
  pegmatite.stages_effect = nil
  -- ==============================================================

  data:extend({pegmatite})
end

-- ============================================================================
-- 2. GEOTHERMAL REACTOR (6x6)
-- ============================================================================
local geothermal_reactor = table.deepcopy(data.raw["assembling-machine"]["chemical-plant"])

geothermal_reactor.name = "geothermal-reactor"
geothermal_reactor.icon = graphics .. "/icons/geothermal-reactor-icon.png"
geothermal_reactor.icon_size = 384
geothermal_reactor.minable = {mining_time = 0.5, result = "geothermal-reactor"}
geothermal_reactor.max_health = 1500
geothermal_reactor.corpse = "big-remnants"
geothermal_reactor.dying_explosion = "massive-explosion"
geothermal_reactor.fluid_boxes_off_when_no_fluid_recipe = true

geothermal_reactor.collision_box = {{-2.9, -2.9}, {2.9, 2.9}}
geothermal_reactor.selection_box = {{-3.0, -3.0}, {3.0, 3.0}}

geothermal_reactor.crafting_categories = {"geothermal-cracking"}
geothermal_reactor.energy_usage = "20MW"
geothermal_reactor.crafting_speed = 1

geothermal_reactor.graphics_set = {
  animation = {
    north = {
      filename = graphics .. "/entity/geothermal-reactor/north-south-geothermal-plant.png",
      priority = "high",
      width = 384,
      height = 384,
      frame_count = 1,
      scale = 0.5,
      tint = sic_tint
    },
    south = {
      filename = graphics .. "/entity/geothermal-reactor/north-south-geothermal-plant.png",
      priority = "high",
      width = 384,
      height = 384,
      frame_count = 1,
      scale = 0.5,
      tint = sic_tint
    },
    east = {
      filename = graphics .. "/entity/geothermal-reactor/east-west-geothermal-plant.png",
      priority = "high",
      width = 384,
      height = 384,
      frame_count = 1,
      scale = 0.5,
      tint = sic_tint
    },
    west = {
      filename = graphics .. "/entity/geothermal-reactor/east-west-geothermal-plant.png",
      priority = "high",
      width = 384,
      height = 384,
      frame_count = 1,
      scale = 0.5,
      tint = sic_tint
    }
  }
}

geothermal_reactor.fluid_boxes = {
  -- Input 1 (Top-Left North & Top-Left West)
  {
    production_type = "input",
    pipe_covers = pipecoverspictures(),
    volume = 1000,
    pipe_connections = {
      { flow_direction = "input-output", direction = defines.direction.north, position = {-1.5, -2.5} },
      { flow_direction = "input-output", direction = defines.direction.west, position = {-2.5, -2.5} }
    }
  },
  -- Input 2 (Top-Right North & Bottom-Right East)
  {
    production_type = "input",
    pipe_covers = pipecoverspictures(),
    volume = 1000,
    pipe_connections = {
      { flow_direction = "input-output", direction = defines.direction.north, position = {1.5, -2.5} },
      { flow_direction = "input-output", direction = defines.direction.east, position = {2.5, 2.5} }
    }
  },
  -- Output 1 (Bottom-Left South & Bottom-Left West)
  {
    production_type = "output",
    pipe_covers = pipecoverspictures(),
    volume = 1000,
    pipe_connections = {
      { flow_direction = "input-output", direction = defines.direction.south, position = {-1.5, 2.5} },
      { flow_direction = "input-output", direction = defines.direction.west, position = {-2.5, 2.5} }
    }
  },
  -- Output 2 (Bottom-Right South & Top-Right East)
  {
    production_type = "output",
    pipe_covers = pipecoverspictures(),
    volume = 1000,
    pipe_connections = {
      { flow_direction = "input-output", direction = defines.direction.south, position = {1.5, 2.5} },
      { flow_direction = "input-output", direction = defines.direction.east, position = {2.5, -2.5} }
    }
  }
}

if geothermal_reactor.fluid_boxes then
  for _, fluid_box in pairs(geothermal_reactor.fluid_boxes) do
    if type(fluid_box) == "table" and fluid_box.pipe_covers then
      apply_recursive_tint(fluid_box.pipe_covers, reactor_cover_tint)
    end
  end
end

-- Circuit Connector (Dead-center at the very bottom edge)
local bottom_center_offset = util.by_pixel(0, 65)
geothermal_reactor.circuit_connector = circuit_connector_definitions.create_vector(
  universal_connector_template,
  {
    { variation = 26, main_offset = bottom_center_offset, shadow_offset = bottom_center_offset, show_shadow = true },
    { variation = 26, main_offset = bottom_center_offset, shadow_offset = bottom_center_offset, show_shadow = true },
    { variation = 26, main_offset = bottom_center_offset, shadow_offset = bottom_center_offset, show_shadow = true },
    { variation = 26, main_offset = bottom_center_offset, shadow_offset = bottom_center_offset, show_shadow = true }
  }
)

data:extend({geothermal_reactor})

-- ============================================================================
-- 3. SILICON CARBIDE FLUID LOGISTICS
-- ============================================================================

-- 3A. Standard Pipe
local sic_pipe = table.deepcopy(data.raw["pipe"]["pipe"])
sic_pipe.name = "sic-high-pressure-pipe"
sic_pipe.minable.result = "sic-high-pressure-pipe"
sic_pipe.max_health = 500 
sic_pipe.icons = {{ icon = sic_pipe.icon, icon_size = sic_pipe.icon_size, tint = sic_tint }}
if sic_pipe.pictures then 
  apply_recursive_tint(sic_pipe.pictures, sic_tint) 
end

-- 3B. Underground Pipe
local sic_underground = table.deepcopy(data.raw["pipe-to-ground"]["pipe-to-ground"])
sic_underground.name = "sic-high-pressure-underground-pipe"
sic_underground.minable.result = "sic-high-pressure-underground-pipe"
sic_underground.max_health = 500
sic_underground.icons = {{ icon = sic_underground.icon, icon_size = sic_underground.icon_size, tint = sic_tint }}
if sic_underground.pictures then 
  apply_recursive_tint(sic_underground.pictures, sic_tint) 
end
if sic_underground.fluid_box and sic_underground.fluid_box.pipe_covers then
  apply_recursive_tint(sic_underground.fluid_box.pipe_covers, sic_tint)
end

-- 3C. Storage Tank (Vanilla Deepcopy with sic_tint)
local sic_tank = table.deepcopy(data.raw["storage-tank"]["storage-tank"])
sic_tank.name = "sic-high-pressure-storage-tank"
sic_tank.minable.result = "sic-high-pressure-storage-tank"
sic_tank.max_health = 1000

sic_tank.icons = {
  {
    icon = sic_tank.icon,
    icon_size = sic_tank.icon_size,
    icon_mipmaps = sic_tank.icon_mipmaps,
    tint = sic_tint
  }
}
sic_tank.icon = nil
sic_tank.icon_size = nil
sic_tank.icon_mipmaps = nil

if sic_tank.pictures and sic_tank.pictures.picture then
  apply_recursive_tint(sic_tank.pictures.picture, sic_tint)
end

if sic_tank.fluid_box and sic_tank.fluid_box.pipe_covers then
  apply_recursive_tint(sic_tank.fluid_box.pipe_covers, sic_tint)
end

data:extend({sic_pipe, sic_underground, sic_tank})

-- ============================================================================
-- 4. SUPERCRITICAL STEAM GENERATOR
-- ============================================================================
local sic_tint = {r = 0.9, g = 0.9, b = 0.9, a = 1}

local supercrit_gen = table.deepcopy(data.raw["fusion-generator"]["fusion-generator"])

supercrit_gen.name = "supercritical-steam-generator"
supercrit_gen.icon = "__advanced-metallurgy__/graphics/icons/supercrit-steam-gen.png"
supercrit_gen.icon_size = 256
supercrit_gen.icon_mipmaps = nil

supercrit_gen.energy_source.output_flow_limit = "15MW"
supercrit_gen.max_fluid_usage = 1 
supercrit_gen.effectivity = 1

supercrit_gen.input_fluid_box = {
    filter = "supercritical-steam",
    volume = 1000,
    production_type = "input-output",
    pipe_connections = {
        { flow_direction = "input", direction = defines.direction.south, position = {-1, 2} },
        { flow_direction = "input", direction = defines.direction.south, position = {1, 2} },
        { flow_direction = "output", direction = defines.direction.north, position = {-1, -2} },
        { flow_direction = "output", direction = defines.direction.north, position = {1, -2} }
    }
}

supercrit_gen.output_fluid_box = {
    filter = "high-pressure-steam",
    volume = 1000,
    production_type = "output",
    pipe_connections = {
        { flow_direction = "output", direction = defines.direction.east, position = {1, 0} },
        { flow_direction = "output", direction = defines.direction.west, position = {-1, 0} }
    }
}

local empty_sprite = {
    filename = "__core__/graphics/empty.png",
    width = 1,
    height = 1
}

local function make_input_layer(filename, img_width, img_height, shift_val)
    return {
        filename = "__advanced-metallurgy__/graphics/entity/supercritical-steam-generator/" .. filename,
        width = img_width,
        height = img_height,
        scale = 0.5,
		animation_speed = 10,
        shift = shift_val,
        tint = sic_tint,
        frame_count = 1,
        repeat_count = 6
    }
end

local function make_layer(filename, sheet_width, sheet_height, is_glow)
    local layer = {
        filename = "__advanced-metallurgy__/graphics/entity/supercritical-steam-generator/" .. filename,
        width = math.floor(sheet_width / 3),
        height = math.floor(sheet_height / 2),
        frame_count = 6,
		animation_speed = 10,
        line_length = 3,
        scale = 0.5
    }
    
    if is_glow then
        layer.draw_as_glow = true
        layer.blend_mode = "additive"
    else
        layer.tint = sic_tint
    end
    
    return layer
end

supercrit_gen.graphics_set = {
    north_graphics_set = {
        animation = {
            layers = {
                make_layer("fusion-generator-north.png", 732, 752, false),       
                make_layer("fusion-generator-north-glow.png", 606, 672, true),
                
                make_input_layer("supercrit-generator-north-input-1.png", 92, 78, util.by_pixel(-31, 70.0)),
                make_input_layer("supercrit-generator-north-input-2.png", 86, 90, util.by_pixel(35.0, 70.0))
            }
        },
        idle_animation = {
            layers = {
                make_layer("fusion-generator-north.png", 732, 752, false),       
                make_layer("fusion-generator-north-glow.png", 606, 672, true),
                
                make_input_layer("supercrit-generator-north-input-1.png", 92, 78, util.by_pixel(-31, 70.0)),
                make_input_layer("supercrit-generator-north-input-2.png", 86, 90, util.by_pixel(35.0, 70.0))
            }
        },
        fluid_input_graphics = { {}, {}, {}, {} }
    },
   east_graphics_set = {
        animation = {
            layers = {
                make_layer("fusion-generator-east.png", 1110, 460, false),       
                make_layer("fusion-generator-east-glow.png", 966, 452, true),
                make_input_layer("supercrit-generator-east-input-1.png", 48, 72, util.by_pixel(-72.0, -30.0)),
                make_input_layer("supercrit-generator-east-input-2.png", 70, 88, util.by_pixel(-70.0, 30.0))
            }
        },
        idle_animation = {
            layers = {
                make_layer("fusion-generator-east.png", 1110, 460, false),       
                make_layer("fusion-generator-east-glow.png", 966, 452, true),
                make_input_layer("supercrit-generator-east-input-1.png", 48, 72, util.by_pixel(-72.0, -30.0)),
                make_input_layer("supercrit-generator-east-input-2.png", 70, 88, util.by_pixel(-70.0, 30.0))
            }
        },
        fluid_input_graphics = { {}, {}, {}, {} }
    },
    south_graphics_set = {
        animation = {
            layers = {
                make_layer("fusion-generator-south.png", 756, 720, false),       
                make_layer("fusion-generator-south-glow.png", 612, 652, true),
                make_input_layer("supercrit-generator-south-input-1.png", 80, 74, util.by_pixel(30, -76)),
                make_input_layer("supercrit-generator-south-input-2.png", 88, 88, util.by_pixel(-30.0, -80.0))
            }
        },
        idle_animation = {
            layers = {
                make_layer("fusion-generator-south.png", 756, 720, false),       
                make_layer("fusion-generator-south-glow.png", 612, 652, true),
                make_input_layer("supercrit-generator-south-input-1.png", 80, 74, util.by_pixel(30, -76)),
                make_input_layer("supercrit-generator-south-input-2.png", 88, 88, util.by_pixel(-30.0, -80.0))
            }
        },
        fluid_input_graphics = { {}, {}, {}, {} }
    },
    
    west_graphics_set = {
        animation = {
            layers = {
                make_layer("fusion-generator-west.png", 1110, 480, false),       
                make_layer("fusion-generator-west-glow.png", 966, 452, true),
                make_input_layer("supercrit-generator-west-input-1.png", 64, 84, util.by_pixel(70.5, 33)),
                make_input_layer("supercrit-generator-west-input-2.png", 44, 68, util.by_pixel(72, -29.5))
            }
        },
        idle_animation = {
            layers = {
                make_layer("fusion-generator-west.png", 1110, 480, false),       
                make_layer("fusion-generator-west-glow.png", 966, 452, true),
                make_input_layer("supercrit-generator-west-input-1.png", 64, 84, util.by_pixel(70.5, 33)),
                make_input_layer("supercrit-generator-west-input-2.png", 44, 68, util.by_pixel(72, -29.5))
            }
        },
        fluid_input_graphics = { {}, {}, {}, {} }
    }
}
data:extend({supercrit_gen})
-- ============================================================================
-- 5. ARC FURNACE
-- ============================================================================
local arc_furnace = table.deepcopy(data.raw["assembling-machine"]["assembling-machine-3"])

arc_furnace.name = "arc-furnace"
arc_furnace.minable = {mining_time = 0.5, result = "arc-furnace"}
arc_furnace.selection_box = {{-2.5, -2.5}, {2.5, 2.5}}
arc_furnace.collision_box = {{-2.4, -2.4}, {2.4, 2.4}}
arc_furnace.crafting_categories = {"arc-smelting"}
arc_furnace.energy_usage = "15MW"
arc_furnace.crafting_speed = 2
arc_furnace.module_specification = { module_slots = 4 }
arc_furnace.icon = graphics .. "/icons/arc-furnace-icon.png"
arc_furnace.icon_size = 64

arc_furnace.fluid_boxes = {
  {
    production_type = "input",
    pipe_covers = pipecoverspictures(),
    volume = 1000,
    pipe_connections = {{ 
        flow_direction = "input", 
        direction = defines.direction.north, 
        position = {0, -2},
        connection_category = {"default", "fusion-reactor", "fusion-generator"} 
    }} 
  },
  {
    production_type = "output",
    volume = 1000, 
    pipe_connections = {{ 
        flow_direction = "output", 
        direction = defines.direction.south, 
        position = {0, 2},
        connection_category = {"default", "fusion-reactor", "fusion-generator"} 
    }}, 
    show_recipe_icon = false
  }
}

arc_furnace.fluid_boxes_off_when_no_fluid_recipe = true

arc_furnace.graphics_set = {
  animation = {
    layers = {
      {
        filename = graphics .. "/entity/arc-furnace/arc-furnace-hr-animation-1.png",
        priority = "high", width = 320, height = 320, frame_count = 50, line_length = 8, shift = {0, 0}, scale = 0.5
      },
      {
        filename = graphics .. "/entity/arc-furnace/arc-furnace-hr-shadow.png",
        priority = "high", width = 600, height = 400, frame_count = 1, repeat_count = 50, draw_as_shadow = true, shift = {0.5, 0.5}, scale = 0.5
      }
    }
  },
  working_visualisations = {
    {
      animation = {
        filename = graphics .. "/entity/arc-furnace/arc-furnace-hr-emission-1.png",
        priority = "high", width = 320, height = 320, frame_count = 50, line_length = 8, blend_mode = "additive", shift = {0, 0}, scale = 0.5
      }
    }
  }
}
-- ============================================================================
-- AUDIO: HEAVY FOUNDRY ARC NOISE
-- ============================================================================
arc_furnace.working_sound = {
  main_sounds = {
    {
      sound = {
		filename = "__space-age__/sound/entity/electromagnetic-plant/emp-coil-1.ogg",
        volume = 0.8,
        speed = 0.25 
      }
    },
    {
      sound = {
        filename = "__advanced-metallurgy__/sound/big-mining-drill-working-loop.ogg",
        volume = 0.6,
        speed = 0.45 
      }
    }
  },
  apparent_volume = 1.5,
  audible_distance_modifier = 0.8,
  fade_in_ticks = 10,
  fade_out_ticks = 30
}
data:extend({arc_furnace})

-- ============================================================================
-- 6. SPACESHIP ABLATIVE ARMOR
-- ============================================================================
local ENTITYPATH = graphics .. "/entity/spaceship-ablative-armor/"

data:extend({
  -- THE REMNANT (CORPSE)
  {
    type = "corpse",
    name = "ablative-armor-remnants",
    localised_name = {"remnant-name", {"entity-name.spaceship-ablative-armor"}},
    icon = graphics .. "/icons/spaceship-ablative-armor.png",
    hidden_in_factoriopedia = true,
    flags = {"placeable-neutral", "not-on-map"},
    subgroup = "defensive-structure-remnants",
    order = "a-a-b",
    collision_box = {{-0.4, -0.4}, {0.4, 0.4}},
    selection_box = {{-0.5, -0.5}, {0.5, 0.5}},
    tile_width = 1,
    tile_height = 1,
    selectable_in_game = false,
    time_before_removed = 60 * 60 * 15, -- 15 minutes
    expires = false,
    final_render_layer = "remnants",
    remove_on_tile_placement = false,
    animation = make_rotated_animation_variations_from_sheet(4, {
      filename = ENTITYPATH .. "remnants/wall-remnants.png", 
      width = 118,
      height = 114,
      line_length = 1,
      direction_count = 2,
      shift = util.by_pixel(3, 7.5),
      scale = 0.5
    })
  },

  -- THE MAIN WALL ENTITY
  {
    type = "wall",
    name = "spaceship-ablative-armor",
    icon = graphics .. "/icons/spaceship-ablative-armor.png",
    flags = {"placeable-neutral", "player-creation"},
    collision_box = {{-0.29, -0.29}, {0.29, 0.29}},
    selection_box = {{-0.5, -0.5}, {0.5, 0.5}},
    damaged_trigger_effect = hit_effects.wall(),
    minable = {mining_time = 0.1, result = "spaceship-ablative-armor"},
    fast_replaceable_group = "wall",
    max_health = 1000,
    repair_speed_modifier = 0,
    corpse = "ablative-armor-remnants",
    dying_explosion = "wall-explosion",
    repair_sound = sounds.manual_repair,
    mined_sound = sounds.deconstruct_bricks(0.8),
    open_sound = sounds.machine_open,
    close_sound = sounds.machine_close,
    impact_category = "metal",
    map_color = {152, 142, 131},

    surface_conditions = {
      {
        property = "gravity",
        min = 0,
        max = 0
      }
    },

    connected_gate_visualization = {
      filename = "__core__/graphics/arrows/underground-lines.png",
      priority = "high",
      width = 64,
      height = 64,
      scale = 0.5
    },
    
    resistances = {
      { type = "physical", decrease = 3, percent = 15 },
      { type = "impact", decrease = 120, percent = 98 },
      { type = "explosion", decrease = 100, percent = 95 },
      { type = "fire", percent = 30 },
      { type = "acid", percent = 1 },
      { type = "laser", percent = 30 },
	  { type = "railgun-piercing", percent = 100}
    },
    
    visual_merge_group = 17, 
    pictures = {
      single = {
        layers = {
          {
            filename = ENTITYPATH .. "wall-single.png",
            priority = "extra-high", width = 64, height = 128, variation_count = 16, line_length = 16, shift = util.by_pixel(0, 7), scale = 0.5
          },
          {
            filename = ENTITYPATH .. "wall-single-shadow.png",
            priority = "extra-high", width = 98, height = 60, repeat_count = 16, shift = util.by_pixel(10, 17), draw_as_shadow = true, scale = 0.5
          }
        }
      },
      straight_vertical = {
        layers = {
          {
            filename = ENTITYPATH .. "wall-vertical.png",
            priority = "extra-high", width = 64, height = 128, variation_count = 16, line_length = 16, shift = util.by_pixel(0, 7), scale = 0.5
          },
          {
            filename = ENTITYPATH .. "wall-vertical-shadow.png",
            priority = "extra-high", width = 98, height = 110, repeat_count = 16, shift = util.by_pixel(10, 29), draw_as_shadow = true, scale = 0.5
          }
        }
      },
      straight_horizontal = {
        layers = {
          {
            filenames = {
              ENTITYPATH .. "wall-horizontal.png",
              ENTITYPATH .. "wall-horizontal-2.png",
            },
            lines_per_file = 1, priority = "extra-high", width = 64, height = 128, variation_count = 32, line_length = 16, shift = util.by_pixel(0, 7), scale = 0.5
          },
          {
            filename = ENTITYPATH .. "wall-horizontal-shadow.png",
            priority = "extra-high", width = 124, height = 68, repeat_count = 32, shift = util.by_pixel(14, 15), draw_as_shadow = true, scale = 0.5
          }
        }
      },
      corner_right_down = {
        layers = {
          {
            filename = ENTITYPATH .. "wall-corner-right.png",
            priority = "extra-high", width = 64, height = 128, variation_count = 16, line_length = 16, shift = util.by_pixel(0, 7), scale = 0.5
          },
          {
            filename = ENTITYPATH .. "wall-corner-right-shadow.png",
            priority = "extra-high", width = 124, height = 120, repeat_count = 16, shift = util.by_pixel(17, 28), draw_as_shadow = true, scale = 0.5
          }
        }
      },
      corner_left_down = {
        layers = {
          {
            filename = ENTITYPATH .. "wall-corner-left.png",
            priority = "extra-high", width = 64, height = 128, variation_count = 16, line_length = 16, shift = util.by_pixel(0, 7), scale = 0.5
          },
          {
            filename = ENTITYPATH .. "wall-corner-left-shadow.png",
            priority = "extra-high", width = 102, height = 120, repeat_count = 16, shift = util.by_pixel(9, 28), draw_as_shadow = true, scale = 0.5
          }
        }
      },
      t_up = {
        layers = {
          {
            filename = ENTITYPATH .. "wall-t.png",
            priority = "extra-high", width = 64, height = 128, variation_count = 16, line_length = 16, shift = util.by_pixel(0, 7), scale = 0.5
          },
          {
            filename = ENTITYPATH .. "wall-t-shadow.png",
            priority = "extra-high", width = 124, height = 120, repeat_count = 16, shift = util.by_pixel(14, 28), draw_as_shadow = true, scale = 0.5
          }
        }
      },
      ending_right = {
        layers = {
          {
            filename = ENTITYPATH .. "wall-ending-right.png",
            priority = "extra-high", width = 64, height = 128, variation_count = 16, line_length = 16, shift = util.by_pixel(0, 7), scale = 0.5
          },
          {
            filename = ENTITYPATH .. "wall-ending-right-shadow.png",
            priority = "extra-high", width = 124, height = 68, repeat_count = 16, shift = util.by_pixel(17, 15), draw_as_shadow = true, scale = 0.5
          }
        }
      },
      ending_left = {
        layers = {
          {
            filename = ENTITYPATH .. "wall-ending-left.png",
            priority = "extra-high", width = 64, height = 128, variation_count = 16, line_length = 16, shift = util.by_pixel(0, 7), scale = 0.5
          },
          {
            filename = ENTITYPATH .. "wall-ending-left-shadow.png",
            priority = "extra-high", width = 102, height = 68, repeat_count = 16, shift = util.by_pixel(9, 15), draw_as_shadow = true, scale = 0.5
          }
        }
      },
      filling = {
        filenames = {
          ENTITYPATH .. "wall-filling.png",
          ENTITYPATH .. "wall-filling-2.png",
          ENTITYPATH .. "wall-filling-3.png",
          ENTITYPATH .. "wall-filling-4.png",
          ENTITYPATH .. "wall-filling-5.png",
          ENTITYPATH .. "wall-filling-6.png",
          ENTITYPATH .. "wall-filling-7.png",
          ENTITYPATH .. "wall-filling-8.png",
        },
        lines_per_file = 1, priority = "extra-high", width = 48, height = 56, variation_count = 64, line_length = 8, shift = util.by_pixel(0, -1), scale = 0.5
      },
      water_connection_patch = util.empty_sprite(),
      gate_connection_patch = {
        sheets = {
          {
            filename = ENTITYPATH .. "wall-gate.png",
            priority = "extra-high", width = 82, height = 108, shift = util.by_pixel(0, -7), scale = 0.5
          },
          {
            filename = ENTITYPATH .. "wall-gate-shadow.png",
            priority = "extra-high", width = 130, height = 78, shift = util.by_pixel(14, 18), draw_as_shadow = true, scale = 0.5
          }
        }
      }
    },

    wall_diode_green = {
      sheet = {
        filename = ENTITYPATH .. "wall-diode-green.png",
        priority = "extra-high", width = 72, height = 44, draw_as_glow = true, shift = util.by_pixel(-1, -23), scale = 0.5
      }
    },
    wall_diode_green_light_top = { minimum_darkness = 0.3, color = {g=1}, shift = util.by_pixel(0, -30), size = 1, intensity = 0.2 },
    wall_diode_green_light_right = { minimum_darkness = 0.3, color = {g=1}, shift = util.by_pixel(12, -23), size = 1, intensity = 0.2 },
    wall_diode_green_light_bottom = { minimum_darkness = 0.3, color = {g=1}, shift = util.by_pixel(0, -17), size = 1, intensity = 0.2 },
    wall_diode_green_light_left = { minimum_darkness = 0.3, color = {g=1}, shift = util.by_pixel(-12, -23), size = 1, intensity = 0.2 },

    wall_diode_red = {
      sheet = {
        filename = ENTITYPATH .. "wall-diode-red.png",
        priority = "extra-high", width = 72, height = 44, draw_as_glow = true, shift = util.by_pixel(-1, -23), scale = 0.5
      }
    },
    wall_diode_red_light_top = { minimum_darkness = 0.3, color = {r=1}, shift = util.by_pixel(0, -30), size = 1, intensity = 0.2 },
    wall_diode_red_light_right = { minimum_darkness = 0.3, color = {r=1}, shift = util.by_pixel(12, -23), size = 1, intensity = 0.2 },
    wall_diode_red_light_bottom = { minimum_darkness = 0.3, color = {r=1}, shift = util.by_pixel(0, -17), size = 1, intensity = 0.2 },
    wall_diode_red_light_left = { minimum_darkness = 0.3, color = {r=1}, shift = util.by_pixel(-12, -23), size = 1, intensity = 0.2 },

    circuit_connector = circuit_connector_definitions["wall"],
    circuit_wire_max_distance = default_circuit_wire_max_distance,
    default_output_signal = {type = "virtual", name = "signal-G"}
  }
})

-- ============================================================================
-- 7. TUNGSTEN KINETIC ACCUMULATOR
-- ============================================================================

-- ============================================================================
-- GRAPHICS
-- ============================================================================
local idle_picture = {
  layers = {
    {
      filename = graphics .. "/entity/tungsten-kinetic-accumulator/shadow.png",
      priority = "high",
      width = 384,
      height = 256,
      shift = {1, -0.25},
      scale = 0.5,
      draw_as_shadow = true
    },
    {
      filename = graphics .. "/entity/tungsten-kinetic-accumulator/integration-patch.png",
      priority = "high",
      width = 256,
      height = 256,
      shift = {0, -0.25},
      scale = 0.5
    },
    {
      filename = graphics .. "/entity/tungsten-kinetic-accumulator/base.png",
      priority = "high",
      width = 256,
      height = 256,
      shift = {0, -0.25},
      scale = 0.5
    },
    {
      filename = graphics .. "/entity/tungsten-kinetic-accumulator/wheel.png",
      priority = "high",
      width = 256,
      height = 256,
      shift = {0, -0.25},
      scale = 0.5
    }
  }
}

local active_animation = {
  layers = {
    {
      filename = graphics .. "/entity/tungsten-kinetic-accumulator/shadow.png",
      priority = "high",
      width = 384,
      height = 256,
      frame_count = 1,
      repeat_count = 8,
      animation_speed = 0.5,
      shift = {1, -0.25},
      scale = 0.5,
      draw_as_shadow = true
    },
    {
      filename = graphics .. "/entity/tungsten-kinetic-accumulator/integration-patch.png",
      priority = "high",
      width = 256,
      height = 256,
      frame_count = 1,
      repeat_count = 8,
      animation_speed = 0.5,
      shift = {0, -0.25},
      scale = 0.5
    },
    {
      filename = graphics .. "/entity/tungsten-kinetic-accumulator/base.png",
      priority = "high",
      width = 256,
      height = 256,
      frame_count = 1,
      repeat_count = 8,
      animation_speed = 0.5,
      shift = {0, -0.25},
      scale = 0.5
    },
    {
      filename = graphics .. "/entity/tungsten-kinetic-accumulator/wheel.png",
      priority = "high",
      width = 256,
      height = 256,
      frame_count = 8,
      line_length = 8,
      animation_speed = 0.5,
      shift = {0, -0.25},
      scale = 0.5
    }
  }
}

-- ============================================================================
-- ENTITY DEFINITION
-- ============================================================================
local kinetic_accumulator = {
  type = "accumulator",
  name = "tungsten-kinetic-accumulator",
  
  -- Inventory UI properties
  icon = graphics .. "/entity/tungsten-kinetic-accumulator/technology.png",
  icon_size = 256,

  -- Standard placement and mining properties
  flags = {"placeable-neutral", "player-creation"},
  minable = {mining_time = 0.1, result = "tungsten-kinetic-accumulator"},
  max_health = 500,
  corpse = "accumulator-remnants",

  -- Your custom 3x3 footprint
  collision_box = {{-1.4, -1.4}, {1.4, 1.4}},
  selection_box = {{-1.5, -1.5}, {1.5, 1.5}},

  -- Your custom extreme power stats with the friction hack included
  energy_source = {
    type = "electric",
    buffer_capacity = "48MJ",
    usage_priority = "tertiary", 
    input_flow_limit = "60kW",
    output_flow_limit = "480kW",
    drain = "25kW" 
  },

  chargable_graphics = {
    picture = idle_picture,
    charge_animation = active_animation,
    charge_cooldown = 30,     
    discharge_animation = active_animation,
    discharge_cooldown = 30   
  },

-- ============================================================================
  -- AUDIO: HEAVY INDUSTRIAL HUM
  -- ============================================================================
  working_sound = {
    main_sounds = {
      {
        sound = {
		  filename = "__advanced-metallurgy__/sound/idle1.ogg",
          volume = 0.2,
          speed = 0.3 
        }
      },
      {
        sound = {
		  filename = "__advanced-metallurgy__/sound/big-mining-drill-working-loop.ogg",
          volume = 0.4,
          speed = 0.4 
        }
      }
    },
    apparent_volume = 1.5,
    audible_distance_modifier = 0.8,
    
    fade_in_ticks = 10,
    fade_out_ticks = 30
  }}

-- 
data:extend({kinetic_accumulator})

-- ============================================================================
-- 8. TUNGSTEN SOLAR ARRAY
-- ============================================================================
local advanced_solar = table.deepcopy(data.raw["solar-panel"]["solar-panel"])
advanced_solar.name = "tungsten-solar-array"
advanced_solar.minable.result = "tungsten-solar-array"
advanced_solar.max_health = 350
advanced_solar.production = "120kW"

if advanced_solar.picture and advanced_solar.picture.layers then
  advanced_solar.picture.layers[1].tint = {r = 0.8, g = 0.8, b = 0.6, a = 1}
end

data:extend({advanced_solar})

-- ============================================================================
-- SILICON CARBIDE ADVANCED INDUSTRIAL STORAGE TANK (ENTITY)
-- ============================================================================
if data.raw["storage-tank"]["advanced-industrial-storage-tank"] then
  
  local sic_adv_tank = table.deepcopy(data.raw["storage-tank"]["advanced-industrial-storage-tank"])
  
  if sic_adv_tank then
    sic_adv_tank.name = "sic-advanced-industrial-storage-tank"
    sic_adv_tank.minable.result = "sic-advanced-industrial-storage-tank"
    sic_adv_tank.max_health = 2000
    
local sic_tint = {r = 0.52, g = 0.56, b = 0.62, a = 1.0}
    
    sic_adv_tank.icons = {
      { 
        icon = sic_adv_tank.icon, 
        icon_size = sic_adv_tank.icon_size, 
        icon_mipmaps = sic_adv_tank.icon_mipmaps, 
        tint = sic_tint 
      }
    }
    sic_adv_tank.icon = nil
    sic_adv_tank.icon_size = nil
    sic_adv_tank.icon_mipmaps = nil

    if sic_adv_tank.pictures then    
      apply_recursive_tint(sic_adv_tank.pictures, sic_tint) 
    end
    if sic_adv_tank.fluid_box and sic_adv_tank.fluid_box.pipe_covers then  
      apply_recursive_tint(sic_adv_tank.fluid_box.pipe_covers, sic_tint)
    end

    data:extend({sic_adv_tank})
  end
end

local core_extractor = table.deepcopy(data.raw["mining-drill"]["big-mining-drill"])
core_extractor.name = "core-extractor"
core_extractor.icon = "__advanced-metallurgy__/graphics/icons/core-extractor.png"
core_extractor.icon_size = 640
core_extractor.icons = nil
core_extractor.minable.result = "core-extractor"
core_extractor.fast_replaceable_group = "core-extractor"
core_extractor.max_health = 4000
core_extractor.mining_speed = 10
core_extractor.energy_usage = "20MW"

core_extractor.resource_categories = {"hard-vitrified-solid"}

core_extractor.collision_box = {{-5.4, -5.4}, {5.4, 5.4}}
core_extractor.selection_box = {{-5.5, -5.5}, {5.5, 5.5}}
core_extractor.vector_to_place_result = {0, -5.85}
core_extractor.radius_visualisation_picture = nil
core_extractor.resource_searching_radius = 6.49

if core_extractor.input_fluid_box then
  core_extractor.input_fluid_box.pipe_connections = {
    {
      flow_direction = "input",
      direction = defines.direction.south,
      position = {0, 5}
    }
  }
end

core_extractor.wet_mining_graphics_set = nil
core_extractor.status_colors = nil

core_extractor.graphics_set = {
  animation = {
    layers = {
      {
        width = 704,
        height = 704,
        frame_count = 120,
        scale = 0.5,
        animation_speed = 0.5,
        stripes = {
          {
            filename = "__advanced-metallurgy__/graphics/entity/core-extractor/core-extractor-hr-animation-1.png",
            width_in_frames = 8,
            height_in_frames = 8
          },
          {
            filename = "__advanced-metallurgy__/graphics/entity/core-extractor/core-extractor-hr-animation-2.png",
            width_in_frames = 8,
            height_in_frames = 7
          }
        }
      },
      {
        filename = "__advanced-metallurgy__/graphics/entity/core-extractor/core-extractor-hr-shadow.png",
        width = 1400,
        height = 1400,
        frame_count = 1,
        repeat_count = 120,
        scale = 0.25,
        draw_as_shadow = true,
        shift = {1.5, 1.0}
      }
    }
  },
  working_visualisations = {
    {
      name = "drill-animation",
      fadeout = true,
      animation = {
        width = 704,
        height = 704,
        frame_count = 120,
        scale = 0.5,
        animation_speed = 0.5,
        draw_as_glow = true,
        blend_mode = "additive",
        stripes = {
          {
            filename = "__advanced-metallurgy__/graphics/entity/core-extractor/core-extractor-hr-emission-1.png",
            width_in_frames = 8,
            height_in_frames = 8
          },
          {
            filename = "__advanced-metallurgy__/graphics/entity/core-extractor/core-extractor-hr-emission-2.png",
            width_in_frames = 8,
            height_in_frames = 7
          }
        }
      }
    }
  }
}

data:extend({core_extractor})

local magma_worm = table.deepcopy(data.raw["turret"]["behemoth-worm-turret"])
magma_worm.name = "magma-worm-turret"
magma_worm.icons = nil
magma_worm.icon = "__advanced-metallurgy__/graphics/icons/forgewyrm.png"
magma_worm.icon_size = 256
magma_worm.icon_mipmaps = 1

magma_worm.resistances = {
  {type = "fire", percent = 100},
  {type = "physical", decrease = 10, percent = 90},
  {type = "explosion", decrease = 10, percent = 80}
}

magma_worm.attack_parameters.type = "stream"
magma_worm.attack_parameters.ammo_category = "flamethrower"
magma_worm.attack_parameters.range = 30
magma_worm.attack_parameters.min_range = 3
magma_worm.attack_parameters.cooldown = 4

magma_worm.attack_parameters.ammo_type = {
  category = "flamethrower",
  action = {
    type = "direct",
    action_delivery = {
      type = "stream",
      stream = "flamethrower-fire-stream",
      max_length = 30,
      duration = 160
    }
  }
}
magma_worm.collision_mask = {
  layers = {
    ground_tile = true,
    object = true,
    player = true,
    train = true
  }
}
data:extend({magma_worm})