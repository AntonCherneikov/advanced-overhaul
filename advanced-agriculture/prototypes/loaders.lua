local util = require("util")
local bio_path = "__advanced-agriculture__/graphics/entity/biomechanical-loader/"

local bio_loader_item = table.deepcopy(data.raw["item"]["turbo-loader"])
bio_loader_item.name = "biomechanical-loader"
bio_loader_item.icon = nil

bio_loader_item.icons = {
  {
    icon = bio_path .. "mdrn-loader-icon-base-dark.png",
    icon_size = 64
  },
  {
    icon = bio_path .. "mdrn-loader-icon-base.png",
    icon_size = 64
  },
  {
    icon = bio_path .. "mdrn-loader-icon-mask-dark.png",
    icon_size = 64
  },
  {
    icon = bio_path .. "mdrn-loader-icon-mask.png",
    icon_size = 64
  }
}

bio_loader_item.subgroup = "belt"
bio_loader_item.order = "d[loader]-a[biomechanical]"
bio_loader_item.place_result = "biomechanical-loader"
bio_loader_item.weight = 20000
bio_loader_item.flags = nil 
bio_loader_item.hidden = false

local bio_loader_recipe = {
  type = "recipe",
  name = "biomechanical-loader",
  enabled = false,
  energy_required = 2,
  ingredients = {
    {type = "item", name = "turbo-transport-belt", amount = 2},
    {type = "item", name = "pneumatic-artificial-muscle", amount = 10},
	{type = "item", name = "processed-chitin-plate", amount = 20},
    {type = "item", name = "biomass-container", amount = 2}
  },
  results = {
    {type = "item", name = "biomechanical-loader", amount = 1}
  }
}

local bio_loader_entity = table.deepcopy(data.raw["loader"]["turbo-loader"])
bio_loader_entity.name = "biomechanical-loader"
bio_loader_entity.minable.result = "biomechanical-loader"
bio_loader_entity.type = "loader-1x1"
bio_loader_entity.collision_box = {{-0.4, -0.4}, {0.4, 0.4}}
bio_loader_entity.selection_box = {{-0.5, -0.5}, {0.5, 0.5}}

bio_loader_entity.hidden = false 
bio_loader_entity.container_distance = 1


local width = 192
local height = 192
local scale = 0.5

bio_loader_entity.structure = {
  direction_in = {
    sheets = {
      { 
        filename = bio_path .. "mdrn-loader-structure-base-dark.png",
        priority = "extra-high",
        width = width,
        height = height,
        y = 0, 
        scale = scale
      },
      { 
        filename = bio_path .. "mdrn-loader-structure-base.png",
        priority = "extra-high",
        width = width,
        height = height,
        y = 0,
        scale = scale
      },
      { 
        filename = bio_path .. "mdrn-loader-structure-mask.png",
        priority = "extra-high",
        width = width,
        height = height,
        y = 0,
        scale = scale
      },
      { 
        filename = bio_path .. "mdrn-loader-structure-shadow.png",
        priority = "extra-high",
        width = width,
        height = height,
        y = 0,
        scale = scale,
        draw_as_shadow = true
      }
    }
  },
  direction_out = {
    sheets = {
      { 
        filename = bio_path .. "mdrn-loader-structure-base-dark.png",
        priority = "extra-high",
        width = width,
        height = height,
        y = height, 
        scale = scale
      },
      { 
        filename = bio_path .. "mdrn-loader-structure-base.png",
        priority = "extra-high",
        width = width,
        height = height,
        y = height,
        scale = scale
      },
      { 
        filename = bio_path .. "mdrn-loader-structure-mask.png",
        priority = "extra-high",
        width = width,
        height = height,
        y = height,
        scale = scale
      },
      { 
        filename = bio_path .. "mdrn-loader-structure-shadow.png",
        priority = "extra-high",
        width = width,
        height = height,
        y = height,
        scale = scale,
        draw_as_shadow = true
      }
    }
  },
  
  front_patch = {
    sheet = {
      filename = bio_path .. "mdrn-loader-structure-front-patch.png",
      priority = "extra-high",
      width = width,
      height = height,
      scale = scale 
    }
  },
  back_patch = {
    sheet = {
      filename = bio_path .. "mdrn-loader-structure-back-patch.png",
      priority = "extra-high",
      width = width,
      height = height,
      scale = scale
    }
  }
}

data:extend({
  bio_loader_item,
  bio_loader_recipe,
  bio_loader_entity
})