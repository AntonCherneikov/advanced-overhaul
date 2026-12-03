data:extend({
  {
    type = "item-subgroup",
    name = "electromagnetism-fluids",
    group = "fluids",
    order = "d[electromagnetism-fluids]"
  }
})


data:extend({
  {
    type = "fluid",
    name = "raw-arc-plasma",
    default_temperature = 10000,
    max_temperature = 20000,
    heat_capacity = "10MJ",
    fuel_value = "10MJ",
    base_color = {r = 0.0, g = 1.0, b = 1.0},
    flow_color = {r = 0.2, g = 1.0, b = 1.0},
    icon = "__advanced-electromagnetism__/graphics/icons/raw-arc-plasma.png",
    icon_size = 128,
    icon_mipmaps = 4,
	subgroup = "electromagnetism-fluids",
    order = "a[plasma]-01[raw-arc-plasma]",
	auto_barrel = false
  },
  {
    type = "fluid",
    name = "effluent-pitch",
    default_temperature = 25,
    max_temperature = 350,
    heat_capacity = "0.1kJ",
    base_color = {r = 0.08, g = 0.07, b = 0.09},
    flow_color = {r = 0.15, g = 0.12, b = 0.14},
    icon = "__advanced-electromagnetism__/graphics/icons/effluent-pitch.png",
    icon_size = 256,
	subgroup = "electromagnetism-fluids",
    order = "b[byproduct]-01[effluent-pitch]",
	auto_barrel = true
  },
  {
    type = "fluid",
    name = "deposition-plasma",
    default_temperature = 25000,
    max_temperature = 500000,
    heat_capacity = "10MJ",
    fuel_value = "15MJ",
    base_color = {r = 0.75, g = 0.15, b = 0.85},
    flow_color = {r = 0.90, g = 0.35, b = 1.00},
    icon = "__advanced-electromagnetism__/graphics/icons/deposition-plasma.png",
    icon_size = 128,
    icon_mipmaps = 4,
	subgroup = "electromagnetism-fluids",
    order = "a[plasma]-02[deposition-plasma]",
	auto_barrel = false
  },
  {
    type = "fluid",
    name = "smelting-plasma",
    default_temperature = 50000,
    max_temperature = 1000000,
    heat_capacity = "10MJ",
    fuel_value = "25MJ",
    base_color = {r = 1.00, g = 0.25, b = 0.10},
    flow_color = {r = 1.00, g = 0.50, b = 0.20},
    icon = "__advanced-electromagnetism__/graphics/icons/smelting-plasma.png",
    icon_size = 128,
    icon_mipmaps = 4,
	subgroup = "electromagnetism-fluids",
    order = "a[plasma]-03[smelting-plasma]",
	auto_barrel = false
  }
})