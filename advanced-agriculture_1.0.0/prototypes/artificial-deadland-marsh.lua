local util = require("util")

-- ============================================================================
-- 1. ARTIFICIAL DEADLAND MARSH (TILE PROTOTYPE)
-- ============================================================================
local marsh_tile = table.deepcopy(data.raw["tile"]["wetland-dead-skin"])
marsh_tile.name = "artificial-deadland-marsh"

marsh_tile.minable = {mining_time = 0.1, result = "artificial-deadland-marsh"}
marsh_tile.autoplace = nil
marsh_tile.collision_mask = marsh_tile.collision_mask or {layers = {}}
marsh_tile.collision_mask.layers["deadskin_wetland_layer"] = true

-- =========================================================
-- 3. INJECT YOUR CUSTOM GRAPHICS (The Traffic Cop)
-- =========================================================
local function swap_to_custom_paths(tbl)
    for k, v in pairs(tbl) do
        if type(v) == "string" then
            if string.find(v, "wetland-dead-skin-shader", 1, true) then
                tbl[k] = "__advanced-agriculture__/graphics/terrain/artificial-wetland-dead-skin-shader.png"
            elseif string.find(v, "wetland-dead-skin", 1, true) then
                tbl[k] = "__advanced-agriculture__/graphics/terrain/artificial-wetland-dead-skin.png"
            end
        elseif type(v) == "table" then
            swap_to_custom_paths(v)
        end
    end
end

if marsh_tile.variants then swap_to_custom_paths(marsh_tile.variants) end
if marsh_tile.material_background then swap_to_custom_paths(marsh_tile.material_background) end

-- ============================================================================
-- 2. ARTIFICIAL DEADLAND MARSH (ITEM & RECIPE)
-- ============================================================================
local marsh_item = table.deepcopy(data.raw["item"]["artificial-yumako-soil"])
marsh_item.name = "artificial-deadland-marsh"
marsh_item.order = "e[soils]-a[artificial]-c[slipstack]"
marsh_item.icon = "__advanced-agriculture__/graphics/icons/artificial-slipstack-soil.png"
marsh_item.icon_size = 64
marsh_item.icon_mipmaps = 1 

if marsh_item.place_as_tile then
    marsh_item.place_as_tile.result = "artificial-deadland-marsh"
    marsh_item.place_as_tile.tile_condition = { 
        "wetland-dead-skin", 
        "wetland-light-dead-skin", 
        "lowland-dead-skin-2" 
    }
    marsh_item.place_as_tile.condition = { layers = {} }
    marsh_item.place_as_tile.condition_size = 1
end

local marsh_recipe = {
    type = "recipe",
    name = "artificial-deadland-marsh",
    categories = {"crafting"},
    icon = "__advanced-agriculture__/graphics/icons/artificial-slipstack-soil.png",
    icon_size = 64,
    enabled = false,
    subgroup = "terrain",
    order = "c[landfill]-c[artificial-jellynut-soil]-b",
    energy_required = 5.0,
    ingredients = {
        {type = "item", name = "slipstack-seed", amount = 2},
        {type = "item", name = "nutrients", amount = 50},
        {type = "item", name = "diatomaceous-earth", amount = 25}
    },
    results = {
        {type = "item", name = "artificial-deadland-marsh", amount = 10}
    },
    allow_productivity = true
}

-- ============================================================================
-- 3. OVERGROWTH SLIPSTACK SOIL (TILE, ITEM & RECIPE)
-- ============================================================================
local overgrowth_tile = table.deepcopy(marsh_tile)
overgrowth_tile.name = "overgrowth-slipstack-soil"
if overgrowth_tile.minable then
    overgrowth_tile.minable.result = "overgrowth-slipstack-soil"
end

local overgrowth_item = table.deepcopy(data.raw["item"]["landfill"])
overgrowth_item.name = "overgrowth-slipstack-soil"
overgrowth_item.order = "e[soils]-b[overgrowth]-c[slipstack]"
overgrowth_item.icon = "__advanced-agriculture__/graphics/icons/overgrowth-slipstack-soil.png"
overgrowth_item.icon_size = 64

if overgrowth_item.place_as_tile then
    overgrowth_item.place_as_tile.result = "overgrowth-slipstack-soil"
    overgrowth_item.place_as_tile.tile_condition = { "lowland-cream-cauliflower" }
    overgrowth_item.place_as_tile.condition = { layers = {} }
    overgrowth_item.place_as_tile.condition_size = 1
end

local overgrowth_recipe = {
    type = "recipe",
    name = "overgrowth-slipstack-soil",
    categories = {"crafting-with-fluid"},
    icon = "__advanced-agriculture__/graphics/icons/overgrowth-slipstack-soil.png",
    icon_size = 64,
    energy_required = 2,
    ingredients = {
        { type = "item", name = "artificial-deadland-marsh", amount = 2 },
        { type = "item", name = "biomass-container", amount = 10 },
        { type = "item", name = "spoilage", amount = 50 },
        { type = "item", name = "diatomaceous-earth", amount = 100 },
        { type = "fluid", name = "water", amount = 100 }
    },
    results = {
        {type = "item", name = "overgrowth-slipstack-soil", amount = 1}
    },
    enabled = false
}

-- ============================================================================
-- 4. EXTEND TO ENGINE
-- ============================================================================
data:extend({
    marsh_tile, 
    marsh_item, marsh_recipe,
    overgrowth_tile,
    overgrowth_item, overgrowth_recipe
})