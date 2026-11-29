-- ============================================================================
-- 1. SPOILAGE REBALANCING
-- ============================================================================
local burnt_spoilage_recipe = data.raw.recipe["burnt-spoilage"]
if burnt_spoilage_recipe then
    burnt_spoilage_recipe.energy_required = 4
    burnt_spoilage_recipe.ingredients = {
        {type = "item", name = "spoilage", amount = 6}
    }
    burnt_spoilage_recipe.result = nil
    burnt_spoilage_recipe.result_count = nil
    burnt_spoilage_recipe.results = {
        {type = "item", name = "carbon", amount = 3}
    }
end

-- ============================================================================
-- 2. ARTIFICIAL SOIL RECIPE ADJUSTMENTS
-- ============================================================================
local soil_recipes = {"artificial-yumako-soil", "artificial-jellynut-soil"}
for _, soil_name in pairs(soil_recipes) do
    local recipe = data.raw.recipe[soil_name]
    if recipe and recipe.ingredients then
        for i, ingredient in pairs(recipe.ingredients) do
            if ingredient.name == "landfill" or ingredient[1] == "landfill" then
                recipe.ingredients[i] = {type = "item", name = "diatomaceous-earth", amount = 25}
            end
        end
    end
end

-- ============================================================================
-- 3. NUTRIENT GEL CONTAINER FUEL VALUE
-- ============================================================================
if data.raw["item"]["nutrient-gel-container"] then
    data.raw["item"]["nutrient-gel-container"].fuel_categories = {"nutrients"}
    data.raw["item"]["nutrient-gel-container"].fuel_value = "25MJ" 
    data.raw["item"]["nutrient-gel-container"].burnt_result = "speciman-container" 
end

-- ============================================================================
-- 4. TECHNOLOGY RECIPE UNLOCKS
-- ============================================================================
if data.raw["technology"]["artificial-soil"] then
    table.insert(data.raw["technology"]["artificial-soil"].effects, { type = "unlock-recipe", recipe = "artificial-deadland-marsh" })
end

if data.raw["technology"]["bacteria-cultivation"] then
    table.insert(data.raw["technology"]["bacteria-cultivation"].effects, { type = "unlock-recipe", recipe = "silica-bacteria-cultivation" })
end

-- ============================================================================
-- 5. OVERGROWTH SOIL RECIPE OVERRIDES
-- ============================================================================
local overgrowth_soils = {
    ["overgrowth-yumako-soil"] = "artificial-yumako-soil",
    ["overgrowth-jellynut-soil"] = "artificial-jellynut-soil"
}

for overgrowth_name, artificial_name in pairs(overgrowth_soils) do
    local recipe = data.raw["recipe"][overgrowth_name]
    if recipe then
        recipe.ingredients = {
            { type = "item", name = artificial_name, amount = 2 },
            { type = "item", name = "biomass-container", amount = 10 },
            { type = "item", name = "spoilage", amount = 50 },
            { type = "item", name = "diatomaceous-earth", amount = 100 },
            { type = "fluid", name = "water", amount = 100 }
        }
    end
end

-- ============================================================================
-- 6. VANILLA TECHNOLOGY OVERRIDES (Safely)
-- ============================================================================
if data.raw["technology"]["overgrowth-soil"] then
    data.raw["technology"]["overgrowth-soil"].prerequisites = {"artificial-soil", "biomass-gestation"}
    
    if data.raw["recipe"]["overgrowth-slipstack-soil"] then
        table.insert(data.raw["technology"]["overgrowth-soil"].effects, { type = "unlock-recipe", recipe = "overgrowth-slipstack-soil" })
    end
end

-- ============================================================================
-- RANDOMIZE BACTERIA CULTIVATION YIELDS
-- ============================================================================
local function randomize_recipe_output(recipe_name, item_name, min_amount, max_amount)
    local recipe = data.raw["recipe"][recipe_name]
    
    if recipe and recipe.results then
        for _, result in pairs(recipe.results) do
            if result.name == item_name then
                result.amount = nil 
                result.amount_min = min_amount
                result.amount_max = max_amount
            end
        end
    end
end

randomize_recipe_output("iron-bacteria-cultivation", "iron-bacteria", 4, 8)
randomize_recipe_output("copper-bacteria-cultivation", "copper-bacteria", 4, 8)
randomize_recipe_output("silica-bacteria-cultivation", "silica-rich-bacteria", 4, 8)

-- ============================================================================
-- INJECT INGREDIENTS INTO VANILLA RECIPES
-- ============================================================================
if data.raw.recipe["stack-inserter"] then
    table.insert(data.raw.recipe["stack-inserter"].ingredients, {
        type = "item", 
        name = "pneumatic-artificial-muscle", 
        amount = 5
    })
end
if data.raw.recipe["biolab"] then
    table.insert(data.raw.recipe["biolab"].ingredients, {
        type = "item", 
        name = "biomass-container", 
        amount = 12
    })
end
if data.raw.recipe["capture-robot-rocket"] then
    table.insert(data.raw.recipe["capture-robot-rocket"].ingredients, {
        type = "item", 
        name = "pneumatic-artificial-muscle", 
        amount = 50
    })
end
if data.raw.recipe["efficiency-module-3"] then
    table.insert(data.raw.recipe["efficiency-module-3"].ingredients, {
        type = "item", 
        name = "biomass-container", 
        amount = 20
    })
end
if data.raw.technology["stack-inserter"] then
    table.insert(data.raw.technology["stack-inserter"].effects, {
        type = "unlock-recipe",
        recipe = "pneumatic-artificial-muscle"
    })
    table.insert(data.raw.technology["stack-inserter"].effects, {
        type = "unlock-recipe",
        recipe = "braided-carbon-tube"
    })
end

-- ============================================================================
-- REMOVE SPECIFIC INGREDIENTS FROM RECIPES
-- ============================================================================
if data.raw.recipe["stack-inserter"] then
    local ingredients = data.raw.recipe["stack-inserter"].ingredients
    for i = #ingredients, 1, -1 do
        local ingredient = ingredients[i]
        local ingredient_name = ingredient.name or ingredient[1]
        
        if ingredient_name == "jelly" then
            table.remove(ingredients, i)
        end
    end
end

-- ============================================================================
-- RANDOMIZE VANILLA & MODDED RECIPE YIELDS
-- ============================================================================

local function randomize_recipe_output(recipe_name, item_name, min_amount, max_amount)
    local recipe = data.raw["recipe"][recipe_name]
    if not recipe then return end

    if recipe.results then
        for _, result in pairs(recipe.results) do
            if result.name == item_name then
                result.amount = nil             
                result.amount_min = min_amount  
                result.amount_max = max_amount  
            end
        end
    elseif recipe.result == item_name then
        recipe.result = nil
        recipe.result_count = nil
        recipe.results = {
            {
                type = "item",
                name = item_name,
                amount_min = min_amount,
                amount_max = max_amount
            }
        }
    end
end

-- ============================================================================
-- THE EASY BULK-UPDATE LIST
-- ============================================================================

local randomized_recipes = {
    {"carbon-fiber", "carbon-fiber", 1, 3},
    {"bioplastic", "plastic-bar", 1, 5},
    {"rocket-fuel-from-jelly", "rocket-fuel", 1, 5},
    {"biosulfur", "sulfur", 1, 3}
}

for _, data in pairs(randomized_recipes) do
    randomize_recipe_output(data[1], data[2], data[3], data[4])
end

-- ============================================================================
-- UPGRADE PLANNER PATHS (Vanilla to Biomechanical)
-- ============================================================================

if data.raw["pump"]["pump"] then
    data.raw["pump"]["pump"].next_upgrade = "biomechanical-pump"
end

if data.raw["fluid-turret"]["flamethrower-turret"] then
    data.raw["fluid-turret"]["flamethrower-turret"].next_upgrade = "biomechanical-flamethrower-turret"
end

if data.raw["agricultural-tower"]["agricultural-tower"] then
    data.raw["agricultural-tower"]["agricultural-tower"].next_upgrade = "biomechanical-agricultural-tower"
end
-- ============================================================================
-- SCIENCE-PACKS 100% USAGE
-- ============================================================================

local science_packs = {
    "agricultural-science-pack"
}

for _, pack_name in pairs(science_packs) do
    local pack = (data.raw["tool"] and data.raw["tool"][pack_name]) or (data.raw["item"] and data.raw["item"][pack_name])
    
    if pack and pack.spoil_ticks then
        pack.lab_ignores_spoil_percent = true
    end
end

data:extend({
    {
        type = "sound",
        name = "biomass-swarm-warning",
        filename = "__advanced-agriculture__/sound/biomass-swarm-warning.ogg",
        volume = 0.85,
        aggregation = {
            max_count = 1,
            remove = true
        }
    },
    {
        type = "sound",
        name = "drone-alarm",
        filename = "__advanced-agriculture__/sound/drone-alarm.ogg",
        volume = 1.0,
        aggregation = {
            max_count = 1,
            remove = true
        }
    }
})

-- ============================================================================
-- PLACE ALL SOILS DIRECTLY AFTER CLIFF EXPLOSIVES IN LOGISTICS (TERRAIN)
-- ============================================================================
local soil_order_map = {
  ["artificial-yumako-soil"]    = "e[soils]-a[artificial]-a[yumako]",
  ["artificial-jellynut-soil"]  = "e[soils]-a[artificial]-b[jellynut]",
  ["artificial-deadland-marsh"] = "e[soils]-a[artificial]-c[slipstack]",
  ["overgrowth-yumako-soil"]    = "e[soils]-b[overgrowth]-a[yumako]",
  ["overgrowth-jellynut-soil"]  = "e[soils]-b[overgrowth]-b[jellynut]",
  ["overgrowth-slipstack-soil"] = "e[soils]-b[overgrowth]-c[slipstack]"
}

for name, sort_order in pairs(soil_order_map) do
  local recipe = data.raw.recipe[name]
  if recipe then
    recipe.subgroup = "terrain"
    recipe.order = sort_order
  end

  local item = data.raw.item[name]
  if item then
    item.subgroup = "terrain"
    item.order = sort_order
  end
end