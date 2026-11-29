local util = require("util")
local beige_tint = {r = 0.8, g = 0.7, b = 0.5, a = 1}

local stromatolite_gfx = require("__advanced-agriculture__.graphics.entity.stone-stromatolite.stone-stromatolite")
local stromatolite_variations = {}
local base_path = "__advanced-agriculture__/graphics/entity/stone-stromatolite/stone-stromatolite"

for _, suffix in pairs(stromatolite_gfx.filenames) do
    table.insert(stromatolite_variations, {
        filename = base_path .. suffix,
        width = stromatolite_gfx.width,
        height = stromatolite_gfx.height,
        scale = stromatolite_gfx.scale,
        shift = stromatolite_gfx.shift,
        tint = beige_tint
    })
end

local stone_stromatolite = {
    type = "simple-entity",
    name = "stone-stromatolite",
    icon = "__advanced-agriculture__/graphics/icons/stone-stromatolite-icon.png",
    icon_size = 256,
    icon_mipmaps = 4,
    flags = {"placeable-neutral", "placeable-off-grid"},
    subgroup = "grass",
    order = "b[decorative]-l[rock]-c[gleba]-b[stone-stromatolite]",
    max_health = 500,
    collision_box = {{-0.5, -0.5}, {0.5, 0.5}},
    selection_box = {{-0.7, -0.7}, {0.7, 0.7}},
    minable = {
        mining_time = 0.4,
        results = {
            {type = "item", name = "stone", amount_min = 3, amount_max = 7},
            {type = "item", name = "silica", amount_min = 13, amount_max = 17},
            {type = "item", name = "silica-rich-bacteria", amount_min = 23, amount_max = 37}
        }
    },
    render_layer = "object",
    pictures = stromatolite_variations
}

data:extend({
    stone_stromatolite
})