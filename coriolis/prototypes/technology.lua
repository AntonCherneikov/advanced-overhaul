data:extend({
  {
    type = "technology",
    name = "planet-discovery-coriolis",
    icons = {
      {
        icon = "__coriolis__/graphics/icons/coriolis.png",
        icon_size = 64,
      }
    },
    effects = {
      {
        type = "unlock-space-location",
        space_location = "coriolis",
        use_icon_overlay_constant = true
      },
      {type = "unlock-recipe", recipe = "coriolis-regolith-foundation"},
      {type = "unlock-recipe", recipe = "atmospheric-anchor"}
    },
    prerequisites = {
      "space-science-pack",
      "planet-discovery-vulcanus",
      "planet-discovery-gleba",
      "discovery-nauvian-ring"
    },
    unit = {
      count = 2000,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"metallurgic-science-pack", 1},
        {"agricultural-science-pack", 1}
      },
      time = 60
    },
    order = "e-a"
  },
  {
    type = "technology",
    name = "coriolis-atmospheric-condensation",
    icon = "__coriolis__/graphics/icons/coriolis.png", 
    icon_size = 64,
    prerequisites = {
      "fluid-handling",
      "planet-discovery-coriolis"
    },
    unit = {
      count = 200,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1}
      },
      time = 30
    },
    effects = {
      {type = "unlock-recipe", recipe = "atmospheric-turbine"},
      {type = "unlock-recipe", recipe = "turbine-nitrogen-nauvis"},
      {type = "unlock-recipe", recipe = "turbine-oxygen-nauvis"},
      {type = "unlock-recipe", recipe = "turbine-carbon-dioxide-nauvis"},
      {type = "unlock-recipe", recipe = "turbine-carbon-dioxide-vulcanus"},
	  {type = "unlock-recipe", recipe = "turbine-nitrogen-aquilo"},
      {type = "unlock-recipe", recipe = "turbine-methane-aquilo"},
      {type = "unlock-recipe", recipe = "turbine-nitrogen-gleba"},
      {type = "unlock-recipe", recipe = "turbine-carbon-dioxide-gleba"},
      {type = "unlock-recipe", recipe = "turbine-nitrogen-fulgora"},
      {type = "unlock-recipe", recipe = "turbine-coriolis-atmosphere-coriolis"},
      {type = "unlock-recipe", recipe = "turbine-hydrogen-coriolis"},
      {type = "unlock-recipe", recipe = "turbine-helium-coriolis"},
      {type = "unlock-recipe", recipe = "turbine-carbon-dioxide-coriolis"}
    }
  },
  {
    type = "technology",
    name = "electrolysis",
    icon = "__coriolis__/graphics/icons/electroylsis-plant.png",
    icon_size = 64,
    effects = {
      {type = "unlock-recipe", recipe = "electrolysis-plant"},
      {type = "unlock-recipe", recipe = "water-electrolysis"}
    },
    prerequisites = {
      "space-platform",
      "fluid-handling"
    }, 
    unit = {
      count = 250,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1}
      },
      time = 30
    }
  },
  {
    type = "technology",
    name = "helium-3-refinement",
    icon = "__coriolis__/graphics/icons/helium-3-gas.png",
    icon_size = 256,
    prerequisites = {
      "coriolis-atmospheric-condensation",
      "deuterium-processing"
    },
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1}
      },
      time = 45
    },
    effects = {
      {type = "unlock-recipe", recipe = "cryogenic-separation"},
      {type = "unlock-recipe", recipe = "isotope-centrifuging"},
	  {type = "unlock-recipe", recipe = "bottle-helium-3-gas"},
	  {type = "unlock-recipe", recipe = "empty-bottled-helium-3-gas"},
	  {type = "unlock-recipe", recipe = "bottle-liquid-helium"},
	  {type = "unlock-recipe", recipe = "empty-bottled-liquid-helium"},
	  {type = "unlock-recipe", recipe = "helium-3-crystal-sublimation"}
    }
  },
  {
    type = "technology",
    name = "sabatier-synthesis",
    icon = "__coriolis__/graphics/icons/sabatier-synthesis.png",
    icon_size = 64,
    prerequisites = {
      "coriolis-atmospheric-condensation",
      "space-science-pack"
    },
    effects = {
      {type = "unlock-recipe", recipe = "sabatier-reaction"}
    },
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1}
      },
      time = 30
    }
  },
  {
    type = "technology",
    name = "methane-processing",
    icon = "__coriolis__/graphics/icons/methane-processing.png",
    icon_size = 256,
    effects = {
      {type = "unlock-recipe", recipe = "methane-liquefaction"},
      {type = "unlock-recipe", recipe = "liquid-methane-vaporization"},
      {type = "unlock-recipe", recipe = "steam-methane-reforming"},
	  {type = "unlock-recipe", recipe = "bottle-liquid-methane"},
	  {type = "unlock-recipe", recipe = "empty-bottled-liquid-methane"},
	  {type = "unlock-recipe", recipe = "methalox-synthesis"}
    },
    prerequisites = {
      "advanced-oil-processing",
      "sabatier-synthesis"
    },
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1}
      },
      time = 30
    },
    order = "c-a"
  },
  {
    type = "technology",
    name = "syngas-processing",
    icon = "__coriolis__/graphics/icons/syngas-processing.png",
    icon_size = 256,
    effects = {
      {type = "unlock-recipe", recipe = "water-gas-shift"},
      {type = "unlock-recipe", recipe = "methanol-synthesis"},
      {type = "unlock-recipe", recipe = "methanol-to-plastic"},
	  {type = "unlock-recipe", recipe = "methane-pyrolysis"},
	  {type = "unlock-recipe", recipe = "bosch-syngas-reduction"},
      {type = "unlock-recipe", recipe = "fischer-tropsch-condensation"}
    },
    prerequisites = {
      "methane-processing",
      "plastics"
    },
    unit = {
      count = 1000,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1}
      },
      time = 45
    },
    order = "c-b"
  }
})

data:extend({
  {
    type = "technology",
    name = "trace-volatiles-refining",
    icon = "__coriolis__/graphics/icons/trace-volatiles.png",
    icon_size = 256,
    prerequisites = {"syngas-processing"},
    effects = {
      {type = "unlock-recipe", recipe = "trace-volatiles-fractionation"},
      {type = "unlock-recipe", recipe = "arc-smelt-sulfur"}
      -- {type = "unlock-recipe", recipe = "nitric-acid-synthesis"},
      -- {type = "unlock-recipe", recipe = "ammonia-explosives"}
      --{type = "unlock-recipe", recipe = "hydrogen-sulfide-oxidation"}
    },
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1}
      },
      time = 45
    }
  }
})

data:extend({
  {
    type = "technology",
    name = "quantum-stabilization",
    icon = "__coriolis__/graphics/icons/quantum-stabilizer-icon-big.png",
    icon_size = 640,
    prerequisites = {
      "planet-discovery-coriolis",
      "trace-volatiles-refining"
    },
    effects = {
      {type = "unlock-recipe", recipe = "quantum-stabilizer"},
	  {type = "unlock-recipe", recipe = "decoherence-model-dataset"},
      {type = "unlock-recipe", recipe = "metallic-hydrogen"},
      {type = "unlock-recipe", recipe = "bottle-metallic-hydrogen"},
      {type = "unlock-recipe", recipe = "empty-bottled-metallic-hydrogen"}
    },
    unit = {
      count = 2500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"metallurgic-science-pack", 1},
        {"cryogenic-science-pack", 1},
		{"electromagnetic-science-pack", 1}
      },
      time = 60
    },
    order = "e-a"
  },
		{
    type = "technology",
    name = "advanced-mono-propellant-metallic-hydrogen",
    icon = "__advanced-fuel-refinery__/graphics/icons/metallic-hydrogen-propellant-canister.png",
    icon_size = 256,
    prerequisites = {
      "quantum-stabilization"
    },
    effects = {
      {type = "unlock-recipe", recipe = "metallic-hydrogen-propellant-canister"},
      {type = "unlock-recipe", recipe = "empty-metallic-hydrogen-propellant-canister"}
    },
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"metallurgic-science-pack", 1},
        {"cryogenic-science-pack", 1},
		{"electromagnetic-science-pack", 1}
      },
      time = 60
    },
    order = "c-c-d"
  },
  {
    type = "technology",
    name = "advanced-superfluidity",
    icon = "__coriolis__/graphics/icons/advanced-superfluidity.png",
    icon_size = 256,
    prerequisites = {"coriolis-atmospheric-condensation", "space-science-pack"},
    effects = {
      --{type = "unlock-recipe", recipe = "liquid-hydrogen"},
      {type = "unlock-recipe", recipe = "liquid-helium"},
      {type = "unlock-recipe", recipe = "superfluid-helium"}
    },
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1}
      },
      time = 45
    }
  },
  {
    type = "technology",
    name = "liquid-hydrogen-bottling",
    icon = "__coriolis__/graphics/icons/liquid-hydrogen-steel-gas-bottle.png",
    icon_size = 256,
    prerequisites = {"coriolis-atmospheric-condensation"},
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1}
      },
      time = 45
    },
    effects = {
      {type = "unlock-recipe", recipe = "liquid-hydrogen"},
      {type = "unlock-recipe", recipe = "liquid-hydrogen-vaporization"},
      {type = "unlock-recipe", recipe = "bottle-liquid-hydrogen"},
      {type = "unlock-recipe", recipe = "empty-bottled-liquid-hydrogen"}
    }
  },
  {
    type = "technology",
    name = "liquid-oxygen-bottling",
    icon = "__coriolis__/graphics/icons/liquid-oxygen-steel-gas-bottle.png",
    icon_size = 256,
    prerequisites = {"coriolis-atmospheric-condensation"},
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1}
      },
      time = 45
    },
    effects = {
      {type = "unlock-recipe", recipe = "liquid-oxygen"},
      {type = "unlock-recipe", recipe = "liquid-oxygen-vaporization"},
      {type = "unlock-recipe", recipe = "bottle-liquid-oxygen"},
      {type = "unlock-recipe", recipe = "empty-bottled-liquid-oxygen"}
    }
  }
})
