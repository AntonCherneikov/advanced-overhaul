-- ==============================================================================
-- 1. GRAPHICS & ICON OVERRIDES
-- ==============================================================================

local circuits = {"electronic-circuit", "advanced-circuit", "processing-unit", "quantum-processor"}
for _, name in pairs(circuits) do
    if data.raw.item[name] then
        data.raw.item[name].icon = "__advanced-nuclear__/graphics/icons/" .. name .. ".png"
        data.raw.item[name].icon_size = 256 
        data.raw.item[name].icon_mipmaps = 4
    end
end

-- ==============================================================================
-- 2. ENTITY & RESOURCE OVERRIDES
-- ==============================================================================

-- Dry Mining: Remove acid requirement from uranium
if data.raw.resource["uranium-ore"] then
    data.raw.resource["uranium-ore"].minable.required_fluid = nil
    data.raw.resource["uranium-ore"].minable.fluid_amount = nil
end

-- Nauvis Crusher: Remove space-only restriction
if data.raw["assembling-machine"]["crusher"] then
    data.raw["assembling-machine"]["crusher"].surface_conditions = nil
end

-- Crash Site: Add Lab and Automation Science so early crushing research is possible
if data.raw["container"]["crash-site-chest-1"] then
    data.raw["container"]["crash-site-chest-1"].inventory_contents = data.raw["container"]["crash-site-chest-1"].inventory_contents or {}
    table.insert(data.raw["container"]["crash-site-chest-1"].inventory_contents, {name = "lab", count = 1})
    table.insert(data.raw["container"]["crash-site-chest-1"].inventory_contents, {name = "automation-science-pack", count = 20})
end

-- ==============================================================================
-- 3. HIDING & DISABLING VANILLA NUCLEAR
-- ==============================================================================

local vanilla_to_hide = {
  "kovarex-enrichment-process", 
  "nuclear-fuel-reprocessing"
}
for _, name in pairs(vanilla_to_hide) do
  if data.raw.recipe[name] then
    data.raw.recipe[name].enabled = false
    data.raw.recipe[name].hidden = true
  end
end

local tech_to_hide = {
  "uranium-processing", 
  "nuclear-power", 
  "kovarex-enrichment-process", 
  "nuclear-fuel-reprocessing",
  "fission-reactor-equipment",
  "fusion-reactor-equipment"
}
for _, name in pairs(tech_to_hide) do
  if data.raw.technology[name] then
    data.raw.technology[name].hidden = true
    data.raw.technology[name].enabled = true
    data.raw.technology[name].effects = {}
  end
end

if data.raw.recipe["fission-reactor-equipment"] then
  data.raw.recipe["fission-reactor-equipment"].enabled = false
  data.raw.recipe["fission-reactor-equipment"].hidden = false
  data.raw.recipe["fission-reactor-equipment"].ingredients = {
    {type = "item", name = "low-density-structure", amount = 50},
    {type = "item", name = "processing-unit", amount = 200},
    {type = "item", name = "uranium-fuel-cell", amount = 4}
  }
end

if data.raw.recipe["fusion-reactor-equipment"] then
  data.raw.recipe["fusion-reactor-equipment"].enabled = false
  data.raw.recipe["fusion-reactor-equipment"].hidden = false
  data.raw.recipe["fusion-reactor-equipment"].ingredients = {
    {type = "item", name = "tungsten-plate", amount = 250},
    {type = "item", name = "magnetic-field-coil", amount = 25},
    {type = "item", name = "carbon-fiber", amount = 100},
    {type = "item", name = "iridium-clad-plating", amount = 20},
    {type = "item", name = "quantum-processor", amount = 100},
    {type = "item", name = "d-t-fuel-cell", amount = 10}
  }
end

if data.raw["generator-equipment"]["fusion-reactor-equipment"] then
  data.raw["generator-equipment"]["fusion-reactor-equipment"].power = "5MW"
end

-- ==============================================================================
-- GLOBAL TECHNOLOGY PREREQUISITE SWAPS
-- ==============================================================================
local prereq_replacements = {
    ["uranium-processing"]         = "uranium-mining",
    ["nuclear-power"]              = "nuclear-reactor-tech",
    ["kovarex-enrichment-process"] = "advanced-uf6-processing",
    ["nuclear-fuel-reprocessing"]  = "depleted-fuel-reprocessing",
    ["fission-reactor-equipment"]  = "portable-fission-reactor",
    ["fusion-reactor-equipment"]   = "portable-fusion-reactor",
    ["uranium-ammo"]               = "depleted-uranium-ammo",
    ["atomic-bomb"]                = "atomic-bomb-tech"
}

for _, tech in pairs(data.raw.technology) do
    if tech.prerequisites then
        for i, prereq in ipairs(tech.prerequisites) do
            if prereq_replacements[prereq] then
                tech.prerequisites[i] = prereq_replacements[prereq]
            end
        end
    end
end

-- ==============================================================================
-- HIJACK VANILLA FUSION TECHNOLOGY
-- ==============================================================================
local fusion_tech = data.raw.technology["fusion-reactor"]
if fusion_tech then
    for i = #fusion_tech.effects, 1, -1 do
        local effect = fusion_tech.effects[i]
        if effect.type == "unlock-recipe" and effect.recipe == "fusion-power-cell" then
            table.remove(fusion_tech.effects, i)
        end
    end
end

-- ==============================================================================
-- 5. RECIPE OVERRIDES
-- ==============================================================================
-- --- EARLY GAME ---
local crusher_recipe = data.raw.recipe["crusher"]
if crusher_recipe then
    crusher_recipe.ingredients = {
        {type = "item", name = "iron-plate", amount = 15},
        {type = "item", name = "iron-gear-wheel", amount = 10},
        {type = "item", name = "stone-brick", amount = 10}
    }
    crusher_recipe.enabled = false
end

if data.raw.recipe["lab"] then
    local lab = data.raw.recipe["lab"]
    local glass_ing = {type = "item", name = "glass", amount = 10} 
    if lab.ingredients then table.insert(lab.ingredients, glass_ing) end
    if lab.normal and lab.normal.ingredients then table.insert(lab.normal.ingredients, glass_ing) end
    if lab.expensive and lab.expensive.ingredients then table.insert(lab.expensive.ingredients, {type = "item", name = "glass", amount = 20}) end
end


-- =======================================================
-- OVERRIDE AUTO-WEIGHT FOR CARGO ROCKETS
-- Space Age Rocket Capacity is 1,000,000 weight units
-- =======================================================
local item_weights = {
    ["solar-panel"] = 20000,        -- 1,000,000 / 20000 = 50 per rocket
    ["small-lamp"] = 2000,          -- Fits 500 per rocket (standard small item)
    ["display-panel"] = 2000,       -- Fits 500 per rocket
    ["storage-tank"] = 20000,       -- Fits 50 per rocket 
    ["biochamber"] = 20000,         -- Fits 50 per rocket
    ["agricultural-tower"] = 20000, -- Fits 50 per rocket
    ["fluid-wagon"] = 100000        -- Fits 10 per rocket (heavy vehicle)
}

for name, target_weight in pairs(item_weights) do
    if data.raw.item[name] then
        data.raw.item[name].weight = target_weight
    end
    if data.raw["item-with-entity-data"] and data.raw["item-with-entity-data"][name] then
        data.raw["item-with-entity-data"][name].weight = target_weight
    end
    if data.raw.ammo and data.raw.ammo[name] then
        data.raw.ammo[name].weight = target_weight
    end
    if data.raw.capsule and data.raw.capsule[name] then
        data.raw.capsule[name].weight = target_weight
    end
end

-- ============================================================================
-- ADJUST AMMO & ROCKET WEIGHTS FOR SPACE LAUNCHES
-- Default cargo rocket payload is 1,000kg (1,000,000g)
-- ============================================================================

-- ROCKETS
if data.raw.ammo["rocket"] then
    data.raw.ammo["rocket"].weight = 1000
end

if data.raw.ammo["explosive-rocket"] then
    data.raw.ammo["explosive-rocket"].weight = 1000
end

-- MAGAZINES
if data.raw.ammo["firearm-magazine"] then
    data.raw.ammo["firearm-magazine"].weight = 400
end

if data.raw.ammo["piercing-rounds-magazine"] then
    data.raw.ammo["piercing-rounds-magazine"].weight = 800
end

if data.raw.ammo["uranium-rounds-magazine"] then
    data.raw.ammo["uranium-rounds-magazine"].weight = 1000
end

if data.raw.ammo["plutonium-rounds-magazine"] then
    data.raw.ammo["plutonium-rounds-magazine"].weight = 1000
end

-- ============================================================================
-- URANIUM ROCKET WEIGHT OVERRIDES
-- ============================================================================
local u235 = data.raw.item["uranium-235"]
if u235 then
  u235.weight = 2000
end

local u238 = data.raw.item["uranium-238"]
if u238 then
  u238.weight = 2000
end

-- 1. Register the custom collision layer
data:extend({
  {
    type = "collision-layer",
    name = "dredge-pump-only"
  }
})

-- 2. Inject this blocker layer into EVERY tile in the game (Water, Dirt, Vanilla Foundation, etc.)
for _, tile in pairs(data.raw.tile) do
  tile.collision_mask = tile.collision_mask or {layers = {}}
  tile.collision_mask.layers["dredge-pump-only"] = true
end

-- 3. Remove the blocker from ONLY your Oil Derrick Foundation
local derrick_foundation = data.raw.tile["oil-derrick-foundation"]
if derrick_foundation then
  derrick_foundation.collision_mask.layers["dredge-pump-only"] = nil
end

-- 4. Add the blocker layer to the Dredge Pump
local dredge_pump = data.raw["mining-drill"]["industrial-dredge-pump"]
if dredge_pump then
  dredge_pump.collision_mask = dredge_pump.collision_mask or {layers = {}}
  dredge_pump.collision_mask.layers["dredge-pump-only"] = true
end