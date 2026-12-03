data:extend({
  {
    type = "item-subgroup",
    name = "metallurgy-fluids",
    group = "fluids",
    order = "b[metallurgy-fluids]"
  }
})


data:extend({
  -- ==============================================================================
  -- MOLTEN FLUIDS
  -- ==============================================================================
  {
    type = "fluid",
    name = "molten-silicon",
    order = "a[molten]-01[molten-silicon]",
    default_temperature = 2500,
    base_color = {r = 0.25, g = 0.0, b = 0.05},
    flow_color = {r = 0.35, g = 0.0, b = 0.10},
    icon = "__advanced-metallurgy__/graphics/icons/molten-silicon.png",
    icon_size = 256,
	subgroup = "metallurgy-fluids",
	auto_barrel = false
  },
  {
    type = "fluid",
    name = "molten-glass",
    order = "a[molten]-02[molten-glass]",
    default_temperature = 2500,
    base_color = {r=0.9, g=1.0, b=0.9},
    flow_color = {r=0.9, g=1.0, b=0.9},
    icon = "__advanced-metallurgy__/graphics/icons/molten-glass.png",
    icon_size = 256, 
	subgroup = "metallurgy-fluids",
	auto_barrel = false
  },
  {
    type = "fluid",
    name = "molten-tungsten",
    order = "a[molten]-03[molten-tungsten]",
    default_temperature = 3400,
    base_color = {r = 1.0, g = 0.85, b = 0.4}, 
    flow_color = {r = 1.0, g = 0.95, b = 0.6}, 
    icon = "__advanced-metallurgy__/graphics/icons/molten-tungsten.png",
    icon_size = 256, 
	subgroup = "metallurgy-fluids",
    auto_barrel = false
  },
  {
    type = "fluid",
    name = "toxic-wastewater",
	default_temperature = 25,
    max_temperature = 100,
    base_color = {r = 0.45, g = 0.35, b = 0.15},
    flow_color = {r = 0.35, g = 0.25, b = 0.10},
    icon = "__advanced-metallurgy__/graphics/icons/toxic-wastewater.png",
    icon_size = 512,
	subgroup = "metallurgy-fluids",
    order = "b[byproduct]-01[toxic-wastewater]",
    auto_barrel = true
  },
  -- ==============================================================================
  -- STEAM & GAS FLUIDS (CASCADE)
  -- ==============================================================================
  {
    type = "fluid",
    name = "low-pressure-steam",
    default_temperature = 15,
    max_temperature = 165,
    gas_temperature = 165,
    heat_capacity = "300J",
    base_color = {r = 0.85, g = 0.90, b = 0.95, a = 1.0},
    flow_color = {r = 0.92, g = 0.96, b = 1.00, a = 1.0},
    icon = "__advanced-metallurgy__/graphics/icons/low-pressure-steam.png",
    icon_size = 256,
    subgroup = "metallurgy-fluids",
    order = "c[steam]-01[low-pressure-steam]",
    auto_barrel = false
  },
  {
    type = "fluid",
    name = "high-pressure-steam",
    default_temperature = 500,
    max_temperature = 500,
    gas_temperature = 500,
    heat_capacity = "300J",
    base_color = {r = 0.85, g = 0.90, b = 0.95, a = 1.0},
    flow_color = {r = 0.92, g = 0.96, b = 1.00, a = 1.0},
    icon = "__advanced-metallurgy__/graphics/icons/high-pressure-steam.png",
    icon_size = 256,
    subgroup = "metallurgy-fluids",
    order = "c[steam]-02[high-pressure-steam]",
    auto_barrel = false
  },
  {
    type = "fluid",
    name = "supercritical-steam",
    default_temperature = 500,
    max_temperature = 1000,
    gas_temperature = 500,
    heat_capacity = "500J",
    base_color = {r = 0.95, g = 0.82, b = 0.70, a = 1.0},
    flow_color = {r = 1.00, g = 0.88, b = 0.75, a = 1.0},
    icon = "__advanced-metallurgy__/graphics/icons/supercritical-steam.png",
    icon_size = 512,
    subgroup = "metallurgy-fluids",
    order = "c[steam]-03[supercritical-steam]",
    auto_barrel = false
  }
})