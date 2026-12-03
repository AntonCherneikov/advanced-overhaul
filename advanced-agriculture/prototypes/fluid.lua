data:extend({
  {
    type = "item-subgroup",
    name = "agriculture-fluids",
    group = "fluids",
    order = "c[agriculture-fluids]"
  }
})

data:extend({
  -- Fluids
  {
    type = "fluid",
    name = "slipstack-emulsion",
    default_temperature = 25,
    max_temperature = 100,
    base_color = {r = 0.8, g = 0.9, b = 0.8},
    flow_color = {r = 0.8, g = 0.9, b = 0.8},
    icon = "__advanced-agriculture__/graphics/icons/slipstack-emulsion.png",
    icon_size = 256,
	subgroup = "agriculture-fluids",
    order = "a[bio]-01[slipstack-emulsion]", 
    auto_barrel = true
  },
  {
    type = "fluid",
    name = "jellynut-suspension",
    default_temperature = 25,
    max_temperature = 100,
	base_color = {r = 0.85, g = 0.95, b = 0.7},
	flow_color = {r = 0.70, g = 0.85, b = 0.5},
    icon = "__advanced-agriculture__/graphics/icons/jellynut-suspension.png",
    icon_size = 256,
	subgroup = "agriculture-fluids",
    order = "a[bio]-02[jellynut-suspension]", 
    auto_barrel = true
  },
  {
    type = "fluid",
    name = "yumako-slurry",
    default_temperature = 25,
    max_temperature = 100,
	base_color = {r = 1.0, g = 0.65, b = 0.35},
    flow_color = {r = 0.9, g = 0.5, b = 0.2},
    icon = "__advanced-agriculture__/graphics/icons/yumako-slurry.png",
    icon_size = 256,
	subgroup = "agriculture-fluids",
    order = "a[bio]-03[yumako-slurry]", 
    auto_barrel = true
  },
  {
    type = "fluid",
    name = "nutrient-gel",
    default_temperature = 25,
    max_temperature = 100,
	base_color = {r = 0.93, g = 0.91, b = 0.87, a = 0.9},
	flow_color = {r = 0.85, g = 0.83, b = 0.79, a = 0.9},
    icon = "__advanced-agriculture__/graphics/icons/nutrient-gel.png",
    icon_size = 256,
	subgroup = "agriculture-fluids",
    order = "a[bio]-04[nutrient-gel]", 
    auto_barrel = false
  },
  {
    type = "fluid",
    name = "bioculture",
    default_temperature = 25,
    max_temperature = 100,
	base_color = {r = 0.92, g = 0.70, b = 0.75, a = 0.6},
	flow_color = {r = 0.82, g = 0.55, b = 0.60, a = 0.6},
    icon = "__advanced-agriculture__/graphics/icons/gestational-bioculture.png",
    icon_size = 256,
	subgroup = "agriculture-fluids",
    order = "a[bio]-05[bioculture]",
	fuel_value = "1000kJ",
    auto_barrel = false
  },
  {
    type = "fluid",
    name = "spoiled-bioculture-gel",
    default_temperature = 25,
    max_temperature = 100,
	base_color = {r = 0.85, g = 0.75, b = 0.20, a = 0.85},
	flow_color = {r = 0.75, g = 0.65, b = 0.15, a = 0.85},
    icon = "__advanced-agriculture__/graphics/icons/spoiled-bioculture.png",
    icon_size = 256,
	subgroup = "agriculture-fluids",
    order = "a[bio]-06[spoiled-bioculture-gel]", 
    auto_barrel = false
  },
  {
    type = "fluid",
    name = "biomass",
    default_temperature = 25,
    max_temperature = 100,
	base_color = {r = 0.35, g = 0.05, b = 0.45, a = 0.9},
	flow_color = {r = 0.25, g = 0.02, b = 0.35, a = 0.9},
    icon = "__advanced-agriculture__/graphics/icons/biomass.png",
    icon_size = 256,
	subgroup = "agriculture-fluids",
    order = "a[bio]-07[biomass]", 
    auto_barrel = false
  },
  {
    type = "fluid",
    name = "bio-crude-oil",
    icon = "__advanced-agriculture__/graphics/icons/bio-crude-oil.png",
    icon_size = 256,
	subgroup = "agriculture-fluids",
    order = "a[bio]-08[bio-crude-oil]",
    auto_barrel = true,
    default_temperature = 25,
    max_temperature = 100,
    base_color = {r = 0.2, g = 0.3, b = 0.1}, 
    flow_color = {r = 0.1, g = 0.2, b = 0.05},
  }
})