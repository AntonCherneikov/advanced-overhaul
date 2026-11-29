local resource_autoplace = require("resource-autoplace")

data:extend({
  {
    type = "autoplace-control",
    name = "hydrothermal-slurry-vent",
    richness = true,
    order = "b-f",
    category = "resource"
  }
})

local hydrothermal_vent = table.deepcopy(data.raw["resource"]["crude-oil"])
hydrothermal_vent.name = "hydrothermal-slurry-vent"
hydrothermal_vent.icon = "__advanced-cryogenics__/graphics/icons/hydrothermal-slurry.png"
hydrothermal_vent.icon_size = 256
hydrothermal_vent.icon_mipmaps = nil
hydrothermal_vent.flags = {"placeable-neutral"}
hydrothermal_vent.category = "basic-fluid"
hydrothermal_vent.subgroup = "mineable-fluids"
hydrothermal_vent.order = "a-e[hydrothermal-slurry]"
hydrothermal_vent.infinite = true
hydrothermal_vent.highlight = true
hydrothermal_vent.minimum = 60000
hydrothermal_vent.normal = 300000
hydrothermal_vent.infinite_depletion_amount = 40
hydrothermal_vent.resource_patch_search_radius = 12

hydrothermal_vent.minable = {
  mining_time = 1,
  results = {
    {
      type = "fluid",
      name = "hydrothermal-slurry",
      amount = 20
    }
  }
}

hydrothermal_vent.map_color = {r = 0.20, g = 0.40, b = 0.35}
hydrothermal_vent.mining_visualisation_tint = {r = 0.20, g = 0.40, b = 0.35}

hydrothermal_vent.autoplace = resource_autoplace.resource_autoplace_settings{
  name = "hydrothermal-slurry-vent",
  order = "c",
  base_density = 8.2,
  base_spots_per_km2 = 1.8,
  has_starting_area_placement = false,
  random_probability = 1/48,     
  random_spot_size_minimum = 1,
  random_spot_size_maximum = 1,  
  regular_rq_factor_multiplier = 1
}

data:extend({hydrothermal_vent})