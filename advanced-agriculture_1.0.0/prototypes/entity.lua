local util = require("util")
local simulations = require("__space-age__.prototypes.factoriopedia-simulations")
local sounds = require("__base__.prototypes.entity.sounds")

-- Time math
local seconds = 60
local minutes = 60 * seconds

-- ============================================================================
-- 1. GRAPHICS GENERATOR
-- ============================================================================
local gleba_tree_underwater_things = {}

local function gleba_tree_variations(name, variation_count, per_row, scale_multiplier, width, height, shift)
  variation_count = variation_count or 8
  per_row = per_row or 5
  scale_multiplier = scale_multiplier or 1
  width = width or 640
  height = height or 560
  shift = shift or util.by_pixel(50, -50)
  
  local variations = {}
  local frame_sequence = {6, 7, 8, 1, 2, 3, 4, 5}

  for i = 1, variation_count do
    local frame_index = frame_sequence[i] or i
    local x = ((frame_index - 1) % per_row) * width
    local y = math.floor((frame_index - 1) / per_row) * height
    
    local variation = {
      trunk = {
        filename = "__advanced-agriculture__/graphics/entity/plant/"..name.."/"..name.."-trunk.png",
        width = width, height = height, x = x, y = y, frame_count = 1, shift = shift, scale = 0.33 * scale_multiplier
      },
      leaves = {
        filename = "__advanced-agriculture__/graphics/entity/plant/"..name.."/"..name.."-harvest.png",
        width = width, height = height, x = x, y = y, frame_count = 1, shift = shift, scale = 0.33 * scale_multiplier
      },
      normal = {
        filename = "__advanced-agriculture__/graphics/entity/plant/"..name.."/"..name.."-normal.png",
        width = width, height = height, x = x, y = y, frame_count = 1, shift = shift, scale = 0.33 * scale_multiplier
      },
      shadow = {
        frame_count = 2, lines_per_file = 1, line_length = 1,
        filenames = {
          "__advanced-agriculture__/graphics/entity/plant/"..name.."/"..name.."-harvest-shadow.png",
          "__advanced-agriculture__/graphics/entity/plant/"..name.."/"..name.."-shadow.png"
        },
        width = width, height = height, x = x, y = y, shift = shift, scale = 0.33 * scale_multiplier
      },
      underwater = gleba_tree_underwater_things[name] and gleba_tree_underwater_things[name].underwater or nil,
      water_reflection = gleba_tree_underwater_things[name] and gleba_tree_underwater_things[name].water_reflection or nil,
      leaf_generation = {
        type = "create-particle", particle_name = "leaf-particle",
        offset_deviation = {{-0.5, -0.5}, {0.5, 0.5}}, initial_height = 2, initial_vertical_speed = 0.01,
        initial_height_deviation = 0.05, speed_from_center = 0.01, speed_from_center_deviation = 0.01
      },
      branch_generation = {
        type = "create-particle", particle_name = "branch-particle",
        offset_deviation = {{-0.5, -0.5}, {0.5, 0.5}}, initial_height = 2, initial_height_deviation = 2,
        initial_vertical_speed = 0.01, speed_from_center = 0.03, speed_from_center_deviation = 0.01,
        frame_speed = 0.4, repeat_count = 15
      }
    }
    table.insert(variations, variation)
  end
  return variations
end

-- ============================================================================
-- 2. COLLISION LAYERS & TILE MODIFICATIONS
-- ============================================================================
data:extend({
  {
    type = "collision-layer",
    name = "deadskin_wetland_layer"
  }
})

local target_tiles = {"lowland-cream-cauliflower"}

for _, tile_name in pairs(target_tiles) do
  local tile = data.raw.tile[tile_name]
  if tile then
    tile.collision_mask = tile.collision_mask or {layers = {}}
    tile.collision_mask.layers["deadskin_wetland_layer"] = true
  end
end
-- ============================================================================
-- 3. THE PLANT ENTITY
-- ============================================================================
local slipstack_tree = table.deepcopy(data.raw["plant"]["jellystem"])
slipstack_tree.name = "slipstack-plant"

slipstack_tree.pictures = nil 

slipstack_tree.minable.mining_particle = "stone-particle"
slipstack_tree.minable.results = {
  {type = "item", name = "slipstack-polyp", amount = 50},
  {type = "item", name = "slipstack-seed", amount = 1, independent_probability = 0.20}
}

slipstack_tree.icon = "__space-age__/graphics/icons/slipstack.png"
slipstack_tree.variations = gleba_tree_variations("slipstack", 8, 5)

slipstack_tree.mining_sound = sound_variations("__space-age__/sound/mining/axe-mining-slipstack", 5, 0.5)
slipstack_tree.mined_sound = sound_variations("__space-age__/sound/mining/mined-slipstack", 7, 0.4)
slipstack_tree.factoriopedia_simulation = simulations.factoriopedia_slipstack

slipstack_tree.ambient_sounds = {
  sound = {
    variations = sound_variations("__space-age__/sound/world/plants/slipstack", 9, 0.6),
    advanced_volume_control = {fades = {fade_in = {curve_type = "cosine", from = {control = 0.5, volume_percentage = 0.0}, to = {1.5, 100.0}}}}
  },
  radius = 7.5, min_entity_count = 2, max_entity_count = 10, entity_to_sound_ratio = 0.3, average_pause_seconds = 7
}

slipstack_tree.growth_ticks = 10 * minutes
slipstack_tree.harvest_emissions = { spores = 10 }
slipstack_tree.order = "a[tree]-c[gleba]-a[seedable]-a[slipstack]"
slipstack_tree.agricultural_tower_tint = {
  primary = {r = 0.15, g = 0.22, b = 0.38, a = 1.000},
  secondary = {r = 0.361, g = 0.113, b = 0.308, a = 1.000}, 
}
slipstack_tree.map_color = {200, 200, 200}
slipstack_tree.collision_mask = {layers={player=true, ground_tile=true, train=true, is_object=true, is_lower_object=true}}

slipstack_tree.tile_buildability_rules = {
  { 
    area = {{-0.55, -0.55}, {0.55, 0.55}}, 
    remove_on_collision = true, 
    required_tiles = {
      layers = { ["deadskin_wetland_layer"] = true }
    } 
  }
}

slipstack_tree.autoplace = {
  control = "gleba_plants", order = "a[tree]-b[forest]-i", probability_expression = "main_probability",
  richness_expression = "random_penalty_at(3, 1)",
  local_expressions = {
    main_box = "gleba_select(gleba_aux, 0.7, 1, 0.1, -10, 1) - 1",
    main_probability = "min(0.02, gleba_water_plant_ramp * 0.2 * (main_box + gleba_plants_noise - 0.2) * control:gleba_plants:size)"
  },
}

-- ============================================================================
-- 4. REGISTER THE ENTITY
-- ============================================================================
data:extend({
  slipstack_tree
})

local hit_effects = require("__base__.prototypes.entity.hit-effects")
local sounds = require("__base__.prototypes.entity.sounds")

local biochemical_reactor = table.deepcopy(data.raw["assembling-machine"]["assembling-machine-3"])

biochemical_reactor.name = "biochemical-reactor"
biochemical_reactor.icon = "__advanced-agriculture__/graphics/icons/biochemical-reactor.png"
biochemical_reactor.icon_size = 64
biochemical_reactor.icon_mipmaps = 1
biochemical_reactor.minable.result = "biochemical-reactor"

biochemical_reactor.collision_box = {{-2.4, -2.4}, {2.4, 2.4}}
biochemical_reactor.selection_box = {{-2.5, -2.5}, {2.5, 2.5}}
biochemical_reactor.max_health = 1500
biochemical_reactor.crafting_speed = 3.0

biochemical_reactor.allowed_effects = {"consumption", "speed", "productivity", "pollution", "quality"}
biochemical_reactor.effect_receiver = {
  base_effect = {
    productivity = 0.5
  }
}

biochemical_reactor.crafting_categories = {"biochemical-processing"}
biochemical_reactor.energy_source = {
  type = "electric",
  usage_priority = "secondary-input",
  emissions_per_minute = { spores = 8 }, 
}
biochemical_reactor.energy_usage = "2MW"
biochemical_reactor.fluid_boxes_off_when_no_fluid_recipe = true

biochemical_reactor.graphics_set = {
  animation = {
    layers = {
      -- 1. BASE LAYER
      {
        filename = "__advanced-agriculture__/graphics/entity/biochemical-reactor/chemical-stager-hr-animation-1.png",
        priority = "high",
        width = 400,
        height = 400,
        frame_count = 60,
        line_length = 8,
        shift = util.by_pixel(0,0),
        animation_speed = 0.5,
        scale = 0.5
      },
      -- 2. EMISSION LAYER (Glow)
      {
        filename = "__advanced-agriculture__/graphics/entity/biochemical-reactor/chemical-stager-hr-emission-1.png",
        priority = "high",
        width = 400,
        height = 400,
        frame_count = 60,
        line_length = 8,
        shift = util.by_pixel(0, 0),
        animation_speed = 0.5,
        scale = 0.5,
        draw_as_glow = true,
        blend_mode = "additive"
      },
      -- 3. SHADOW LAYER (Static Image)
      {
        filename = "__advanced-agriculture__/graphics/entity/biochemical-reactor/chemical-stager-hr-shadow.png",
        priority = "high",
        width = 800,
        height = 600,
        frame_count = 1,
        repeat_count = 60, 
        shift = util.by_pixel(0, 0), 
        animation_speed = 0.5,
        scale = 0.5,
        draw_as_shadow = true
      }
    }
  }
}

-- The Fluid Connections
local template_fluid_box = data.raw["assembling-machine"]["assembling-machine-2"].fluid_boxes[1]

biochemical_reactor.fluid_boxes = {
  {
    production_type = "input",
    pipe_covers = template_fluid_box.pipe_covers,
    pipe_picture = template_fluid_box.pipe_picture,
    volume = 1000, 
    pipe_connections = {{ 
      flow_direction = "input", 
      direction = defines.direction.west, -- Forces the pipe to point West
      position = {-2, -1}                 -- The internal left-edge tile
    }}
  },
  {
    production_type = "input",
    pipe_covers = template_fluid_box.pipe_covers,
    pipe_picture = template_fluid_box.pipe_picture,
    volume = 1000, 
    pipe_connections = {{ 
      flow_direction = "input", 
      direction = defines.direction.west, 
      position = {-2, 1} 
    }}
  },
  {
    production_type = "output",
    pipe_covers = template_fluid_box.pipe_covers,
    pipe_picture = template_fluid_box.pipe_picture,
    volume = 1000,
    pipe_connections = {{ 
      flow_direction = "output", 
      direction = defines.direction.east, -- Forces the pipe to point East
      position = {2, -1}                  -- The internal right-edge tile
    }}
  },
  {
    production_type = "output",
    pipe_covers = template_fluid_box.pipe_covers,
    pipe_picture = template_fluid_box.pipe_picture,
    volume = 1000,
    pipe_connections = {{ 
      flow_direction = "output", 
      direction = defines.direction.east, 
      position = {2, 1} 
    }}
  }
}

data:extend({biochemical_reactor})

local util = require("util")

-- ============================================================================
-- BIOINCUBATOR ENTITY
-- ============================================================================

local bioincubator = table.deepcopy(data.raw["assembling-machine"]["biochamber"])
bioincubator.name = "bioincubator"
bioincubator.minable.result = "bioincubator"

bioincubator.collision_box = {{-1.8, -1.8}, {1.8, 1.8}}
bioincubator.selection_box = {{-2.0, -2.0}, {2.0, 2.0}}
bioincubator.max_health = 1250
bioincubator.crafting_speed = 3.0
bioincubator.energy_source.emissions_per_minute = { spores = 10 }

bioincubator.allowed_effects = {"consumption", "speed", "productivity", "pollution", "quality"}
bioincubator.effect_receiver.base_effect = { productivity = 0.5 }
bioincubator.crafting_categories = {"bioincubation"}

bioincubator.working_visualisations = {}
bioincubator.water_reflection = nil

local scale_factor = 0.4

bioincubator.graphics_set = {
  animation = {
    layers = {
      {
        filename = "__advanced-agriculture__/graphics/entity/bioincubator/back.png",
        width = 450,
        height = 450,
        frame_count = 1,
        shift = {0, -0.5},
        scale = scale_factor
      },
      {
        filename = "__advanced-agriculture__/graphics/entity/bioincubator/base.png",
        width = 450,
        height = 450,
        frame_count = 1,
        shift = {0, -0.5},
        scale = scale_factor
      },
      {
        filename = "__advanced-agriculture__/graphics/entity/bioincubator/top.png",
        width = 450,
        height = 450,
        frame_count = 1,
        shift = {0, -0.5},
        scale = scale_factor
      }
    }
  }
}
-- ============================================================================
-- FLUID BOX FIX (4x4 Grid Alignment)
-- ============================================================================

local bio_pipe_covers = data.raw["assembling-machine"]["biochamber"].fluid_boxes[1].pipe_covers

bioincubator.fluid_boxes = {
  {
    production_type = "input",
    pipe_covers = bio_pipe_covers,
    volume = 1000,
    pipe_connections = {
      { 
        flow_direction = "input", 
        direction = defines.direction.north, 
        position = {-1.5, -1.5}              
      }
    }
  },
  {
    production_type = "input",
    pipe_covers = bio_pipe_covers,
    volume = 1000,
    pipe_connections = {
      { 
        flow_direction = "input", 
        direction = defines.direction.north, 
        position = {1.5, -1.5}               
      }
    }
  },
  {
    production_type = "output",
    pipe_covers = bio_pipe_covers,
    volume = 1000,
    pipe_connections = {
      { 
        flow_direction = "output", 
        direction = defines.direction.south, 
        position = {-1.5, 1.5}               
      }
    }
  },
  {
    production_type = "output",
    pipe_covers = bio_pipe_covers,
    volume = 1000,
    pipe_connections = {
      { 
        flow_direction = "output", 
        direction = defines.direction.south, 
        position = {1.5, 1.5}                
      }
    }
  }
}

data:extend({
  bioincubator
})

-- ============================================================================
-- 1. THE BIOMECHANICAL PUMP ENTITY
-- ============================================================================
local bio_pump = table.deepcopy(data.raw["pump"]["pump"])

bio_pump.name          = "biomechanical-pump"
bio_pump.minable       = {mining_time = 0.2, result = "biomechanical-pump"}
bio_pump.pumping_speed = 40
bio_pump.energy_usage  = "45kW"
bio_pump.fluid_wagon_connector_speed = 0.09
bio_pump.fast_replaceable_group = "pipe"

bio_pump.icons = nil
bio_pump.icon = "__advanced-agriculture__/graphics/icons/biomechanical-pump-icon.png"
bio_pump.icon_size = 64
bio_pump.icon_mipmaps = 4

local directions = {"north", "east", "south", "west"}

for _, dir in ipairs(directions) do
    bio_pump.animations[dir].animation_speed = (bio_pump.animations[dir].animation_speed or 1) * 1.5

    if bio_pump.animations[dir].layers then
        for _, layer in ipairs(bio_pump.animations[dir].layers) do
            if layer.filename and string.find(layer.filename, "pump%-" .. dir .. "%.png") then
                
                layer.filename = "__advanced-agriculture__/graphics/entity/biomechanical-pump/biomechanical-pump-" .. dir .. ".png"
                layer.hr_version = nil
            end
        end
    end
end

local pump_item = table.deepcopy(data.raw["item"]["pump"])

pump_item.name         = "biomechanical-pump"
pump_item.place_result = "biomechanical-pump"
pump_item.order        = "b[fluid-logistics]-a[pump]-d[biomechanical-pump]"

pump_item.icons        = nil
pump_item.icon         = "__advanced-agriculture__/graphics/icons/biomechanical-pump-icon.png"
pump_item.icon_size    = 64
pump_item.icon_mipmaps = 4

local pump_recipe = {
    type = "recipe",
    name = "biomechanical-pump",
    enabled = false, 
    categories = {"crafting"}, 
    energy_required = 3.0,
    ingredients = {
        {type = "item", name = "pump", amount = 1},
        {type = "item", name = "pneumatic-artificial-muscle", amount = 12},
		{type = "item", name = "processed-chitin-plate", amount = 24},
        {type = "item", name = "biomass-container", amount = 1} 
    },
    results = {
        {type = "item", name = "biomechanical-pump", amount = 1}
    }
}

data:extend({bio_pump, pump_item, pump_recipe})

local util = require("util")

-- ============================================================================
-- 1. THE BIOMECHANICAL AGRICULTURAL TOWER ENTITY
-- ============================================================================

local bio_tower = table.deepcopy(data.raw["agricultural-tower"]["agricultural-tower"])

bio_tower.name = "biomechanical-agricultural-tower"
bio_tower.minable.result = "biomechanical-agricultural-tower"

bio_tower.radius = 5 
bio_tower.inventory_size = 200
bio_tower.output_inventory_size = 8
bio_tower.randomize_planting_tile = false

bio_tower.planting_speed   = (bio_tower.planting_speed or 0.1) * 3
bio_tower.harvesting_speed = (bio_tower.harvesting_speed or 0.1) * 3


local function buff_kinematics(node, multiplier)
    if type(node) == "table" then
        for k, v in pairs(node) do
            if type(v) == "table" then
                buff_kinematics(v, multiplier)
            elseif type(v) == "number" and type(k) == "string" then
                local lower_k = string.lower(k)
                if string.find(lower_k, "speed") or string.find(lower_k, "force") or string.find(lower_k, "accel") then
                    node[k] = v * multiplier
                elseif string.find(lower_k, "friction") or string.find(lower_k, "mass") or string.find(lower_k, "damping") then
                    if v ~= 0 then node[k] = v / multiplier end
                end
            end
        end
    end
end

if bio_tower.crane then
    if bio_tower.crane.speed then
        buff_kinematics(bio_tower.crane.speed, 2.5) 
    end
    
    if bio_tower.crane.parts then
        buff_kinematics(bio_tower.crane.parts, 2.5) 
    end
end

bio_tower.energy_source = {
    type = "fluid",
    emissions_per_minute = { spores = 5 },
    fluid_box = {
        volume = 200, 
        pipe_connections = {
            { direction = defines.direction.north, position = {0, -1} }, 
            { direction = defines.direction.south, position = {0,  1} },
            { direction = defines.direction.east,  position = {1,  0} },
            { direction = defines.direction.west,  position = {-1, 0} }
        },
        filter = "bioculture"
    },
    burns_fluid = true,
    fluid_usage_per_tick = 0.1, 
    buffer_capacity = "10MJ"  
}



local bio_tower_item = table.deepcopy(data.raw["item"]["agricultural-tower"])
bio_tower_item.name = "biomechanical-agricultural-tower"
bio_tower_item.place_result = "biomechanical-agricultural-tower"
bio_tower_item.subgroup = "agriculture"
bio_tower_item.order = "b[biomechanical-agricultural-tower]"
bio_tower_item.icon = "__advanced-agriculture__/graphics/entity/biomechanical-agricultural-tower/biomechanical-agricultural-tower-icon.png"
bio_tower_item.icon_size = 64
bio_tower_item.icon_mipmaps = 4

local bio_tower_recipe = {
    type = "recipe",
    name = "biomechanical-agricultural-tower",
    enabled = false, 
    categories = {"crafting"}, 
    energy_required = 5.0,
    ingredients = {
        {type = "item", name = "agricultural-tower", amount = 1},
        {type = "item", name = "pneumatic-artificial-muscle", amount = 32},
		{type = "item", name = "processed-chitin-plate", amount = 64},
        {type = "item", name = "biomass-container", amount = 2} 
    },
    results = {{type = "item", name = "biomechanical-agricultural-tower", amount = 1}}
}

data:extend({bio_tower, bio_tower_item, bio_tower_recipe})

-- ============================================================================
-- 3. THE BIOMECHANICAL ASTEROID COLLECTOR ENTITY
-- ============================================================================

local bio_collector = table.deepcopy(data.raw["asteroid-collector"]["asteroid-collector"])

bio_collector.name = "biomechanical-asteroid-collector"
bio_collector.minable.result = "biomechanical-asteroid-collector"

bio_collector.max_health = 500
bio_collector.inventory_size = 88
bio_collector.passive_energy_usage = "220J"
bio_collector.head_collection_radius = 0.8
bio_collector.arm_count_base = 4
bio_collector.arm_count_quality_scaling = 1
bio_collector.arm_speed_base = 0.8
bio_collector.arm_angular_speed_cap_base = 0.4
bio_collector.collection_radius = 14
bio_collector.collection_box_offset = 8

local bio_collector_item = table.deepcopy(data.raw["item"]["asteroid-collector"])

bio_collector_item.name = "biomechanical-asteroid-collector"
bio_collector_item.place_result = "biomechanical-asteroid-collector"
bio_collector_item.subgroup = "space-platform"
bio_collector_item.order = "a[space-platform]-b[biomechanical-asteroid-collector]"

bio_collector_item.icons = nil
bio_collector_item.icon = "__advanced-agriculture__/graphics/icons/biomechanical-asteroid-collector.png"
bio_collector_item.icon_size = 512
bio_collector_item.icon_mipmaps = 1

local bio_collector_recipe = {
    type = "recipe",
    name = "biomechanical-asteroid-collector",
    enabled = false, 
    categories = {"crafting"}, 
    energy_required = 10.0,
    ingredients = {
        {type = "item", name = "asteroid-collector", amount = 1},
        {type = "item", name = "pneumatic-artificial-muscle", amount = 32},
		{type = "item", name = "processed-chitin-plate", amount = 64},
        {type = "item", name = "biomass-container", amount = 10} 
    },
    results = {{type = "item", name = "biomechanical-asteroid-collector", amount = 1}}
}

data:extend({bio_collector, bio_collector_item, bio_collector_recipe})


local function get_stomper_loot(multiplier)
    return {
        {type = "item", name = "pentapod-egg", amount = 1 * multiplier},
        {type = "item", name = "silicate-frustule", amount = 5 * multiplier},
        {type = "item", name = "stomper-chitin", amount = 5 * multiplier},
		{type = "item", name = "spoilage", amount = 5 * multiplier}
    }
end


if data.raw["simple-entity"]["small-stomper-shell"] then
    data.raw["simple-entity"]["small-stomper-shell"].minable = {
        mining_time = 0.5,
        results = get_stomper_loot(1) -- 1x
    }
end

if data.raw["simple-entity"]["medium-stomper-shell"] then
    data.raw["simple-entity"]["medium-stomper-shell"].minable = {
        mining_time = 1.0,
        results = get_stomper_loot(3) -- 3x
    }
end

if data.raw["simple-entity"]["big-stomper-shell"] then
    data.raw["simple-entity"]["big-stomper-shell"].minable = {
        mining_time = 2.0,
        results = get_stomper_loot(5) -- 9x
    }
end

local util = require("util")

local util = require("util")

-- ============================================================================
-- BIOMECHANICAL FLAMETHROWER ENTITY
-- ============================================================================
local bio_flamethrower_entity = table.deepcopy(data.raw["fluid-turret"]["flamethrower-turret"])
bio_flamethrower_entity.name = "biomechanical-flamethrower-turret"
bio_flamethrower_entity.minable.result = "biomechanical-flamethrower-turret"

bio_flamethrower_entity.icons = nil
bio_flamethrower_entity.icon = "__advanced-agriculture__/graphics/icons/biomechanical-flamethrower-turret.png"
bio_flamethrower_entity.icon_size = 256
bio_flamethrower_entity.icon_mipmaps = 1

bio_flamethrower_entity.attack_parameters.range = 45
bio_flamethrower_entity.attack_parameters.turn_range = 1/4
bio_flamethrower_entity.attack_parameters.min_range = 10
bio_flamethrower_entity.rotation_speed = 0.06
bio_flamethrower_entity.base_damage_modifier = 1.5 
bio_flamethrower_entity.max_health = 2800

local mod_graphics_path = "__advanced-agriculture__/graphics/entity/biomechanical-flamethrower-turret/"

local function localize_sprites(node)
  if type(node) == "table" then
    if node.filename and string.find(node.filename, "__base__/graphics/entity/flamethrower%-turret/") then
        local file_name = string.match(node.filename, "[^/]+$")
        node.filename = "__advanced-agriculture__/graphics/entity/biomechanical-flamethrower-turret/" .. file_name
    end
    for _, v in pairs(node) do
      localize_sprites(v)
    end
  end
end

localize_sprites(bio_flamethrower_entity)

-- ============================================================================
-- CUSTOM HIGH-VELOCITY FIRE STREAM
-- ============================================================================
local bio_stream = table.deepcopy(data.raw["stream"]["flamethrower-fire-stream"])
bio_stream.name = "biomechanical-fire-stream"

bio_stream.particle_horizontal_speed = 0.75
bio_stream.particle_horizontal_speed_deviation = 0.05
bio_stream.particle_vertical_acceleration = 0.002

if bio_stream.particle and bio_stream.particle.layers then
  for _, layer in pairs(bio_stream.particle.layers) do
    layer.tint = {r = 1, g = 0.4, b = 0.2, a = 1} 
  end
end

bio_flamethrower_entity.attack_parameters.ammo_type.action.action_delivery.stream = "biomechanical-fire-stream"

data:extend({
  bio_stream,
  bio_flamethrower_entity
})