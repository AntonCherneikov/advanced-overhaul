data:extend({
  {
    type = "technology",
    name = "advanced-fuel-refinery",
    icon = "__advanced-fuel-refinery__/graphics/icons/fuel-refinery-icon-big.png",
    icon_size = 640,
    prerequisites = {
      "space-platform-thruster",
      "fluid-handling"
    },
    effects = {
      {
        type = "unlock-recipe",
        recipe = "advanced-fuel-refinery"
      }
    },
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"space-science-pack", 1}
      },
      time = 60
    },
    order = "c-c-a"
  },
  {
    type = "technology",
    name = "liquid-rocket-propellant",
    icon = "__advanced-fuel-refinery__/graphics/icons/thruster-fuel-propellant-canister.png", 
    icon_size = 256,
    prerequisites = {
      "space-platform-thruster",
      "fluid-handling",
      "advanced-fuel-refinery"
    },
    effects = {
      {type = "unlock-recipe", recipe = "propellant-canister"},
      {type = "unlock-recipe", recipe = "advanced-hydrocracking-liquid"},
      {type = "unlock-recipe", recipe = "thruster-oxidizer-propellant-canister"},
      {type = "unlock-recipe", recipe = "empty-thruster-oxidizer-propellant-canister"},
      {type = "unlock-recipe", recipe = "thruster-fuel-propellant-canister"},
      {type = "unlock-recipe", recipe = "empty-thruster-fuel-propellant-canister"},
      {type = "unlock-recipe", recipe = "liquid-rocket-fuel"}
    },
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"space-science-pack", 1}
      },
      time = 60
    },
    order = "c-c-a"
  },
  {
    type = "technology",
    name = "advanced-synthetic-fuels",
    icon = "__advanced-fuel-refinery__/graphics/icons/fuel-refinery-icon-big.png", 
    icon_size = 640,
    prerequisites = {
      "advanced-fuel-refinery"
    },
    effects = {
      {type = "unlock-recipe", recipe = "industrial-solid-fuel"},
      {type = "unlock-recipe", recipe = "synthetic-solid-fuel"},
      {type = "unlock-recipe", recipe = "rp-1-rocket-fuel"}
    },
    unit = {
      count = 500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1}
      },
      time = 45
    },
    order = "c-c-b"
  },
  {
    type = "technology",
    name = "advanced-standard-fuels",
    icon = "__advanced-fuel-refinery__/graphics/icons/fuel-refinery-icon-big.png", 
    icon_size = 640,
    prerequisites = {
      "advanced-fuel-refinery"
    },
    effects = {
      {type = "unlock-recipe", recipe = "advanced-solid-fuel-from-light-oil"},
      {type = "unlock-recipe", recipe = "advanced-solid-fuel-from-heavy-oil"},
	  {type = "unlock-recipe", recipe = "advanced-rocket-fuel"},
      {type = "unlock-recipe", recipe = "advanced-solid-fuel-from-petroleum-gas"}
    },
    unit = {
      count = 250,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1}
      },
      time = 45
    },
    order = "c-c-b"
  }
})

data:extend({
  {
    type = "technology",
    name = "advanced-propellant-packaging",
	icon = "__advanced-fuel-refinery__/graphics/icons/decant-liquid-hydrogen-propellant-canister.png",
    icon_size = 256,
    effects = {
      {type = "unlock-recipe", recipe = "lox-propellant-canister"},
      {type = "unlock-recipe", recipe = "empty-lox-propellant-canister"},
      {type = "unlock-recipe", recipe = "liquid-hydrogen-propellant-canister"},
      {type = "unlock-recipe", recipe = "empty-liquid-hydrogen-propellant-canister"}
    },
    prerequisites = {
      "liquid-rocket-propellant",
      "cryogenic-science-pack"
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
        {"electromagnetic-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 60
    }
  }
})

data:extend({
  {
    type = "technology",
    name = "advanced-mono-propellant-methalox",
	icon = "__advanced-fuel-refinery__/graphics/icons/decant-methalox-propellant-canister.png",
    icon_size = 256,
    effects = {
      {type = "unlock-recipe", recipe = "methalox-propellant-canister"},
      {type = "unlock-recipe", recipe = "empty-methalox-propellant-canister"}
    },
    prerequisites = {
      "advanced-propellant-packaging",
      "methane-processing"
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
        {"electromagnetic-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 60
    }
  }
})