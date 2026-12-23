data:extend({
  -- =========================================================================
  -- 1. ORBITAL MANUFACTURING
  -- =========================================================================
  {
    type = "technology",
    name = "orbital-manufacturing",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/orbital-manufacturer-tech.png",
    icon_size = 640,
    effects = {
      {
        type = "unlock-recipe",
        recipe = "orbital-manufacturer"
      }
    },
    prerequisites = {
      "he3-d-fusion-fuel",
      "iridium-composite-armor",
      "pentapod-egg-stabilization",
      "ablative-armor"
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
    }
  },

  -- =========================================================================
  -- 2. FIELD PROJECTORS
  -- =========================================================================
  {
    type = "technology",
    name = "planetary-field-projector",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/planetary-field-projector.png",
    icon_size = 256,
    effects = {
      {
        type = "unlock-recipe",
        recipe = "planetary-field-projector"
      },
	  {
		type = "unlock-recipe",
		recipe = "field-topology-dataset"
	  }
    },
    prerequisites = {
      "particle-accelerator"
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
        {"electromagnetic-science-pack", 1},
        {"cryogenic-science-pack", 1},
        {"promethium-science-pack", 1}
      },
      time = 60
    }
  },
  {
    type = "technology",
    name = "field-projector",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/field-projector.png",
    icon_size = 256,
    effects = {
      {
        type = "unlock-recipe",
        recipe = "field-projector"
      }
    },
    prerequisites = {
      "particle-accelerator",
      "planetary-field-projector"
    },
    unit = {
      count = 4000,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"metallurgic-science-pack", 1},
        {"electromagnetic-science-pack", 1},
        {"cryogenic-science-pack", 1},
        {"promethium-science-pack", 1}
      },
      time = 60
    }
  },

  -- =========================================================================
  -- 3. PULSE-DISCHARGE ACCUMULATOR
  -- =========================================================================
  {
    type = "technology",
    name = "pulse-discharge-accumulator",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/pulse-discharge-accumulator.png",
    icon_size = 256,
    effects = {
      {
        type = "unlock-recipe",
        recipe = "pulse-discharge-accumulator"
      }
    },
    prerequisites = {
      "field-projector",
      "magnetic-energy-storage"
    },
    unit = {
      count = 3000,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"metallurgic-science-pack", 1},
        {"electromagnetic-science-pack", 1},
        {"cryogenic-science-pack", 1},
        {"promethium-science-pack", 1}
      },
      time = 60
    }
  }
})