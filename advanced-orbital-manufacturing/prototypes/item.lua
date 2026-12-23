local item_sounds = require("__base__.prototypes.item_sounds")

data:extend({
  -- =========================================================================
  -- 0. SPACE TAB SUBGROUPS
  -- =========================================================================
  {
    type = "item-subgroup",
    name = "orbital-manufacturing-buildings",
    group = "space",
    order = "y-a[orbital-manufacturing-buildings]"
  },
  {
    type = "item-subgroup",
    name = "orbital-manufacturing-modules",
    group = "space",
    order = "y-b[orbital-manufacturing-modules]"
  },
  {
    type = "item-subgroup",
    name = "orbital-manufacturing-compute",
    group = "space",
    order = "y-c[orbital-manufacturing-compute]"
  },

  -- =========================================================================
  -- 1. ORBITAL BUILDINGS (Space Tab — Row 1)
  -- =========================================================================
  {
    type = "item",
    name = "orbital-manufacturer",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/orbital-manufacturer.png",
    icon_size = 64,
    subgroup = "orbital-manufacturing-buildings",
    order = "a[orbital-manufacturer]",
    inventory_move_sound = item_sounds.mechanical_inventory_move,
    pick_sound = item_sounds.mechanical_inventory_pickup,
    drop_sound = item_sounds.mechanical_inventory_move,
    place_result = "orbital-manufacturer",
    stack_size = 10,
    weight = 100 * kg
  },
  {
    type = "item",
    name = "particle-accelerator",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/particle-accelerator.png",
    icon_size = 256,
    subgroup = "orbital-manufacturing-buildings",
    order = "b[particle-accelerator]",
    inventory_move_sound = item_sounds.mechanical_inventory_move,
    pick_sound = item_sounds.mechanical_inventory_pickup,
    drop_sound = item_sounds.mechanical_inventory_move,
    place_result = "particle-accelerator",
    stack_size = 1,
    weight = 100000 * kg
  },
  {
    type = "item",
    name = "field-projector",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/field-projector.png",
    icon_size = 256,
    subgroup = "orbital-manufacturing-buildings",
    order = "c[field-projector]",
    inventory_move_sound = item_sounds.mechanical_inventory_move,
    pick_sound = item_sounds.mechanical_inventory_pickup,
    drop_sound = item_sounds.mechanical_inventory_move,
    place_result = "field-projector",
    stack_size = 5,
    weight = 200 * kg -- 5 per rocket launch
  },
  {
    type = "item",
    name = "planetary-field-projector",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/planetary-field-projector.png",
    icon_size = 256,
    subgroup = "orbital-manufacturing-buildings",
    order = "d[planetary-field-projector]",
    inventory_move_sound = item_sounds.mechanical_inventory_move,
    pick_sound = item_sounds.mechanical_inventory_pickup,
    drop_sound = item_sounds.mechanical_inventory_move,
    place_result = "planetary-field-projector",
    stack_size = 20,
    weight = 40 * kg -- 20 per rocket launch
  },
  {
    type = "item",
    name = "radiative-thermal-manifold",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/radiative-thermal-manifold.png",
    icon_size = 256,
    subgroup = "orbital-manufacturing-buildings",
    order = "e[radiative-thermal-manifold]",
    inventory_move_sound = item_sounds.mechanical_inventory_move,
    pick_sound = item_sounds.mechanical_inventory_pickup,
    drop_sound = item_sounds.mechanical_inventory_move,
    place_result = "radiative-thermal-manifold",
    stack_size = 10,
    weight = 200 * kg
  },
  {
    type = "item",
    name = "compute-array",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/compute-array.png",
    icon_size = 256,
    subgroup = "orbital-manufacturing-buildings",
    order = "f[compute-array]",
    inventory_move_sound = item_sounds.electric_large_inventory_move,
    pick_sound = item_sounds.electric_large_inventory_pickup,
    drop_sound = item_sounds.electric_large_inventory_move,
    place_result = "compute-array",
    stack_size = 20,
    weight = 40 * kg
  },
  {
    type = "item",
    name = "orbital-research-laboratory",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/orbital-research-laboratory-icon.png",
    icon_size = 256,
    subgroup = "orbital-manufacturing-buildings",
    order = "g[orbital-research-laboratory]",
    inventory_move_sound = item_sounds.electric_large_inventory_move,
    pick_sound = item_sounds.electric_large_inventory_pickup,
    drop_sound = item_sounds.electric_large_inventory_move,
    place_result = "orbital-research-laboratory",
    stack_size = 10,
    weight = 200 * kg -- 5 per rocket launch
  },

  -- =========================================================================
  -- 2. ORBITAL MEGASTRUCTURE MODULES (Space Tab — Row 2)
  -- =========================================================================
  {
    type = "item",
    name = "toroidal-coil-section",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/toroidal-coil-section.png",
    icon_size = 256,
    subgroup = "orbital-manufacturing-modules",
    order = "a[toroidal-coil-section]",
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
    subgroup = "orbital-manufacturing-modules",
    order = "b[rf-accelerator-cryomodule]",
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
    subgroup = "orbital-manufacturing-modules",
    order = "c[collider-detector-core]",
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
    subgroup = "orbital-manufacturing-modules",
    order = "d[collider-shielding-segment]",
    inventory_move_sound = item_sounds.mechanical_inventory_move,
    pick_sound = item_sounds.mechanical_inventory_pickup,
    drop_sound = item_sounds.mechanical_inventory_move,
    stack_size = 1,
    weight = 1000 * kg
  },

  -- =========================================================================
  -- 3. SOLID-STATE STORAGE & COMPUTE INTERMEDIATES (Space Tab — Row 3)
  -- =========================================================================
  {
    type = "item",
    name = "diamond-substrate-storage",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/diamond-substrate-storage.png",
    icon_size = 256,
    subgroup = "orbital-manufacturing-compute",
    order = "a[diamond-substrate-storage]",
    inventory_move_sound = item_sounds.electric_small_inventory_move,
    pick_sound = item_sounds.electric_small_inventory_pickup,
    drop_sound = item_sounds.electric_small_inventory_move,
    stack_size = 50,
    weight = 5 * kg
  },
  {
    type = "item",
    name = "solid-state-storage-matrix",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/solid-state-storage-matrix.png",
    icon_size = 256,
    subgroup = "orbital-manufacturing-compute",
    order = "b[solid-state-storage-matrix]",
    inventory_move_sound = item_sounds.electric_small_inventory_move,
    pick_sound = item_sounds.electric_small_inventory_pickup,
    drop_sound = item_sounds.electric_small_inventory_move,
    stack_size = 50,
    weight = 20 * kg
  },
  {
    type = "item",
    name = "depleted-storage-matrix",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/depleted-storage-matrix.png",
    icon_size = 256,
    subgroup = "orbital-manufacturing-compute",
    order = "b[solid-state-storage-matrix]-z[depleted]",
    inventory_move_sound = item_sounds.electric_small_inventory_move,
    pick_sound = item_sounds.electric_small_inventory_pickup,
    drop_sound = item_sounds.electric_small_inventory_move,
    stack_size = 50,
    weight = 20 * kg
  },
  {
    type = "tool",
    name = "heuristic-dataset",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/heuristic-dataset.png",
    icon_size = 256,
    subgroup = "orbital-manufacturing-datasets",
    order = "a[heuristic-dataset]",
    inventory_move_sound = item_sounds.science_inventory_move,
    pick_sound = item_sounds.science_inventory_pickup,
    drop_sound = item_sounds.science_inventory_move,
    stack_size = 200,
    weight = 1 * kg,
    durability = 1,
    durability_description_key = "description.science-pack-remaining-amount-key",
    factoriopedia_durability_description_key = "description.factoriopedia-science-pack-remaining-amount-key",
    durability_description_value = "description.science-pack-remaining-amount-value"
  },
  -- =========================================================================
  -- 4. PULSE-DISCHARGE ACCUMULATOR (Production Tab — Energy Subgroup)
  -- =========================================================================
  {
    type = "item",
    name = "pulse-discharge-accumulator",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/pulse-discharge-accumulator.png",
    icon_size = 256,
    subgroup = "energy",
    order = "e[accumulator]-d[pulse-discharge-accumulator]",
    inventory_move_sound = item_sounds.electric_large_inventory_move,
    pick_sound = item_sounds.electric_large_inventory_pickup,
    drop_sound = item_sounds.electric_large_inventory_move,
    place_result = "pulse-discharge-accumulator",
    stack_size = 20,
    weight = 100 * kg -- 10 per rocket launch
  }
})