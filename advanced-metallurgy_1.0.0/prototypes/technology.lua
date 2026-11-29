data:extend({

  -- ==============================================================================
  -- 1. ADVANCED METALLURGY CORE
  -- ==============================================================================
  {
    type = "technology",
    name = "advanced-metallurgy-tech",
    title = "Advanced Metallurgy: Extraction",
    icon = "__advanced-metallurgy__/graphics/icons/advanced-extraction-tech.png",
    icon_size = 256,
    prerequisites = {"tungsten-carbide", "metallurgic-science-pack"}, 
    effects = {
      {type = "unlock-recipe", recipe = "core-extractor"},
      {type = "unlock-recipe", recipe = "stone-re-liquefaction"},
      {type = "unlock-recipe", recipe = "silica-liquefaction-melting"},
      {type = "unlock-recipe", recipe = "sand-liquefaction-melting"},
      {type = "unlock-recipe", recipe = "pegmatite-crushing-sorting"}
    },
    unit = {
      count = 600,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"metallurgic-science-pack", 1}
      },
      time = 60
    },
    order = "c-a-1",
    enabled = false,              
    visible_when_disabled = false  
  },
  {
    type = "technology",
    name = "advanced-metallurgy-casting",
    title = "Advanced Metallurgy: Casting",
    icon = "__advanced-metallurgy__/graphics/icons/advanced-casting-tech.png", 
    icon_size = 256,
    prerequisites = {"advanced-metallurgy-tech"}, 
    effects = {
      {type = "unlock-recipe", recipe = "cast-glass"},
      {type = "unlock-recipe", recipe = "cast-purified-silicon"},
      {type = "unlock-recipe", recipe = "cast-silicon-carbide"},
      {type = "unlock-recipe", recipe = "cast-industrial-ceramic-gear"}
    },
    unit = {
      count = 1000,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"metallurgic-science-pack", 1}
      },
      time = 60
    },
    order = "c-a-2",
    enabled = true,              
    visible_when_disabled = false  
  },
  {
    type = "technology",
    name = "arc-furnace-tech",
    icon = "__advanced-metallurgy__/graphics/icons/arc-furnace-icon.png",
    icon_size = 64,
    prerequisites = {"advanced-geothermal-power", "metallurgic-science-pack"},
    effects = {
      {type = "unlock-recipe", recipe = "arc-furnace"},
      {type = "unlock-recipe", recipe = "arc-lava-from-stone"},
      {type = "unlock-recipe", recipe = "arc-molten-silicon"},
      {type = "unlock-recipe", recipe = "arc-molten-glass"},
      {type = "unlock-recipe", recipe = "arc-molten-tungsten"},
      {type = "unlock-recipe", recipe = "cast-tungsten-plate"},
      {type = "unlock-recipe", recipe = "tungsten-oxide"},
      {type = "unlock-recipe", recipe = "advanced-metallurgical-science"},
      {type = "unlock-recipe", recipe = "arc-tungsten-nanopowder"}
    },
    unit = {
      count = 1000, 
      ingredients = {
        {"automation-science-pack", 1}, 
        {"logistic-science-pack", 1}, 
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},    
        {"metallurgic-science-pack", 1}
      }, 
      time = 30 
    },
    order = "g-r4c"
  },

  -- ==============================================================================
  -- 2. ENERGY & POWER
  -- ==============================================================================
  {
    type = "technology",
    name = "advanced-geothermal-power",
    title = "Advanced Geothermal Power",
    icon = "__advanced-metallurgy__/graphics/icons/geothermal-reactor-tech.png", 
    icon_size = 256,
    prerequisites = {"advanced-metallurgy-casting"}, 
    effects = {
      {type = "unlock-recipe", recipe = "geothermal-reactor"},
      {type = "unlock-recipe", recipe = "geothermal-magma-catalysis"},
      {type = "unlock-recipe", recipe = "basaltic-foundation"},   
      {type = "unlock-recipe", recipe = "sic-high-pressure-pipe"},
      {type = "unlock-recipe", recipe = "sic-high-pressure-storage-tank"},
      {type = "unlock-recipe", recipe = "supercritical-steam-generator"},
      {type = "unlock-recipe", recipe = "sic-high-pressure-underground-pipe"},
      {type = "unlock-recipe", recipe = "sic-advanced-industrial-storage-tank"}
    },
    unit = {
      count = 1500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"metallurgic-science-pack", 1}
      },
      time = 60
    },
    order = "c-a-3",
    enabled = true,              
    visible_when_disabled = false  
  },
  {
    type = "technology",
    name = "advanced-energy-systems",
    icon = "__advanced-metallurgy__/graphics/entity/tungsten-kinetic-accumulator/tungsten-kinetic-accumulator.png",
    icon_size = 512,
    icon_mipmaps = 4,
    prerequisites = {"arc-furnace-tech"}, 
    effects = {
      {type = "unlock-recipe", recipe = "tungsten-kinetic-accumulator"},
      {type = "unlock-recipe", recipe = "tungsten-solar-array"}
    },
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"metallurgic-science-pack", 1}
      },
      time = 45
    },
    order = "c-a"
  },

  -- ==============================================================================
  -- 3. CHEMISTRY & REFINING
  -- ==============================================================================
  {
    type = "technology",
    name = "acid-catalyzed-coal-liquefaction",
    icon = "__advanced-metallurgy__/graphics/icons/acid-coal-liquefaction.png",
    icon_size = 256,
    icon_mipmaps = 4,
    prerequisites = {"calcite-processing", "advanced-metallurgy-tech"}, 
    effects = {
      {type = "unlock-recipe", recipe = "quicklime-calcination"},
      {type = "unlock-recipe", recipe = "coal-crushing"},
      {type = "unlock-recipe", recipe = "acid-coal-liquefaction"},
      {type = "unlock-recipe", recipe = "wastewater-neutralization"}
    },
    unit = {
      count = 200,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"metallurgic-science-pack", 1}
      },
      time = 30
    },
    order = "e-c-b"
  },
  {
    type = "technology",
    name = "advanced-hydrocracking-tech",
    title = "Advanced Hydrocracking",
    icon = "__advanced-metallurgy__/graphics/icons/liquid-fuel.png",
    icon_size = 256,
    prerequisites = {
      "advanced-oil-processing", 
      "acid-catalyzed-coal-liquefaction", 
      "arc-furnace-tech", 
      "coal-liquefaction"
    }, 
    effects = {
      {type = "unlock-recipe", recipe = "advanced-hydrocracking"}
    },
    unit = {
      count = 250,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"metallurgic-science-pack", 1}
      },
      time = 30
    },
    order = "c-a"
  },

  -- ==============================================================================
  -- 4. MILITARY & ARMOR
  -- ==============================================================================
  {
    type = "technology",
    name = "tungsten-carbide-rounds",
    icon = "__advanced-metallurgy__/graphics/icons/tungsten-carbide-magazine-rounds-tech.png", 
    icon_size = 256,
    icon_mipmaps = 4,
    effects = {
      {type = "unlock-recipe", recipe = "tungsten-carbide-rounds-magazine"},
      {type = "unlock-recipe", recipe = "heavy-machine-gun"}
    },
    prerequisites = {"military-4", "advanced-metallurgy-casting"}, 
    unit = {
      count = 250,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"military-science-pack", 1},
        {"chemical-science-pack", 1},
        {"metallurgic-science-pack", 2}
      },
      time = 60
    }
  },
  {
    type = "technology",
    name = "tungsten-carbide-shells",
    icon = "__advanced-metallurgy__/graphics/icons/tungsten-carbide-cannon-shell-tech.png", 
    icon_size = 256,
    icon_mipmaps = 4,
    effects = {
      {type = "unlock-recipe", recipe = "tungsten-carbide-cannon-shell"}
    },
    prerequisites = {"tungsten-carbide-rounds", "tank"}, 
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"military-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"metallurgic-science-pack", 2}
      },
      time = 60
    }
  },
  {
    type = "technology",
    name = "ablative-armor",
    icon = "__advanced-metallurgy__/graphics/icons/personal-ablative-armor.png",
    icon_size = 512,
    prerequisites = {"arc-furnace-tech", "tungsten-carbide-shells"},
    effects = {
      {type = "unlock-recipe", recipe = "spaceship-ablative-armor"},
      {type = "unlock-recipe", recipe = "ablative-armor"},
      {type = "unlock-recipe", recipe = "personal-ablative-armor"},  
      {type = "unlock-recipe", recipe = "ablative-armor-repair-pack"}
    },
    unit = {
      count = 200,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"military-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"metallurgic-science-pack", 1}
      },
      time = 60
    }
  },
  {
    type = "technology",
    name = "ablative-armor-optimization",
    title = "Ablative Armor Optimization",
    icon = "__advanced-metallurgy__/graphics/icons/ablative-armor-repair-pack.png",
    icon_size = 512,
    prerequisites = {"ablative-armor"},
    effects = {}, -- Purely script-driven effect!
    unit = {
      count = 1000,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"space-science-pack", 1},
        {"metallurgic-science-pack", 1}
      },
      time = 60
    },
    order = "c-a-3"
  },
  {
    type = "technology",
    name = "ablative-armor-deployment-1",
    localised_name = {"technology-name.ablative-armor-deployment-1"},
    localised_description = {"technology-description.ablative-armor-deployment-1"},
    icon = "__advanced-metallurgy__/graphics/icons/ablative-armor-repair-pack.png",
    icon_size = 512,
    prerequisites = {"ablative-armor-optimization"},
    effects = {}, 
    unit = {
      count = 1000,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"space-science-pack", 1},
        {"metallurgic-science-pack", 1},
        {"electromagnetic-science-pack", 1}
      },
      time = 60
    },
    order = "c-a-4"
  },
  {
    type = "technology",
    name = "ablative-armor-deployment-2",
    localised_name = {"technology-name.ablative-armor-deployment-2"},
    localised_description = {"technology-description.ablative-armor-deployment-2"},
    icon = "__advanced-metallurgy__/graphics/icons/ablative-armor-repair-pack.png",
    icon_size = 512,
    prerequisites = {"ablative-armor-deployment-1"},
    effects = {}, 
    unit = {
      count = 2500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"space-science-pack", 1},
        {"metallurgic-science-pack", 1},
        {"electromagnetic-science-pack", 1},
        {"promethium-science-pack", 1} 
      },
      time = 60
    },
    order = "c-a-5"
  }
})

if mods["advanced_industrial_storage_tank"] then
  if data.raw["technology"]["advanced-geothermal-power"] then  
    table.insert(data.raw["technology"]["advanced-geothermal-power"].effects, {
      type = "unlock-recipe",
      recipe = "sic-advanced-industrial-storage-tank"
    })
  end
end

data:extend({
  {
    type = "technology",
    name = "tungsten-clad-wafer",
    icon = "__advanced-metallurgy__/graphics/icons/tungsten-clad-wafer.png",
    icon_size = 256,
    prerequisites = {"spin-zero-diamond-wafer", "arc-furnace-tech"},
    effects = {
      {type = "unlock-recipe", recipe = "craft-tungsten-clad-wafer"}
    },
    unit = {
      count = 250,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"metallurgic-science-pack", 1}
      },
      time = 60
    },
    order = "c-c"
  }
})