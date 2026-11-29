data:extend({
  {
    type = "item",
    name = "advanced-fuel-refinery",
    icon = "__advanced-fuel-refinery__/graphics/icons/fuel-refinery-icon.png",
    icon_size = 64,
    subgroup = "production-machine",
    order = "e-a",
    place_result = "advanced-fuel-refinery",
    stack_size = 50
  },
  {
    type = "item",
    name = "propellant-canister",
    icon = "__advanced-fuel-refinery__/graphics/icons/propellant-canister.png",
    icon_size = 256,
    subgroup = "advanced-fuels",
    order = "a[adv-fuels]-a[propellant-canister]",
    weight = 2000,
    stack_size = 20 
  },
  {
    type = "item",
    name = "thruster-fuel-propellant-canister",
    icon = "__advanced-fuel-refinery__/graphics/icons/thruster-fuel-propellant-canister.png",
    icon_size = 256,
    subgroup = "advanced-fuels",
    order = "a[adv-fuels]-b[thruster-fuel-propellant-canister]",
    weight = 10000,
    stack_size = 20 
  },
  {
    type = "item",
    name = "thruster-oxidizer-propellant-canister",
    icon = "__advanced-fuel-refinery__/graphics/icons/thruster-oxidizer-propellant-canister.png",
    icon_size = 256,
    subgroup = "advanced-fuels",
    order = "a[adv-fuels]-c[thruster-oxidizer-propellant-canister]",
    weight = 10000,
    stack_size = 20 
  },
    {
    type = "item",
    name = "methalox-propellant-canister",
    icon = "__advanced-fuel-refinery__/graphics/icons/methalox-propellant-canister.png",
    icon_size = 256,
    subgroup = "advanced-fuels",
    order = "d[adv-fuels]-f[methalox-propellant-canister]",
    weight = 10000,
    stack_size = 20 
  }
})

data:extend({
  {
    type = "item",
    name = "lox-propellant-canister",
    icon = "__advanced-fuel-refinery__/graphics/icons/lox-propellant-canister.png",
    icon_size = 256,
    subgroup = "advanced-fuels",
    order = "c[adv-fuels]-a[lox]",
    weight = 10000,
    stack_size = 20
  },
  {
    type = "item",
    name = "liquid-hydrogen-propellant-canister",
    icon = "__advanced-fuel-refinery__/graphics/icons/liquid-hydrogen-propellant-canister.png",
    icon_size = 256,
    subgroup = "advanced-fuels",
    order = "c[adv-fuels]-b[hydrogen]",
    weight = 10000,
    stack_size = 20
  }
})