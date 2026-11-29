local item_sounds = require("__base__.prototypes.item_sounds")

data:extend({
  {
    type = "item",
    name = "orbital-manufacturer",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/orbital-manufacturer.png",
    icon_size = 64,
	subgroup = "space-platform",
    order = "h[orbital-manufacturer]",
    inventory_move_sound = item_sounds.mechanical_inventory_move,
    pick_sound = item_sounds.mechanical_inventory_pickup,
    drop_sound = item_sounds.mechanical_inventory_move,
    place_result = "orbital-manufacturer",
    stack_size = 10,
    weight = 100 * kg
  }
})

local item_sounds = require("__base__.prototypes.item_sounds")

data:extend({
  {
    type = "item",
    name = "particle-accelerator",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/particle-accelerator.png",
    icon_size = 256,
    subgroup = "space-platform",
    order = "i[particle-accelerator]",
    inventory_move_sound = item_sounds.mechanical_inventory_move,
    pick_sound = item_sounds.mechanical_inventory_pickup,
    drop_sound = item_sounds.mechanical_inventory_move,
    place_result = "particle-accelerator",
    stack_size = 1,
    weight = 100000 * kg
  }
})

local item_sounds = require("__base__.prototypes.item_sounds")

data:extend({
  {
    type = "item",
    name = "toroidal-coil-section",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/toroidal-coil-section.png",
    icon_size = 256,
    subgroup = "space-platform",
    order = "i[particle-accelerator]-a[toroidal-coil-section]",
    inventory_move_sound = item_sounds.mechanical_inventory_move,
    pick_sound = item_sounds.mechanical_inventory_pickup,
    drop_sound = item_sounds.mechanical_inventory_move,
    stack_size = 1,
    weight = 1000 * kg -- 1,000,000 (1 per rocket launch)
  },
  {
    type = "item",
    name = "rf-accelerator-cryomodule",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/rf-accelerator-cryomodule.png",
    icon_size = 256,
    subgroup = "space-platform",
    order = "i[particle-accelerator]-b[rf-accelerator-cryomodule]",
    inventory_move_sound = item_sounds.mechanical_inventory_move,
    pick_sound = item_sounds.mechanical_inventory_pickup,
    drop_sound = item_sounds.mechanical_inventory_move,
    stack_size = 1,
    weight = 1000 * kg
  },
  {
    type = "item",
    name = "collider-detector-core",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/collider-detector-core.png",
    icon_size = 256,
    subgroup = "space-platform",
    order = "i[particle-accelerator]-c[collider-detector-core]",
    inventory_move_sound = item_sounds.mechanical_inventory_move,
    pick_sound = item_sounds.mechanical_inventory_pickup,
    drop_sound = item_sounds.mechanical_inventory_move,
    stack_size = 1,
    weight = 1000 * kg
  },
  {
    type = "item",
    name = "collider-shielding-segment",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/collider-shielding-segment.png",
    icon_size = 256,
    subgroup = "space-platform",
    order = "i[particle-accelerator]-d[collider-shielding-segment]",
    inventory_move_sound = item_sounds.mechanical_inventory_move,
    pick_sound = item_sounds.mechanical_inventory_pickup,
    drop_sound = item_sounds.mechanical_inventory_move,
    stack_size = 1,
    weight = 1000 * kg
  }
})

local item_sounds = require("__base__.prototypes.item_sounds")

data:extend({
  {
    type = "item",
    name = "field-projector",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/field-projector.png",
    icon_size = 256,
    subgroup = "space-platform",
    order = "j[field-projector]",
    inventory_move_sound = item_sounds.mechanical_inventory_move,
    pick_sound = item_sounds.mechanical_inventory_pickup,
    drop_sound = item_sounds.mechanical_inventory_move,
    place_result = "field-projector",
    stack_size = 5,
    weight = 200 * kg -- 5 per rocket launch
  }
})