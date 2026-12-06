local nuclear_prereq = mods["advanced-nuclear"] and "atomic-bomb-tech" or "atomic-bomb"

data:extend({
  {
    type = "technology",
    name = "tech-artillery-advanced-munitions",
    icon = "__advanced-artillery__/graphics/technology/advanced-artillery-munitions.png",
    icon_size = 256,
    prerequisites = {"artillery", "military-3", "military-4", "flammables"},
    unit = {
      count = 1500,
      time = 60,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"military-science-pack", 1},
        {"utility-science-pack", 1},
        {"chemical-science-pack", 1}
      }
    },
    effects = {
      {type = "unlock-recipe", recipe = "cluster-artillery-shell"},
      {type = "unlock-recipe", recipe = "chemical-artillery-shell"},
      {type = "unlock-recipe", recipe = "napalm-artillery-shell"}
    },
    order = "e-a-a"
  },
  {
    type = "technology",
    name = "tech-artillery-tungsten",
    icon = "__advanced-artillery__/graphics/technology/tungsten-artillery-munitions.png",
    icon_size = 256,
    prerequisites = {"artillery", "metallurgic-science-pack"},
    unit = {
      count = 2500,
      time = 60,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"military-science-pack", 1},
        {"chemical-science-pack", 1},
        {"metallurgic-science-pack", 1}
      }
    },
    effects = {
      {type = "unlock-recipe", recipe = "tungsten-artillery-shell"}
    },
    order = "e-a-b"
  },
  {
    type = "technology",
    name = "tech-artillery-plague",
    icon = "__advanced-artillery__/graphics/technology/plague-artillery-munitions.png",
    icon_size = 256,
    prerequisites = {"artillery", "agricultural-science-pack"},
    unit = {
      count = 10000,
      time = 60,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"military-science-pack", 1},
        {"chemical-science-pack", 1},
        {"agricultural-science-pack", 1}
      }
    },
    effects = {
      {type = "unlock-recipe", recipe = "plague-artillery-shell"}
    },
    order = "e-a-c"
  },
  {
    type = "technology",
    name = "tech-artillery-nuclear",
    icon = "__advanced-artillery__/graphics/technology/nuclear-artillery-munitions.png",
    icon_size = 256,
    prerequisites = {"artillery", "military-4", nuclear_prereq},
    unit = {
      count = 5000,
      time = 60,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"military-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"space-science-pack", 1},
        {"utility-science-pack", 1}
      }
    },
    effects = {
      {type = "unlock-recipe", recipe = "nuclear-artillery-shell"}
    },
    order = "e-a-d"
  },
  {
    type = "technology",
    name = "tech-artillery-emp",
    icon = "__advanced-artillery__/graphics/technology/emp-artillery-munitions.png",
    icon_size = 256,
    prerequisites = {"artillery", "electromagnetic-science-pack"},
    unit = {
      count = 7500,
      time = 60,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"military-science-pack", 1},
        {"chemical-science-pack", 1},
        {"electromagnetic-science-pack", 1}
      }
    },
    effects = {
      {type = "unlock-recipe", recipe = "emp-artillery-shell"}
    },
    order = "e-a-e"
  }
})
