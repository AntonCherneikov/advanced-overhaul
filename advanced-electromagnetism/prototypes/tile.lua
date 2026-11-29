local util = require("util")

local bit_foundation_tile = util.table.deepcopy(data.raw["tile"]["foundation"])
bit_foundation_tile.name = "bituminous-foundation"
bit_foundation_tile.check_collision_with_entities = false

if bit_foundation_tile.minable then
    bit_foundation_tile.minable.result = "bituminous-foundation"
end

data:extend({bit_foundation_tile})

local oil_oceans = {
    "oil-ocean-shallow",
    "oil-ocean-shallow-2",
    "oil-ocean-shallow-island",
    "oil-ocean-deep",
    "oil-ocean-deep-2"
}

for _, ocean_name in ipairs(oil_oceans) do
    local ocean_tile = data.raw["tile"][ocean_name]
    if ocean_tile then
        ocean_tile.default_cover_tile = "bituminous-foundation"
    end
end