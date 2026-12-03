data:extend({
  {
    type = "item-subgroup",
    name = "afr-propellant-fluids",
    group = "fluids",
    order = "j[afr-propellant-fluids]"
  }
})

data:extend({
  {
    type = "fluid",
    name = "liquid-rocket-fuel",
    default_temperature = 25,
    max_temperature = 1000,
    base_color = {r = 0.85, g = 0.42, b = 0.15},
    flow_color = {r = 1.0, g = 0.72, b = 0.3},
    icon = "__space-age__/graphics/icons/fluid/thruster-fuel.png",
    icon_size = 64,
    subgroup = "afr-propellant-fluids",
    order = "a[propellant]-01[liquid-rocket-fuel]",
    auto_barrel = false
  },
  {
    type = "fluid",
    name = "WO3-oxidizer",
    default_temperature = 800,
    max_temperature = 1000,
    base_color = {r = 0.85, g = 0.75, b = 0.1}, 
    flow_color = {r = 1.0, g = 0.95, b = 0.4}, 
    icon = "__advanced-fuel-refinery__/graphics/icons/WO3-oxidizer.png",
    icon_size = 256, 
    subgroup = "afr-propellant-fluids",
    order = "a[propellant]-02[WO3-oxidizer]",
    auto_barrel = false
  },
  {
    type = "fluid",
    name = "reaction-mass",
    default_temperature = 15,
    max_temperature = 1000,
    heat_capacity = "1kJ",
    base_color = {r = 0.20, g = 0.65, b = 0.85},
    flow_color = {r = 0.40, g = 0.80, b = 1.00},
    icon = "__advanced-fuel-refinery__/graphics/icons/reaction-mass.png",
    icon_size = 256,
    subgroup = "afr-propellant-fluids",
    order = "a[propellant]-03[reaction-mass]",
    auto_barrel = false
  }
})