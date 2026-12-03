data:extend({
  {
    type = "recipe-category",
    name = "geothermal-cracking"
  },

  -- ==========================================================================
  -- 1. CRUSHING & SORTING
  -- ==========================================================================
  {
    type = "recipe",
    name = "pegmatite-crushing-sorting",
    categories = {"crushing"}, 
    enabled = false,
    hide_from_player_crafting = true,
    energy_required = 3.5,
    ingredients = {
      {type = "item", name = "vitrified-pegmatite", amount = 3}
    },
    results = {
      {type = "item", name = "silica", amount = 40},
      {type = "item", name = "sand", amount = 20},
      {type = "item", name = "stone", amount = 10},
      {type = "item", name = "tungsten-ore", amount = 8, independent_probability = 0.20},                
      {type = "item", name = "iron-ore", amount = 8, independent_probability = 0.10},   
      {type = "item", name = "copper-ore", amount = 8, independent_probability = 0.05}
    },
    allow_productivity = true,
    icon = "__advanced-metallurgy__/graphics/icons/pegmatite-crushing.png",
    icon_size = 256
  },
  {
    type = "recipe",
    name = "coal-crushing",
    categories = {"crushing"}, 
    enabled = false,
    hide_from_player_crafting = true,
    energy_required = 1,
    ingredients = {
      {type = "item", name = "coal", amount = 2}
    },
    results = {
      {type = "item", name = "coal-dust", amount = 8}
    },
    allow_productivity = true
  },
  -- ==========================================================================
  -- CORE EXTRACTOR
  -- ==========================================================================
  {
    type = "recipe",
    name = "core-extractor",
    enabled = false,
    energy_required = 45,
    ingredients = {
      {type = "item", name = "silicon-carbide", amount = 80},
      {type = "item", name = "processing-unit", amount = 60},
      {type = "item", name = "electric-engine-unit", amount = 40},
      {type = "item", name = "industrial-ceramic-gear", amount = 20},
      {type = "item", name = "tungsten-plate", amount = 200}
    },
    results = {
      {type = "item", name = "core-extractor", amount = 1}
    }
  },
  -- ==========================================================================
  -- 2. ARC SMELTING (Arc Furnace)
  -- ==========================================================================
  {
    type = "recipe",
    name = "arc-lava-from-stone",
    categories = {"arc-smelting"}, 
    enabled = false,
    hide_from_player_crafting = true,
    energy_required = 5,
    ingredients = {
      {type = "item", name = "stone", amount = 300},
      {type = "item", name = "calcite", amount = 100}
    },
    results = {
      {type = "fluid", name = "lava", amount = 200}
    },
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "arc-molten-silicon",
    categories = {"arc-smelting"}, 
    enabled = false,
    hide_from_player_crafting = true,
    energy_required = 5,
    ingredients = {
      {type = "item", name = "silica", amount = 500},
      {type = "item", name = "coal", amount = 250}
    },
    results = {
      {type = "fluid", name = "molten-silicon", amount = 250}
    },
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "arc-molten-glass",
    categories = {"arc-smelting"}, 
    enabled = false,
    hide_from_player_crafting = true,
    energy_required = 5,
    ingredients = {
      {type = "item", name = "sand", amount = 400},
      {type = "item", name = "calcite", amount = 100}
    },
    results = {
      {type = "fluid", name = "molten-glass", amount = 300}
    },
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "arc-molten-tungsten",
    categories = {"arc-smelting"}, 
    enabled = false,
    hide_from_player_crafting = true,
    energy_required = 10,
    ingredients = {
      {type = "item", name = "tungsten-ore", amount = 500}
    },
    results = {
      {type = "fluid", name = "molten-tungsten", amount = 250}
    },
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "arc-tungsten-nanopowder",
    categories = {"arc-smelting"}, 
    enabled = false, 
    energy_required = 30,
    surface_conditions = {
      { property = "gravity", min = 0, max = 0 } 
    },
    ingredients = {
      {type = "item", name = "tungsten-oxide", amount = 10},
      {type = "item", name = "calcite", amount = 1}
    },
    results = {
      {type = "item", name = "tungsten-nanopowder", amount = 2},
      {type = "fluid", name = "supercritical-steam", amount = 200, temperature = 1000}
    },
    main_product = "tungsten-nanopowder",
    allow_productivity = true
  },

  -- ==========================================================================
  -- 3. LIQUEFACTION & MELTING (Foundry)
  -- ==========================================================================
  {
    type = "recipe",
    name = "silica-liquefaction-melting",
    categories = {"metallurgy"}, 
    enabled = false,
    hide_from_player_crafting = true,
    energy_required = 2.0,
    ingredients = {
      {type = "item", name = "silica", amount = 24},
      {type = "fluid", name = "lava", amount = 100}
    },
    results = {
      {type = "fluid", name = "molten-silicon", amount = 20}
    },
    allow_productivity = true,
    main_product = "molten-silicon"
  },
  {
    type = "recipe",
    name = "sand-liquefaction-melting",
    categories = {"metallurgy"}, 
    enabled = false,
    hide_from_player_crafting = true,
    energy_required = 2.0,
    ingredients = {
      {type = "item", name = "sand", amount = 40},
      {type = "fluid", name = "lava", amount = 100}
    },
    results = {
      {type = "fluid", name = "molten-glass", amount = 30}
    },
    allow_productivity = true,
    main_product = "molten-glass"
  },
  {
    type = "recipe",
    name = "stone-re-liquefaction",
    categories = {"metallurgy"}, 
    enabled = false,
    hide_from_player_crafting = true,
    energy_required = 1.5,
    ingredients = {
      {type = "item", name = "stone", amount = 100},
      {type = "fluid", name = "lava", amount = 100}
    },
    results = {
      {type = "fluid", name = "lava", amount = 120}
    },
    allow_productivity = false,
    main_product = "lava",
    icon = "__advanced-metallurgy__/graphics/icons/stone-re-liquefaction.png",
    icon_size = 256
  },
  {
    type = "recipe",
    name = "quicklime-calcination",
    categories = {"smelting"}, 
    enabled = false,
    energy_required = 3.2,
    ingredients = {
      {type = "item", name = "calcite", amount = 5}
    },
    results = {
      {type = "item", name = "quicklime", amount = 3}
    },
    main_product = "quicklime",
    allow_productivity = true
  },

  -- ==========================================================================
  -- 4. CHEMISTRY & REFINING (Chemical Plants / Oil Processing)
  -- ==========================================================================
  {
    type = "recipe",
    name = "tungsten-oxide",
    categories = {"chemistry"}, 
    enabled = false,
    energy_required = 10,
    ingredients = {
      {type = "item", name = "tungsten-ore", amount = 10},
      {type = "fluid", name = "sulfuric-acid", amount = 10}
    },
    results = {
      {type = "item", name = "tungsten-oxide", amount = 50}
    }
  },
  {
    type = "recipe",
    name = "advanced-hydrocracking",
    categories = {"oil-processing"}, 
    enabled = false,
    energy_required = 8,
    ingredients = {
      {type = "fluid", name = "heavy-oil", amount = 50},
      {type = "fluid", name = "steam", amount = 50},
      {type = "item", name = "tungsten-oxide", amount = 5}
    },
    results = {
      {type = "item", name = "WO3-liquid-fuel", amount = 5},
      {type = "item", name = "tungsten-oxide", amount = 5, independent_probability = 0.75} 
    },
    main_product = "WO3-liquid-fuel",
    icon = "__advanced-metallurgy__/graphics/icons/liquid-fuel.png",
    icon_size = 256,
    subgroup = "fluid-recipes",
    order = "b[fluid-chemistry]-d[liquid-fuel]"
  },
  {
    type = "recipe",
    name = "acid-coal-liquefaction",
    categories = {"oil-processing"}, 
    enabled = false,
    energy_required = 10,
    ingredients = {
      {type = "item", name = "coal-dust", amount = 50},
      {type = "fluid", name = "sulfuric-acid", amount = 50},
    },
    results = {
      {type = "fluid", name = "heavy-oil", amount = 100},
      {type = "fluid", name = "toxic-wastewater", amount = 50}
    },
    main_product = "heavy-oil",
    icon = "__advanced-metallurgy__/graphics/icons/acid-coal-liquefaction.png",
    icon_size = 256,
    icon_mipmaps = 4,
    subgroup = "fluid-recipes",
    order = "b[fluid-chemistry]-e[acid-coal-liquefaction]",
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "wastewater-neutralization",
    categories = {"chemistry"}, 
    enabled = false,
    energy_required = 5,
    ingredients = {
      {type = "fluid", name = "toxic-wastewater", amount = 50},
      {type = "item", name = "quicklime", amount = 10}
    },
    results = {
      {type = "fluid", name = "water", amount = 50},
      {type = "item", name = "sulfur", amount = 5}
    },
    main_product = "water",
    subgroup = "fluid-recipes",
    order = "b[fluid-chemistry]-f[wastewater-neutralization]",
    allow_productivity = true
  },

  -- ==========================================================================
  -- 5. CASTING & INTERMEDIATES (Foundry)
  -- ==========================================================================
  {
    type = "recipe",
    name = "cast-purified-silicon",
    categories = {"metallurgy"}, 
    enabled = false,
    energy_required = 2,
    ingredients = {
      {type = "fluid", name = "molten-silicon", amount = 20},
      {type = "fluid", name = "water", amount = 20}
    },
    results = {
      {type = "item", name = "purified-silicon", amount = 20},
      {type = "fluid", name = "steam", amount = 200, temperature = 500}
    },
    main_product = "purified-silicon",
    allow_productivity = false,
    icon = "__advanced-metallurgy__/graphics/icons/purified-silicon.png",
    icon_size = 256
  },
  {
    type = "recipe",
    name = "cast-glass",
    categories = {"metallurgy"}, 
    enabled = false,
    energy_required = 1, 
    ingredients = {
      {type = "fluid", name = "molten-glass", amount = 10},
      {type = "fluid", name = "water", amount = 10}
    },
    results = {
      {type = "item", name = "glass", amount = 1},
      {type = "fluid", name = "steam", amount = 60, temperature = 500}
    },
    main_product = "glass",
    allow_productivity = false,
    icon = "__advanced-metallurgy__/graphics/icons/glass.png",
    icon_size = 256
  },
  {
    type = "recipe",
    name = "cast-silicon-carbide",
    categories = {"metallurgy"}, 
    enabled = false,
    energy_required = 1, 
    ingredients = {
      {type = "fluid", name = "molten-silicon", amount = 40},
      {type = "item", name = "carbon", amount = 20},
      {type = "fluid", name = "water", amount = 100}
    },
    results = {
      {type = "item", name = "silicon-carbide", amount = 20},
      {type = "fluid", name = "steam", amount = 100, temperature = 500}
    },
    main_product = "silicon-carbide",
    allow_productivity = false,
    icon = "__advanced-metallurgy__/graphics/icons/silicon-carbide.png",
    icon_size = 64
  },
  {
    type = "recipe",
    name = "cast-industrial-ceramic-gear",
    categories = {"metallurgy"}, 
    enabled = false,
    energy_required = 1, 
    ingredients = {
      {type = "fluid", name = "molten-glass", amount = 40},
      {type = "fluid", name = "water", amount = 100},
      {type = "item", name = "concrete", amount = 20}
    },
    results = {
      {type = "item", name = "industrial-ceramic-gear", amount = 20},
      {type = "fluid", name = "steam", amount = 100, temperature = 500}
    },
    main_product = "industrial-ceramic-gear",
    allow_productivity = false,
    icon = "__advanced-metallurgy__/graphics/icons/industrial-ceramic-gear.png",
    icon_size = 256
  },
  {
    type = "recipe",
    name = "cast-tungsten-plate",
    categories = {"metallurgy"}, 
    enabled = false,
    energy_required = 8,
    ingredients = {
      {type = "fluid", name = "molten-tungsten", amount = 400},
      {type = "fluid", name = "water", amount = 100}
    },
    results = {
      {type = "item", name = "tungsten-plate", amount = 20},
      {type = "fluid", name = "supercritical-steam", amount = 100, temperature = 500}
    },
    main_product = "tungsten-plate",
    allow_productivity = true
  },

  -- ==========================================================================
  -- 6. GEOTHERMAL PROCESSING
  -- ==========================================================================
  {
    type = "recipe",
    name = "geothermal-magma-catalysis",
    categories = {"geothermal-cracking"}, 
    enabled = true,
    hide_from_player_crafting = true,
    energy_required = 5,
    ingredients = {
      {type = "fluid", name = "lava", amount = 2000},
      {type = "fluid", name = "water", amount = 1440}
    },
    results = {
      {type = "fluid", name = "supercritical-steam", amount = 6000, temperature = 1000},
      {type = "item", name = "basaltic-slag", amount = 144},
      {type = "item", name = "vitrified-pegmatite", amount = 1, independent_probability = 0.05} 
    },
    main_product = "supercritical-steam",
    allow_productivity = false 
  },

  -- ==========================================================================
  -- 7. BUILDINGS & LOGISTICS
  -- ==========================================================================
  {
    type = "recipe",
    name = "arc-furnace",
    enabled = false,
    energy_required = 10,
    ingredients = {
      {type = "item", name = "tungsten-plate", amount = 20},
      {type = "item", name = "silicon-carbide", amount = 100},
      {type = "item", name = "processing-unit", amount = 20},
      {type = "item", name = "refined-concrete", amount = 50}
    },
    results = {
      {type = "item", name = "arc-furnace", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "geothermal-reactor",
    enabled = false,
    energy_required = 60,
    ingredients = {
      {type = "item", name = "silicon-carbide", amount = 500},
      {type = "item", name = "tungsten-plate", amount = 200},
      {type = "item", name = "industrial-ceramic-gear", amount = 50},
      {type = "item", name = "refined-concrete", amount = 500},
      {type = "item", name = "processing-unit", amount = 50},
    },
    results = {
      {type = "item", name = "geothermal-reactor", amount = 1}
    },
    main_product = "geothermal-reactor",
    allow_productivity = false,
    icon = "__advanced-metallurgy__/graphics/icons/geothermal-reactor-icon.png",
    icon_size = 256
  },
  {
    type = "recipe",
    name = "supercritical-steam-generator",
    enabled = false,
    energy_required = 5,
    ingredients = {
      {type = "item", name = "steam-turbine", amount = 1},
      {type = "item", name = "silicon-carbide", amount = 20},
      {type = "item", name = "tungsten-carbide", amount = 100},
      {type = "item", name = "processing-unit", amount = 10}
    },
    results = {
      {type = "item", name = "supercritical-steam-generator", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "basaltic-foundation",
    categories = {"metallurgy"}, 
    enabled = false,
    energy_required = 2,
    ingredients = {
      {type = "item", name = "basaltic-slag", amount = 40},
      {type = "item", name = "tungsten-carbide", amount = 20},
      {type = "item", name = "silicon-carbide", amount = 20}
    },
    results = {
      {type = "item", name = "basaltic-foundation", amount = 4}
    }
  },
  {
    type = "recipe",
    name = "sic-high-pressure-pipe",
    enabled = false,
    energy_required = 1,
    subgroup = "energy-pipe-distribution",
    order = "a[pipe]-c[sic-pipe]",
    ingredients = {
      {type = "item", name = "tungsten-plate", amount = 1},
      {type = "item", name = "silicon-carbide", amount = 1}
    },
    results = {
      {type = "item", name = "sic-high-pressure-pipe", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "sic-high-pressure-underground-pipe",
    enabled = false,
    energy_required = 2,
    subgroup = "energy-pipe-distribution",
    order = "a[pipe]-d[sic-underground]",
    ingredients = {
      {type = "item", name = "sic-high-pressure-pipe", amount = 10},
      {type = "item", name = "tungsten-plate", amount = 5}
    },
    results = {
      {type = "item", name = "sic-high-pressure-underground-pipe", amount = 2}
    }
  },
  {
    type = "recipe",
    name = "sic-high-pressure-storage-tank",
    enabled = false,
    energy_required = 3,
    ingredients = {
      {type = "item", name = "silicon-carbide", amount = 20},
      {type = "item", name = "tungsten-plate", amount = 5}
    },
    results = {
      {type = "item", name = "sic-high-pressure-storage-tank", amount = 1}
    }
  },

  -- ==========================================================================
  -- 8. MILITARY, ARMOR & WEAPONS
  -- ==========================================================================
  {
    type = "recipe",
    name = "heavy-machine-gun",
    enabled = false, 
    energy_required = 5,
    ingredients = {
      {type = "item", name = "submachine-gun", amount = 1},
      {type = "item", name = "tungsten-carbide", amount = 15},
      {type = "item", name = "iron-gear-wheel", amount = 20}
    },
    results = {
      {type = "item", name = "heavy-machine-gun", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "tungsten-carbide-rounds-magazine",
    enabled = false,
    categories = {"metallurgy"}, 
    energy_required = 10,
    ingredients = {
      {type = "item", name = "piercing-rounds-magazine", amount = 10},
      {type = "item", name = "tungsten-carbide", amount = 10}
    },
    results = {
      {type = "item", name = "tungsten-carbide-rounds-magazine", amount = 10}
    }
  },
  {
    type = "recipe",
    name = "tungsten-carbide-cannon-shell",
    enabled = false,
    categories = {"metallurgy"}, 
    energy_required = 12,
    ingredients = {
      {type = "item", name = "cannon-shell", amount = 1},
      {type = "item", name = "tungsten-carbide", amount = 2},
      {type = "item", name = "plastic-bar", amount = 2}
    },
    results = {
      {type = "item", name = "tungsten-carbide-cannon-shell", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "ablative-armor",
    enabled = false,
    categories = {"metallurgy"}, 
    energy_required = 10,
    allow_productivity = true,
    ingredients = {
      {type = "item", name = "tungsten-nanopowder", amount = 4},
      {type = "item", name = "silicon-carbide", amount = 10},
      {type = "fluid", name = "molten-glass", amount = 10},
    },
    results = {
      {type = "item", name = "ablative-armor", amount = 1},
    }
  },
  {
    type = "recipe",
    name = "spaceship-ablative-armor",
    always_show_made_in = true,
    categories = {"metallurgy"}, 
    energy_required = 10,
    enabled = false,
    allow_productivity = false,
    ingredients = {
      {type = "item", name = "stone-wall", amount = 1},
      {type = "item", name = "ablative-armor", amount = 10},
      {type = "item", name = "space-platform-foundation", amount = 1},
    },
    results = {
      {type = "item", name = "spaceship-ablative-armor", amount = 1},
    }
  },
  {
    type = "recipe",
    name = "ablative-armor-repair-pack",
    enabled = false,
    energy_required = 1,
    ingredients = {
      {type = "item", name = "repair-pack", amount = 8},
      {type = "item", name = "tungsten-nanopowder", amount = 4},
      {type = "item", name = "electronic-circuit", amount = 4}
    },
    results = {
      {type = "item", name = "ablative-armor-repair-pack", amount = 8}
    }
  },
  {
    type = "recipe",
    name = "personal-ablative-armor",
    enabled = false, 
    categories = {"metallurgy"}, 
    energy_required = 10,
    ingredients = {
      {type = "item", name = "ablative-armor", amount = 40},
      {type = "item", name = "tungsten-nanopowder", amount = 10},
      {type = "item", name = "concrete", amount = 20}
    },
    results = {
      {type = "item", name = "personal-ablative-armor", amount = 1}
    }
  },

  -- ==========================================================================
  -- 9. SCIENCE PACKS
  -- ==========================================================================
  {
    type = "recipe",
    name = "advanced-metallurgical-science",
    enabled = false, 
    categories = {"metallurgy"}, 
    energy_required = 60,
    surface_conditions = {
      { property = "gravity", min = 0, max = 0 } 
    },
    ingredients = {
      {type = "item", name = "tungsten-nanopowder", amount = 10},
      {type = "fluid", name = "supercritical-steam", amount = 20},
      {type = "item", name = "silicon-carbide", amount = 10}
    },
    results = {
      {type = "item", name = "metallurgic-science-pack", amount = 10}
    }
  }

})

data:extend({
  {
    type = "recipe",
    name = "tungsten-kinetic-accumulator",
    enabled = false,
    energy_required = 15,
    icon = "__advanced-metallurgy__/graphics/icons/tungsten-kinetic-accumulator.png",
    icon_size = 256,
	categories = {"crafting-with-fluid"}, 
    ingredients = {
      {type = "item", name = "silicon-carbide", amount = 4},
      {type = "item", name = "tungsten-plate", amount = 2},
      {type = "item", name = "industrial-ceramic-gear", amount = 12},
      {type = "fluid", name = "lubricant", amount = 20}
    },
    results = {
      {type = "item", name = "tungsten-kinetic-accumulator", amount = 1}
    }
  }
})

data:extend({
  {
    type = "recipe",
    name = "tungsten-solar-array",
    enabled = false,
    energy_required = 5,
    categories = {"crafting"}, 
	surface_conditions = {
      { property = "gravity", min = 0, max = 0 }
    },
    ingredients = {
      {type = "item", name = "solar-panel", amount = 1},
      {type = "item", name = "tungsten-oxide", amount = 4},
      {type = "item", name = "silicon-wafer", amount = 2},
      {type = "item", name = "glass", amount = 8} 
    },
    results = {
      {type = "item", name = "tungsten-solar-array", amount = 1}
    },
    main_product = "tungsten-solar-array"
  }
})

if data.raw["item"]["advanced-industrial-storage-tank"] then
  data:extend({
    {
      type = "recipe",
      name = "sic-advanced-industrial-storage-tank",
      enabled = false,
      energy_required = 5,
      ingredients = {
        {type = "item", name = "sic-high-pressure-storage-tank", amount = 4},
        {type = "item", name = "silicon-carbide", amount = 50},
	    {type = "item", name = "tungsten-plate", amount = 50},
        {type = "item", name = "concrete", amount = 50}
      },
      results = {
        {type = "item", name = "sic-advanced-industrial-storage-tank", amount = 1}
      }
    }
  })
end

data:extend({
  {
    type = "recipe",
    name = "craft-tungsten-clad-wafer",
    categories = {"metallurgy"}, 
    enabled = false, 
    energy_required = 8, 
    ingredients = {
      {type = "item", name = "spin-zero-diamond-substrate", amount = 1},
      {type = "item", name = "tungsten-nanopowder", amount = 5}
    },
    results = {
      {type = "item", name = "tungsten-clad-wafer", amount = 1}
    },
    allow_productivity = true,
    main_product = "tungsten-clad-wafer"
  }
})