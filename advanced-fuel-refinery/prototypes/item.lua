-- Cleaned up: merged split data:extend blocks, added explicit weight to
-- advanced-fuel-refinery, and unified sequential order strings.
data:extend({
    {
        type = "item",
        name = "advanced-fuel-refinery",
        icon = "__advanced-fuel-refinery__/graphics/icons/fuel-refinery-icon.png",
        icon_size = 64,
        subgroup = "production-machine",
        order = "f[refining]-a[advanced-fuel-refinery]",
        place_result = "advanced-fuel-refinery",
        weight = 50 * kg,
        stack_size = 50
    },
    {
        type = "item",
        name = "propellant-canister",
        icon = "__advanced-fuel-refinery__/graphics/icons/propellant-canister.png",
        icon_size = 256,
        subgroup = "advanced-fuels",
        order = "a[adv-fuels]-01[propellant-canister]",
        weight = 2000,
        stack_size = 20
    },
    {
        type = "item",
        name = "thruster-fuel-propellant-canister",
        icon = "__advanced-fuel-refinery__/graphics/icons/thruster-fuel-propellant-canister.png",
        icon_size = 256,
        subgroup = "advanced-fuels",
        order = "a[adv-fuels]-02[thruster-fuel-propellant-canister]",
        weight = 10000,
        stack_size = 20
    },
    {
        type = "item",
        name = "thruster-oxidizer-propellant-canister",
        icon = "__advanced-fuel-refinery__/graphics/icons/thruster-oxidizer-propellant-canister.png",
        icon_size = 256,
        subgroup = "advanced-fuels",
        order = "a[adv-fuels]-03[thruster-oxidizer-propellant-canister]",
        weight = 10000,
        stack_size = 20
    },
    {
        type = "item",
        name = "lox-propellant-canister",
        icon = "__advanced-fuel-refinery__/graphics/icons/lox-propellant-canister.png",
        icon_size = 256,
        subgroup = "advanced-fuels",
        order = "a[adv-fuels]-04[lox]",
        weight = 10000,
        stack_size = 20
    },
    {
        type = "item",
        name = "liquid-hydrogen-propellant-canister",
        icon = "__advanced-fuel-refinery__/graphics/icons/liquid-hydrogen-propellant-canister.png",
        icon_size = 256,
        subgroup = "advanced-fuels",
        order = "a[adv-fuels]-05[hydrogen]",
        weight = 10000,
        stack_size = 20
    },
    {
        type = "item",
        name = "methalox-propellant-canister",
        icon = "__advanced-fuel-refinery__/graphics/icons/methalox-propellant-canister.png",
        icon_size = 256,
        subgroup = "advanced-fuels",
        order = "a[adv-fuels]-06[methalox-propellant-canister]",
        weight = 10000,
        stack_size = 20
    },
    {
    type = "item",
    name = "metallic-hydrogen-propellant-canister",
    icon = "__advanced-fuel-refinery__/graphics/icons/metallic-hydrogen-propellant-canister.png",
    icon_size = 256,
    subgroup = "advanced-fuels",
    order = "a[adv-fuels]-07[metallic-hydrogen-propellant-canister]",
    weight = 10000,
    stack_size = 20
  }
})
