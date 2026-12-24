-- ==========================================================
-- HELPER FUNCTIONS & INGREDIENT LISTS
-- ==========================================================
local function to_ingredients(packs)
  local ingredients = {}
  for _, pack in ipairs(packs) do
    table.insert(ingredients, {pack, 1})
  end
  return ingredients
end

-- Science Pack Loadouts (String lists for belt techs)
local base_packs = {
  "automation-science-pack",
  "logistic-science-pack",
  "chemical-science-pack",
  "production-science-pack",
  "utility-science-pack",
  "space-science-pack"
}

local icarus_packs = {
  "automation-science-pack",
  "logistic-science-pack",
  "chemical-science-pack",
  "production-science-pack",
  "utility-science-pack",
  "space-science-pack",
  "metallurgic-science-pack"
}

local trojan_packs = {
  "automation-science-pack",
  "logistic-science-pack",
  "chemical-science-pack",
  "production-science-pack",
  "utility-science-pack",
  "space-science-pack",
  "electromagnetic-science-pack",
  "cryogenic-science-pack"
}

local terminus_packs = {
  "automation-science-pack",
  "logistic-science-pack",
  "chemical-science-pack",
  "production-science-pack",
  "utility-science-pack",
  "space-science-pack",
  "cryogenic-science-pack"
}

-- Pre-built unit ingredient lists for standard technology definitions
local base_ingredients = to_ingredients(base_packs)
local terminus_ingredients = to_ingredients(terminus_packs)
local early_space_ingredients = to_ingredients({
  "automation-science-pack",
  "logistic-science-pack",
  "chemical-science-pack",
  "space-science-pack"
})
local starter_pack_ingredients = to_ingredients({
  "automation-science-pack",
  "logistic-science-pack",
  "chemical-science-pack",
  "production-science-pack",
  "utility-science-pack",
  "space-science-pack",
  "metallurgic-science-pack",
  "agricultural-science-pack"
})

local function make_belt_tech(tech_name, location_to_unlock, icon_filename, prereqs, science_packs, count)
  return {
    type = "technology",
    name = tech_name,
    icon = "__advanced-asteroid-belts__/graphics/icons/" .. icon_filename,
    icon_size = 256,
    scale = 0.25,
    effects = {
      {
        type = "unlock-space-location",
        space_location = location_to_unlock,
        use_icon_overlay_constant = true
      }
    },
    prerequisites = prereqs,
    unit = {
      count = count,
      ingredients = to_ingredients(science_packs),
      time = 60
    }
  }
end

-- ==========================================================
-- TECHNOLOGY TREE PROTOTYPES
-- ==========================================================
data:extend({
  -- ==========================================
  -- SPACE LOCATIONS & DISCOVERY
  -- ==========================================
  -- 1. The Icarus Expanse
  make_belt_tech(
    "discovery-icarus-expanse",
    "icarus-expanse",
    "icarus-expanse.png",
    {"planet-discovery-vulcanus"},
    icarus_packs,
    1000
  ),

  -- 2. The Nauvian Ring
  make_belt_tech(
    "discovery-nauvian-ring",
    "nauvian-ring",
    "nauvian-ring.png",
    {"space-platform"},
    base_packs,
    500
  ),

  -- 3. The Achaean Drift
  make_belt_tech(
    "discovery-achaean-drift",
    "achaean-drift",
    "asteroid-belt.png",
    {"planet-discovery-fulgora"},
    trojan_packs,
    2000
  ),

  -- 4. The Iliad Cluster
  make_belt_tech(
    "discovery-iliad-cluster",
    "iliad-cluster",
    "asteroid-belt.png",
    {"planet-discovery-fulgora"},
    trojan_packs,
    2000
  ),

  -- 5. Terminus
  make_belt_tech(
    "discovery-terminus",
    "terminus",
    "asteroid-belt.png",
    {"planet-discovery-aquilo", "discovery-achaean-drift", "discovery-iliad-cluster"},
    terminus_packs,
    5000
  ),

  -- 6. Scoria (Dwarf Planet)
  make_belt_tech(
    "discovery-scoria",
    "scoria",
    "scoria-icon.png",
    {"discovery-nauvian-ring"},
    base_packs,
    1000
  ),

  -- ==========================================
  -- PROCESSING & ENTITIES
  -- ==========================================
  {
    type = "technology",
    name = "regolith-processing",
    icon = "__advanced-asteroid-belts__/graphics/icons/regolith.png",
    icon_size = 256,
    effects = {
      {type = "unlock-recipe", recipe = "regolith-crushing"},
      {type = "unlock-recipe", recipe = "regolith-smelting"},
      {type = "unlock-recipe", recipe = "regolith-concrete"},
      {type = "unlock-recipe", recipe = "regolith-refined-concrete"},
      {type = "unlock-recipe", recipe = "arc-smelt-regolith"},
      {type = "unlock-recipe", recipe = "separate-molten-regolith"}
    },
    prerequisites = {"space-platform"},
    unit = {
      count = 500,
      ingredients = base_ingredients,
      time = 60
    }
  },
  {
    type = "technology",
    name = "clathrate-processing",
    icon = "__advanced-asteroid-belts__/graphics/icons/clathrate-hydrate.png",
    icon_size = 256,
    effects = {
      {type = "unlock-recipe", recipe = "clathrate-crushing"},
      {type = "unlock-recipe", recipe = "clathrate-volatile-fractionation"}
    },
    prerequisites = {"regolith-processing"},
    unit = {
      count = 500,
      ingredients = base_ingredients,
      time = 60
    }
  },
  {
    type = "technology",
    name = "beryllium-thruster-tech",
    icon = "__advanced-asteroid-belts__/graphics/icons/beryllium-thruster.png",
    icon_size = 64,
    effects = {
      {
        type = "unlock-recipe",
        recipe = "beryllium-thruster"
      }
    },
    prerequisites = {"space-platform"},
    unit = {
      count = 1000,
      ingredients = base_ingredients,
      time = 60
    }
  },
  {
    type = "technology",
    name = "large-analysis-building",
    icon = "__advanced-asteroid-belts__/graphics/entities/large-analysis-building/icon.png",
    icon_size = 64,
    effects = {
      {
        type = "unlock-recipe",
        recipe = "large-analysis-building"
      }
    },
    prerequisites = {"space-science-pack"},
    unit = {
      count = 2500,
      ingredients = base_ingredients,
      time = 60
    }
  },
  {
    type = "technology",
    name = "advanced-cargo-bay",
    icon = "__advanced-asteroid-belts__/graphics/entities/advanced-cargo-bay/advanced-cargo-bay.png",
    icon_size = 64,
    effects = {
      {
        type = "unlock-recipe",
        recipe = "advanced-cargo-bay"
      }
    },
    prerequisites = {"landing-pad-unloading-bay"},
    unit = {
      count = 500,
      ingredients = base_ingredients,
      time = 60
    }
  },
  {
    type = "technology",
    name = "platinum-refining",
    icon = "__advanced-asteroid-belts__/graphics/icons/platinum-plate.png",
    icon_size = 256,
    effects = {
      {
        type = "unlock-recipe",
        recipe = "platinum-refining"
      }
    },
    prerequisites = {"space-platform"},
    unit = {
      count = 100,
      ingredients = early_space_ingredients,
      time = 30
    },
    order = "c-a-b"
  },
  {
    type = "technology",
    name = "beryllium-low-density-structure",
    icon = "__advanced-asteroid-belts__/graphics/icons/beryllium-lds.png",
    icon_size = 64,
    effects = {
      {
        type = "unlock-recipe",
        recipe = "beryllium-low-density-structure"
      }
    },
    prerequisites = {"space-platform"},
    unit = {
      count = 100,
      ingredients = early_space_ingredients,
      time = 30
    },
    order = "c-a-c"
  },

  -- ==========================================
  -- SPACE PLATFORM STARTER PACKS
  -- ==========================================
  {
    type = "technology",
    name = "advanced-space-platform-starter-pack",
    icons = {
      {
        icon = "__space-age__/graphics/technology/space-platform.png",
        icon_size = 256,
        tint = {r = 0.5, g = 0.85, b = 1.0, a = 1.0}
      }
    },
    effects = {
      {type = "unlock-recipe", recipe = "advanced-space-platform-starter-pack"}
    },
    prerequisites = {"ablative-armor"},
    unit = {
      count = 500,
      ingredients = starter_pack_ingredients,
      time = 60
    }
  },
  {
    type = "technology",
    name = "asteroid-harvesting-space-platform-starter-pack",
    icons = {
      {
        icon = "__space-age__/graphics/technology/space-platform.png",
        icon_size = 256,
        tint = {r = 1.0, g = 0.8, b = 0.3, a = 1.0}
      }
    },
    effects = {
      {type = "unlock-recipe", recipe = "asteroid-harvesting-space-platform-starter-pack"}
    },
    prerequisites = {
      "advanced-space-platform-starter-pack",
      "advanced-cargo-bay",
      "biomechanical-logistics"
    },
    unit = {
      count = 1000,
      ingredients = starter_pack_ingredients,
      time = 60
    }
  },
  {
    type = "technology",
    name = "weapons-platform-space-platform-starter-pack",
    icons = {
      {
        icon = "__space-age__/graphics/technology/space-platform.png",
        icon_size = 256,
        tint = {r = 1.0, g = 0.35, b = 0.35, a = 1.0}
      }
    },
    effects = {
      {type = "unlock-recipe", recipe = "weapons-platform-space-platform-starter-pack"}
    },
    prerequisites = {
      "asteroid-harvesting-space-platform-starter-pack",
      "ballistic-missile-platform"
    },
    unit = {
      count = 1500,
      ingredients = starter_pack_ingredients,
      time = 60
    }
  },

  -- ==========================================
  -- ENDGAME & TERMINUS PROCESSING
  -- ==========================================
  -- 1. Promethium Extraction & Metallurgy
  {
    type = "technology",
    name = "promethium-processing",
    icon = "__advanced-asteroid-belts__/graphics/icons/promethium-plate.png",
    icon_size = 256,
    effects = {
      {type = "unlock-recipe", recipe = "promethium-asteroid-crushing"},
      {type = "unlock-recipe", recipe = "promethium-acid-leaching"},
      {type = "unlock-recipe", recipe = "promethium-plate"}
    },
    prerequisites = {
      "discovery-terminus"
    },
    unit = {
      count = 1500,
      ingredients = terminus_ingredients,
      time = 60
    }
  },

  -- 2. Spin-Zero Diamond & Platinum Wafer Processing
  {
    type = "technology",
    name = "spin-zero-diamond-processing",
    icon = "__advanced-asteroid-belts__/graphics/icons/platinum-clad-wafer.png",
    icon_size = 256,
    effects = {
      {type = "unlock-recipe", recipe = "diamond-grit"},
      {type = "unlock-recipe", recipe = "ion-implanted-silicon-wafer"},
      {type = "unlock-recipe", recipe = "promethium-spin-zero-diamond-substrate"},
      {type = "unlock-recipe", recipe = "platinum-clad-wafer"},
      {type = "unlock-recipe", recipe = "craft-platinum-holmium-etched-qubit-array"}
    },
    prerequisites = {
      "promethium-processing",
      "quantum-processor"
    },
    unit = {
      count = 2500,
      ingredients = terminus_ingredients,
      time = 60
    }
  },
})
