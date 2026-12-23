-- prototypes/ai-faction-item.lua
-- Faction-exclusive items for aom_ai_faction.

local item_sounds = require("__base__.prototypes.item_sounds")

data:extend({
  {
    type = "item",
    name = "aom-ai-fusion-reactor",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/ai-fusion-reactor.png",
    icon_size = 256,
    subgroup = "energy",
    order = "g[fusion-energy]-z[aom-ai-fusion-reactor]",
    hidden_in_factoriopedia = true,
    inventory_move_sound = item_sounds.electric_large_inventory_move,
    pick_sound = item_sounds.electric_large_inventory_pickup,
    drop_sound = item_sounds.electric_large_inventory_move,
    place_result = "aom-ai-fusion-reactor",
    stack_size = 5,
    weight = 1000 * kg
  },
  {
    type = "item",
    name = "aom-ai-fusion-generator",
    icon = (data.raw.item["fusion-generator"] and data.raw.item["fusion-generator"].icon)
      or "__space-age__/graphics/icons/fusion-generator.png",
    icon_size = (data.raw.item["fusion-generator"] and data.raw.item["fusion-generator"].icon_size) or 64,
    subgroup = "energy",
    order = "g[fusion-energy]-za[aom-ai-fusion-generator]",
    hidden_in_factoriopedia = true,
    inventory_move_sound = item_sounds.electric_large_inventory_move,
    pick_sound = item_sounds.electric_large_inventory_pickup,
    drop_sound = item_sounds.electric_large_inventory_move,
    place_result = "aom-ai-fusion-generator",
    stack_size = 5,
    weight = 1000 * kg
  }
})