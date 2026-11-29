data:extend({
  {
    type = "item",
    name = "atmospheric-turbine",
    icon = "__coriolis__/graphics/icons/atmospheric-turbine.png",
    icon_size = 64,
    subgroup = "production-machine",
    order = "x[atmospheric-turbine]",
    place_result = "atmospheric-turbine",
    stack_size = 50
  },
  {
    type = "item",
    name = "electrolysis-plant",
    icon = "__coriolis__/graphics/icons/electroylsis-plant.png",
    icon_size = 64,
    subgroup = "production-machine",
    order = "e[electrolysis-plant]",
    place_result = "electrolysis-plant",
    stack_size = 50
  },
  {
    type = "item",
    name = "atmospheric-anchor",
    icon = "__coriolis__/graphics/icons/atmospheric-anchor.png",
    icon_size = 256,
    subgroup = "space-platform", 
    order = "c[landfill]-d[space-platform-foundation]-a[atmospheric-anchor]",
    weight = 100 * 1000,
    place_result = "atmospheric-anchor",
    stack_size = 10
  },
  {
    type = "item",
    name = "helium-3-crystal",
    icon = "__coriolis__/graphics/icons/helium-3-crystal.png",
    icon_size = 256,
    subgroup = "raw-resource",
    order = "k[helium-3-crystal]",
    weight = 2000,
    stack_size = 50
  },
  {
    type = "item",
    name = "bottled-helium-3-gas",
    icon = "__coriolis__/graphics/icons/helium-3-steel-gas-bottle.png",
    icon_size = 256,
    subgroup = "an-bottled-gases",
    order = "h[helium-3-bottle]",
    weight = 1000,
    stack_size = 50
  },
  {
    type = "item",
    name = "bottled-liquid-helium",
    icon = "__coriolis__/graphics/icons/liquid-helium-steel-gas-bottle.png",
    icon_size = 256,
    subgroup = "an-bottled-gases",
    order = "h[liquid-helium]",
    weight = 2000,
    stack_size = 50
  },
  {
    type = "item",
    name = "quantum-stabilizer",
    icon = "__coriolis__/graphics/icons/quantum-stabilizer-icon.png",
    icon_size = 64,
    subgroup = "production-machine",
    order = "g[quantum-stabilizer]",
    place_result = "quantum-stabilizer",
    weight = 250000,
    stack_size = 10
  },
  {
    type = "item",
    name = "bottled-metallic-hydrogen",
    icon = "__coriolis__/graphics/icons/metallic-hydrogen-steel-gas-bottle.png",
    icon_size = 256, 
    subgroup = "an-bottled-gases",
    order = "m[metallic-hydrogen]",
    weight = 2000,
    stack_size = 50
  },
  {
    type = "item",
    name = "liquid-methane-steel-gas-bottle",
    icon = "__coriolis__/graphics/icons/liquid-methane-steel-gas-bottle.png",
    icon_size = 256,
    subgroup = "an-bottled-gases",
    order = "l[liquid-methane-bottle]",
    weight = 1000,
    stack_size = 50
  },
  {
    type = "item",
    name = "liquid-oxygen-steel-gas-bottle",
    icon = "__coriolis__/graphics/icons/liquid-oxygen-steel-gas-bottle.png",
    icon_size = 256,
    subgroup = "an-bottled-gases",
    order = "o[liquid-oxygen-bottle]",
    weight = 1000,
    stack_size = 50
  },
  {
    type = "item",
    name = "liquid-hydrogen-steel-gas-bottle",
    icon = "__coriolis__/graphics/icons/liquid-hydrogen-steel-gas-bottle.png",
    icon_size = 256,
    subgroup = "an-bottled-gases",
    order = "h[liquid-hydrogen-bottle]",
    weight = 1000,
    stack_size = 50
  }
})