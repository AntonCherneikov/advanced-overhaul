data:extend({
  -- =========================================================================
  -- 1. QUANTUM & CYBERNETICS
  -- =========================================================================
  {
    type = "technology",
    name = "lithium-qubit-enclosure",
    icon = "__advanced-cryogenics__/graphics/icons/lithium-qubit-enclosure.png",
    icon_size = 256,
    prerequisites = {"quantum-processor", "holmium-etched-qubit-array"},
    effects = {
      {type = "unlock-recipe", recipe = "lithium-qubit-enclosure"}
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
        {"cryogenic-science-pack", 1}
      },
      time = 60
    },
    order = "c-e"
  },

  -- =========================================================================
  -- 2. DEUTERIUM & HEAVY WATER
  -- =========================================================================
  {
    type = "technology",
    name = "deuterium-processing",
    icon = "__base__/graphics/icons/fluid/water.png",
    icon_size = 64,
    icon_mipmaps = 4,
    prerequisites = {"tritium-reclamation"},
    effects = {
      {type = "unlock-recipe", recipe = "heavy-water-separation"},
      {type = "unlock-recipe", recipe = "deuterium-electrolysis"},
      {type = "unlock-recipe", recipe = "bottle-deuterium-gas"},
      {type = "unlock-recipe", recipe = "empty-bottled-deuterium-gas"},
      {type = "unlock-recipe", recipe = "girdler-sulfide-process"},
      {type = "unlock-recipe", recipe = "crush-oxide-asteroid"}
    },
    unit = {
      count = 1500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"utility-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 60
    },
    order = "g-w4"
  },

  -- =========================================================================
  -- 3. THERMAL CONDUITS & DISTRIBUTION
  -- =========================================================================
  {
    type = "technology",
    name = "advanced-heat-distribution",
    icon = "__advanced-cryogenics__/graphics/icons/advanced-heat-pipe.png",
    icon_size = 128,
    icon_mipmaps = 4,
    prerequisites = {"advanced-portable-power", "cryogenic-science-pack"},
    effects = {
      {type = "unlock-recipe", recipe = "advanced-heat-pipe"}
    },
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"space-science-pack", 1},
        {"metallurgic-science-pack", 1}
      },
      time = 30
    },
    order = "a-b-c"
  },

  -- =========================================================================
  -- 4. CRYOGENICS & PRESERVATION INFRASTRUCTURE
  -- =========================================================================
  {
    type = "technology",
    name = "cryogenic-nitrogen-processing",
    icon = "__advanced-cryogenics__/graphics/icons/liquid-nitrogen.png",
    icon_size = 256,
    prerequisites = {"cryogenic-science-pack"},
    effects = {
      {type = "unlock-recipe", recipe = "nitrogen-liquefaction"},
      {type = "unlock-recipe", recipe = "liquid-nitrogen-vaporization"},
      {type = "unlock-recipe", recipe = "bottle-liquid-nitrogen"},
      {type = "unlock-recipe", recipe = "empty-bottled-liquid-nitrogen"}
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
        {"cryogenic-science-pack", 1}
      },
      time = 60
    },
    order = "c-a[cryogenics]-n[liquid-nitrogen]"
  },
  {
    type = "technology",
    name = "cryogenic-preservation",
    icon = "__advanced-cryogenics__/graphics/icons/cryo-preservation-chest-powered.png",
    icon_size = 256,
    prerequisites = {
      "cryogenic-science-pack",
      "cryogenic-nitrogen-processing"
    },
    effects = {
      {type = "unlock-recipe", recipe = "cryo-pipe"},
      {type = "unlock-recipe", recipe = "cryo-underground-pipe"},
      {type = "unlock-recipe", recipe = "cryo-pump"},
      {type = "unlock-recipe", recipe = "cryo-chest-warm"},
      {type = "unlock-recipe", recipe = "advanced-cryogenic-industrial-storage-tank"},
      {type = "unlock-recipe", recipe = "small-cryogenic-storage-tank"}
    },
    unit = {
      count = 1000,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"military-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 60
    },
    order = "c-a[cryogenics]-p[preservation]"
  },

  -- =========================================================================
  -- 5. AQUILO CHEMICAL BASELINES & BENEFICIATION
  -- =========================================================================
  {
    type = "technology",
    name = "aquilo-electrosynthesis",
    icon = "__advanced-cryogenics__/graphics/icons/ammonia-cracking.png",
    icon_size = 256,
    prerequisites = {"cryogenic-science-pack"},
    effects = {
      {type = "unlock-recipe", recipe = "ammonia-cracking"},
      {type = "unlock-recipe", recipe = "ammonium-chloride-from-hydrogen-chloride"},
      {type = "unlock-recipe", recipe = "hydrogen-chloride-synthesis"},
      {type = "unlock-recipe", recipe = "ammonium-chloride-from-chlorine"},
      {type = "unlock-recipe", recipe = "bottle-chlorine-gas"},
      {type = "unlock-recipe", recipe = "empty-bottled-chlorine-gas"},
      {type = "unlock-recipe", recipe = "bottle-hydrogen-chloride"},
      {type = "unlock-recipe", recipe = "empty-bottled-hydrogen-chloride"}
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
        {"cryogenic-science-pack", 1}
      },
      time = 60
    },
    order = "c-a[aquilo]-a[electrosynthesis]"
  },
  {
    type = "technology",
    name = "aquilo-nitric-acid-processing",
    icon = "__advanced-cryogenics__/graphics/icons/nitric-acid.png",
    icon_size = 256,
    prerequisites = {"aquilo-electrosynthesis"},
    effects = {
      {type = "unlock-recipe", recipe = "ostwald-ammonia-oxidation"},
      {type = "unlock-recipe", recipe = "nitric-acid-absorption"},
      {type = "unlock-recipe", recipe = "halide-precipitation"},
      {type = "unlock-recipe", recipe = "alkali-halide-crystallization"}
    },
    unit = {
      count = 750,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 60
    },
    order = "c-a[aquilo]-b[nitric-acid]"
  },
  {
    type = "technology",
    name = "hydrothermal-dredge-beneficiation",
    icon = "__advanced-cryogenics__/graphics/icons/hydrothermal-slurry.png",
    icon_size = 256,
    prerequisites = {"aquilo-electrosynthesis"},
    effects = {
      {type = "unlock-recipe", recipe = "hydrothermal-slurry-centrifuging"},
      {type = "unlock-recipe", recipe = "silica-acid-washing"}
    },
    unit = {
      count = 750,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 60
    },
    order = "c-a[aquilo]-c[hydrothermal-beneficiation]"
  },
  {
    type = "technology",
    name = "industrial-explosives",
    icon = "__advanced-cryogenics__/graphics/icons/industrial-explosives.png",
    icon_size = 256,
    prerequisites = {"aquilo-nitric-acid-processing"},
    effects = {
      {type = "unlock-recipe", recipe = "industrial-explosives"},
      {type = "unlock-recipe", recipe = "artillery-shell-from-industrial-explosives"},
      {type = "unlock-recipe", recipe = "rocket-from-industrial-explosives"},
      {type = "unlock-recipe", recipe = "explosive-rocket-from-industrial-explosives"},
      {type = "unlock-recipe", recipe = "land-mine-from-industrial-explosives"},
      {type = "unlock-recipe", recipe = "cluster-grenade-from-industrial-explosives"},
      {type = "unlock-recipe", recipe = "cannon-shell-from-industrial-explosives"},
      {type = "unlock-recipe", recipe = "explosive-cannon-shell-from-industrial-explosives"}
    },
    unit = {
      count = 750,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"utility-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 60
    },
    order = "c-a[aquilo]-e[industrial-explosives]"
  },
  {
    type = "technology",
    name = "magnetite-processing",
    icon = "__advanced-cryogenics__/graphics/icons/magnetite.png",
    icon_size = 256,
    prerequisites = {"cryogenic-science-pack", "electromagnetic-science-pack"},
    effects = {
      {type = "unlock-recipe", recipe = "plasma-molten-iron-magnetite"},
      {type = "unlock-recipe", recipe = "plasma-steel-magnetite"}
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
        {"cryogenic-science-pack", 1}
      },
      time = 60
    },
    order = "c-a[aquilo]-m[magnetite-processing]"
  },
  {
    type = "technology",
    name = "nickel-processing",
    icon = "__advanced-cryogenics__/graphics/icons/nickel.png",
    icon_size = 256,
    prerequisites = {"cryogenic-science-pack", "electromagnetic-science-pack"},
    effects = {
      {type = "unlock-recipe", recipe = "catalyst-mesh-plate"},
      {type = "unlock-recipe", recipe = "plasma-molten-nickel"}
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
        {"cryogenic-science-pack", 1}
      },
      time = 60
    },
    order = "c-a[aquilo]-n[nickel-processing]"
  },
  {
    type = "technology",
    name = "lithium-power-cells",
    icon = "__advanced-cryogenics__/graphics/icons/lithium-power-cell.png",
    icon_size = 256,
    prerequisites = {
      "aquilo-nitric-acid-processing",
      "hydrothermal-dredge-beneficiation"
    },
    effects = {
      {type = "unlock-recipe", recipe = "lithium-power-cell"},
      {type = "unlock-recipe", recipe = "recharge-lithium-power-cell"}
    },
    unit = {
      count = 600,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 60
    },
    order = "c-a[aquilo]-e[lithium-power-cells]"
  },

  -- =========================================================================
  -- 6. THORIUM & MOLTEN SALT PROGRESSION (STAGES 1 - 4)
  -- =========================================================================

  -- STAGE 1: Precursors & Beryllium Fluoride Salt
  {
    type = "technology",
    name = "actinide-fluorination",
    icon = "__advanced-cryogenics__/graphics/icons/thorium-tetrafluoride.png",
    icon_size = 256,
    prerequisites = {
      "aquilo-nitric-acid-processing",
      "hydrothermal-dredge-beneficiation"
    },
    effects = {
      {type = "unlock-recipe", recipe = "actinide-acid-digest"},
      {type = "unlock-recipe", recipe = "thorium-fluorination"},
      {type = "unlock-recipe", recipe = "flibe-fluorination"}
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
        {"cryogenic-science-pack", 1}
      },
      time = 60
    },
    order = "c-a[aquilo]-d[actinide-fluorination]"
  },

  -- STAGE 2: Direct-Circulation LFTR & Starter Salt (Once-Through "Dirty" Core)
  {
    type = "technology",
    name = "liquid-fluoride-reactors",
    icon = "__advanced-cryogenics__/graphics/icons/liquid-fluoride-thorium-reactor.png",
    icon_size = 64,
    prerequisites = {
      "actinide-fluorination",
      "advanced-heat-distribution"
    },
    effects = {
      {type = "unlock-recipe", recipe = "lithium-thorium-fluoride-fluorination"},
      {type = "unlock-recipe", recipe = "liquid-fluoride-thorium-reactor"},
      {type = "unlock-recipe", recipe = "liquid-fluoride-burner-reactor"}
    },
    unit = {
      count = 1200,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"metallurgic-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 60
    },
    order = "c-a[aquilo]-e[liquid-fluoride-reactors]"
  },

  -- STAGE 3: Halide FLiNaK & Sintered Solid Power Cells
  {
    type = "technology",
    name = "thorium-fuel-cycle",
    icon = "__advanced-cryogenics__/graphics/icons/thorium-fuel-cell.png",
    icon_size = 256,
    prerequisites = {
      "liquid-fluoride-reactors",
      "tungsten-carbide"
    },
    effects = {
      {type = "unlock-recipe", recipe = "flinak-fluorination"},
      {type = "unlock-recipe", recipe = "thorium-reduction"},
      {type = "unlock-recipe", recipe = "craft-flinak-thorium-fuel-pellets"},
      {type = "unlock-recipe", recipe = "craft-flibe-thorium-fuel-pellets"},
      {type = "unlock-recipe", recipe = "craft-thorium-fuel-rod"},
      {type = "unlock-recipe", recipe = "thorium-fuel-cell"},
      {type = "unlock-recipe", recipe = "radiation-baffling-tile"}
    },
    unit = {
      count = 800,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"metallurgic-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 45
    },
    order = "c-a[aquilo]-f[thorium-fuel-cycle]"
  },

  -- STAGE 4A: Closed-Loop Salt Scrubbing & U-233 Seed Recovery
  {
    type = "technology",
    name = "thorium-reprocessing",
    icon = "__advanced-cryogenics__/graphics/icons/depleted-thorium-fuel-cell.png",
    icon_size = 256,
    prerequisites = {
      "thorium-fuel-cycle"
    },
    effects = {
      {type = "unlock-recipe", recipe = "depleted-thorium-fuel-cell-reprocessing"},
      {type = "unlock-recipe", recipe = "reprocess-depleted-molten-salt"},
      {type = "unlock-recipe", recipe = "advanced-craft-fuel-pellets"}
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
        {"metallurgic-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 60
    },
    order = "c-a[aquilo]-g[thorium-reprocessing]"
  },

  -- STAGE 4B: Fast-Neutron Target Assemblies (Pure U-233 Breeding)
  {
    type = "technology",
    name = "thorium-breeder-fuel-cycle",
    icon = "__advanced-cryogenics__/graphics/icons/thorium-target-cell.png",
    icon_size = 256,
    prerequisites = {
      "thorium-reprocessing"
    },
    effects = {
      {type = "unlock-recipe", recipe = "craft-thorium-target-cell"},
      {type = "unlock-recipe", recipe = "reprocess-irradiated-thorium-target-cell"}
    },
    unit = {
      count = 1500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"metallurgic-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 60
    },
    order = "c-a[aquilo]-h[thorium-breeder-fuel-cycle]"
  },

  -- =========================================================================
  -- 7. END-GAME ARMOR, MUNITIONS & SCIENCE
  -- =========================================================================
  {
    type = "technology",
    name = "iridium-composite-armor",
    icon = "__advanced-cryogenics__/graphics/icons/iridium-clad-plating.png",
    icon_size = 256,
    prerequisites = {"cryogenic-science-pack", "advanced-plasma-generation"},
    effects = {
      {type = "unlock-recipe", recipe = "cryo-invar-plate"},
      {type = "unlock-recipe", recipe = "iridium-clad-plating"},
      {type = "unlock-recipe", recipe = "iridium-clad-invar-hull"}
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
        {"electromagnetic-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 60
    },
    order = "c-a[aquilo]-i[iridium-armor]"
  },
  {
    type = "technology",
    name = "automated-hull-repair",
    icon = "__advanced-cryogenics__/graphics/entity/repair-station/radio-station-icon-big.png",
    icon_size = 640,
    prerequisites = {"space-science-pack", "ablative-armor"},
    effects = {
      {type = "unlock-recipe", recipe = "spaceship-repair-bay"}
    },
    unit = {
      count = 1500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1}
      },
      time = 60
    }
  },
  {
    type = "technology",
    name = "nano-pulse-technology",
    icon = "__advanced-cryogenics__/graphics/icons/nano-pulse-repair-pack.png",
    icon_size = 256,
    prerequisites = {"automated-hull-repair", "cryogenic-science-pack"},
    effects = {
      {type = "unlock-recipe", recipe = "nano-pulse-repair-pack"}
    },
    unit = {
      count = 1000,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"space-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 60
    }
  },
  {
    type = "technology",
    name = "nano-pulse-efficiency-1",
    icon = "__advanced-cryogenics__/graphics/icons/nano-pulse-repair-pack.png",
    icon_size = 256,
    prerequisites = {"nano-pulse-technology"},
    effects = {},
    unit = {
      count = 1500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"space-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 60
    }
  },
  {
    type = "technology",
    name = "nano-pulse-efficiency-2",
    icon = "__advanced-cryogenics__/graphics/icons/nano-pulse-repair-pack.png",
    icon_size = 256,
    prerequisites = {"nano-pulse-efficiency-1"},
    effects = {},
    unit = {
      count = 2500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"space-science-pack", 1},
        {"electromagnetic-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 60
    }
  },
  {
    type = "technology",
    name = "nuclear-railgun-munitions",
    icon = "__advanced-cryogenics__/graphics/icons/nuclear-railgun-ammo.png",
    icon_size = 256,
    prerequisites = {
      "railgun",
      "thorium-fuel-cycle"
    },
    effects = {
      {type = "unlock-recipe", recipe = "nuclear-railgun-ammo"}
    },
    unit = {
      count = 1500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"military-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"metallurgic-science-pack", 1},
        {"electromagnetic-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 60
    },
    order = "e-a[aquilo]-w[nuclear-railgun-munitions]"
  },
  {
    type = "technology",
    name = "advanced-cryogenic-science",
    icon = "__space-age__/graphics/technology/cryogenic-science-pack.png",
    icon_size = 256,
    prerequisites = {
      "lithium-qubit-enclosure",
      "thorium-fuel-cycle",
      "lithium-power-cells",
      "iridium-composite-armor",
      "cryogenic-nitrogen-processing"
    },
    effects = {
      {type = "unlock-recipe", recipe = "advanced-cryogenic-science-pack"}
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
        {"electromagnetic-science-pack", 1},
        {"agricultural-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 60
    },
    order = "c-a[aquilo]-z[orbital-cryogenic-science]"
  }
})

data:extend({
  {
    type = "technology",
    name = "advanced-mining-explosives",
    icon = "__advanced-cryogenics__/graphics/icons/mining-explosives.png",
    icon_size = 256,
    prerequisites = {
      "industrial-explosives",
      "iridium-composite-armor",
      "cliff-explosives"
    },
    effects = {
      {type = "unlock-recipe", recipe = "mining-explosives"},
      {type = "unlock-recipe", recipe = "strip-mining-charge"},
      {type = "unlock-recipe", recipe = "strip-mining-detonator"}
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
        {"metallurgic-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 60
    },
    order = "c-a[aquilo]-f[mining-explosives]"
  }
})