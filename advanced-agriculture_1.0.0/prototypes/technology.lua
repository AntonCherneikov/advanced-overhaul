data:extend({ 
  -- ============================================================================
  -- TECHNOLOGIES
  -- ============================================================================
  {
    type = "technology",
    name = "slipstack-propagation",
    icon = "__advanced-agriculture__/graphics/icons/slipstack-research.png",
    icon_size = 256,
    prerequisites = {"agriculture"},
    effects = {
      { type = "unlock-recipe", recipe = "slipstack-emulsion-processing" },
      { type = "unlock-recipe", recipe = "silicate-bacteria" },
      { type = "unlock-recipe", recipe = "emulsion-to-nutrients" }
    },
    research_trigger = {
      type = "mine-entity",
      entities = {"slipstack"}
    }
  },
  {
    type = "technology",
    name = "silicate-stromatolite-processing",
    icon = "__advanced-agriculture__/graphics/icons/stone-stromatolite-icon.png",
    icon_size = 256,
    prerequisites = {"agriculture"},
    effects = {
      { type = "unlock-recipe", recipe = "process-silicate-frustule" }
    },
    research_trigger = {
      type = "mine-entity",
      entities = {"stone-stromatolite"}
    }
  },
  {
    type = "technology",
    name = "slipstack-frustule-crushing-and-sorting",
    icon = "__advanced-agriculture__/graphics/icons/silicate-frustules.png",
    icon_size = 64,
    icon_mipmaps = 4,
    prerequisites = {"agricultural-science-pack", "silicate-stromatolite-processing"},
    effects = {
      { type = "unlock-recipe", recipe = "crushing-silica" }
    },
    unit = {
      count = 250,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"agricultural-science-pack", 1}
      },
      time = 30
    }  
  },
  {
    type = "technology",
    name = "biological-containment",
    icon = "__advanced-agriculture__/graphics/icons/speciman-container.png",
    icon_size = 256,
    prerequisites = {"agricultural-science-pack", "slipstack-propagation", "slipstack-frustule-crushing-and-sorting"},
    effects = {
      { type = "unlock-recipe", recipe = "speciman-container" }
    },
    unit = {
      count = 250,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"agricultural-science-pack", 1}
      },
      time = 30
    }  
  },
  {
    type = "technology",
    name = "biological-refining-and-cultivating",
    icon = "__advanced-agriculture__/graphics/entity/biochemical-reactor/chemical-stager-icon-big.png",
    icon_size = 320,
    prerequisites = {"agricultural-science-pack", "flammables", "slipstack-propagation"},
    effects = {
      { type = "unlock-recipe", recipe = "biochemical-reactor"},
      { type = "unlock-recipe", recipe = "bioincubator"},
	  { type = "unlock-recipe", recipe = "advanced-agricultural-science-pack"}
    },
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"agricultural-science-pack", 1}
      },
      time = 30
    }
  },
  {
    type = "technology",
    name = "bioculture-processing",
    icon = "__advanced-agriculture__/graphics/icons/gestational-bioculture.png",
    icon_size = 256,
    prerequisites = {"agricultural-science-pack", "biological-containment"},
    effects = {
      {type = "unlock-recipe", recipe = "nutrient-gel"},
      {type = "unlock-recipe", recipe = "nutrient-gel-container"},
      {type = "unlock-recipe", recipe = "bioculture"},
      {type = "unlock-recipe", recipe = "spoiled-bioculture-container"}
    },
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"agricultural-science-pack", 1}
      },
      time = 30
    },
    order = "c-a"
  },
  {
    type = "technology",
    name = "biomass-gestation",
    icon = "__advanced-agriculture__/graphics/icons/biomass.png",
    icon_size = 256,
    prerequisites = {"bioculture-processing"},
    effects = {
      {type = "unlock-recipe", recipe = "gestational-bioculture-container"},
      {type = "unlock-recipe", recipe = "biomass-from-bioflux"},
      {type = "unlock-recipe", recipe = "biomass-from-emulsion"},
      {type = "unlock-recipe", recipe = "biomass-from-yumako"},
      {type = "unlock-recipe", recipe = "biomass-from-jelly"},
      {type = "unlock-recipe", recipe = "biomass-from-pentapod-egg-speciman-container"},
	  {type = "unlock-recipe", recipe = "biomass-container"}
    },
    unit = {
      count = 1000,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"agricultural-science-pack", 1}
      },
      time = 45
    },
    order = "c-b"
  },
  {
    type = "technology",
    name = "chitin-processing",
    icon = "__advanced-agriculture__/graphics/icons/stomper-chitin.png",
    icon_size = 256,
    prerequisites = {"biomass-gestation"},
    effects = {
      {type = "unlock-recipe", recipe = "chitin-processing"},
      {type = "unlock-recipe", recipe = "stomper-chitin-cultivation"},
      {type = "unlock-recipe", recipe = "chitin-plate-processing"},
      {type = "unlock-recipe", recipe = "chitin-plate-space-platform"},
--    {type = "unlock-recipe", recipe = "compost-crushed-chitin"},
      {type = "unlock-recipe", recipe = "crush-stomper-chitin"}
    },
    unit = {
      count = 300,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"agricultural-science-pack", 1}
      },
      time = 45
    },
    order = "c-b"
  },
  {
    type = "technology",
    name = "advanced-seed-processing",
    icon = "__advanced-agriculture__/graphics/icons/biochemical-reactor.png",
    icon_size = 64,
    prerequisites = {"biological-refining-and-cultivating", "agricultural-science-pack"},
    effects = {
      {type = "unlock-recipe", recipe = "advanced-slipstack-emulsion-processing"},
      {type = "unlock-recipe", recipe = "advanced-yumako-mash-processing"},
	  {type = "unlock-recipe", recipe = "advanced-jellynut-jelly-processing"}
    },
    unit = {
      count = 250,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"agricultural-science-pack", 1}
      },
      time = 45
    },
    order = "c-b"
  },
  {
    type = "technology",
    name = "spoiled-bioculture-processing",
    icon = "__advanced-agriculture__/graphics/icons/spoiled-bioculture-container.png",
    icon_size = 256,
    prerequisites = {"biomass-gestation", "agricultural-science-pack"},
    effects = {
      {type = "unlock-recipe", recipe = "reclaim-spoiled-container"},
	  {type = "unlock-recipe", recipe = "anaerobic-spoilage-digestion"},
      {type = "unlock-recipe", recipe = "coagulate-spoiled-gel"}
    },
    unit = {
      count = 250,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"agricultural-science-pack", 1}
      },
      time = 45
    },
    order = "c-b"
  },
  {
    type = "technology",
    name = "pentapod-egg-stabilization",
    icon = "__advanced-agriculture__/graphics/icons/pentapod-egg-speciman-container.png",
    icon_size = 256,
    prerequisites = {"spoiled-bioculture-processing", "agricultural-science-pack"},
    effects = {
      {type = "unlock-recipe", recipe = "pentapod-egg-speciman-container"}
    --  {type = "unlock-recipe", recipe = "wriggler-speciman-container"}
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
        {"agricultural-science-pack", 1}
      },
      time = 45
    },
    order = "c-b"
  },
  {
    type = "technology",
    name = "biomechanical-logistics",
    icon = "__advanced-agriculture__/graphics/icons/biomechanical-pump-icon.png",
    icon_size = 64,
    icon_mipmaps = 4,
    prerequisites = {"biomass-gestation", "fluid-handling", "agricultural-science-pack"},
    effects = {
      {type = "unlock-recipe", recipe = "biomechanical-pump"},
	  {type = "unlock-recipe", recipe = "biomechanical-agricultural-tower"},
	  {type = "unlock-recipe", recipe = "biomechanical-asteroid-collector"},
	  {type = "unlock-recipe", recipe = "biomechanical-exoskeleton-equipment"},
	  {type = "unlock-recipe", recipe = "biomechanical-loader"},
	  {type = "unlock-recipe", recipe = "biomechanical-flamethrower-turret"}

    },
    unit = {
      count = 1000,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"agricultural-science-pack", 1}
      },
      time = 45
    },
    order = "c-b"
  },
  {
    type = "technology",
    name = "spin-zero-diamond-wafer",
    icon = "__advanced-agriculture__/graphics/icons/spin-zero-diamond-substrate.png",
    icon_size = 256,
    prerequisites = {"spoiled-bioculture-processing", "space-science-pack", "neutron-transmutation-doping"},
    effects = {
      {type = "unlock-recipe", recipe = "spin-zero-diamond-substrate"}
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
        {"agricultural-science-pack", 1}
      },
      time = 45
    },
    order = "c-b"
  },
  {
    type = "technology",
    name = "plague-weapons",
    icon = "__advanced-agriculture__/graphics/icons/plague-capsule.png",
    icon_size = 256,
    icon_mipmaps = 4,
    prerequisites = {"biomass-gestation", "fluid-handling", "agricultural-science-pack"},
    effects = {
      {type = "unlock-recipe", recipe = "plague-capsule"}
    },
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"military-science-pack", 1},
        {"agricultural-science-pack", 1}
      },
      time = 45
    },
    order = "c-b"
  },
    {
    type = "technology",
    name = "biochemical-oil-processing",
	icon = "__advanced-agriculture__/graphics/icons/biochemical-oil-processing.png",   
	icon_size = 256,
    icon_mipmaps = 1,
    prerequisites = {"advanced-oil-processing", "agricultural-science-pack"},
    effects = {
      {type = "unlock-recipe", recipe = "lipophilic-bacteria"},
	  {type = "unlock-recipe", recipe = "bio-crude-oil"},
	  {type = "unlock-recipe", recipe = "lipolytic-bacteria"},
	  {type = "unlock-recipe", recipe = "heavy-oil-digest"},
	  {type = "unlock-recipe", recipe = "light-oil-digest"},
	  {type = "unlock-recipe", recipe = "petroleum-gas-digest"}
    },
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"military-science-pack", 1},
        {"agricultural-science-pack", 1}
      },
      time = 45
    },
    order = "c-b"
  }
})