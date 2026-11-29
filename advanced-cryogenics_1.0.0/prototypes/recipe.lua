local ie_badge = {
  icon = "__advanced-cryogenics__/graphics/icons/industrial-explosives.png",
  icon_size = 256,
  scale = 0.07,
  shift = {-8, -8}
}

data:extend({
  -- Quantum Intermediates & Assembly
  {
    type = "recipe",
    name = "lithium-qubit-enclosure",
    categories = {"cybernetics"},
    enabled = false,
    energy_required = 4,
    ingredients = {
      {type = "item", name = "lithium-plate", amount = 2},
      {type = "item", name = "glass", amount = 5}
    },
    results = {
      {type = "item", name = "lithium-qubit-enclosure", amount = 1}
    },
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "quantum-processor",
    categories = {"cryogenics"},
    enabled = false,
    energy_required = 10,
    ingredients = {
      {type = "item", name = "holmium-etched-qubit-array", amount = 1},
      {type = "item", name = "lithium-qubit-enclosure", amount = 1},
      {type = "fluid", name = "fluoroketone-cold", amount = 100}
    },
    results = {
      {type = "item", name = "quantum-processor", amount = 1},
      {type = "fluid", name = "fluoroketone-hot", amount = 100, ignored_by_stats = 100}
    },
    main_product = "quantum-processor",
    allow_productivity = true
  },
  -- Ammonium-Nitrate Based Industrial Explosives
  {
    type = "recipe",
    name = "industrial-explosives",
    categories = {"chemistry"},
	hide_from_player_crafting = true,
    enabled = false,
    energy_required = 6,
    ingredients = {
      {type = "fluid", name = "ammonia", amount = 30},
      {type = "fluid", name = "nitric-acid", amount = 30},
      {type = "item", name = "carbon", amount = 1},
      {type = "item", name = "ammonium-chloride", amount = 2}
    },
    results = {
      {type = "item", name = "industrial-explosives", amount = 2}
    },
    main_product = "industrial-explosives",
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "artillery-shell-from-industrial-explosives",
    categories = {"chemistry"},
	hide_from_player_crafting = true,
    subgroup = "ammo",
    order = "d[artillery-shell]-b[industrial]",
    enabled = false,
    energy_required = 12,
	icons = {
      {icon = "__base__/graphics/icons/artillery-shell.png", icon_size = 64},
      ie_badge
    },
    ingredients = {
      {type = "item", name = "explosive-cannon-shell", amount = 2},
      {type = "item", name = "radar",                  amount = 1},
      {type = "item", name = "industrial-explosives",  amount = 2}
    },
    results = {
      {type = "item", name = "artillery-shell", amount = 1}
    },
    main_product = "artillery-shell",
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "rocket-from-industrial-explosives",
    categories = {"crafting"},
	hide_from_player_crafting = true,
    subgroup = "ammo",
    order = "b[rocket]-b[industrial]",
    enabled = false,
    energy_required = 4,
	icons = {
      {icon = "__base__/graphics/icons/rocket.png", icon_size = 64},
      ie_badge
    },
    ingredients = {
      {type = "item", name = "iron-plate",            amount = 3},
      {type = "item", name = "industrial-explosives", amount = 1}
    },
    results = {
      {type = "item", name = "rocket", amount = 2}
    },
    main_product = "rocket",
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "explosive-rocket-from-industrial-explosives",
    categories = {"crafting"},
	hide_from_player_crafting = true,
    subgroup = "ammo",
    order = "b[rocket]-d[explosive-industrial]",
    enabled = false,
    energy_required = 6,
	icons = {
      {icon = "__base__/graphics/icons/explosive-rocket.png", icon_size = 64},
      ie_badge
    },
    ingredients = {
      {type = "item", name = "rocket",                amount = 2},
      {type = "item", name = "industrial-explosives", amount = 1}
    },
    results = {
      {type = "item", name = "explosive-rocket", amount = 2}
    },
    main_product = "explosive-rocket",
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "land-mine-from-industrial-explosives",
    categories = {"crafting"},
	hide_from_player_crafting = true,
    subgroup = "defensive-structure",
    order = "f[land-mine]-b[industrial]",
    enabled = false,
    energy_required = 5,
	icons = {
      {icon = "__base__/graphics/icons/land-mine.png", icon_size = 64},
      ie_badge
    },
    ingredients = {
      {type = "item", name = "steel-plate",           amount = 2},
      {type = "item", name = "industrial-explosives", amount = 1}
    },
    results = {
      {type = "item", name = "land-mine", amount = 4}
    },
    main_product = "land-mine",
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "cluster-grenade-from-industrial-explosives",
    categories = {"crafting"},
	hide_from_player_crafting = true,
    subgroup = "capsule",
    order = "a[grenade]-b[cluster-industrial]",
    enabled = false,
    energy_required = 6,
	icons = {
      {icon = "__base__/graphics/icons/cluster-grenade.png", icon_size = 64},
      ie_badge
    },
    ingredients = {
      {type = "item", name = "grenade",               amount = 5},
      {type = "item", name = "steel-plate",           amount = 3},
      {type = "item", name = "industrial-explosives", amount = 1}
    },
    results = {
      {type = "item", name = "cluster-grenade", amount = 1}
    },
    main_product = "cluster-grenade",
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "cannon-shell-from-industrial-explosives",
    categories = {"crafting"},
	hide_from_player_crafting = true,
    subgroup = "ammo",
    order = "c[cannon-shell]-b[industrial]",
    enabled = false,
    energy_required = 6,
	icons = {
      {icon = "__base__/graphics/icons/cannon-shell.png", icon_size = 64},
      ie_badge
    },
    ingredients = {
      {type = "item", name = "steel-plate",           amount = 3},
      {type = "item", name = "plastic-bar",           amount = 2},
      {type = "item", name = "industrial-explosives", amount = 1}
    },
    results = {
      {type = "item", name = "cannon-shell", amount = 2}
    },
    main_product = "cannon-shell",
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "explosive-cannon-shell-from-industrial-explosives",
    categories = {"crafting"},
	hide_from_player_crafting = true,
    subgroup = "ammo",
    order = "c[cannon-shell]-d[explosive-industrial]",
    enabled = false,
    energy_required = 6,
	icons = {
      {icon = "__base__/graphics/icons/explosive-cannon-shell.png", icon_size = 64},
      ie_badge
    },
    ingredients = {
      {type = "item", name = "cannon-shell",          amount = 2},
      {type = "item", name = "plastic-bar",           amount = 2},
      {type = "item", name = "industrial-explosives", amount = 1}
    },
    results = {
      {type = "item", name = "explosive-cannon-shell", amount = 2}
    },
    main_product = "explosive-cannon-shell",
    allow_productivity = true
  },
  -- Deuterium & Girdler-Sulfide Processing
  {
    type = "recipe",
    name = "heavy-water-separation",
    categories = {"chemistry"},
    enabled = false,
    energy_required = 120,
    subgroup = "nuclear-gases",
    order = "d[deuterium]-a",
    ingredients = {
      {type = "fluid", name = "water", amount = 100}
    },
    results = {
      {type = "fluid", name = "heavy-water", amount = 1}
    },
    main_product = "heavy-water",
    allow_productivity = false
  },
  {
    type = "recipe",
    name = "deuterium-electrolysis",
    categories = {"electrolysis"},
    enabled = false,
    energy_required = 4,
    subgroup = "nuclear-gases",
    order = "d[deuterium]-b",
    ingredients = {
      {type = "fluid", name = "heavy-water", amount = 10}
    },
    results = {
      {type = "fluid", name = "deuterium-gas", amount = 20}
    },
    main_product = "deuterium-gas",
    allow_productivity = false
  },
  {
    type = "recipe",
    name = "girdler-sulfide-process",
    categories = {"cryogenics"},
    energy_required = 8.0,
    enabled = false,
    ingredients = {
      {type = "fluid", name = "water", amount = 100},
      {type = "fluid", name = "hydrogen-sulfide", amount = 50}
    },
    results = {
      {type = "fluid", name = "heavy-water", amount = 5},
      {type = "fluid", name = "hydrogen-sulfide", amount = 50, ignored_by_stats = 1},
      {type = "fluid", name = "water", amount = 95, ignored_by_stats = 1}
    },
    subgroup = "fluid-recipes",
    order = "b[fluid-chemistry]-g[girdler-sulfide]",
    main_product = "heavy-water",
    allow_productivity = false
  },

  -- Bottling & Unbottling
  {
    type = "recipe",
    name = "bottle-deuterium-gas",
    categories = {"crafting-with-fluid"},
    enabled = false,
    energy_required = 1,
    subgroup = "an-bottled-gases",
    order = "d[deuterium]-c",
    ingredients = {
      {type = "fluid", name = "deuterium-gas", amount = 100},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    },
    results = {
      {type = "item", name = "bottled-deuterium-gas", amount = 1}
    },
    main_product = "bottled-deuterium-gas",
    allow_productivity = false
  },
  {
    type = "recipe",
    name = "empty-bottled-deuterium-gas",
    categories = {"crafting-with-fluid"},
    enabled = false,
    energy_required = 0.5,
    subgroup = "nuclear-gases",
    order = "d[deuterium]-e",
    ingredients = {
      {type = "item", name = "bottled-deuterium-gas", amount = 1}
    },
    results = {
      {type = "fluid", name = "deuterium-gas", amount = 100},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    },
    main_product = "deuterium-gas",
    allow_productivity = false
  },
  {
    type = "recipe",
    name = "bottle-fluorine",
    categories = {"crafting-with-fluid"},
    enabled = false,
    energy_required = 1,
    ingredients = {
      {type = "fluid", name = "fluorine", amount = 1000},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    },
    results = {
      {type = "item", name = "bottled-fluorine", amount = 1}
    },
    main_product = "bottled-fluorine",
    allow_productivity = false
  },
  {
    type = "recipe",
    name = "empty-bottled-fluorine",
    categories = {"crafting-with-fluid"},
    enabled = false,
    energy_required = 0.2,
    ingredients = {
      {type = "item", name = "bottled-fluorine", amount = 1}
    },
    results = {
      {type = "fluid", name = "fluorine", amount = 1000},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    },
    main_product = "fluorine",
    allow_productivity = false
  },
  {
    type = "recipe",
    name = "bottle-liquid-nitrogen",
    categories = {"crafting-with-fluid"},
    order = "s-g[bottled-liquid-nitrogen]-a",
    enabled = false,
    hide_from_player_crafting = false,
    energy_required = 1,
    icon = "__advanced-cryogenics__/graphics/icons/liquid-nitrogen-steel-gas-bottle.png",
    icon_size = 256,
    ingredients = {
      {type = "fluid", name = "liquid-nitrogen", amount = 100},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    },
    results = {
      {type = "item", name = "liquid-nitrogen-steel-gas-bottle", amount = 1}
    },
    allow_productivity = false
  },
  {
    type = "recipe",
    name = "empty-bottled-liquid-nitrogen",
    categories = {"crafting-with-fluid"},
    order = "s-g[bottled-liquid-nitrogen]-b",
    enabled = false,
    hide_from_player_crafting = true,
    energy_required = 0.5,
    icon = "__advanced-cryogenics__/graphics/icons/empty-liquid-nitrogen-steel-gas-bottle.png",
    icon_size = 256,
    ingredients = {
      {type = "item", name = "liquid-nitrogen-steel-gas-bottle", amount = 1}
    },
    results = {
      {type = "fluid", name = "liquid-nitrogen", amount = 100},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    },
    allow_productivity = false,
    main_product = "liquid-nitrogen"
  },
  {
    type = "recipe",
    name = "bottle-chlorine-gas",
    categories = {"crafting-with-fluid"},
    order = "s-g[bottled-chlorine-gas]-a",
    enabled = false,
    hide_from_player_crafting = false,
    energy_required = 1,
    icon = "__advanced-cryogenics__/graphics/icons/chlorine-gas-steel-gas-bottle.png",
    icon_size = 256,
    ingredients = {
      {type = "fluid", name = "chlorine-gas", amount = 100},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    },
    results = {
      {type = "item", name = "chlorine-gas-steel-gas-bottle", amount = 1}
    },
    allow_productivity = false
  },
  {
    type = "recipe",
    name = "empty-bottled-chlorine-gas",
    categories = {"crafting-with-fluid"},
    order = "s-g[bottled-chlorine-gas]-b",
    enabled = false,
    hide_from_player_crafting = true,
    energy_required = 0.5,
    icon = "__advanced-cryogenics__/graphics/icons/empty-chlorine-gas-steel-gas-bottle.png",
    icon_size = 256,
    ingredients = {
      {type = "item", name = "chlorine-gas-steel-gas-bottle", amount = 1}
    },
    results = {
      {type = "fluid", name = "chlorine-gas", amount = 100},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    },
    allow_productivity = false,
    main_product = "chlorine-gas"
  },
  {
    type = "recipe",
    name = "bottle-hydrogen-chloride",
    categories = {"crafting-with-fluid"},
    order = "s-g[bottled-hydrogen-chloride]-a",
    enabled = false,
    hide_from_player_crafting = false,
    energy_required = 1,
    icon = "__advanced-cryogenics__/graphics/icons/hydrogen-chloride-steel-gas-bottle.png",
    icon_size = 256,
    ingredients = {
      {type = "fluid", name = "hydrogen-chloride", amount = 100},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    },
    results = {
      {type = "item", name = "hydrogen-chloride-steel-gas-bottle", amount = 1}
    },
    allow_productivity = false
  },
  {
    type = "recipe",
    name = "empty-bottled-hydrogen-chloride",
    categories = {"crafting-with-fluid"},
    order = "s-g[bottled-hydrogen-chloride]-b",
    enabled = false,
    hide_from_player_crafting = true,
    energy_required = 0.5,
    icon = "__advanced-cryogenics__/graphics/icons/empty-hydrogen-chloride-steel-gas-bottle.png",
    icon_size = 256,
    ingredients = {
      {type = "item", name = "hydrogen-chloride-steel-gas-bottle", amount = 1}
    },
    results = {
      {type = "fluid", name = "hydrogen-chloride", amount = 100},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    },
    allow_productivity = false,
    main_product = "hydrogen-chloride"
  },
  -- Nitrogen Cycle
  {
    type = "recipe",
    name = "nitrogen-liquefaction",
    categories = {"cryogenics"},
    energy_required = 1,
    enabled = false,
    auto_recycle = false,
    main_product = "liquid-nitrogen",
    subgroup = "fluid-recipes",
    order = "b[fluid-chemistry]-m[nitrogen-liquefaction]",
    ingredients = {
      {type = "fluid", name = "nitrogen", amount = 10}
    },
    results = {
      {type = "fluid", name = "liquid-nitrogen", amount = 1, temperature = -196}
    }
  },
  {
    type = "recipe",
    name = "liquid-nitrogen-vaporization",
    categories = {"cryogenics"},
    energy_required = 1.0,
    icon = "__advanced-cryogenics__/graphics/icons/liquid-nitrogen-vaporization.png",
    icon_size = 256,
    enabled = false,
    auto_recycle = false,
    main_product = "nitrogen",
    subgroup = "fluid-recipes",
    order = "b[fluid-chemistry]-m[nitrogen-vaporization]",
    ingredients = {
      {type = "fluid", name = "liquid-nitrogen", amount = 100}
    },
    results = {
      {type = "fluid", name = "nitrogen", amount = 1000, temperature = 25}
    }
  },

  -- Cryo Infrastructure & Storage
{
    type = "recipe",
    name = "advanced-cryogenic-industrial-storage-tank",
    categories = {"crafting"},
	subgroup = "energy-pipe-distribution",
    order = "b[pipe]-f[cryo-pipe]",
    enabled = false,
    energy_required = 8.0,
    ingredients = {
      {type = "item", name = "steel-plate", amount = 40},
      {type = "item", name = "tungsten-plate", amount = 30},
      {type = "item", name = "plastic-bar", amount = 20}
    },
    results = {
      {type = "item", name = "advanced-cryogenic-industrial-storage-tank", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "small-cryogenic-storage-tank",
    categories = {"crafting"},
	subgroup = "energy-pipe-distribution",
    order = "b[pipe]-g[cryo-pipe-underground]",
    enabled = false,
    energy_required = 2.0,
    ingredients = {
      {type = "item", name = "steel-plate", amount = 5},
      {type = "item", name = "tungsten-plate", amount = 4},
      {type = "item", name = "plastic-bar", amount = 2}
    },
    results = {
      {type = "item", name = "small-cryogenic-storage-tank", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "cryo-pipe",
    categories = {"crafting"},
    subgroup = "aquilo-processes",
    order = "h[cryo-pipe]-a",
    enabled = false,
    energy_required = 1,
    ingredients = {
      {type = "item", name = "pipe", amount = 1},
      {type = "item", name = "steel-plate", amount = 1},
      {type = "item", name = "plastic-bar", amount = 1}
    },
    results = {
      {type = "item", name = "cryo-pipe", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "cryo-underground-pipe",
    categories = {"crafting"},
    subgroup = "aquilo-processes",
    order = "h[cryo-pipe]-b",
    enabled = false,
    energy_required = 2,
    ingredients = {
      {type = "item", name = "pipe-to-ground", amount = 2},
      {type = "item", name = "steel-plate", amount = 2},
      {type = "item", name = "plastic-bar", amount = 2}
    },
    results = {
      {type = "item", name = "cryo-underground-pipe", amount = 2}
    }
  },
  {
    type = "recipe",
    name = "cryo-pump",
    categories = {"crafting"},
    subgroup = "aquilo-processes",
    order = "h[cryo-pipe]-c",
    enabled = false,
    energy_required = 2,
    ingredients = {
      {type = "item", name = "pump", amount = 1},
      {type = "item", name = "steel-plate", amount = 2},
      {type = "item", name = "plastic-bar", amount = 2}
    },
    results = {
      {type = "item", name = "cryo-pump", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "cryo-chest-warm",
    categories = {"crafting"},
    subgroup = "aquilo-processes",
    order = "i[cryo-preservation-chest]",
    enabled = false,
    energy_required = 5,
    ingredients = {
      {type = "item", name = "steel-chest", amount = 1},
      {type = "item", name = "cryo-pipe", amount = 4},
      {type = "item", name = "tungsten-plate", amount = 2}
    },
    results = {
      {type = "item", name = "cryo-chest-warm", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "advanced-heat-pipe",
    categories = {"crafting"},
    enabled = false,
    energy_required = 2,
    ingredients = {
      {type = "item", name = "heat-pipe", amount = 1},
      {type = "item", name = "tungsten-plate", amount = 2}
    },
    results = {
      {type = "item", name = "advanced-heat-pipe", amount = 1}
    }
  }
})

data:extend({
  -- =========================================================================
  -- 1. ELECTROLYSIS LOOP
  -- =========================================================================

  -- Water Splitting: 2 H2O -> 2 H2 + O2
  {
    type = "recipe",
    name = "water-electrolysis",
    categories = {"electrolysis"},
    subgroup = "aquilo-processes",
    order = "a[electrolysis]-a[water]",
    enabled = false,
    energy_required = 4,
    allow_productivity = false,
    ingredients = {
      {type = "fluid", name = "water", amount = 100}
    },
    results = {
      {type = "fluid", name = "hydrogen", amount = 100},
      {type = "fluid", name = "oxygen", amount = 50}
    },
    main_product = "hydrogen"
  },

  -- Ammonia Cracking: 2 NH3 -> N2 + 3 H2
  {
    type = "recipe",
    name = "ammonia-cracking",
    categories = {"electrolysis"},
    subgroup = "aquilo-processes",
    order = "a[electrolysis]-b[ammonia]",
    enabled = false,
    energy_required = 4,
    allow_productivity = false,
    ingredients = {
      {type = "fluid", name = "ammonia", amount = 100}
    },
    results = {
      {type = "fluid", name = "nitrogen", amount = 50},
      {type = "fluid", name = "hydrogen", amount = 150}
    },
    main_product = "hydrogen"
  },
  {
    type = "recipe",
    name = "platinum-mesh",
    categories = {"chemistry"},
    enabled = true,
    energy_required = 3,
    ingredients = {
      {type = "item", name = "platinum-plate", amount = 2},
      {type = "item", name = "holmium-wire", amount = 4}
    },
    results = {
      {type = "item", name = "platinum-mesh", amount = 2}
    },
    main_product = "platinum-mesh",
    subgroup = "iridium-processing",
    order = "e[platinum-mesh]",
    icon = "__advanced-cryogenics__/graphics/icons/platinum-mesh.png",
    icon_size = 256,
    allow_productivity = true,
    auto_recycle = false
  },

  -- =========================================================================
  -- 2. NITRIC ACID CHAIN (OSTWALD PROCESS)
  -- =========================================================================

  -- Step 1: Catalytic Ammonia Oxidation (4 NH3 + 5 O2 -> 4 NO + 6 H2O)
  {
    type = "recipe",
    name = "ostwald-ammonia-oxidation",
    categories = {"chemistry"},
    subgroup = "aquilo-processes",
    order = "b[ostwald]-a[oxidation]",
    enabled = false,
    energy_required = 5,
    allow_productivity = true,
    ingredients = {
      {type = "fluid", name = "ammonia", amount = 40},
      {type = "fluid", name = "oxygen", amount = 50},
      {type = "item",  name = "platinum-mesh", amount = 1}
    },
    results = {
      {type = "fluid", name = "nitric-oxide", amount = 40},
      {type = "fluid", name = "water", amount = 60},
      {type = "item",  name = "platinum-mesh", amount = 1, ignored_by_stats = 1}
    },
    main_product = "nitric-oxide"
  },

  -- Step 2: Nitric Acid Absorption
  {
    type = "recipe",
    name = "nitric-acid-absorption",
    categories = {"chemistry"},
    subgroup = "aquilo-processes",
    order = "b[ostwald]-b[absorption]",
    enabled = false,
    energy_required = 4,
    allow_productivity = true,
    ingredients = {
      {type = "fluid", name = "nitric-oxide", amount = 40},
      {type = "fluid", name = "water", amount = 40}
    },
    results = {
      {type = "fluid", name = "nitric-acid", amount = 40}
    },
    main_product = "nitric-acid"
  },

  -- =========================================================================
  -- 3. BRINE PROCESSING & FLINAK REAGENTS
  -- =========================================================================

  -- Halide Precipitation & Acid Stripping
  {
    type = "recipe",
    name = "halide-precipitation",
    categories = {"cryogenics"},
    subgroup = "aquilo-processes",
    order = "c[lithium]-a[precipitation]",
    enabled = false,
    energy_required = 5,
    allow_productivity = true,
    ingredients = {
      {type = "fluid", name = "lithium-brine", amount = 100},
      {type = "fluid", name = "nitric-acid", amount = 50}
    },
    results = {
      {type = "item",  name = "lithium", amount = 5},
      {type = "fluid", name = "hydrogen-chloride", amount = 40},
      {type = "fluid", name = "alkali-halide-fluid", amount = 60}
    },
    main_product = "lithium"
  },

  -- Freeze-Crystallization of Dry Alkali Salts
  {
    type = "recipe",
    name = "alkali-halide-crystallization",
    categories = {"cryogenics"},
    subgroup = "aquilo-processes",
    order = "c[lithium]-b[crystallization]",
    enabled = false,
    energy_required = 4,
    allow_productivity = true,
    ingredients = {
      {type = "fluid", name = "alkali-halide-fluid", amount = 60}
    },
    results = {
      {type = "item", name = "sodium-chloride", amount = 3},
      {type = "item", name = "potassium-chloride", amount = 3}
    },
    main_product = "potassium-chloride"
  },
  -- Primary Thorium Fluorination
  {
    type = "recipe",
    name = "lithium-thorium-fluoride-fluorination",
    categories = {"cryogenics"},
    subgroup = "aquilo-processes",
    order = "c[lithium]-b[lithium-thorium-salt]",
    enabled = false,
    energy_required = 8,
    allow_productivity = false,
    ingredients = {
      {type = "item",  name = "lithium",              amount = 4},
      {type = "item",  name = "thorium-tetrafluoride", amount = 2},
      {type = "fluid", name = "fluorine",             amount = 40}
    },
    results = {
      {type = "fluid", name = "flith-salt", amount = 50}
    },
    main_product = "flith-salt"
  },
  -- Ternary FLiNaK/FLiBe Fluorination
  {
	type = "recipe",
	name = "flinak-fluorination",
    categories = {"cryogenics"},
	subgroup = "aquilo-processes",
	order = "c[lithium]-c[flinak]",
	enabled = false,
	energy_required = 8,
	allow_productivity = false,
	ingredients = {
	  {type = "item",  name = "lithium",            amount = 4},
	  {type = "item",  name = "potassium-chloride", amount = 4},
	  {type = "item",  name = "sodium-chloride",    amount = 1},
	  {type = "fluid", name = "fluorine",           amount = 90}
	},
	results = {
	  {type = "fluid", name = "flinak-salt",        amount = 50},
	  {type = "fluid", name = "chlorine-gas",       amount = 50}
	},
	  main_product = "flinak-salt"
	},
	{
	type = "recipe",
	name = "flibe-fluorination",
    categories = {"cryogenics"},
	subgroup = "aquilo-processes",
	order = "c[lithium]-d[flibe]",
	enabled = false,
	energy_required = 8,
	allow_productivity = false,
	ingredients = {
	  {type = "item",  name = "lithium",        amount = 2},
	  {type = "item",  name = "beryllium-dust", amount = 1},
	  {type = "fluid", name = "fluorine",       amount = 40}
	},
	results = {
	  {type = "fluid", name = "flibe-salt",     amount = 50}
	},
	main_product = "flibe-salt"
  },
  {
    type = "recipe",
    name = "craft-flinak-thorium-fuel-pellets",
    categories = {"crafting-with-fluid"},
	subgroup = "an-thorium",
    order = "f[thorium]-a[pellets]",
    enabled = false,
    energy_required = 4,
    auto_recycle = false,
    allow_productivity = true,
    ingredients = {
	  {type = "item",  name = "thorium-232", amount = 4},
      {type = "fluid", name = "flinak-salt", amount = 50},
      {type = "item",  name = "carbon", amount = 2}
    },
    results = {
      {type = "item", name = "thorium-fuel-pellet", amount = 10}
    },
    main_product = "thorium-fuel-pellet"
  },
    {
    type = "recipe",
    name = "craft-flibe-thorium-fuel-pellets",
    categories = {"crafting-with-fluid"},
	subgroup = "an-thorium",
    order = "f[thorium]-a[pellets]",
    enabled = false,
    energy_required = 4,
    auto_recycle = false,
    allow_productivity = true,
    ingredients = {
	  {type = "item",  name = "thorium-232", amount = 4},
      {type = "fluid", name = "flibe-salt", amount = 25},
      {type = "item",  name = "carbon", amount = 2}
    },
    results = {
      {type = "item", name = "thorium-fuel-pellet", amount = 10}
    },
    main_product = "thorium-fuel-pellet"
  },
  {
    type = "recipe",
    name = "craft-thorium-fuel-rod",
    categories = {"crafting"},
	subgroup = "an-thorium",
    order = "f[thorium]-b[rods]",
    enabled = false,
    energy_required = 3,
    auto_recycle = false,
    allow_productivity = true,
    ingredients = {
      {type = "item", name = "thorium-fuel-pellet", amount = 2},
      {type = "item", name = "steel-plate",         amount = 1}
    },
    results = {
      {type = "item", name = "thorium-fuel-rod", amount = 1}
    },
    main_product = "thorium-fuel-rod"
  },
  {
    type = "recipe",
    name = "thorium-fuel-cell",
    categories = {"crafting-with-fluid"},
	subgroup = "an-thorium",
    order = "f[thorium]-c[cells]",
    enabled = false,
    energy_required = 6,
    auto_recycle = false,
    allow_productivity = true,
    ingredients = {
      {type = "item",  name = "thorium-fuel-rod",   amount = 5},
      {type = "item",  name = "tungsten-plate",     amount = 2},
      {type = "fluid", name = "fluoroketone-cold",  amount = 200}
    },
    results = {
      {type = "item",  name = "thorium-fuel-cell", amount = 1},
	  {type = "fluid", name = "fluoroketone-hot",  amount = 200, ignored_by_productivity = 200, ignored_by_stats = 200}    
	  },
    main_product = "thorium-fuel-cell"
  },
  {
  type = "recipe",
  name = "depleted-thorium-fuel-cell-reprocessing",
  categories = {"centrifuging"},
  subgroup = "an-raw-materials",
  order = "f[thorium]-e[reprocessing]",
  hide_from_player_crafting = true,
  enabled = false,
  energy_required = 30,
  auto_recycle = false,
  allow_productivity = true,
  ingredients = {
    {type = "item", name = "depleted-thorium-fuel-cell", amount = 1}
  },
  results = {
    {type = "item",  name = "uranium-233",         amount = 1, independent_probability = 0.35},
    {type = "fluid", name = "depleted-molten-salt", amount = 50},
    {type = "item",  name = "tungsten-plate",      amount = 1},
    {type = "item",  name = "steel-plate",         amount = 2}
  },
  main_product = "depleted-molten-salt"
  },
  {
  type = "recipe",
  name = "reprocess-depleted-molten-salt",
  categories = {"chemistry"},
  subgroup = "an-raw-materials",
  order = "f[thorium]-f[salt-scrub]",
  enabled = false,
  energy_required = 8,
  auto_recycle = false,
  allow_productivity = true,
  ingredients = {
      {type = "fluid", name = "depleted-molten-salt", amount = 50},
      {type = "fluid", name = "nitric-acid",          amount = 25}
    },
    results = {
      {type = "fluid", name = "flinak-salt",       amount = 45},
      {type = "item",  name = "actinide-tailings", amount = 2}
    },
    main_product = "flinak-salt"
  },
  {
        type = "recipe",
        name = "advanced-craft-fuel-pellets",
        enabled = false,
        auto_recycle = false,
        order = "a", 
        energy_required = 2,
        allow_productivity = true, 
        ingredients = {
            {type = "item", name = "uranium-233", amount = 1},
            {type = "item", name = "uranium-238", amount = 9},
            {type = "item", name = "iron-plate",  amount = 10},
            {type = "item", name = "carbon",      amount = 5}
        },
        results = {
            {type = "item", name = "uranium-fuel-pellet", amount = 40}
        }
  },
  {
    type = "recipe",
    name = "radiation-baffling-tile",
    categories = {"cryogenics", "crafting"},
    subgroup = "aquilo-processes",
    order = "d[hydrothermal]-c[baffling]",
    energy_required = 6,
    enabled = false,
    allow_productivity = true,
    ingredients = {
      {type = "item", name = "magnetite",      amount = 6},
      {type = "item", name = "tungsten-plate", amount = 2}
    },
    results = {
      {type = "item", name = "radiation-baffling-tile", amount = 2}
    },
    main_product = "radiation-baffling-tile"
  },
  -- Step 1: Shielded Target Cell Assembly
  {
  type = "recipe",
  name = "craft-thorium-target-cell",
  categories = {"crafting"},
  subgroup = "an-raw-materials",
  order = "f[thorium]-g[target-cell]",
  enabled = false,
  energy_required = 6,
  auto_recycle = false,
  allow_productivity = true,
  ingredients = {
    {type = "item", name = "thorium-232",            amount = 14},
    {type = "item", name = "radiation-baffling-tile", amount = 2},
    {type = "item", name = "tungsten-plate",         amount = 2}
  },
  results = {
    {type = "item", name = "thorium-target-cell", amount = 1}
  },
  main_product = "thorium-target-cell"
},

-- Step 2: Irradiated Target Reprocessing (Deterministic 100% U-233 yield, No Salt)
{
  type = "recipe",
  name = "reprocess-irradiated-thorium-target-cell",
  categories = {"centrifuging"},
  subgroup = "an-raw-materials",
  order = "f[thorium]-h[target-reprocessing]",
  hide_from_player_crafting = true,
  enabled = false,
  energy_required = 20,
  auto_recycle = false,
  allow_productivity = true,
  ingredients = {
    {type = "item", name = "irradiated-thorium-target-cell", amount = 1}
  },
  results = {
    {type = "item", name = "uranium-233",    amount = 4},
    {type = "item", name = "tungsten-plate", amount = 2}
  },
  main_product = "uranium-233"
  },
  {
    type = "recipe",
    name = "thorium-reduction",
    categories = {"arc-smelting"},
	subgroup = "an-raw-materials",
    order = "f[thorium]-g[reduction]",
    enabled = false,
    energy_required = 8,
    auto_recycle = false,
    allow_productivity = true,
    ingredients = {
      {type = "item",  name = "thorium-tetrafluoride", amount = 2},
      {type = "fluid", name = "smelting-plasma",             amount = 40}
    },
    results = {
      {type = "item",  name = "thorium-232", amount = 2},
      {type = "fluid", name = "fluorine",    amount = 10}
    },
    main_product = "thorium-232"
  },
  -- Acid Digest / Thorium Leaching
  {
    type = "recipe",
    name = "actinide-acid-digest",
    categories = {"chemistry"},
    subgroup = "aquilo-processes",
    order = "e[slurry]-b[acid-digest]",
    enabled = false,
    energy_required = 5,
    allow_productivity = true,
    ingredients = {
      {type = "item",  name = "actinide-tailings", amount = 12},
      {type = "fluid", name = "nitric-acid", amount = 50}
    },
    results = {
      {type = "fluid", name = "thorium-nitrate-solution", amount = 50}
    },
    main_product = "thorium-nitrate-solution"
  },

  -- Actinide Fluorination / TF4 Precipitation
  {
    type = "recipe",
    name = "thorium-fluorination",
    categories = {"cryogenics"},
    subgroup = "aquilo-processes",
    order = "e[slurry]-c[fluorination]",
    enabled = false,
    energy_required = 6,
    allow_productivity = false,
    ingredients = {
      {type = "fluid", name = "thorium-nitrate-solution", amount = 50},
      {type = "fluid", name = "fluorine", amount = 40}
    },
    results = {
      {type = "item",  name = "thorium-tetrafluoride", amount = 5},
      {type = "fluid", name = "nitric-acid", amount = 50}
    },
    main_product = "thorium-tetrafluoride"
  },
  
  -- =========================================================================
  -- 4. BYPRODUCT NEUTRALIZATION (SAL-AMMONIAC DUMPS)
  -- =========================================================================

  -- NH3 + HCl -> NH4Cl
  {
    type = "recipe",
    name = "ammonium-chloride-from-hydrogen-chloride",
    categories = {"chemistry"},
    subgroup = "aquilo-processes",
    order = "d[waste]-a[nh4cl-hcl]",
    enabled = false,
    energy_required = 2,
    allow_productivity = false,
    ingredients = {
      {type = "fluid", name = "ammonia", amount = 50},
      {type = "fluid", name = "hydrogen-chloride", amount = 50}
    },
    results = {
      {type = "item", name = "ammonium-chloride", amount = 2}
    },
    main_product = "ammonium-chloride"
  },

  -- 8 NH3 + 3 Cl2 -> 6 NH4Cl + N2
  {
    type = "recipe",
    name = "ammonium-chloride-from-chlorine",
    categories = {"chemistry"},
    subgroup = "aquilo-processes",
    order = "d[waste]-b[nh4cl-cl2]",
    enabled = false,
    energy_required = 3,
    allow_productivity = false,
    ingredients = {
      {type = "fluid", name = "ammonia", amount = 80},
      {type = "fluid", name = "chlorine-gas", amount = 30}
    },
    results = {
      {type = "item",  name = "ammonium-chloride", amount = 4},
      {type = "fluid", name = "nitrogen", amount = 10}
    },
    main_product = "ammonium-chloride"
  },

  -- =========================================================================
  -- 5. HYDROTHERMAL SLURRY & ACTINIDE LEACHING
  -- =========================================================================

  -- Centrifugal Mineral Beneficiation
  {
    type = "recipe",
    name = "hydrothermal-slurry-centrifuging",
    categories = {"centrifuging"},
    subgroup = "aquilo-processes",
    order = "e[slurry]-a[centrifuging]",
    enabled = false,
    energy_required = 8,
    allow_productivity = true,
    ingredients = {
      {type = "fluid", name = "hydrothermal-slurry", amount = 100}
    },
    results = {
      {type = "item", name = "magnetite", amount = 8},
      {
        type = "item",
        name = "trace-nickel",
        amount = 4,
        independent_probability = 0.25
      },
      {
        type = "item",
        name = "silica-precipitate",
        amount = 4,
        independent_probability = 0.20
      },
      {type = "item", name = "actinide-tailings", amount = 8}
    },
    main_product = "magnetite"
  },
  {
    type = "recipe",
    name = "silica-acid-washing",
    categories = {"chemistry"},
    subgroup = "aquilo-processes",
    order = "e[slurry]-d[silica-wash]",
    enabled = false,
    energy_required = 3,
    allow_productivity = true,
    ingredients = {
      {type = "item",  name = "silica-precipitate", amount = 2},
      {type = "fluid", name = "hydrogen-chloride",  amount = 20}
    },
    results = {
      {type = "item",  name = "silica", amount = 4},
      {type = "fluid", name = "water",  amount = 20}
    },
    main_product = "silica"
  },
  {
    type = "recipe",
    name = "hydrogen-chloride-synthesis",
    categories = {"chemistry"},
    subgroup = "aquilo-processes",
    order = "d[waste]-c[hcl-synthesis]",
    enabled = false,
    energy_required = 2,
    allow_productivity = false,
    ingredients = {
      {type = "fluid", name = "chlorine-gas", amount = 50},
      {type = "fluid", name = "hydrogen",     amount = 50}
    },
    results = {
      {type = "fluid", name = "hydrogen-chloride", amount = 100}
    },
    main_product = "hydrogen-chloride"
  },
  {
    type = "recipe",
    name = "silica-acid-washing",
    categories = {"chemistry"},
    subgroup = "aquilo-processes",
    order = "d[hydrothermal]-b[silica-wash]",
    enabled = false,
    energy_required = 3,
    allow_productivity = true,
    ingredients = {
      {type = "item",  name = "silica-precipitate", amount = 2},
      {type = "fluid", name = "hydrogen-chloride",  amount = 20}
    },
    results = {
      {type = "item",  name = "silica", amount = 4},
      {type = "fluid", name = "water",  amount = 20}
    },
    main_product = "silica"
  },
  {
    type = "recipe",
    name = "hydrogen-chloride-synthesis",
    categories = {"chemistry"},
    subgroup = "aquilo-processes",
    order = "c[lithium]-d[hcl-synthesis]",
    enabled = false,
    energy_required = 2,
    allow_productivity = false,
    ingredients = {
      {type = "fluid", name = "chlorine-gas", amount = 50},
      {type = "fluid", name = "hydrogen",     amount = 50}
    },
    results = {
      {type = "fluid", name = "hydrogen-chloride", amount = 100}
    },
    main_product = "hydrogen-chloride"
  },
  {
    type = "recipe",
    name = "plasma-molten-iron-magnetite",
    categories = {"arc-smelting"},
    subgroup = "fulgora-plasma",
    order = "b[arc-smelting]-a[molten-iron-magnetite]",
    enabled = false,
    energy_required = 3.2,
    allow_productivity = true,
    allow_decomposition = false,
    always_show_made_in = true,
    ingredients = {
      {type = "item",  name = "magnetite",       amount = 25},
      {type = "fluid", name = "smelting-plasma", amount = 25}
    },
    results = {
      {type = "fluid", name = "molten-iron", amount = 60}
    },
    main_product = "molten-iron"
  },
  {
    type = "recipe",
    name = "plasma-steel-magnetite",
    categories = {"arc-smelting"},
    subgroup = "fulgora-plasma",
    order = "b[arc-smelting]-c[steel-magnetite]",
    enabled = false,
    energy_required = 4.8,
    allow_productivity = true,
    allow_decomposition = false,
    always_show_made_in = true,
    ingredients = {
      {type = "item",  name = "magnetite",       amount = 20},
      {type = "item",  name = "carbon",          amount = 10},
      {type = "fluid", name = "smelting-plasma", amount = 30}
    },
    results = {
      {type = "item", name = "steel-plate", amount = 30}
    },
    main_product = "steel-plate"
  },
  {
    type = "recipe",
    name = "plasma-molten-nickel",
    categories = {"arc-smelting"},
    subgroup = "fulgora-plasma",
    order = "b[arc-smelting]-d[molten-nickel]",
    enabled = false,
    energy_required = 3.2,
    allow_productivity = true,
    allow_decomposition = false,
    always_show_made_in = true,
    ingredients = {
      {type = "item",  name = "trace-nickel",   amount = 20},
      {type = "fluid", name = "smelting-plasma", amount = 25}
    },
    results = {
      {type = "fluid", name = "molten-nickel", amount = 30}
    },
    main_product = "molten-nickel"
  },
  {
    type = "recipe",
    name = "invar-accelerator-rail",
    categories = {"metallurgy"},
    enabled = false,
    energy_required = 10,
    allow_productivity = true,
    ingredients = {
      {type = "item", name = "cryo-invar-plate", amount = 12},
      {type = "fluid", name = "molten-nickel", amount = 50},
      {type = "item", name = "superconductor", amount = 5}
    },
    results = {
      {type = "item", name = "invar-accelerator-rail", amount = 2}
    }
  },
  {
    type = "recipe",
    name = "conductive-sabot",
    categories = {"metallurgy"},
    subgroup = "ammo",
    order = "g[railgun-ammo]-a[sabot]",
    enabled = false,
    energy_required = 0.3,
    allow_productivity = true,
    ingredients = {
      {type = "item", name = "holmium-plate", amount = 1},
      {type = "fluid", name = "molten-nickel", amount = 10}
    },
    results = {
      {type = "item", name = "conductive-sabot", amount = 4}
    },
    main_product = "conductive-sabot"
  },
  {
    type = "recipe",
    name = "nuclear-railgun-ammo",
    categories = {"crafting"},
    subgroup = "ammo",
    order = "g[railgun-ammo]-c[nuclear-ammo]",
    enabled = false,
    hide_from_player_crafting = true,
    energy_required = 8,
    auto_recycle = false,
    allow_productivity = true,
    ingredients = {
      {type = "item", name = "railgun-dart",     amount = 1},
      {type = "item", name = "conductive-sabot", amount = 1},
      {type = "item", name = "uranium-233",      amount = 1},
      {type = "item", name = "beryllium-dust",   amount = 2}
    },
    results = {
      {type = "item", name = "nuclear-railgun-ammo", amount = 1}
    },
    main_product = "nuclear-railgun-ammo"
  },
  {
    type = "recipe",
    name = "antimatter-railgun-ammo",
    categories = {"crafting-with-fluid", "cryogenics"},
    subgroup = "ammo",
    order = "g[railgun-ammo]-d[antimatter-ammo]",
    enabled = false,
    hide_from_player_crafting = true,
    energy_required = 8,
    auto_recycle = false,
    allow_productivity = true,
    ingredients = {
      {type = "item",  name = "railgun-dart",     amount = 10},
      {type = "item",  name = "conductive-sabot", amount = 10},
      {type = "fluid", name = "antihydrogen",     amount = 2}
    },
    results = {
      {type = "item", name = "antimatter-railgun-ammo", amount = 10}
    },
    main_product = "antimatter-railgun-ammo"
  },
  {
    type = "recipe",
    name = "catalyst-mesh-plate",
    categories = {"metallurgy"},
    subgroup = "aquilo-processes",
    order = "d[hydrothermal]-e[catalyst-mesh]",
    enabled = false,
    energy_required = 4,
    allow_productivity = true,
    ingredients = {
      {type = "fluid", name = "molten-nickel", amount = 40}
    },
    results = {
      {type = "item", name = "nickel-mesh", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "cryo-invar-plate",
    categories = {"metallurgy"},
    subgroup = "aquilo-processes",
    order = "f[armor]-a[cryo-invar]",
    enabled = false,
    energy_required = 6,
    allow_productivity = true,
    ingredients = {
      {type = "item", name = "steel-plate", amount = 8},
      {type = "fluid", name = "molten-nickel", amount = 4}
    },
    results = {
      {type = "item", name = "cryo-invar-plate", amount = 1}
    }
  },

  -- 2. Iridium-Clad Plating (Final Assembly)
  {
    type = "recipe",
    name = "iridium-clad-plating",
    categories = {"metallurgy"},
    subgroup = "aquilo-processes",
    order = "f[armor]-b[iridium-clad]",
    enabled = false,
    energy_required = 8,
    allow_productivity = true,
    ingredients = {
      {type = "item", name = "cryo-invar-plate", amount = 1},
      {type = "item", name = "iridium-ingot", amount = 1}
    },
    results = {
      {type = "item", name = "iridium-clad-plating", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "iridium-clad-invar-hull",
    categories = {"metallurgy"},
    subgroup = "aquilo-processes",
    order = "f[armor]-c[iridium-hull]",
    enabled = false,
    energy_required = 8,
    allow_productivity = true,
    ingredients = {
      {type = "item", name = "iridium-clad-plating", amount = 5}
    },
    results = {
      {type = "item", name = "iridium-clad-invar-hull", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "spaceship-repair-bay",
	categories = {"crafting"},
	subgroup = "space-rocket",
    order = "c[repair-bay]",
    enabled = false, 
    energy_required = 5,
	allow_productivity = false,
    ingredients = {
      {type = "item", name = "steel-plate", amount = 30},
      {type = "item", name = "processing-unit", amount = 10},
	  {type = "item", name = "roboport", amount = 1},
	  {type = "item", name = "fiber-optic-cable", amount =50}
    },
    results = {
      {type = "item", name = "spaceship-repair-bay", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "nano-pulse-repair-pack",
    categories = {"cryogenics"},
    enabled = false, 
    energy_required = 5,
    ingredients = {
      {type = "item", name = "repair-pack", amount = 1},
      {type = "item", name = "beryllium-dust", amount = 5},
      {type = "item", name = "processing-unit", amount = 2},
      {type = "fluid", name = "liquid-nitrogen", amount = 25}
    },
    results = {
      {type = "item", name = "nano-pulse-repair-pack", amount = 1}
    }
  }
})

data:extend({
  {
    type = "recipe",
    name = "lithium-power-cell",
    categories = {"electromagnetics", "cryogenics"},
    subgroup = "aquilo-processes",
    order = "c[lithium]-e[power-cell]",
    enabled = false,
    energy_required = 8,
    allow_productivity = true,
    ingredients = {
      {type = "item", name = "lithium-plate",   amount = 4},
      {type = "item", name = "silicon-wafer",   amount = 4},
      {type = "item", name = "sodium-chloride", amount = 2},
      {type = "item", name = "steel-plate",     amount = 1}
    },
    results = {
      {type = "item", name = "lithium-power-cell", amount = 1}
    },
    main_product = "lithium-power-cell"
  },
  {
    type = "recipe",
    name = "recharge-lithium-power-cell",
    categories = {"electromagnetics", "crafting"},
    subgroup = "aquilo-processes",
    order = "c[lithium]-f[recharge]",
    enabled = false,
    energy_required = 10,
    allow_productivity = false,
    auto_recycle = false,
    ingredients = {
      {type = "item", name = "depleted-lithium-power-cell", amount = 1}
    },
    results = {
      {type = "item", name = "lithium-power-cell", amount = 1, independent_probability= 0.98}
    },
    main_product = "lithium-power-cell"
  }
})

data:extend({
{
    type = "recipe",
    name = "advanced-cryogenic-science-pack",
    icon = "__space-age__/graphics/icons/cryogenic-science-pack.png",
    icon_size = 64,
    categories = {"cryogenics"},
    subgroup = "science-pack",
    order = "k[cryogenic-science-pack]-b[orbital]",
    enabled = false,
    energy_required = 20,
    surface_conditions = {
      {property = "gravity", min = 0, max = 0}
    },
    ingredients = {
      {type = "item",  name = "quantum-processor",   amount = 1},
      {type = "item",  name = "thorium-fuel-pellet", amount = 10},
      {type = "item",  name = "lithium-power-cell",  amount = 2},
      {type = "item",  name = "cryo-invar-plate",    amount = 2},
      {type = "fluid", name = "liquid-nitrogen",     amount = 10}
    },
    results = {
      {type = "item",  name = "cryogenic-science-pack", amount = 10},
      {type = "fluid", name = "nitrogen", amount = 90, temperature = 25, ignored_by_productivity = 90, ignored_by_stats = 1}
    },
    main_product = "cryogenic-science-pack",
    allow_productivity = true
  }
})

data:extend({
  -- 1. Liquid Fluoride Thorium Reactor (6x6 Fluid Core)
  {
    type = "recipe",
    name = "liquid-fluoride-thorium-reactor",
    categories = {"cryogenics", "crafting"},
	subgroup = "energy",
	order = "f[nuclear-energy]-a[reactor]-b[liquid-fluoride-thorium-reactor]",
    enabled = false,
    energy_required = 30,
    auto_recycle = false,
    allow_productivity = false,
    ingredients = {
      {type = "item", name = "nuclear-reactor",         amount = 1},
      {type = "item", name = "tungsten-plate",          amount = 200},
      {type = "item", name = "radiation-baffling-tile", amount = 100},
      {type = "item", name = "superconductor",          amount = 100},
      {type = "item", name = "processing-unit",         amount = 100},
      {type = "item", name = "refined-concrete",        amount = 500}
    },
    results = {
      {type = "item", name = "liquid-fluoride-thorium-reactor", amount = 1}
    },
    main_product = "liquid-fluoride-thorium-reactor"
  },

  -- 2. Liquid Fluoride Burner Reactor (3x3 Companion Core)
  {
    type = "recipe",
    name = "liquid-fluoride-burner-reactor",
    categories = {"cryogenics", "crafting"},
    subgroup = "energy",
    order = "f[nuclear-energy]-a[reactor]-c[liquid-fluoride-burner-reactor]",
    enabled = false,
    energy_required = 20,
    auto_recycle = false,
    allow_productivity = false,
    ingredients = {
      {type = "item", name = "tungsten-plate",          amount = 100},
      {type = "item", name = "radiation-baffling-tile", amount = 50},
      {type = "item", name = "superconductor",          amount = 50},
      {type = "item", name = "processing-unit",         amount = 50},
      {type = "item", name = "refined-concrete",        amount = 250}
    },
    results = {
      {type = "item", name = "liquid-fluoride-burner-reactor", amount = 1}
    },
    main_product = "liquid-fluoride-burner-reactor"
  }
})

data:extend({
  {
    type = "recipe",
    name = "mining-explosives",
    categories = {"cryogenics", "chemistry"},
    subgroup = "terrain",
    order = "d[cliff-explosives]-b[mining-explosives]",
    enabled = false,
    energy_required = 8,
    allow_productivity = true,
    ingredients = {
      {type = "item", name = "industrial-explosives", amount = 4},
      {type = "item", name = "cryo-invar-plate",      amount = 1},
      {type = "item", name = "lithium-plate",         amount = 2},
      {type = "item", name = "advanced-circuit",      amount = 1}
    },
    results = {
      {type = "item", name = "mining-explosives", amount = 1}
    },
    main_product = "mining-explosives"
  }
})

data:extend({
  {
    type = "recipe",
    name = "strip-mining-charge",
    categories = {"crafting"},
    subgroup = "terrain",
    order = "d[cliff-explosives]-c[strip-mining-charge]",
    enabled = false,
    energy_required = 1,
    allow_productivity = false,
    ingredients = {
      {type = "item", name = "mining-explosives",  amount = 1},
      {type = "item", name = "strip-mining-detonator", amount = 1}
    },
    results = {
      {type = "item", name = "strip-mining-charge", amount = 4}
    },
    main_product = "strip-mining-charge"
  },
  {
    type = "recipe",
    name = "strip-mining-detonator",
    categories = {"crafting"},
    subgroup = "terrain",
    order = "d[cliff-explosives]-d[mining-detonator-remote]",
    enabled = false,
    energy_required = 5,
    allow_productivity = false,
    ingredients = {
      {type = "item", name = "iron-plate", amount = 2},
      {type = "item", name = "advanced-circuit", amount = 2}
    },
    results = {
  {type = "item", name = "strip-mining-detonator", amount = 1}
	},
	main_product = "strip-mining-detonator"
  }
})