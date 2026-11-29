local techs = {
  -- ==============================================================================
  -- ROOT NODE: Uranium Mining
  -- ==============================================================================
  {
    type = "technology",
    name = "uranium-mining",
    icon = "__advanced-nuclear__/graphics/icons/yellowcake.png",
    icon_size = 256,
    prerequisites = {"chemical-science-pack"},
    effects = {
      {type = "unlock-recipe", recipe = "direct-leach-yellowcake"},
      {type = "unlock-recipe", recipe = "enrich-yellowcake"},
      {type = "unlock-recipe", recipe = "centrifuge"} 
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
    order = "g-a1"
  },
  {
    type = "technology",
    name = "gas-handling",
    icon = "__base__/graphics/technology/fluid-handling.png",
    icon_size = 256,
    prerequisites = {"fluid-handling"},
    effects = {
      {type = "unlock-recipe", recipe = "steel-gas-bottle"}
    },
    unit = {
      count = 100,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1}
      },
      time = 30
    },
    order = "d-a"
  },

  -- ==============================================================================
  -- BRANCH 1: ADVANCED MINING & PROCESSING
  -- ==============================================================================
  {
    type = "technology",
    name = "advanced-uranium-mining",
    icon = "__advanced-nuclear__/graphics/icons/advanced-uranium-mining-recipe.png",
    icon_size = 256,
    prerequisites = {"uranium-mining"},
    effects = {
      {type = "unlock-recipe", recipe = "crush-uranium"},
      {type = "unlock-recipe", recipe = "advanced-leach-yellowcake"}
    },
    unit = {
      count = 300,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1}
      },
      time = 30
    },
    order = "g-a2"
  },
  {
    type = "technology",
    name = "advanced-uf6-processing",
    icon = "__advanced-nuclear__/graphics/icons/uf6-enrichment-tech.png",
    icon_size = 256,
    icon_mipmaps = 4,
    prerequisites = {"advanced-uranium-mining", "cryogenic-science-pack", "gas-handling"}, 
    effects = {
      {type = "unlock-recipe", recipe = "fluorination-uf6"},
      {type = "unlock-recipe", recipe = "enrich-uf6"},
      {type = "unlock-recipe", recipe = "bottle-uranium-hexafluoride"},
      {type = "unlock-recipe", recipe = "empty-bottled-uranium-hexafluoride"},
      {type = "unlock-recipe", recipe = "bottle-fluorine"},
      {type = "unlock-recipe", recipe = "empty-bottled-fluorine"}
    },
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1}
      },
      time = 30
    },
    order = "g-a2a" 
  },
  {
    type = "technology",
    name = "infinite-crushing-productivity",
    icon = "__advanced-nuclear__/graphics/icons/crushed-uranium.png", 
    icon_size = 64,
    prerequisites = {"advanced-uranium-mining"},
    max_level = "infinite",
    effects = {}, 
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1}
      },
      time = 60
    },
    order = "g-a3"
  },

  -- ==============================================================================
  -- BRANCH 2: NUCLEAR WEAPONRY
  -- ==============================================================================
  {
    type = "technology",
    name = "nuclear-weaponry",
    icon = "__base__/graphics/technology/atomic-bomb.png",
    icon_size = 256, 
    prerequisites = {"uranium-mining", "military-science-pack"},
    effects = {}, 
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"military-science-pack", 1},
        {"chemical-science-pack", 1}
      },
      time = 45
    },
    order = "g-w1"
  },
  {
    type = "technology",
    name = "depleted-uranium-ammo",
    icon = "__advanced-nuclear__/graphics/icons/uranium-rounds.png",
    icon_size = 256, 
    prerequisites = {"nuclear-weaponry"},
    effects = {
      {type = "unlock-recipe", recipe = "uranium-rounds-magazine"} 
    }, 
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"military-science-pack", 1},
        {"chemical-science-pack", 1}
      },
      time = 45
    },
    order = "g-w2a"
  },
  {
    type = "technology",
    name = "plutonium-ammo",
    icons = {
      {
        icon = "__advanced-nuclear__/graphics/icons/plutonium-rounds.png",
        icon_size = 256
      }
    },
    prerequisites = {"depleted-uranium-ammo", "depleted-fuel-reprocessing"}, 
    effects = {
      {type = "unlock-recipe", recipe = "plutonium-rounds-magazine"}
    }, 
    unit = {
      count = 1000,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"military-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1}
      },
      time = 45
    },
    order = "g-w3a"
  },
  {
    type = "technology",
    name = "atomic-bomb-tech", 
    icon = "__base__/graphics/technology/atomic-bomb.png",
    icon_size = 256, 
    prerequisites = {"nuclear-weaponry"}, 
    effects = {
      {type = "unlock-recipe", recipe = "atomic-bomb"}
    },
    unit = {
      count = 1500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"military-science-pack", 1},
        {"chemical-science-pack", 1},
        {"utility-science-pack", 1}
      },
      time = 45
    },
    order = "g-w3b"
  },
  {
    type = "technology",
    name = "depleted-uranium-tank-shell",
    icon = "__advanced-nuclear__/graphics/icons/depleted-uranium-tank-shell-tech.png",  
    icon_size = 256, 
    prerequisites = {"nuclear-weaponry"},
    effects = {
      {type = "unlock-recipe", recipe = "uranium-cannon-shell"} 
    }, 
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"military-science-pack", 1},
        {"chemical-science-pack", 1}
      },
      time = 45
    },
    order = "g-w2c"
  },
  {
    type = "technology",
    name = "explosive-atomic-tank-shell",
    icon = "__advanced-nuclear__/graphics/icons/explosive-atomic-tank-shell-tech.png",    
    icon_size = 256, 
    prerequisites = {"depleted-uranium-tank-shell"},
    effects = {
      {type = "unlock-recipe", recipe = "explosive-uranium-cannon-shell"} 
    }, 
    unit = {
      count = 1000,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"military-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1}
      },
      time = 45
    },
    order = "g-w3c"
  },
  {
    type = "technology",
    name = "plutonium-tank-shells",
    icons = {
      {
        icon = "__advanced-nuclear__/graphics/icons/plutonium-tank-shell-tech.png",
        icon_size = 256
      }
    },
    prerequisites = {"explosive-atomic-tank-shell", "depleted-fuel-reprocessing"},
    effects = {
      {type = "unlock-recipe", recipe = "plutonium-cannon-shell"},
      {type = "unlock-recipe", recipe = "explosive-plutonium-cannon-shell"}
    }, 
    unit = {
      count = 1000,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"military-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1}
      },
      time = 45
    },
    order = "g-w4c"
  },

  -- ==============================================================================
  -- BRANCH 3: REACTORS 
  -- ==============================================================================
  {
    type = "technology",
    name = "nuclear-reactor-tech",
    icon = "__advanced-nuclear__/graphics/icons/nuclear-reactor-tech.png",
    icon_size = 256, 
    prerequisites = {"uranium-mining"},
    effects = {
      {type = "unlock-recipe", recipe = "nuclear-reactor"}
    },
    unit = {
      count = 800,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1}
      },
      time = 45
    },
    order = "g-r1"
  },
  {
    type = "technology",
    name = "portable-fission-reactor",
    icon = "__base__/graphics/icons/fission-reactor-equipment.png",
    icon_size = 64,
    icon_mipmaps = 4,
    prerequisites = {"nuclear-reactor-tech"},
    effects = {
      {type = "unlock-recipe", recipe = "fission-reactor-equipment"}
    }, 
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"military-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1}
      },
      time = 30
    },
    order = "g-r2a"
  },
  {
    type = "technology",
    name = "advanced-portable-power",
    icon = "__advanced-nuclear__/graphics/icons/rtg-icon.png",
    icon_size = 64,
    prerequisites = {"neptunium-processing", "solar-panel-equipment"},
    effects = {
      {type = "unlock-recipe", recipe = "rtg-equipment"},
      {type = "unlock-recipe", recipe = "radioisotope-thermoelectric-generator-outpost"}
    },
    unit = {
      count = 1500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 60
    },
    order = "g-e-e"
  },
  {
    type = "technology",
    name = "heat-management",
    icon = "__base__/graphics/technology/nuclear-power.png",
    icon_size = 256,
    prerequisites = {"nuclear-reactor-tech"},
    effects = {
      {type = "unlock-recipe", recipe = "heat-pipe"},
      {type = "unlock-recipe", recipe = "heat-exchanger"},
      {type = "unlock-recipe", recipe = "steam-turbine"},
      {type = "unlock-recipe", recipe = "condense-steam"},
      {type = "unlock-recipe", recipe = "nuclear-cooling-tower"}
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
    order = "g-r2b"
  },
  {
    type = "technology",
    name = "condenser-turbine",
    icon = "__base__/graphics/technology/steam-power.png", 
    icon_size = 256,
    prerequisites = {"heat-management", "metallurgic-science-pack"},
    effects = {
      {type = "unlock-recipe", recipe = "condenser-turbine"},
	        {type = "unlock-recipe", recipe = "condense-low-pressure-steam"}
	}, 
    unit = {
      count = 1000,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"metallurgic-science-pack", 1}
      },
      time = 45
    },
    order = "g-r3b"
  },
  {
    type = "technology",
    name = "uranium-fuel-assembly",
    icon = "__advanced-nuclear__/graphics/icons/uranium-fuel-cell.png",
    icon_size = 64,
    prerequisites = {"nuclear-reactor-tech"},
    effects = {
      {type = "unlock-recipe", recipe = "craft-fuel-pellets"},
      {type = "unlock-recipe", recipe = "craft-fuel-rod"},
      {type = "unlock-recipe", recipe = "uranium-fuel-cell"}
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
    order = "g-r2c"
  },
  {
    type = "technology",
    name = "mox-fuel-technology",
    icon = "__advanced-nuclear__/graphics/icons/mox-fuel-cell.png",
    icon_size = 64,
    prerequisites = {"uranium-fuel-assembly"},
    effects = {
      {type = "unlock-recipe", recipe = "plutonium-pellet"},
      {type = "unlock-recipe", recipe = "mox-pellet"},
      {type = "unlock-recipe", recipe = "craft-mox-fuel-rod"},
      {type = "unlock-recipe", recipe = "mox-fuel-cell"}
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
      time = 60
    },
    order = "g-r3c"
  },
  {
    type = "technology",
    name = "tritium-breeding",
    icon = "__advanced-nuclear__/graphics/icons/lithium-doped-mox-fuel-cell.png",
    icon_size = 256, 
    tint = {r = 0.2, g = 1.0, b = 0.2, a = 1},
    prerequisites = {"uranium-fuel-assembly", "cryogenic-science-pack", "gas-handling"},
    effects = {
      {type = "unlock-recipe", recipe = "lithium-doped-uranium-fuel-cell"},
      {type = "unlock-recipe", recipe = "lithium-doped-mox-fuel-cell"}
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
      time = 45
    },
    order = "g-r4a"
  },
  {
    type = "technology",
    name = "tritium-reclamation",
    icon = "__advanced-nuclear__/graphics/icons/tritium-breeding.png",
    icon_size = 256, 
    prerequisites = {"tritium-breeding"},
    effects = {
      {type = "unlock-recipe", recipe = "arc-extract-tritium-uranium"},
      {type = "unlock-recipe", recipe = "arc-extract-tritium-mox"},
      {type = "unlock-recipe", recipe = "fill-bottle-tritium"},
      {type = "unlock-recipe", recipe = "empty-bottled-tritium-gas"},
      {type = "unlock-recipe", recipe = "liquid-centrifuge"}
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
      time = 45
    },
    order = "g-r4b"
  },
  {
    type = "technology",
    name = "depleted-fuel-reprocessing",
    icon = "__advanced-nuclear__/graphics/icons/depleted-fuel-reprocessing.png",
    icon_size = 256,
    prerequisites = {"nuclear-reactor-tech"},
    effects = {
      {type = "unlock-recipe", recipe = "reprocess-depleted-cell"}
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
    order = "g-r2d"
  },
  {
    type = "technology",
    name = "mox-reprocessing",
    icon = "__advanced-nuclear__/graphics/icons/depleted-mox-reprocessing.png",
    icon_size = 256,
    prerequisites = {"depleted-fuel-reprocessing", "mox-fuel-technology"},
    effects = {
      {type = "unlock-recipe", recipe = "reprocess-depleted-mox"}
    },
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"metallurgic-science-pack", 1}
      },
      time = 45
    },
    order = "g-r3d"
  },
  {
    type = "technology",
    name = "waste-management",
    icon = "__advanced-nuclear__/graphics/icons/secure-nuclear-waste-barrel.png",
    icon_size = 64, 
    prerequisites = {"depleted-fuel-reprocessing", "metallurgic-science-pack"},
    effects = {
      {type = "unlock-recipe", recipe = "secure-nuclear-waste-barrel"}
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
    order = "g-r3e"
  },
  {
    type = "technology",
    name = "neptunium-processing",
    icon = "__advanced-nuclear__/graphics/icons/plutonium-238.png",
    icon_size = 64,
    prerequisites = {"mox-fuel-technology", "agricultural-science-pack", "carbon-fiber"},
    effects = {
      {type = "unlock-recipe", recipe = "craft-neptunium-fuel-pellets"},
      {type = "unlock-recipe", recipe = "craft-neptunium-fuel-rod"},
      {type = "unlock-recipe", recipe = "neptunium-fuel-cell"},
      {type = "unlock-recipe", recipe = "reprocess-depleted-neptunium-cell"}
    },
    unit = {
      count = 1000,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"agricultural-science-pack", 1}
      },
      time = 60
    },
    order = "e-a-c"
  },

  -- ==============================================================================
  -- BRANCH 4: THE THORIUM CYCLE
  -- ==============================================================================
  
  -- Phase 1: Early Game Silica Dredging
  {
    type = "technology",
    name = "coastal-dredging",
    icons = {
      {
        icon = "__advanced-nuclear__/graphics/icons/industrial-offshore-dredge-left.png",
        icon_size = 256,
        icon_mipmaps = 4
      }
    },
    prerequisites = {"fluid-handling", "oil-processing"},
    effects = {
      {type = "unlock-recipe", recipe = "industrial-dredge-pump"},
      {type = "unlock-recipe", recipe = "oil-derrick-foundation"},
      {type = "unlock-recipe", recipe = "crude-slurry-washing"},
      {type = "unlock-recipe", recipe = "carbon-from-wood"},
      {type = "unlock-recipe", recipe = "purified-silicon-smelting"}
    },
    unit = {
      count = 150,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1}
      },
      time = 30
    },
    order = "t-1"
  },

  -- ==============================================================================
  -- TIER 5 / CAPSTONE NODES: Deuterium, Breeder, and Thermonuclear
  -- ==============================================================================
  {
    type = "technology",
    name = "advanced-breeder-reactor-tech",
    icon = "__advanced-nuclear__/graphics/icons/breeder-reactor-icon.png",
    icon_size = 256,
    prerequisites = {"nuclear-reactor-tech", "mox-reprocessing"},
    effects = {
      {type = "unlock-recipe", recipe = "advanced-breeder-reactor"}
    },
    unit = {
      count = 1500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"utility-science-pack", 1},
        {"production-science-pack", 1},
		{"space-science-pack", 2},
        {"metallurgic-science-pack", 2},
		{"agricultural-science-pack", 2}
      },
      time = 60
    },
    order = "g-r5"
  },
  {
    type = "technology",
    name = "thermonuclear-yield-boosting",
    icon = "__advanced-nuclear__/graphics/icons/thermonuclear-bomb.png",
    icon_size = 256,
    tint = {r = 0.1, g = 1.0, b = 0.3, a = 1},
    prerequisites = {"atomic-bomb-tech", "deuterium-processing"},
    effects = {
      {type = "unlock-recipe", recipe = "thermonuclear-bomb"},
      {type = "unlock-recipe", recipe = "thermonuclear-artillery-shell"}
    },
    unit = {
      count = 2000,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"military-science-pack", 1},
        {"chemical-science-pack", 1},
        {"utility-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 60
    },
    order = "g-w5"
  }
}

-- Extend the game data with our massive new tech tree
data:extend(techs)

data:extend({
  {
    type = "technology",
    name = "silicon-processing",
    icon = "__advanced-nuclear__/graphics/icons/silicon-processing-tech.png",
    icon_size = 256,
    icon_mipmaps = 4,
    prerequisites = {"electronics", "steel-processing", "oil-processing"},
    effects = {
      {
        type = "unlock-recipe",
        recipe = "purified-silicon-smelting"
      },
      {
        type = "unlock-recipe",
        recipe = "silicon-wafer"
      },
      {
        type = "unlock-recipe",
        recipe = "fiber-optic-cable"
      }
    },
    unit = {
      count = 150,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1}
      },
      time = 15 -- 15 seconds per pack
    },
    order = "c-a"
  }
})

-- ==============================================================================
-- CLEANUP: Sever and hide legacy vanilla technologies
-- ==============================================================================
local vanilla_techs_to_hide = {
  "nuclear-power",
  "uranium-processing",
  "uranium-ammo",
  "atomic-bomb"
}

for _, tech_name in pairs(vanilla_techs_to_hide) do
  if data.raw.technology[tech_name] then
      data.raw.technology[tech_name].prerequisites = {}
      data.raw.technology[tech_name].hidden = true
      data.raw.technology[tech_name].enabled = false
  end
end

data:extend({
  {
    type = "technology",
    name = "ore-crushing",
    icon = "__space-age__/graphics/icons/crusher.png",
    icon_size = 64,
    icon_mipmaps = 4,
    prerequisites = {"automation"}, -- Requires basic assembling first
    effects = {
      {type = "unlock-recipe", recipe = "crusher"},
      {type = "unlock-recipe", recipe = "crush-stone-to-sand"},
      {type = "unlock-recipe", recipe = "crush-uranium"}
    },
    unit = {
      count = 15,
      ingredients = {
        {"automation-science-pack", 1}
      },
      time = 10
    },
    order = "a-b-a"
  }
})

-- ============================================================================
-- TECHNOLOGY: GREENHOUSE & IRONWOOD PROCESSING
-- ============================================================================
data:extend({
  {
    type = "technology",
    name = "greenhouse-tech",
    icons = {
      {
        icon = "__advanced-nuclear__/graphics/icons/greenhouse-icon-big.png",
        icon_size = 640
      }
    },
    prerequisites = {"electronics", "steel-processing", "fluid-handling"},
    effects = {
      {type = "unlock-recipe", recipe = "greenhouse"},
      {type = "unlock-recipe", recipe = "seed-extraction"},
      {type = "unlock-recipe", recipe = "greenhouse-wood"}
    },
    unit = {
      count = 100,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1}
      },
      time = 30
    },
    order = "g-a[greenhouse]"
  },
  {
    type = "technology",
    name = "ironwood-processing",
    icons = {
      {
        icon = "__advanced-nuclear__/graphics/icons/lignin-briquette.png",
        icon_size = 512
      }
    },
    prerequisites = {"greenhouse-tech", "fluid-handling"},
    effects = {
      {type = "unlock-recipe", recipe = "grow-ironwood"},
      {type = "unlock-recipe", recipe = "chip-ironwood"},
      {type = "unlock-recipe", recipe = "press-lignin-briquette"},
      {type = "unlock-recipe", recipe = "pyrolysis-lignin"}
    },
    unit = {
      count = 150,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1}
      },
      time = 45
    },
    order = "g-b[ironwood-processing]"
  }
})

data:extend({
  {
    type = "technology",
    name = "neutron-transmutation-doping",
    icon = "__advanced-nuclear__/graphics/icons/neutron-doped-silicon-wafer.png", 
    icon_size = 256,
    prerequisites = {"nuclear-power", "silicon-processing", "space-science-pack"},
    effects = {
      {type = "unlock-recipe", recipe = "craft-silicon-target-rod"},
      {type = "unlock-recipe", recipe = "craft-silicon-target-cell"},
      {type = "unlock-recipe", recipe = "reprocess-depleted-silicon-cell"},
      {type = "unlock-recipe", recipe = "smelt-purified-silicon-wafer"}
    },
    unit = {
      count = 2500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"military-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1}
      },
      time = 60
    },
    order = "g-n-s"
  }
})

-- ==============================================================================
-- FUSION COMPONENT TECHNOLOGIES
-- ==============================================================================
data:extend({
    -- 1. Magnetic Containment Capsule
    {
        type = "technology",
        name = "magnetic-containment",
        icon = "__advanced-nuclear__/graphics/icons/magnetic-containment-capsule.png", -- Update to your actual icon path
        icon_size = 256,
        prerequisites = {"fusion-reactor", "electromagnetic-science-pack"},
        effects = {
            {type = "unlock-recipe", recipe = "magnetic-containment-capsule"}
        },
        unit = {
            count = 10,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"military-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1},
                {"electromagnetic-science-pack", 1},
				{"cryogenic-science-pack", 1}
            },
            time = 60
        },
        order = "f-a"
    },
    
    -- 2. D-T Fuel Cell Filling
    {
        type = "technology",
        name = "d-t-fusion-fuel",
        icon = "__advanced-nuclear__/graphics/icons/fusion-fuel-cell.png",
        icon_size = 256,
        prerequisites = {"magnetic-containment"},
        effects = {
            {type = "unlock-recipe", recipe = "fill-d-t-cell"}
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
                {"electromagnetic-science-pack", 1},
				{"cryogenic-science-pack", 1}
            },
            time = 60
        },
        order = "f-b"
    },
    
    -- 3. He3-D Fuel Cell Filling
    {
        type = "technology",
        name = "he3-d-fusion-fuel",
        icon = "__advanced-nuclear__/graphics/icons/he3-d-fuel-cell.png", -- Update to your actual icon path
        icon_size = 256,
        prerequisites = {"d-t-fusion-fuel"},
        effects = {
            {type = "unlock-recipe", recipe = "fill-he3-d-cell"}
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
                {"electromagnetic-science-pack", 1},
				{"cryogenic-science-pack", 1}
            },
            time = 60
        },
        order = "f-c"
    },
	{
    type = "technology",
    name = "antimatter-bomb",
    icon = "__advanced-nuclear__/graphics/icons/antimatter-bomb.png",
    icon_size = 64,
    icon_mipmaps = 4,
    prerequisites = {"thermonuclear-yield-boosting", "promethium-science-pack", "antihydrogen-synthesis"},
    effects = {
      {type = "unlock-recipe", recipe = "antimatter-bomb"},
	  {type = "unlock-recipe", recipe = "antimatter-railgun-ammo"}
    },
    unit = {
      count = 5000,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"military-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"metallurgic-science-pack", 1},
        {"agricultural-science-pack", 1},
        {"electromagnetic-science-pack", 1},
        {"cryogenic-science-pack", 1},
        {"promethium-science-pack", 1}
      },
      time = 60
    },
    order = "g-w6"
  }
})

data:extend({
  {
    type = "technology",
    name = "advanced-portable-fusion-reactor-equipment",
    icon = "__space-age__/graphics/technology/fusion-reactor-equipment.png",
    icon_size = 256,
    prerequisites = {
      "advanced-portable-power",
      "portable-fission-reactor"
    },
    effects = {
      {
        type = "unlock-recipe",
        recipe = "fusion-reactor-equipment"
      }
    },
    unit = {
      count = 2500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"military-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"metallurgic-science-pack", 1},
        {"agricultural-science-pack", 1},
        {"electromagnetic-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 60
    },
    order = "g-l-b"
  }
})