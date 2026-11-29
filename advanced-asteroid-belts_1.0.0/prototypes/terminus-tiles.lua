-- terminus-tiles.lua
local tiles = {}

local function apply_tint_recursive(node, tint_color)
    if type(node) ~= "table" then return end
    for _, v in pairs(node) do
        if type(v) == "table" then
            if v.filename or v.picture then
                v.tint = tint_color
            end
            apply_tint_recursive(v, tint_color)
        end
    end
end

local terminus_ground_tint = {r = 0.32, g = 0.38, b = 0.50, a = 1.0}

local function make_terminus_tile(base_name, new_name, target_elev, map_rgb)
    local tile = table.deepcopy(data.raw.tile[base_name])
    tile.name = new_name
    tile.autoplace = { probability_expression = "10 - abs(terminus_elevation - " .. target_elev .. ")" }
    tile.map_color = map_rgb
    tile.tint = terminus_ground_tint
    if tile.variants then
        apply_tint_recursive(tile.variants, terminus_ground_tint)
    end
    table.insert(tiles, tile)
end

-- 1. Lowlands/Craters (Obsidian Black-Blue)
make_terminus_tile("dust-flat", "terminus-dust-flat", 8.0, {r = 22, g = 28, b = 40})

-- 2. Lower Slopes (Deep Navy Slate)
make_terminus_tile("dust-patchy", "terminus-dust-patchy", 9.3, {r = 30, g = 38, b = 52})

-- 3. Upper Slopes (Dark Midnight Blue-Grey)
make_terminus_tile("dust-lumpy", "terminus-dust-lumpy", 10.6, {r = 38, g = 48, b = 65})

-- 4. Ridges/Peaks (Cold Dark Slate)
make_terminus_tile("dust-crests", "terminus-dust-crests", 12.0, {r = 48, g = 60, b = 80})

-- 5. The Edge of the World & Space Between Islands
local terminus_void = table.deepcopy(data.raw.tile["empty-space"])
terminus_void.name = "terminus-void"

terminus_void.collision_mask = {
    layers = {
        player = true,
        water_tile = true,
        ground_tile = true,
        resource = true,
        floor = true,
        item = true,
        object = true,
        doodad = true
    }
}

terminus_void.autoplace = {
    probability_expression = "(8.0 - terminus_elevation) * 1000"
}
table.insert(tiles, terminus_void)

data:extend(tiles)