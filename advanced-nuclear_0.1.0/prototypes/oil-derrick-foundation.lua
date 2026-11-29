local tile_name = "oil-derrick-foundation"

-- ============================================================================
-- 1. THE TILE (Deepcopy Refined Concrete for perfect edge/transition logic)
-- ============================================================================
local foundation_tile = table.deepcopy(data.raw["tile"]["refined-concrete"])
foundation_tile.name = tile_name
foundation_tile.minable.result = tile_name

foundation_tile.collision_mask = {layers={ground_tile=true}} 
foundation_tile.layer = 15 
foundation_tile.transition_merges_with_tile = nil 

-- The Aggressive Swapper to apply your custom graphics over Wube's complex paths
local function swap_graphics(node)
    for k, v in pairs(node) do
        if type(v) == "table" then
            swap_graphics(v)
        elseif (k == "picture" or k == "filename") and type(v) == "string" then
            -- Make sure we are only swapping actual image files
            if string.find(v, "%.png") then
                if string.find(v, "outer%-corner") then
                    node[k] = "__advanced-nuclear__/graphics/terrain/oil-derrick-foundation-outer-corner.png"
                elseif string.find(v, "corner") then
                    node[k] = "__advanced-nuclear__/graphics/terrain/oil-derrick-foundation-corner.png"
                elseif string.find(v, "%-o%.") or string.find(v, "o%.png") then
                    node[k] = "__advanced-nuclear__/graphics/terrain/oil-derrick-foundation-o.png"
                elseif string.find(v, "side") then
                    node[k] = "__advanced-nuclear__/graphics/terrain/oil-derrick-foundation-side.png"
                elseif string.find(v, "%-u%.") or string.find(v, "u%.png") then
                    node[k] = "__advanced-nuclear__/graphics/terrain/oil-derrick-foundation-u.png"
                else
                    node[k] = "__advanced-nuclear__/graphics/terrain/oil-derrick-foundation.png"
                end
            end
        end
    end
end

-- Apply the swapper to the core graphics and the edge transitions!
if foundation_tile.variants then swap_graphics(foundation_tile.variants) end
if foundation_tile.transitions then swap_graphics(foundation_tile.transitions) end
if foundation_tile.transitions_between_transitions then swap_graphics(foundation_tile.transitions_between_transitions) end

-- ============================================================================
-- 2. THE ITEM (Inventory Item & Placement Restrictor)
-- ============================================================================
local foundation_item = table.deepcopy(data.raw["item"]["refined-concrete"])
foundation_item.name = tile_name

local foundation_item = table.deepcopy(data.raw["item"]["landfill"])
foundation_item.name = tile_name
foundation_item.place_as_tile.result = tile_name

foundation_item.icons = nil
foundation_item.icon = "__advanced-nuclear__/graphics/terrain/oil-derrick-foundation-icon.png"
foundation_item.icon_size = 64
foundation_item.icon_mipmaps = 4

foundation_item.place_as_tile = {
    result = tile_name,
    condition_size = 1,
    condition = {
        layers = {} 
  }
}

-- ============================================================================
-- 3. THE RECIPE
-- ============================================================================
local foundation_recipe = {
    type = "recipe",
    name = tile_name,
    enabled = true,
    ingredients = {
        {type = "item", name = "refined-concrete", amount = 1},
        {type = "item", name = "steel-plate", amount = 5},
		{type = "item", name = "iron-stick", amount = 10}
    },
    results = {{type = "item", name = tile_name, amount = 1}}
}

-- Push everything into the game
data:extend({foundation_tile, foundation_item, foundation_recipe})