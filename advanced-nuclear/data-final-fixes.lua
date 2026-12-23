-- =======================================================
-- GRAPHICS & ENTITY OVERRIDES
-- =======================================================

if data.raw.item["plutonium-239"] then
  data.raw.item["plutonium-239"].icons = nil 
  data.raw.item["plutonium-239"].icon = "__advanced-nuclear__/graphics/icons/plutonium-239.png"
  data.raw.item["plutonium-239"].icon_size = 64
  data.raw.item["plutonium-239"].icon_mipmaps = nil
end

if data.raw.resource["mineral-slurry-patch"] then
    data.raw.resource["mineral-slurry-patch"].autoplace = nil
end

-- =======================================================
-- THE MUSHROOM CLOUD & SCALED THERMONUCLEAR BLAST
-- =======================================================
local BLAST_SCALE = 1.6 

local function scale_blast_radius(node, multiplier)
    if type(node) ~= "table" then return end
    if type(node.radius) == "number" then
        node.radius = node.radius * multiplier
    end
    if type(node.distance) == "number" then
        node.distance = node.distance * multiplier
    end
    for _, v in pairs(node) do
        if type(v) == "table" then
            scale_blast_radius(v, multiplier)
        end
    end
end

local base_nuke_action = table.deepcopy(data.raw["projectile"]["atomic-rocket"].action)
if base_nuke_action.type then
    base_nuke_action = {base_nuke_action}
end

scale_blast_radius(base_nuke_action, BLAST_SCALE)

local massive_shockwave = {
    type = "direct",
    action_delivery = {
        type = "instant",
        target_effects = {
            {
                type = "nested-result",
                action = {
                    type = "area",
                    radius = 35 * BLAST_SCALE,
                    action_delivery = {
                        type = "instant",
                        target_effects = {
                            {
                                type = "damage",
                                damage = {amount = 3000, type = "explosion"}
                            }
                        }
                    }
                }
            }
        }
    }
}

table.insert(base_nuke_action, massive_shockwave)

if data.raw["artillery-projectile"]["thermonuclear-artillery-projectile"] then
    data.raw["artillery-projectile"]["thermonuclear-artillery-projectile"].action = table.deepcopy(base_nuke_action)
end

if data.raw["projectile"]["thermonuclear-rocket"] then
    data.raw["projectile"]["thermonuclear-rocket"].action = table.deepcopy(base_nuke_action)
end

-- -- =======================================================
-- -- ANTIMATTER BOMB (~100-TILE ANNIHILATION BLAST)
-- -- =======================================================
-- local ANTIMATTER_SCALE = 2.85 -- ~100 tiles (vanilla is ~35)

-- local antimatter_action = table.deepcopy(data.raw["projectile"]["atomic-rocket"].action)
-- if antimatter_action.type then
    -- antimatter_action = {antimatter_action}
-- end

-- scale_blast_radius(antimatter_action, ANTIMATTER_SCALE)

-- local antimatter_shockwave = {
    -- type = "direct",
    -- action_delivery = {
        -- type = "instant",
        -- target_effects = {
            -- {
                -- type = "nested-result",
                -- action = {
                    -- type = "area",
                    -- radius = 100,
                    -- action_delivery = {
                        -- type = "instant",
                        -- target_effects = {
                            -- {
                                -- type = "damage",
                                -- damage = {amount = 10000, type = "explosion"}
                            -- }
                        -- }
                    -- }
                -- }
            -- }
        -- }
    -- }
-- }

-- table.insert(antimatter_action, antimatter_shockwave)

-- if data.raw["projectile"]["antimatter-bomb-projectile"] then
    -- data.raw["projectile"]["antimatter-bomb-projectile"].action = antimatter_action
-- end

-- =======================================================
-- MASTER HELPER FUNCTIONS (Assembler + Recycler Support)
-- =======================================================

local function add_ingredient(recipe_name, item_name, item_amount)
    -- 1. Modify the Assembler Recipe
    local recipe = data.raw.recipe[recipe_name]
    if recipe then
        recipe.ingredients = recipe.ingredients or {}
        table.insert(recipe.ingredients, {type = "item", name = item_name, amount = item_amount})
    end
    
    -- 2. Modify the Hardcoded Vanilla Recycler Recipe (if it exists)
    local recycling = data.raw.recipe[recipe_name .. "-recycling"]
    if recycling then
        recycling.results = recycling.results or {}
        table.insert(recycling.results, {type = "item", name = item_name, amount = item_amount})
    end
end

local function remove_ingredient(recipe_name, item_name)
    local recipe = data.raw.recipe[recipe_name]
    if recipe and recipe.ingredients then
        for i = #recipe.ingredients, 1, -1 do
            local ing = recipe.ingredients[i]
            local name = ing.name or ing[1]
            if name == item_name then
                table.remove(recipe.ingredients, i)
            end
        end
    end
    
    local recycling = data.raw.recipe[recipe_name .. "-recycling"]
    if recycling and recycling.results then
        for i = #recycling.results, 1, -1 do
            local res = recycling.results[i]
            local name = res.name or res[1]
            if name == item_name then
                table.remove(recycling.results, i)
            end
        end
    end
end

local function replace_ingredient(recipe_name, old_item, new_item)
    local recipe = data.raw.recipe[recipe_name]
    if recipe and recipe.ingredients then
        for i, ing in pairs(recipe.ingredients) do
            local name = ing.name or ing[1]
            if name == old_item then
                local amt = ing.amount or ing[2] or 1
                recipe.ingredients[i] = {type = "item", name = new_item, amount = amt}
            end
        end
    end
    
    local recycling = data.raw.recipe[recipe_name .. "-recycling"]
    if recycling and recycling.results then
        for i, res in pairs(recycling.results) do
            local name = res.name or res[1]
            if name == old_item then
                local amt = res.amount or res[2] or 1
                recycling.results[i] = {type = "item", name = new_item, amount = amt}
            end
        end
    end
end

local function swap_robot_brains(recipe_name, wafer_amount, fiber_amount)
    local recipe = data.raw.recipe[recipe_name]
    if recipe then
        recipe.ingredients = recipe.ingredients or {}
        for i = #recipe.ingredients, 1, -1 do
            local ing = recipe.ingredients[i]
            local name = ing.name or ing[1]
            if name == "electronic-circuit" or name == "advanced-circuit" then
                table.remove(recipe.ingredients, i)
            end
        end
        table.insert(recipe.ingredients, {type = "item", name = "silicon-wafer", amount = wafer_amount})
        table.insert(recipe.ingredients, {type = "item", name = "fiber-optic-cable", amount = fiber_amount})
    end
    
    local recycling = data.raw.recipe[recipe_name .. "-recycling"]
    if recycling and recycling.results then
        for i = #recycling.results, 1, -1 do
            local res = recycling.results[i]
            local name = res.name or res[1]
            if name == "electronic-circuit" or name == "advanced-circuit" then
                table.remove(recycling.results, i)
            end
        end
        table.insert(recycling.results, {type = "item", name = "silicon-wafer", amount = wafer_amount})
        table.insert(recycling.results, {type = "item", name = "fiber-optic-cable", amount = fiber_amount})
    end
end

-- =======================================================
-- RECIPE INJECTIONS
-- =======================================================

-- Semiconductors
add_ingredient("advanced-circuit", "silicon-wafer", 1)
if data.raw.item["advanced-circuit"] then
    data.raw.item["advanced-circuit"].weight = 2000
end
add_ingredient("processing-unit", "silicon-wafer", 2)
if data.raw.item["processing-unit"] then
    data.raw.item["processing-unit"].weight = 3333
end
--add_ingredient("quantum-processor", "silicon-wafer", 10)
add_ingredient("substation", "silicon-wafer", 5)
add_ingredient("accumulator", "silicon-wafer", 1)
add_ingredient("asteroid-collector", "silicon-wafer", 5)

-- Fiber Optics
remove_ingredient("radar", "electronic-circuit")
add_ingredient("radar", "silicon-wafer", 2)
add_ingredient("radar", "fiber-optic-cable", 4)

local combinators = {"arithmetic-combinator", "decider-combinator", "selector-combinator"}
for _, name in pairs(combinators) do
    remove_ingredient(name, "copper-cable")
    add_ingredient(name, "silicon-wafer", 1)
    add_ingredient(name, "fiber-optic-cable", 5)
end

remove_ingredient("programmable-speaker", "copper-cable")
add_ingredient("programmable-speaker", "fiber-optic-cable", 5)

remove_ingredient("display-panel", "copper-cable")
add_ingredient("display-panel", "fiber-optic-cable", 5)

remove_ingredient("roboport", "advanced-circuit")
add_ingredient("roboport", "fiber-optic-cable", 45)

add_ingredient("laser-turret", "silicon-wafer", 5)
add_ingredient("laser-turret", "fiber-optic-cable", 10)
add_ingredient("artillery-targeting-remote", "fiber-optic-cable", 10)
add_ingredient("spidertron", "silicon-wafer", 50)
add_ingredient("spidertron", "fiber-optic-cable", 100)
add_ingredient("asteroid-collector", "fiber-optic-cable", 10)
add_ingredient("space-platform-hub", "fiber-optic-cable", 100)
add_ingredient("utility-science-pack", "fiber-optic-cable", 2)

-- Robotics & Combat
remove_ingredient("defender-capsule", "piercing-rounds-magazine")
add_ingredient("defender-capsule", "firearm-magazine", 1)
add_ingredient("defender-capsule", "fiber-optic-cable", 1)

add_ingredient("distractor-capsule", "fiber-optic-cable", 2)
add_ingredient("destroyer-capsule", "fiber-optic-cable", 4)

swap_robot_brains("construction-robot", 1, 2)
swap_robot_brains("logistic-robot", 2, 4)

-- Nuclear & Weapons
replace_ingredient("atomic-bomb", "uranium-235", "uranium-fuel-pellet")
add_ingredient("atomic-bomb", "rocket", 1)
replace_ingredient("biolab", "uranium-235", "uranium-fuel-rod")

local u_mag = data.raw.recipe["uranium-rounds-magazine"]
if u_mag then
    u_mag.ingredients = {
        {type = "item", name = "piercing-rounds-magazine", amount = 20},
        {type = "item", name = "uranium-fuel-pellet", amount = 1}
    }
    u_mag.results = {
        {type = "item", name = "uranium-rounds-magazine", amount = 20}
    }
end

local u_shell = data.raw.recipe["uranium-cannon-shell"]
if u_shell then
    u_shell.ingredients = {
        {type = "item", name = "cannon-shell", amount = 5},
        {type = "item", name = "uranium-fuel-pellet", amount = 1}
    }
    u_shell.results = {
        {type = "item", name = "uranium-cannon-shell", amount = 5}
    }
end

local exp_u_shell = data.raw.recipe["explosive-uranium-cannon-shell"]
if exp_u_shell then
    exp_u_shell.ingredients = {
        {type = "item", name = "explosive-cannon-shell", amount = 5},
        {type = "item", name = "uranium-fuel-pellet", amount = 1}
    }
    exp_u_shell.results = {
        {type = "item", name = "explosive-uranium-cannon-shell", amount = 5}
    }
end

-- The Glass Era
remove_ingredient("solar-panel", "copper-plate")
remove_ingredient("biochamber", "nutrients")
add_ingredient("solar-panel", "glass", 40)
add_ingredient("small-lamp", "glass", 8)
add_ingredient("display-panel", "glass", 3)
add_ingredient("storage-tank", "glass", 4)
add_ingredient("fluid-wagon", "glass", 4)
add_ingredient("biochamber", "glass", 20)
add_ingredient("agricultural-tower", "glass", 10)

-- ==============================================================================
-- OFFSHORE CONCRETE ENFORCEMENT (Zero-UPS Collision Mask)
-- ==============================================================================
local collision_mask_util = require("collision-mask-util")
local default_masks = require("collision-mask-defaults")
local util = require("util")

local LAYER_NAME = "oil-derrick-restricted"

if not data.raw["collision-layer"][LAYER_NAME] then
  data:extend({
    {
      type = "collision-layer",
      name = LAYER_NAME
    }
  })
end

local foundation = data.raw.tile["oil-derrick-foundation"]
if foundation then
  local tile_mask = util.copy(collision_mask_util.get_mask(foundation))
  tile_mask.layers[LAYER_NAME] = true
  foundation.collision_mask = tile_mask
end

local ALLOWED_TYPES = {
  ["pipe"] = true,
  ["pipe-to-ground"] = true,
  ["storage-tank"] = true,
  ["pump"] = true,
  ["electric-pole"] = true,
  ["lamp"] = true
}

local SKIP_TYPES = {
  ["tile"] = true,
  ["character"] = true,
  ["car"] = true,
  ["spider-vehicle"] = true,
  ["unit"] = true,
  ["resource"] = true,
  ["item-entity"] = true,
  ["corpse"] = true,
  ["tree"] = true,
  ["cliff"] = true,
  ["simple-entity"] = true,
  ["fish"] = true
}

local function is_fluid_mining_drill(proto)
  if proto.type ~= "mining-drill" or not proto.resource_categories then
    return false
  end
  for _, category in pairs(proto.resource_categories) do
    if category == "basic-fluid" then
      return true
    end
  end
  return false
end

for type_name, _ in pairs(default_masks) do
  if not ALLOWED_TYPES[type_name] and not SKIP_TYPES[type_name] and data.raw[type_name] then
    for _, proto in pairs(data.raw[type_name]) do
      if not is_fluid_mining_drill(proto) then
        local mask = util.copy(collision_mask_util.get_mask(proto))
        if mask.layers["object"] then
          mask.layers[LAYER_NAME] = true
          proto.collision_mask = mask
        end
      end
    end
  end
end