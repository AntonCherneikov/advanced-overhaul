-- ============================================================================
-- CAPTIVE BITER SPAWNER: ADVANCED AGRICULTURE INTEGRATION
-- ============================================================================

local spawner_entity = data.raw["assembling-machine"]["captive-biter-spawner"]
if spawner_entity then
  spawner_entity.surface_conditions = {
    { property = "pressure", min = 1000, max = 2000 }
  }
end

local spawner_recipe = data.raw.recipe["captive-biter-spawner"]
if spawner_recipe then
  spawner_recipe.categories = { "bioincubation" }
  spawner_recipe.energy_required = 20
  spawner_recipe.emissions_multiplier = 20
  spawner_recipe.allow_productivity = false
  spawner_recipe.surface_conditions = {
    { property = "pressure", min = 1000, max = 2000 }
  }
  spawner_recipe.ingredients = {
    { type = "item", name = "capture-robot-rocket",        amount = 1  },
    { type = "item", name = "biter-egg",                   amount = 10 },
    { type = "item", name = "uranium-fuel-rod",            amount = 20 },
    { type = "item", name = "pneumatic-artificial-muscle", amount = 15 },
    { type = "item", name = "biomass-container",           amount = 10 }
  }
end

local spawner_tech = data.raw.technology["captive-biter-spawner"]
if spawner_tech then
  spawner_tech.prerequisites = {
    "captivity",
    "biomass-gestation",
    "biomechanical-logistics"
  }
  spawner_tech.unit = {
    count = 1500,
    ingredients = {
      { "automation-science-pack",   1 },
      { "logistic-science-pack",     1 },
      { "chemical-science-pack",     1 },
      { "production-science-pack",   1 },
      { "utility-science-pack",      1 },
      { "space-science-pack",        1 },
      { "agricultural-science-pack", 1 }
    },
    time = 60
  }
end