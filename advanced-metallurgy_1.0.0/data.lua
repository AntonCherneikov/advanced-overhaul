require("prototypes.entity")
require("prototypes.equipment")
require("prototypes.fluid")
require("prototypes.item")
require("prototypes.recipe")
require("prototypes.technology")
require("prototypes.tile")

data:extend({
  {
    type = "recipe",
    name = "core-extractor",
    enabled = false,
    energy_required = 45,
    ingredients = {
      {type = "item", name = "silicon-carbide", amount = 80},
      {type = "item", name = "processing-unit", amount = 60},
      {type = "item", name = "electric-engine-unit", amount = 40},
      {type = "item", name = "industrial-ceramic-gear", amount = 20},
      {type = "item", name = "tungsten-plate", amount = 200}
    },
    results = {{type = "item", name = "core-extractor", amount = 1}}
  },
  {
    type = "item",
    name = "core-extractor",
    icon = "__advanced-metallurgy__/graphics/icons/core-extractor.png",
    icon_size = 640,
    subgroup = "extraction-machine",
    order = "a[core-extractor]",
    place_result = "core-extractor",
    stack_size = 5
  }
})

local core_extractor = table.deepcopy(data.raw["mining-drill"]["big-mining-drill"])
core_extractor.name = "core-extractor"
core_extractor.minable.result = "core-extractor"
core_extractor.max_health = 4000
core_extractor.mining_speed = 10
core_extractor.energy_usage = "20MW"

core_extractor.resource_categories = {"hard-vitrified-solid"}

core_extractor.collision_box = {{-5.4, -5.4}, {5.4, 5.4}}
core_extractor.selection_box = {{-5.5, -5.5}, {5.5, 5.5}}
core_extractor.vector_to_place_result = {0, -5.85}
core_extractor.radius_visualisation_picture = nil
core_extractor.resource_searching_radius = 6.49

if core_extractor.input_fluid_box and core_extractor.input_fluid_box.pipe_connections then
  core_extractor.input_fluid_box.pipe_connections[1].position = {0, 5.0} 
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

local ablative_sound = {
  type = "sound",
  name = "ablative-armor-repair-sound",
  variations = {
    { filename = "__space-age__/sound/entity/railgun-turret/railgun-turret-activate-1.ogg", volume = 1.0 }
  }
}

data:extend({
  core_extractor,
  magma_worm,
  ablative_sound
})