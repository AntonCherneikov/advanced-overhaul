-- ============================================================================
-- VANILLA ARTILLERY OVERRIDES (NAUVIS TIER / NO TUNGSTEN)
-- ============================================================================

-- 1. Vanilla Artillery Shell Item
local base_shell = data.raw["ammo"]["artillery-shell"]
if base_shell then
  base_shell.icons = nil
  base_shell.icon = "__advanced-artillery__/graphics/icons/artillery-shell-icon.png"
  base_shell.icon_size = 256
  base_shell.pictures = {{filename = "__advanced-artillery__/graphics/icons/artillery-shell.png", size = 256, scale = 0.125}}
  base_shell.stack_size = 5
  base_shell.subgroup = "advanced-artillery-shells"
  base_shell.order = "a[vanilla]"
end

-- 2. Move Artillery Technology to Nauvis Tier
local art_tech = data.raw.technology["artillery"]
if art_tech then
  art_tech.prerequisites = {"military-3", "tank", "chemical-science-pack"}
  art_tech.unit = {
    count = 5000,
    time = 60,
    ingredients = {
      {"automation-science-pack", 1},
      {"logistic-science-pack", 1},
      {"military-science-pack", 1},
      {"chemical-science-pack", 1}
    }
  }
end

-- 3. Scrub Tungsten from Vanilla Artillery Recipes
local art_shell_recipe = data.raw.recipe["artillery-shell"]
if art_shell_recipe then
  art_shell_recipe.icon = nil
  art_shell_recipe.icons = nil
  art_shell_recipe.ingredients = {
    {type = "item", name = "steel-plate", amount = 4},
    {type = "item", name = "explosives", amount = 4},
    {type = "item", name = "solid-fuel", amount = 1}
  }
end

local art_turret_recipe = data.raw.recipe["artillery-turret"]
if art_turret_recipe then
  art_turret_recipe.ingredients = {
    {type = "item", name = "steel-plate", amount = 60},
    {type = "item", name = "concrete", amount = 60},
    {type = "item", name = "iron-gear-wheel", amount = 40},
    {type = "item", name = "advanced-circuit", amount = 20}
  }
end

local art_wagon_recipe = data.raw.recipe["artillery-wagon"]
if art_wagon_recipe then
  art_wagon_recipe.ingredients = {
    {type = "item", name = "engine-unit", amount = 64},
    {type = "item", name = "iron-gear-wheel", amount = 10},
    {type = "item", name = "steel-plate", amount = 40},
    {type = "item", name = "pipe", amount = 16},
    {type = "item", name = "advanced-circuit", amount = 20}
  }
end
