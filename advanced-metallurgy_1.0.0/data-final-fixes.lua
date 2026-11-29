-- ==============================================================================
-- VANILLA RECIPE OVERRIDES: ADVANCED METALLURGY
-- ==============================================================================

-- 1. Big Mining Drill Override
local drill_recipe = data.raw.recipe["big-mining-drill"]
if drill_recipe then
    drill_recipe.ingredients = {
        {type = "item", name = "advanced-circuit", amount = 10},
        {type = "item", name = "industrial-ceramic-gear", amount = 20},
		{type = "item", name = "silicon-carbide", amount = 20},
		{type = "item", name = "electric-engine-unit", amount = 20},
        {type = "item", name = "electric-mining-drill", amount = 2}
    }
end

-- 2. Turbo Transport Belt Override
local turbo_belt = data.raw.recipe["turbo-transport-belt"]
if turbo_belt then
    turbo_belt.ingredients = {
        {type = "item", name = "express-transport-belt", amount = 1},
        {type = "item", name = "industrial-ceramic-gear", amount = 20},
		{type = "fluid", name = "lubricant", amount = 20},
        {type = "item", name = "tungsten-carbide", amount = 2}
    }
end

-- 3. Turbo Splitter Override
local turbo_splitter = data.raw.recipe["turbo-splitter"]
if turbo_splitter then
    turbo_splitter.ingredients = {
        {type = "item", name = "express-splitter", amount = 1},
        {type = "item", name = "industrial-ceramic-gear", amount = 20},
		{type = "fluid", name = "lubricant", amount = 80},
		{type = "item", name = "processing-unit", amount = 2},
        {type = "item", name = "tungsten-carbide", amount = 8}
	}
end

-- 4. Turbo Underground Belt Override
local turbo_underground = data.raw.recipe["turbo-underground-belt"]
if turbo_underground then
    turbo_underground.ingredients = {
        {type = "item", name = "express-underground-belt", amount = 2},
        {type = "item", name = "industrial-ceramic-gear", amount = 20},
		{type = "fluid", name = "lubricant", amount = 40},
        {type = "item", name = "tungsten-carbide", amount = 20}
    }
end
-- 4.1. Speed Module 3 Override
local speed_module_3 = data.raw.recipe["speed-module-3"]
if speed_module_3 then
    speed_module_3.ingredients = {
        {type = "item", name = "advanced-circuit", amount = 5},
        {type = "item", name = "processing-unit", amount = 5},
        {type = "item", name = "speed-module-2", amount = 4},
        {type = "item", name = "tungsten-nanopowder", amount = 20}
    }
end

-- ==============================================================================
-- ULTIMATE DEMOLISHER REMAINS FIX (data-final-fixes.lua)
-- Big thanks to fynnbrem for the correct prototype and trigger, I was so stuck.
-- ==============================================================================

local function strip_demolisher_remains(prototype)
    if prototype.dying_trigger_effect then
        for i = #prototype.dying_trigger_effect, 1, -1 do
            local effect = prototype.dying_trigger_effect[i]
            if effect and effect.type == "create-entity" then
                table.remove(prototype.dying_trigger_effect, i)
            end
        end
    end

    prototype.corpse = nil
end

if data.raw["segmented-unit"] then
    for name, prototype in pairs(data.raw["segmented-unit"]) do
        if name:find("demolisher") then
            strip_demolisher_remains(prototype)
        end
    end
end

if data.raw["segment"] then
    for name, prototype in pairs(data.raw["segment"]) do
        if name:find("demolisher") then
            strip_demolisher_remains(prototype)
        end
    end
end

-- ============================================================================
-- HIDE VANILLA SIMPLE COAL LIQUEFACTION
-- ============================================================================

if data.raw.recipe["simple-coal-liquefaction"] then
    data.raw.recipe["simple-coal-liquefaction"].enabled = false
    data.raw.recipe["simple-coal-liquefaction"].hidden = true
end

local calcite_tech = data.raw.technology["calcite-processing"]
if calcite_tech and calcite_tech.effects then
    
    for i = #calcite_tech.effects, 1, -1 do
        local effect = calcite_tech.effects[i]
        if effect.type == "unlock-recipe" and effect.recipe == "simple-coal-liquefaction" then
            table.remove(calcite_tech.effects, i)
        end
    end
end

local vanilla_coal_tech = data.raw.technology["coal-liquefaction"]

if vanilla_coal_tech then
    vanilla_coal_tech.prerequisites = vanilla_coal_tech.prerequisites or {}
    table.insert(vanilla_coal_tech.prerequisites, "acid-catalyzed-coal-liquefaction")
end