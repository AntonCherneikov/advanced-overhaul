-- ==========================================
-- ADVANCED INDUSTRIAL STORAGE TANK (AIST)
-- ==========================================
data:extend({
  {
    type = "technology",
    name = "advanced-industrial-storage-tank",
    icon = "__advanced_industrial_storage_tank__/graphics/icons/advanced-storage-tank.png",
    icon_size = 64,
    icon_mipmaps = 4,
    prerequisites = {"fluid-handling", "production-science-pack", "utility-science-pack"},
    effects = {
      {
        type = "unlock-recipe",
        recipe = "advanced-industrial-storage-tank"
      }
    },
    unit = {
      count = 200,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1}
      },
      time = 30
    },
    order = "c-a"
  }
})
-- ==========================================
-- ADVANCED INDUSTRIAL GAS STORAGE TANK (AIGST)
-- ==========================================
data:extend({
  {
    type = "technology",
    name = "advanced-industrial-gas-storage-tank",
    icon = "__advanced_industrial_storage_tank__/graphics/icons/advanced-industrial-gas-storage-tank.png",
    icon_size = 64,
    prerequisites = {"fluid-handling", "production-science-pack", "utility-science-pack"},
    effects = {
      {
        type = "unlock-recipe",
        recipe = "advanced-industrial-gas-storage-tank"
      }
    },
    unit = {
      count = 200,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1}
      },
      time = 30
    },
    order = "c-a"
  }
})