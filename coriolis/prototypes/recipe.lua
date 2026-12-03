data:extend({
  {
    type = "recipe-category",
    name = "quantum-stabilization"
  }
})

local fluid_icons = {
  ["nitrogen"] = "nitrogen-gas.png",
  ["oxygen"] = "oxygen-gas.png",
  ["carbon-dioxide"] = "carbon-dioxide-gas.png",
  ["hydrogen"] = "hydrogen-gas.png",
  ["helium"] = "helium-gas.png",
  ["methane"] = "methane-gas.png",
  ["coriolis-atmosphere"] = "coriolis-atmosphere.png"
}

local planet_atmospheres = {
  {
    name = "nauvis",
    gravity = 10,
    gases = { ["nitrogen"] = 0.78, ["oxygen"] = 0.21, ["carbon-dioxide"] = 0.01 }
  },
  {
    name = "vulcanus",
    gravity = 40,
    gases = { ["carbon-dioxide"] = 0.65 }
  },
  {
    name = "gleba",
    gravity = 20,
    gases = { ["nitrogen"] = 0.70, ["carbon-dioxide"] = 0.20 }
  },
  {
    name = "fulgora",
    gravity = 8,
    gases = { ["nitrogen"] = 0.95 }
  },
  {
    name = "aquilo",
    gravity = 15,
    gases = { ["nitrogen"] = 0.94, ["methane"] = 0.06 }
  },
  {
    name = "coriolis",
    gravity = 50,
    gases = { ["coriolis-atmosphere"] = 0.49, ["hydrogen"] = 0.39, ["helium"] = 0.08, ["carbon-dioxide"] = 0.04 }
  }
}

for _, planet in ipairs(planet_atmospheres) do
  for fluid_name, percentage in pairs(planet.gases) do
    local crafting_time = 10 * (2 - (2 * percentage))
    if crafting_time < 0.5 then crafting_time = 0.5 end

    data:extend({
      {
        type = "recipe",
        name = "turbine-" .. fluid_name .. "-" .. planet.name,
        categories = {"atmospheric-condensation"},
        energy_required = crafting_time,
        enabled = false,
        main_product = fluid_name,
        subgroup = "atmospheric-gases",
        order = "a[atmospheric-turbine]-" .. planet.name .. "[" .. fluid_name .. "]",
        ingredients = {},
        results = {
          {type = "fluid", name = fluid_name, amount = 50}
        },
        icon = "__coriolis__/graphics/icons/" .. fluid_icons[fluid_name],
        icon_size = 256,
        always_show_made_in = true,
        allow_decomposition = false,
        hide_from_player_crafting = true,
        surface_conditions = {
          {
            property = "gravity",
            min = planet.gravity,
            max = planet.gravity
          }
        }
      }
    })
  end
end

data:extend({
  {
    type = "recipe",
    name = "atmospheric-turbine",
    categories = {"crafting"},
    enabled = false,
    main_product = "atmospheric-turbine",
    subgroup = "production-machine",
    order = "f[refining]-c[atmospheric-turbine]",
    ingredients = {
      {type = "item", name = "steel-plate", amount = 20},
      {type = "item", name = "electronic-circuit", amount = 15},
      {type = "item", name = "pipe", amount = 10}
    },
    results = {
      {type = "item", name = "atmospheric-turbine", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "electrolysis-plant",
    categories = {"electromagnetics"},
    enabled = false,
    energy_required = 5,
    main_product = "electrolysis-plant",
    subgroup = "production-machine",
    order = "f[refining]-b[electrolysis-plant]",
    ingredients = {
      {type = "item", name = "steel-plate", amount = 20},
      {type = "item", name = "advanced-circuit", amount = 10},
      {type = "item", name = "copper-cable", amount = 15},
      {type = "item", name = "supercapacitor", amount = 20},
      {type = "item", name = "refined-concrete", amount = 50}
    },
    results = {
      {type = "item", name = "electrolysis-plant", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "quantum-stabilizer",
    categories = {"electromagnetics"},
    enabled = false,
    energy_required = 20,
    main_product = "quantum-stabilizer",
    subgroup = "production-machine",
    order = "h[quantum]-b[quantum-stabilizer]",
    ingredients = {
      {type = "item", name = "tungsten-plate", amount = 150},
      {type = "item", name = "silicon-carbide", amount = 250},
      {type = "item", name = "magnetic-field-coil", amount = 200},
      {type = "item", name = "carbon-fiber", amount = 80},
      {type = "item", name = "fiber-optic-cable", amount = 240},
      {type = "item", name = "quantum-processor", amount = 120}
    },
    results = {
      {type = "item", name = "quantum-stabilizer", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "coriolis-regolith-foundation",
    categories = {"crafting"},
    energy_required = 2,
    enabled = false,
    subgroup = "space-platform-tiles",
    order = "b[concrete]-d[coriolis-foundation]",
    main_product = "coriolis-regolith-foundation",
    ingredients = {
      {type = "item", name = "regolith-refined-concrete", amount = 10},
      {type = "item", name = "beryllium-ingot", amount = 3}
    },
    results = {
      {type = "item", name = "coriolis-regolith-foundation", amount = 10}
    },
    requester_paste_multiplier = 4
  },
  {
    type = "recipe",
    name = "atmospheric-anchor",
    categories = {"crafting"},
    enabled = false,
    energy_required = 15,
    subgroup = "space-platform-tiles",
    order = "b[concrete]-e[coriolis-anchor]",
    main_product = "atmospheric-anchor",
    ingredients = {
      {type = "item", name = "cargo-landing-pad", amount = 1},
      {type = "item", name = "coriolis-regolith-foundation", amount = 234},
      {type = "item", name = "processing-unit", amount = 20}
    },
    results = {
      {type = "item", name = "atmospheric-anchor", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "water-electrolysis",
    categories = {"electrolysis"},
    enabled = false,
    energy_required = 4,
    main_product = "hydrogen",
    subgroup = "atmospheric-gases",
    order = "b[separation]-a[water-electrolysis]",
    ingredients = {
      {type = "fluid", name = "water", amount = 200}
    },
    results = {
      {type = "fluid", name = "hydrogen", amount = 2000},
      {type = "fluid", name = "oxygen", amount = 1000}
    },
    icon = "__coriolis__/graphics/icons/water-electrolysis.png",
    icon_size = 256
  },
  {
    type = "recipe",
    name = "cryogenic-separation",
    categories = {"cryogenics"},
	icon = "__coriolis__/graphics/icons/coriolis-cryogenic-separation.png",
	icon_size = 256,
    energy_required = 10,
    subgroup = "atmospheric-gases",
    order = "b[separation]-b[cryogenic-separation]",
    enabled = false,
    allow_productivity = false,
    main_product = "crude-helium",
    ingredients = {
      {type = "fluid", name = "coriolis-atmosphere", amount = 100}
    },
    results = {
      {type = "fluid", name = "hydrogen", amount = 50},
      {type = "fluid", name = "crude-helium", amount = 30},
      {type = "fluid", name = "trace-volatiles", amount = 50}
    }
  },
  {
    type = "recipe",
    name = "isotope-centrifuging",
    categories = {"centrifuging"},
    energy_required = 8,
    subgroup = "atmospheric-gases",
    order = "b[separation]-c[isotope-centrifuging]",
    enabled = false,
    allow_productivity = false,
    main_product = "helium-3-gas",
    ingredients = {
      {type = "fluid", name = "crude-helium", amount = 100}
    },
    results = {
      {type = "fluid", name = "helium-3-gas", amount = 10},
      {type = "fluid", name = "helium", amount = 90}
    }
  },
  {
    type = "recipe",
    name = "trace-volatiles-fractionation",
    categories = {"cryogenics"},
    energy_required = 5.0,
    icon = "__coriolis__/graphics/icons/trace-volatiles.png",
    icon_size = 256,
    enabled = false,
    main_product = "methane",
    subgroup = "atmospheric-gases",
    order = "b[separation]-d[trace-volatiles]",
    ingredients = {
      {type = "fluid", name = "trace-volatiles", amount = 150}
    },
    results = {
      {type = "fluid", name = "methane", amount = 90},
      {type = "fluid", name = "ammonia", amount = 30},
      {type = "fluid", name = "hydrogen-sulfide", amount = 30}
    }
  },
  {
    type = "recipe",
    name = "liquid-hydrogen",
    categories = {"cryogenics"},
    enabled = false,
    energy_required = 120,
    main_product = "liquid-hydrogen",
    subgroup = "atmospheric-gases",
    order = "c[phase-change]-a[liquid-hydrogen]",
    ingredients = {
      {type = "fluid", name = "hydrogen", amount = 1000}
    },
    results = {
      {type = "fluid", name = "liquid-hydrogen", amount = 100}
    }
  },
  {
    type = "recipe",
    name = "liquid-hydrogen-vaporization",
    categories = {"cryogenics"},
    energy_required = 1.0,
    icon = "__coriolis__/graphics/icons/liquid-hydrogen-vaporization.png",
    icon_size = 256,
    enabled = false,
    auto_recycle = false,
    main_product = "hydrogen",
    subgroup = "atmospheric-gases",
    order = "c[phase-change]-h[hydrogen-vaporization]",
    ingredients = {
      {type = "fluid", name = "liquid-hydrogen", amount = 100}
    },
    results = {
      {type = "fluid", name = "hydrogen", amount = 1000, temperature = 25}
    }
  },
{
    type = "recipe",
    name = "liquid-oxygen",
    categories = {"cryogenics"},
    enabled = false,
    energy_required = 120,
    main_product = "liquid-oxygen",
    subgroup = "atmospheric-gases",
    order = "c[phase-change]-a[liquid-oxygen]",
    ingredients = {
      {type = "fluid", name = "oxygen", amount = 1000}
    },
    results = {
      {type = "fluid", name = "liquid-oxygen", amount = 100}
    }
  },
  {
    type = "recipe",
    name = "liquid-oxygen-vaporization",
    categories = {"cryogenics"},
    energy_required = 1.0,
    icon = "__coriolis__/graphics/icons/liquid-oxygen-vaporization.png",
    icon_size = 256,
    enabled = false,
    auto_recycle = false,
    main_product = "oxygen",
    subgroup = "atmospheric-gases",
    order = "c[phase-change]-o[oxygen-vaporization]",
    ingredients = {
      {type = "fluid", name = "liquid-oxygen", amount = 100}
    },
    results = {
      {type = "fluid", name = "oxygen", amount = 1000, temperature = 25}
    }
  },
  {
    type = "recipe",
    name = "liquid-helium",
    categories = {"cryogenics"},
    enabled = false,
    energy_required = 120,
    main_product = "liquid-helium",
    subgroup = "atmospheric-gases",
    order = "c[phase-change]-b[liquid-helium]",
    ingredients = {
      {type = "fluid", name = "helium", amount = 1000}
    },
    results = {
      {type = "fluid", name = "liquid-helium", amount = 100}
    }
  },
  {
    type = "recipe",
    name = "superfluid-helium",
    categories = {"cryogenics"},
    enabled = false,
    energy_required = 120,
    main_product = "superfluid-helium",
    subgroup = "atmospheric-gases",
    order = "c[phase-change]-c[superfluid-helium]",
    ingredients = {
      {type = "fluid", name = "liquid-helium", amount = 1000}
    },
    results = {
      {type = "fluid", name = "superfluid-helium", amount = 100}
    }
  },
  {
    type = "recipe",
    name = "methane-liquefaction",
    categories = {"cryogenics"},
    energy_required = 10,
    enabled = false,
    auto_recycle = false,
    main_product = "liquid-methane",
    subgroup = "atmospheric-gases",
    order = "c[phase-change]-d[liquid-methane]",
    ingredients = {
      {type = "fluid", name = "methane", amount = 10}
    },
    results = {
      {type = "fluid", name = "liquid-methane", amount = 1, temperature = -165}
    }
  },
  {
    type = "recipe",
    name = "liquid-methane-vaporization",
    categories = {"cryogenics"},
    energy_required = 1.0,
    icon = "__coriolis__/graphics/icons/liquid-methane-vaporization.png",
    icon_size = 256,
    enabled = false,
    auto_recycle = false,
    main_product = "methane",
    subgroup = "atmospheric-gases",
    order = "c[phase-change]-e[methane-vaporization]",
    ingredients = {
      {type = "fluid", name = "liquid-methane", amount = 100}
    },
    results = {
      {type = "fluid", name = "methane", amount = 1000, temperature = 15}
    }
  },
  {
    type = "recipe",
    name = "methalox-synthesis",
    categories = {"cryogenics"},
    energy_required = 4.0,
    enabled = false,
    allow_productivity = false,
    main_product = "methalox",
    subgroup = "atmospheric-gases",
    order = "c[phase-change]-f[methalox]",
    ingredients = {
      {type = "fluid", name = "liquid-methane", amount = 50},
      {type = "fluid", name = "liquid-oxygen", amount = 50}
    },
    results = {
      {type = "fluid", name = "methalox", amount = 100, temperature = -165}
    }
  },
  {
    type = "recipe",
    name = "metallic-hydrogen",
    categories = {"quantum-stabilization"},
    enabled = false,
    energy_required = 180,
    main_product = "metallic-hydrogen",
    subgroup = "atmospheric-gases",
    order = "d[quantum]-a[metallic-hydrogen]",
    ingredients = {
      {type = "fluid", name = "liquid-hydrogen", amount = 1000},
      {type = "fluid", name = "superfluid-helium", amount = 500}
    },
    results = {
      {type = "fluid", name = "liquid-helium", amount = 1000},
      {type = "fluid", name = "metallic-hydrogen", amount = 100}
    }
  },
  {
    type = "recipe",
    name = "sabatier-reaction",
    categories = {"chemistry"},
    enabled = false,
    energy_required = 15,
    main_product = "water",
    subgroup = "fluid-recipes",
    order = "b[fluid-chemistry]-a[sabatier]",
    ingredients = {
      {type = "fluid", name = "hydrogen", amount = 160},
      {type = "fluid", name = "carbon-dioxide", amount = 40},
      {type = "item", name = "iron-plate", amount = 1}
    },
    results = {
      {type = "fluid", name = "water", amount = 100},
      {type = "fluid", name = "methane", amount = 60},
      {type = "item", name = "iron-plate", amount = 1, independent_probability = 0.8}
    }
  },
  {
    type = "recipe",
    name = "steam-methane-reforming",
    categories = {"chemistry"},
    energy_required = 4.0,
    enabled = false,
    main_product = "syngas",
    subgroup = "fluid-recipes",
    order = "b[fluid-chemistry]-b[smr]",
    ingredients = {
      {type = "fluid", name = "methane", amount = 40},
      {type = "fluid", name = "steam", amount = 40, minimum_temperature = 165}
    },
    results = {
      {type = "fluid", name = "syngas", amount = 80}
    }
  },
  {
    type = "recipe",
    name = "water-gas-shift",
    categories = {"chemistry"},
    energy_required = 2.0,
    enabled = false,
    main_product = "hydrogen",
    subgroup = "fluid-recipes",
    order = "b[fluid-chemistry]-c[wgs]",
    ingredients = {
      {type = "fluid", name = "syngas", amount = 40},
      {type = "fluid", name = "steam", amount = 20}
    },
    results = {
      {type = "fluid", name = "hydrogen", amount = 40},
      {type = "fluid", name = "carbon-dioxide", amount = 20}
    }
  },
  {
    type = "recipe",
    name = "methanol-synthesis",
    categories = {"cryogenics"},
    energy_required = 3.0,
    enabled = false,
    main_product = "methanol",
    subgroup = "fluid-recipes",
    order = "b[fluid-chemistry]-d[methanol]",
    ingredients = {
      {type = "fluid", name = "syngas", amount = 60}
    },
    results = {
      {type = "fluid", name = "methanol", amount = 30}
    }
  },
  {
    type = "recipe",
    name = "fischer-tropsch-condensation",
    categories = {"chemistry", "cryogenics"},
    energy_required = 6.0,
    icon = "__coriolis__/graphics/icons/fischer-tropsch-process.png",
    icon_size = 256,
    enabled = false,
    main_product = "lubricant",
    subgroup = "fluid-recipes",
    order = "b[fluid-chemistry]-e[fischer-tropsch]",
    ingredients = {
      {type = "fluid", name = "syngas", amount = 80},
      {type = "item", name = "platinum-mesh", amount = 1}
    },
    results = {
      {type = "fluid", name = "lubricant", amount = 30},
      {type = "fluid", name = "light-oil", amount = 30},
      {type = "fluid", name = "water", amount = 20},
      {type = "item", name = "platinum-mesh", amount = 1, independent_probability = 0.80}
    }
  },
  {
    type = "recipe",
    name = "methane-pyrolysis",
    categories = {"chemistry", "fuel-refining"},
    energy_required = 3.0,
    icon = "__coriolis__/graphics/icons/solid-fuel-from-methane.png",
    icon_size = 256,
    main_product = "solid-fuel",
    enabled = false,
    allow_productivity = true,
    subgroup = "fluid-recipes",
    order = "b[fluid-chemistry]-f[solid-fuel-methane]",
    ingredients = {
      {type = "fluid", name = "methane", amount = 40}
    },
    results = {
      {type = "item", name = "solid-fuel", amount = 1},
      {type = "fluid", name = "hydrogen", amount = 30}
    }
  },
  {
    type = "recipe",
    name = "methanol-to-plastic",
    categories = {"chemistry", "cryogenics"},
    energy_required = 5.0,
	icon = "__coriolis__/graphics/icons/methanol-to-plastic.png",
    icon_size = 128,
    enabled = false,
    main_product = "plastic-bar",
    subgroup = "raw-material",
    order = "g[plastic]-b[methanol]",
    ingredients = {
      {type = "fluid", name = "methanol", amount = 40},
      {type = "fluid", name = "water", amount = 10}
    },
    results = {
      {type = "item", name = "plastic-bar", amount = 3},
      {type = "fluid", name = "water", amount = 20}
    }
  },
  {
    type = "recipe",
    name = "bosch-syngas-reduction",
    categories = {"chemistry", "cryogenics"},
    energy_required = 4.0,
    icon = "__coriolis__/graphics/icons/bosch-syngas-reduction.png",
    icon_size = 256,
    enabled = false,
    allow_productivity = true,
    main_product = "carbon",
    subgroup = "fluid-recipes",
    order = "b[fluid-chemistry]-e2[bosch-carbon]",
    ingredients = {
      {type = "fluid", name = "syngas", amount = 60},
      {type = "item", name = "nickel-mesh", amount = 1}
    },
    results = {
      {type = "item", name = "carbon", amount = 3},
      {type = "fluid", name = "water", amount = 30},
      {type = "item", name = "nickel-mesh", amount = 1, independent_probability = 0.80}
    }
  },
  {
    type = "recipe",
    name = "arc-smelt-sulfur",
    categories = {"arc-smelting"},
    energy_required = 3.0,
    enabled = false,
    main_product = "sulfur",
    subgroup = "raw-material",
    order = "g[sulfur]-b[claus]",
    ingredients = {
      {type = "fluid", name = "hydrogen-sulfide", amount = 40}
    },
    results = {
      {type = "item", name = "sulfur", amount = 4},
      {type = "fluid", name = "hydrogen", amount = 20}
    }
  },
  {
    type = "recipe",
    name = "crush-oxide-asteroid",
    categories = {"crushing"},
    enabled = false,
    energy_required = 2,
    allow_productivity = false,
    subgroup = "nuclear-gases",
    order = "h[helium]-a[crush-oxide]",
    main_product = "helium-3-crystal",
    ingredients = {
      {type = "item", name = "oxide-asteroid-chunk", amount = 1}
    },
    results = {
      {type = "item", name = "helium-3-crystal", amount_min = 1, amount_max = 2, independent_probability = 0.03}
    }
  },
  {
    type = "recipe",
    name = "bottle-liquid-helium",
    subgroup = "an-bottled-gases",
    categories = {"crafting-with-fluid"},
    order = "i[coriolis]-02a[liquid-helium-fill]",
    enabled = false,
    hide_from_player_crafting = false,
    energy_required = 1,
    icon = "__coriolis__/graphics/icons/liquid-helium-steel-gas-bottle.png",
    icon_size = 256,
    ingredients = {
      {type = "fluid", name = "liquid-helium", amount = 100},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    },
    results = {
      {type = "item", name = "bottled-liquid-helium", amount = 1}
    },
    allow_productivity = false
  },
  {
    type = "recipe",
    name = "empty-bottled-liquid-helium",
    subgroup = "an-bottled-gases",
    categories = {"crafting-with-fluid"},
    order = "i[coriolis]-02b[liquid-helium-empty]",
    enabled = false,
    hide_from_player_crafting = true,
    energy_required = 0.5,
    icon = "__coriolis__/graphics/icons/empty-liquid-helium-steel-gas-bottle.png",
    icon_size = 256,
    ingredients = {
      {type = "item", name = "bottled-liquid-helium", amount = 1}
    },
    results = {
      {type = "fluid", name = "liquid-helium", amount = 100},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    },
    allow_productivity = false,
    main_product = "liquid-helium"
  },
  {
  type = "recipe",
  name = "helium-3-crystal-sublimation",
  categories = {"cryogenics"},
  enabled = false,
  energy_required = 4,
  ingredients = {
    {type = "item", name = "helium-3-crystal", amount = 2}
  },
  results = {
    {type = "fluid", name = "helium-3-gas", amount = 20},
    {type = "fluid", name = "helium",   amount = 50}
  },
  main_product = "helium-3-gas",
  subgroup = "nuclear-gases",
  order = "h[helium]-b[sublimate-crystal]",
  allow_productivity = true
  },
  -- {
    -- type = "recipe",
    -- name = "process-helium-3",
    -- categories = {"chemistry"},
    -- enabled = false,
    -- energy_required = 5,
    -- allow_productivity = false,
    -- subgroup = "nuclear-gases",
    -- order = "h[helium]-b[process-gas]",
    -- main_product = "helium-3-gas",
    -- ingredients = {
      -- {type = "item", name = "helium-3-crystal", amount = 10},
      -- {type = "fluid", name = "water", amount = 100}
    -- },
    -- results = {
      -- {type = "fluid", name = "helium-3-gas", amount = 500}
    -- }
  -- },
  {
    type = "recipe",
    name = "bottle-helium-3-gas",
    categories = {"crafting-with-fluid"},
    enabled = false,
    energy_required = 2,
    allow_productivity = false,
    main_product = "bottled-helium-3-gas",
    subgroup = "an-bottled-gases",
    order = "i[coriolis]-01a[helium-3-fill]",
    ingredients = {
      {type = "fluid", name = "helium-3-gas", amount = 100},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    },
    results = {
      {type = "item", name = "bottled-helium-3-gas", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "empty-bottled-helium-3-gas",
    categories = {"crafting-with-fluid"},
    enabled = false,
    energy_required = 2,
    allow_productivity = false,
    main_product = "helium-3-gas",
    subgroup = "an-bottled-gases",
    order = "i[coriolis]-01b[helium-3-empty]",
    ingredients = {
      {type = "item", name = "bottled-helium-3-gas", amount = 1}
    },
    results = {
      {type = "fluid", name = "helium-3-gas", amount = 100},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "bottle-liquid-hydrogen",
    categories = {"crafting-with-fluid"},
    enabled = false,
    energy_required = 2,
    allow_productivity = false,
    main_product = "liquid-hydrogen-steel-gas-bottle",
    subgroup = "an-bottled-gases",
    order = "i[coriolis]-03a[liquid-hydrogen-fill]",
    ingredients = {
      {type = "fluid", name = "liquid-hydrogen", amount = 100},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    },
    results = {
      {type = "item", name = "liquid-hydrogen-steel-gas-bottle", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "empty-bottled-liquid-hydrogen",
    categories = {"crafting-with-fluid"},
    enabled = false,
    energy_required = 2,
    allow_productivity = false,
    main_product = "liquid-hydrogen",
    subgroup = "an-bottled-gases",
    order = "i[coriolis]-03b[liquid-hydrogen-empty]",
    ingredients = {
      {type = "item", name = "liquid-hydrogen-steel-gas-bottle", amount = 1}
    },
    results = {
      {type = "fluid", name = "liquid-hydrogen", amount = 100},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "bottle-liquid-oxygen",
    categories = {"crafting-with-fluid"},
    enabled = false,
    energy_required = 2,
    allow_productivity = false,
    main_product = "liquid-oxygen-steel-gas-bottle",
    subgroup = "an-bottled-gases",
    order = "i[coriolis]-04a[liquid-oxygen-fill]",
    ingredients = {
      {type = "fluid", name = "liquid-oxygen", amount = 100},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    },
    results = {
      {type = "item", name = "liquid-oxygen-steel-gas-bottle", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "empty-bottled-liquid-oxygen",
    icon = "__coriolis__/graphics/icons/empty-liquid-oxygen-steel-gas-bottle.png",
    icon_size = 256,
    categories = {"crafting-with-fluid"},
    enabled = false,
    energy_required = 2,
    allow_productivity = false,
    main_product = "liquid-oxygen",
    subgroup = "an-bottled-gases",
    order = "i[coriolis]-04b[liquid-oxygen-empty]",
    ingredients = {
      {type = "item", name = "liquid-oxygen-steel-gas-bottle", amount = 1}
    },
    results = {
      {type = "fluid", name = "liquid-oxygen", amount = 100},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "bottle-metallic-hydrogen",
    categories = {"crafting-with-fluid"},
    enabled = false,
    hide_from_player_crafting = false,
    energy_required = 1,
    main_product = "bottled-metallic-hydrogen",
    subgroup = "an-bottled-gases",
    order = "i[coriolis]-06a[metallic-hydrogen-fill]",
    icon = "__coriolis__/graphics/icons/metallic-hydrogen-steel-gas-bottle.png",
    icon_size = 256,
    ingredients = {
      {type = "fluid", name = "metallic-hydrogen", amount = 100},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    },
    results = {
      {type = "item", name = "bottled-metallic-hydrogen", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "empty-bottled-metallic-hydrogen",
    categories = {"crafting-with-fluid"},
    enabled = false,
    hide_from_player_crafting = true,
    energy_required = 0.5,
    allow_productivity = false,
    main_product = "metallic-hydrogen",
    subgroup = "an-bottled-gases",
    order = "i[coriolis]-06b[metallic-hydrogen-empty]",
    icon = "__coriolis__/graphics/icons/empty-metallic-hydrogen-steel-gas-bottle.png",
    icon_size = 256,
    ingredients = {
      {type = "item", name = "bottled-metallic-hydrogen", amount = 1}
    },
    results = {
      {type = "fluid", name = "metallic-hydrogen", amount = 100},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "bottle-liquid-methane",
    categories = {"crafting-with-fluid"},
    enabled = false,
    hide_from_player_crafting = false,
    energy_required = 1,
    main_product = "liquid-methane-steel-gas-bottle",
    subgroup = "an-bottled-gases",
    order = "i[coriolis]-05a[liquid-methane-fill]",
    icon = "__coriolis__/graphics/icons/liquid-methane-steel-gas-bottle.png",
    icon_size = 256,
    ingredients = {
      {type = "fluid", name = "liquid-methane", amount = 100},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    },
    results = {
      {type = "item", name = "liquid-methane-steel-gas-bottle", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "empty-bottled-liquid-methane",
    categories = {"crafting-with-fluid"},
    enabled = false,
    hide_from_player_crafting = true,
    energy_required = 0.5,
    allow_productivity = false,
    main_product = "liquid-methane",
    subgroup = "an-bottled-gases",
    order = "i[coriolis]-05b[liquid-methane-empty]",
    icon = "__coriolis__/graphics/icons/empty-liquid-methane-steel-gas-bottle.png",
    icon_size = 256,
    ingredients = {
      {type = "item", name = "liquid-methane-steel-gas-bottle", amount = 1}
    },
    results = {
      {type = "fluid", name = "liquid-methane", amount = 100},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    }
  }
})