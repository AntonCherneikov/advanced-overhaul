local low_gravity_condition = {
  {
    property = "gravity",
    min = 0,
    max = 3
  }
}

data:extend({
  -- =========================================================================
  -- 1. RECIPE CATEGORIES
  -- =========================================================================
  {
    type = "recipe-category",
    name = "particle-acceleration"
  },
  {
    type = "recipe-category",
    name = "compute"
  },
  {
    type = "recipe-category",
    name = "radiative-heat-rejection"
  },

  -- =========================================================================
  -- 2. ORBITAL BUILDINGS
  -- =========================================================================
  {
    type = "recipe",
    name = "orbital-manufacturer",
    categories = {"crafting"},
    enabled = false,
    energy_required = 20,
    ingredients = {
      {type = "item", name = "assembling-machine-3",  amount = 2},
      {type = "item", name = "quantum-processor",     amount = 20},
      {type = "item", name = "fulgoran-ai-core",      amount = 20},
      {type = "item", name = "low-density-structure", amount = 50},
      {type = "item", name = "iridium-clad-plating",  amount = 40}
    },
    results = {
      {type = "item", name = "orbital-manufacturer", amount = 1}
    },
    main_product = "orbital-manufacturer",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "particle-accelerator",
    categories = {"crafting"},
    enabled = false,
    energy_required = 120,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "toroidal-coil-section",      amount = 18},
      {type = "item", name = "rf-accelerator-cryomodule",  amount = 8},
      {type = "item", name = "collider-detector-core",     amount = 2},
      {type = "item", name = "collider-shielding-segment", amount = 12}
    },
    results = {
      {type = "item", name = "particle-accelerator", amount = 1}
    },
    main_product = "particle-accelerator",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "field-projector",
    categories = {"crafting"},
    enabled = false,
    energy_required = 30,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "unbihexium-clad-plate",      amount = 100},
      {type = "item", name = "toroidal-coil-section",      amount = 4},
      {type = "item", name = "rf-accelerator-cryomodule",  amount = 2},
      {type = "item", name = "collider-detector-core",     amount = 1},
      {type = "item", name = "collider-shielding-segment", amount = 4}
    },
    results = {
      {type = "item", name = "field-projector", amount = 1}
    },
    main_product = "field-projector",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "planetary-field-projector",
    categories = {"crafting"},
    enabled = false,
    energy_required = 30,
    surface_conditions = {
      {
        property = "gravity",
        min = 3
      }
    },
    ingredients = {
      {type = "item", name = "unbihexium-clad-plate",      amount = 25},
      {type = "item", name = "toroidal-coil-section",      amount = 1},
      {type = "item", name = "rf-accelerator-cryomodule",  amount = 1},
      {type = "item", name = "collider-detector-core",     amount = 1},
      {type = "item", name = "collider-shielding-segment", amount = 1}
    },
    results = {
      {type = "item", name = "planetary-field-projector", amount = 1}
    },
    main_product = "planetary-field-projector",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "radiative-thermal-manifold",
    categories = {"crafting"},
    enabled = false,
    energy_required = 30,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "unbihexium-clad-plate", amount = 30},
      {type = "item", name = "toroidal-coil-section", amount = 1},
      {type = "item", name = "braided-carbon-tube",   amount = 40},
      {type = "item", name = "tungsten-carbide",      amount = 50},
      {type = "item", name = "quantum-processor",     amount = 25}
    },
    results = {
      {type = "item", name = "radiative-thermal-manifold", amount = 1}
    },
    main_product = "radiative-thermal-manifold",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "compute-array",
    categories = {"crafting"},
    enabled = false,
    energy_required = 25,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "quantum-processor",          amount = 50},
      {type = "item", name = "solid-state-storage-matrix", amount = 16},
      {type = "item", name = "fulgoran-ai-core",           amount = 4},
      {type = "item", name = "fiber-optic-cable",          amount = 80},
      {type = "item", name = "invar-accelerator-rail",     amount = 10},
      {type = "item", name = "unbihexium-clad-plate",      amount = 12}
    },
    results = {
      {type = "item", name = "compute-array", amount = 1}
    },
    main_product = "compute-array",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "orbital-research-laboratory",
    categories = {"cybernetics"},
    enabled = false,
    energy_required = 30,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "quantum-processor",          amount = 128},
      {type = "item", name = "solid-state-storage-matrix", amount = 64},
      {type = "item", name = "fulgoran-ai-core",           amount = 256},
      {type = "item", name = "unbihexium-clad-plate",      amount = 32},
      {type = "item", name = "fiber-optic-cable",          amount = 512}
    },
    results = {
      {type = "item", name = "orbital-research-laboratory", amount = 1}
    },
    main_product = "orbital-research-laboratory",
    allow_productivity = false,
    auto_recycle = false
  },

  -- =========================================================================
  -- 3. ORBITAL MEGASTRUCTURE MODULES
  -- =========================================================================
  {
    type = "recipe",
    name = "toroidal-coil-section",
    categories = {"crafting"},
    enabled = false,
    energy_required = 45,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "invar-accelerator-rail", amount = 10},
      {type = "item", name = "magnetic-field-coil",    amount = 110},
      {type = "item", name = "braided-carbon-tube",    amount = 30},
      {type = "item", name = "beryllium-carbide",      amount = 80}
    },
    results = {
      {type = "item", name = "toroidal-coil-section", amount = 1}
    },
    main_product = "toroidal-coil-section",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "rf-accelerator-cryomodule",
    categories = {"crafting-with-fluid"},
    enabled = false,
    energy_required = 60,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "silicon-carbide",     amount = 125},
      {type = "item", name = "superconductor",      amount = 50},
      {type = "item", name = "braided-carbon-tube", amount = 15}
    },
    results = {
      {type = "item", name = "rf-accelerator-cryomodule", amount = 1}
    },
    main_product = "rf-accelerator-cryomodule",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "collider-detector-core",
    categories = {"crafting"},
    enabled = false,
    energy_required = 90,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "quantum-processor", amount = 125},
      {type = "item", name = "fiber-optic-cable", amount = 550},
      {type = "item", name = "spallation-target", amount = 10}
    },
    results = {
      {type = "item", name = "collider-detector-core", amount = 1}
    },
    main_product = "collider-detector-core",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "collider-shielding-segment",
    categories = {"crafting"},
    enabled = false,
    energy_required = 40,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "regolith-refined-concrete", amount = 400},
      {type = "item", name = "uranium-238",               amount = 50},
      {type = "item", name = "tungsten-carbide",          amount = 20}
    },
    results = {
      {type = "item", name = "collider-shielding-segment", amount = 1}
    },
    main_product = "collider-shielding-segment",
    allow_productivity = false,
    auto_recycle = false
  },

  -- =========================================================================
  -- 4. SOLID-STATE DIAMOND STORAGE CHAIN
  -- =========================================================================
  {
    type = "recipe",
    name = "diamond-substrate-storage",
    categories = {"electromagnetics"},
    enabled = false,
    energy_required = 12,
    ingredients = {
      {type = "item",  name = "diamond-grit",      amount = 8},
      {type = "fluid", name = "deposition-plasma", amount = 20},
      {type = "fluid", name = "ion-beam",          amount = 15}
    },
    results = {
      {type = "item", name = "diamond-substrate-storage", amount = 1}
    },
    main_product = "diamond-substrate-storage",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "solid-state-storage-matrix",
    categories = {"cybernetics"},
    enabled = false,
    energy_required = 20,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "diamond-substrate-storage", amount = 8},
      {type = "item", name = "promethium-plate",          amount = 8},
      {type = "item", name = "fiber-optic-cable",         amount = 4},
      {type = "item", name = "silicon-carbide",           amount = 1},
      {type = "item", name = "superconductor",            amount = 2}
    },
    results = {
      {type = "item", name = "solid-state-storage-matrix", amount = 4}
    },
    main_product = "solid-state-storage-matrix",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "storage-matrix-reformatting",
    icons = {
      {
        icon = "__advanced-orbital-manufacturing__/graphics/icons/solid-state-storage-matrix.png",
        icon_size = 256
      },
      {
        icon = "__advanced-orbital-manufacturing__/graphics/icons/depleted-storage-matrix.png",
        icon_size = 256,
        scale = 0.065,
        shift = {-8, -8}
      }
    },
    subgroup = "orbital-manufacturing-compute",
    order = "b[solid-state-storage-matrix]-za[reformatting]",
    categories = {"electromagnetics"},
    enabled = false,
    energy_required = 8,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item",  name = "depleted-storage-matrix",   amount = 1},
      {type = "item",  name = "diamond-substrate-storage", amount = 2},
      {type = "fluid", name = "ion-beam",                  amount = 15}
    },
    results = {
      {type = "item", name = "solid-state-storage-matrix", amount = 1}
    },
    allow_productivity = false,
    auto_recycle = false
  },

  -- =========================================================================
  -- 5. COMPUTE RECIPES
  -- =========================================================================
  {
    type = "recipe",
    name = "heuristic-dataset",
    categories = {"compute"},
    enabled = false,
    energy_required = 10,
    ingredients = {
      {type = "fluid", name = "water", amount = 120}
    },
    results = {
      {type = "item", name = "heuristic-dataset", amount = 1}
    },
    main_product = "heuristic-dataset",
    allow_productivity = true,
    auto_recycle = false
  },
  -- =========================================================================
  -- 6. PULSE-DISCHARGE ACCUMULATOR
  -- =========================================================================
  {
    type = "recipe",
    name = "pulse-discharge-accumulator",
    categories = {"crafting"},
    enabled = false,
    energy_required = 20,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "superconducting-accumulator", amount = 2},
      {type = "item", name = "magnetic-field-coil",         amount = 24},
      {type = "item", name = "supercapacitor",              amount = 32},
      {type = "item", name = "unbihexium-clad-plate",       amount = 12},
      {type = "item", name = "fulgoran-ai-core",            amount = 4}
    },
    results = {
      {type = "item", name = "pulse-discharge-accumulator", amount = 1}
    },
    main_product = "pulse-discharge-accumulator",
    allow_productivity = true,
    auto_recycle = false
  },

  -- =========================================================================
  -- 7. HIDDEN FIXED RECIPES
  -- =========================================================================
  {
    type = "recipe",
    name = "radiative-heat-rejection",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/radiative-thermal-manifold.png",
    icon_size = 256,
    subgroup = "orbital-manufacturing-buildings",
    categories = {"radiative-heat-rejection"},
    enabled = true,
    hidden = true,
    hide_from_player_crafting = true,
    energy_required = 1,
    ingredients = {},
    results = {},
    allow_productivity = false,
    allow_decomposition = false,
    auto_recycle = false
  }
})