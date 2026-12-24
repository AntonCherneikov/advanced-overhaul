data:extend({
  -- ==========================================
  -- IRIDIUM & PLATINUM PROCESSING
  -- ==========================================
  {
    type = "recipe",
    name = "iridium-asteroid-crushing",
    categories = {"crushing"},
    enabled = true,
    energy_required = 2,
    ingredients = {
      {type = "item", name = "iridium-asteroid-chunk", amount = 1}
    },
    results = {
      {type = "item", name = "iridium-ore", amount = 10}
    },
    subgroup = "iridium-processing",
    order = "a[crushing]",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "iridium-magnetic-separation",
    categories = {"electromagnetics"},
    enabled = true,
    energy_required = 4,
    ingredients = {
      {type = "item", name = "iridium-ore", amount = 10}
    },
    results = {
      {type = "item", name = "platinum-group-metals", amount_min = 2, amount_max = 4},
      {type = "item", name = "iron-ore",              amount_min = 2, amount_max = 5},
      {type = "item", name = "copper-ore",            amount_min = 2, amount_max = 5},
      {type = "item", name = "basaltic-slag",         amount_min = 0, amount_max = 5}
    },
    main_product = "platinum-group-metals",
    icon = "__advanced-asteroid-belts__/graphics/icons/platinum-group-metals.png",
    icon_size = 256,
    subgroup = "iridium-processing",
    order = "b[separation]",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "iridium-solution",
    categories = {"chemistry"},
    enabled = true,
    energy_required = 4,
    ingredients = {
      {type = "item",  name = "platinum-group-metals", amount = 5},
      {type = "fluid", name = "nitric-acid",           amount = 50}
    },
    results = {
      {type = "fluid", name = "iridium-solution", amount = 30},
      {type = "fluid", name = "toxic-wastewater", amount = 25}
    },
    main_product = "iridium-solution",
    icon = "__advanced-asteroid-belts__/graphics/icons/iridium-solution.png",
    icon_size = 256,
    subgroup = "iridium-processing",
    order = "c[solution]",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "iridium-precipitation",
    categories = {"chemistry"},
    enabled = true,
    energy_required = 3.0,
    ingredients = {
      {type = "fluid", name = "iridium-solution", amount = 50}
    },
    results = {
      {type = "item",  name = "iridium-sponge",   amount = 4},
      {type = "fluid", name = "toxic-wastewater", amount = 20}
    },
    main_product = "iridium-sponge",
    icon = "__advanced-asteroid-belts__/graphics/icons/iridium-sponge.png",
    icon_size = 256,
    subgroup = "iridium-processing",
    order = "c[solution]-b[precipitation]",
    allow_productivity = true,
    auto_recycle = false,
    always_show_made_in = true
  },
  {
    type = "recipe",
    name = "platinum-refining",
    categories = {"chemistry"},
    enabled = false,
    energy_required = 4,
    ingredients = {
      {type = "item",  name = "platinum-group-metals", amount = 10},
      {type = "fluid", name = "sulfuric-acid",         amount = 50}
    },
    results = {
      {type = "item",  name = "platinum-plate",   amount = 6},
      {type = "item",  name = "palladium-plate",  amount = 2},
      {type = "fluid", name = "toxic-wastewater", amount = 30}
    },
    main_product = "platinum-plate",
    icon = "__advanced-asteroid-belts__/graphics/icons/platinum-plate.png",
    icon_size = 256,
    subgroup = "iridium-processing",
    order = "c[solution]-c[platinum]",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "iridium-ingot",
    categories = {"arc-smelting"},
    enabled = true,
    energy_required = 6.4,
    ingredients = {
      {type = "item",  name = "iridium-sponge",  amount = 4},
      {type = "fluid", name = "smelting-plasma", amount = 25}
    },
    results = {
      {type = "item", name = "iridium-ingot", amount = 4}
    },
    main_product = "iridium-ingot",
    icon = "__advanced-asteroid-belts__/graphics/icons/iridium-ingot.png",
    icon_size = 256,
    subgroup = "iridium-processing",
    order = "d[ingot]",
    allow_productivity = true,
    auto_recycle = false
  },

  -- ==========================================
  -- BERYLLIUM & PEGMATITE PROCESSING
  -- ==========================================
  {
    type = "recipe",
    name = "pegmatite-asteroid-crushing",
    categories = {"crushing"},
    enabled = true,
    energy_required = 2,
    ingredients = {
      {type = "item", name = "pegmatite-asteroid-chunk", amount = 1}
    },
    results = {
      {type = "item", name = "vitrified-pegmatite", amount = 10}
    },
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "beryllium-asteroid-crushing",
    categories = {"crushing"},
    energy_required = 2,
    ingredients = {
      {type = "item", name = "beryllium-asteroid-chunk", amount = 1}
    },
    results = {
      {type = "item", name = "beryllium-ore",  amount_min = 5,  amount_max = 15},
      {type = "item", name = "stone",          amount_min = 25, amount_max = 35},
      {type = "item", name = "beryllium-dust", amount_min = 1,  amount_max = 5}
    },
    main_product = "beryllium-ore",
    icon = "__advanced-asteroid-belts__/graphics/icons/beryllium-ore.png",
    icon_size = 64,
    subgroup = "beryllium-processing",
    order = "a[crushing]",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "molten-beryl",
    categories = {"metallurgy"},
    energy_required = 4,
    ingredients = {
      {type = "item", name = "beryllium-ore", amount = 10},
      {type = "item", name = "calcite",       amount = 1}
    },
    results = {
      {type = "fluid", name = "molten-beryl", amount = 100}
    },
    icon = "__advanced-asteroid-belts__/graphics/icons/molten-beryl.png",
    icon_size = 256,
    subgroup = "beryllium-processing",
    order = "b[molten]",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "quench-molten-beryl",
    categories = {"metallurgy"},
    energy_required = 3,
    ingredients = {
      {type = "fluid", name = "molten-beryl", amount = 50},
      {type = "fluid", name = "water",        amount = 250}
    },
    results = {
      {type = "item",  name = "beryllium-frit", amount_min = 2, amount_max = 4},
      {type = "item",  name = "silica",         amount_min = 1, amount_max = 3},
      {type = "fluid", name = "steam",          amount = 250}
    },
    main_product = "beryllium-frit",
    icon = "__advanced-asteroid-belts__/graphics/icons/beryllium-frit.png",
    icon_size = 256,
    subgroup = "beryllium-processing",
    order = "c[quench]",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "beryllium-sulfate",
    categories = {"chemistry"},
    energy_required = 5,
    ingredients = {
      {type = "item",  name = "beryllium-frit", amount = 5},
      {type = "fluid", name = "sulfuric-acid",  amount = 50}
    },
    results = {
      {type = "fluid", name = "beryllium-sulfate", amount = 50}
    },
    icon = "__advanced-asteroid-belts__/graphics/icons/beryllium-sulfate.png",
    icon_size = 256,
    subgroup = "beryllium-processing",
    order = "d[sulfate]",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "beryllium-ingot",
    categories = {"metallurgy"},
    energy_required = 6.4,
    ingredients = {
      {type = "fluid", name = "beryllium-sulfate", amount = 100},
      {type = "item",  name = "coal-dust",         amount = 2}
    },
    results = {
      {type = "item",  name = "beryllium-ingot",  amount = 5},
      {type = "fluid", name = "toxic-wastewater", amount = 20}
    },
    main_product = "beryllium-ingot",
    icon = "__advanced-asteroid-belts__/graphics/icons/beryllium-ingot.png",
    icon_size = 256,
    icon_mipmaps = 4,
    subgroup = "beryllium-processing",
    order = "e[ingot]",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "beryllium-carbide",
    categories = {"metallurgy"},
    energy_required = 6.4,
    ingredients = {
      {type = "fluid", name = "beryllium-sulfate", amount = 100},
      {type = "item",  name = "carbon",            amount = 2}
    },
    results = {
      {type = "item",  name = "beryllium-carbide", amount = 5},
      {type = "fluid", name = "toxic-wastewater",  amount = 20}
    },
    main_product = "beryllium-carbide",
    icon = "__advanced-asteroid-belts__/graphics/icons/beryllium-carbide.png",
    icon_size = 64,
    icon_mipmaps = 4,
    subgroup = "beryllium-processing",
    order = "f[carbide]",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "beryllium-low-density-structure",
    categories = {"metallurgy"},
    enabled = false,
    energy_required = 15,
    ingredients = {
      {type = "item", name = "beryllium-carbide", amount = 2},
      {type = "item", name = "plastic-bar",       amount = 5},
      {type = "item", name = "copper-plate",      amount = 10}
    },
    results = {
      {type = "item", name = "low-density-structure", amount = 3}
    },
    main_product = "low-density-structure",
    icon = "__advanced-asteroid-belts__/graphics/icons/beryllium-lds.png",
    icon_size = 64,
    subgroup = "beryllium-processing",
    order = "g[lds]",
    allow_productivity = true,
    auto_recycle = false
  },

  -- ==========================================
  -- CORONAL PLASMA & ANTIPROTON PROCESSING
  -- ==========================================
  {
    type = "recipe",
    name = "fill-coronal-plasma-magnetic-containment-empty",
    categories = {"electromagnetics"},
    enabled = false,
    energy_required = 9.99,
    ingredients = {
      {type = "item",  name = "magnetic-containment-storage-empty", amount = 1},
      {type = "fluid", name = "coronal-plasma",                     amount = 100}
    },
    results = {
      {type = "item", name = "coronal-plasma-magnetic-containment-storage-full", amount = 1}
    },
    main_product = "coronal-plasma-magnetic-containment-storage-full",
    subgroup = "fulgora-plasma",
    order = "c[magnetic-containment]-f[coronal-fill]",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "empty-coronal-plasma-magnetic-containment-full",
    categories = {"electromagnetics"},
    enabled = false,
    energy_required = 6.66,
    ingredients = {
      {type = "item", name = "coronal-plasma-magnetic-containment-storage-full", amount = 1}
    },
    results = {
      {type = "fluid", name = "coronal-plasma",                     amount = 100},
      {type = "item",  name = "magnetic-containment-storage-empty", amount = 1}
    },
    main_product = "coronal-plasma",
    subgroup = "fulgora-plasma",
    order = "c[magnetic-containment]-g[coronal-empty]",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "coronal-plasma-gas-separation",
    categories = {"cryogenics"},
    enabled = false,
    energy_required = 10,
    ingredients = {
      {type = "fluid", name = "coronal-plasma", amount = 100}
    },
    results = {
      {type = "fluid", name = "hydrogen",      amount = 75},
      {type = "fluid", name = "crude-helium",  amount = 45},
      {type = "fluid", name = "deuterium-gas", amount = 5, independent_probability = 0.25}
    },
    main_product = "hydrogen",
    icon = "__advanced-asteroid-belts__/graphics/icons/coronal-plasma-gas-separation.png",
    icon_size = 256,
    subgroup = "atmospheric-gases",
    order = "d[coronal]-a[gas-separation]",
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "mhd-coronal-quantum-skimming",
    categories = {"quantum-stabilization"},
    enabled = false,
    energy_required = 20,
    ingredients = {
      {type = "fluid", name = "coronal-plasma", amount = 100},
      {type = "fluid", name = "liquid-helium",  amount = 10}
    },
    results = {
      {type = "fluid", name = "antiproton", amount = 2, independent_probability = 0.22},
      {type = "fluid", name = "helium",     amount = 100}
    },
    main_product = "antiproton",
    subgroup = "fluid-recipes",
    order = "d[coronal]-b[quantum-skimming]",
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "fill-catalyzed-he3-d-cell",
    categories = {"electromagnetics"},
    enabled = false,
    energy_required = 20,
    ingredients = {
      {type = "item",  name = "magnetic-containment-capsule", amount = 1},
      {type = "fluid", name = "deuterium-gas",                amount = 25},
      {type = "fluid", name = "helium-3-gas",                 amount = 25},
      {type = "item",  name = "antiproton-penning-trap",      amount = 1}
    },
    results = {
      {type = "item", name = "catalyzed-he3-d-fuel-cell", amount = 1}
    },
    main_product = "catalyzed-he3-d-fuel-cell"
  },
  {
    type = "recipe",
    name = "penning-trap",
    categories = {"cybernetics", "electromagnetics"},
    enabled = false,
    energy_required = 10,
    ingredients = {
      {type = "item", name = "superconductor",    amount = 10},
      {type = "item", name = "platinum-plate",    amount = 4},
      {type = "item", name = "beryllium-carbide", amount = 4},
      {type = "item", name = "quantum-processor", amount = 1},
      {type = "item", name = "holmium-wire",      amount = 16}
    },
    results = {
      {type = "item", name = "penning-trap", amount = 16}
    },
    main_product = "penning-trap",
    order = "c[magnetic-storage]-x[penning-trap-empty]",
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "antiproton-bottling",
    categories = {"quantum-stabilization"},
    enabled = false,
    energy_required = 8,
    ingredients = {
      {type = "fluid", name = "antiproton",   amount = 1},
      {type = "item",  name = "penning-trap", amount = 1}
    },
    results = {
      {type = "item", name = "antiproton-penning-trap", amount = 1, ignored_by_productivity = 1}
    },
    main_product = "antiproton-penning-trap",
    order = "d[coronal]-c[antiproton-bottling]",
    allow_productivity = true,
    auto_recycle = false
  },

  -- ==========================================
  -- POSITRON & ANTIMATTER PROCESSING
  -- ==========================================
  {
    type = "recipe",
    name = "ion-beam-extraction",
    categories = {"electromagnetics"},
    enabled = false,
    energy_required = 10,
    surface_conditions = {
      {property = "gravity", min = 0, max = 3}
    },
    ingredients = {
      {type = "fluid", name = "smelting-plasma", amount = 100}
    },
    results = {
      {type = "fluid", name = "ion-beam", amount = 80},
      {type = "fluid", name = "hydrogen", amount = 12}
    },
    main_product = "ion-beam",
    order = "d[coronal]-d[ion-beam-extraction]",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "spallation-target",
    categories = {"crafting"},
    enabled = false,
    energy_required = 15,
    surface_conditions = {
      {property = "gravity", min = 0, max = 3}
    },
    ingredients = {
      {type = "item", name = "beryllium-carbide",   amount = 2},
      {type = "item", name = "silicon-carbide",     amount = 2},
      {type = "item", name = "braided-carbon-tube", amount = 1}
    },
    results = {
      {type = "item", name = "spallation-target", amount = 1}
    },
    main_product = "spallation-target",
    order = "d[coronal]-e[spallation-target]",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "positron-spallation",
    categories = {"particle-acceleration"},
    enabled = false,
    energy_required = 120,
    surface_conditions = {
      {property = "gravity", min = 0, max = 3}
    },
    ingredients = {
      {type = "fluid", name = "ion-beam",          amount = 1000},
      {type = "item",  name = "spallation-target", amount = 1}
    },
    results = {
      {type = "fluid", name = "positron", amount = 1}
    },
    main_product = "positron",
    order = "d[coronal]-f[positron-spallation]",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "positron-bottling",
    categories = {"quantum-stabilization"},
    enabled = false,
    energy_required = 8,
    surface_conditions = {
      {property = "gravity", min = 0, max = 3}
    },
    ingredients = {
      {type = "fluid", name = "positron",     amount = 1},
      {type = "item",  name = "penning-trap", amount = 1}
    },
    results = {
      {type = "item", name = "positron-penning-trap", amount = 1}
    },
    main_product = "positron-penning-trap",
    order = "d[coronal]-g[positron-bottling]",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "antihydrogen-synthesis",
    categories = {"quantum-stabilization"},
    enabled = false,
    energy_required = 30,
    surface_conditions = {
      {property = "gravity", min = 0, max = 3}
    },
    ingredients = {
      {type = "item", name = "positron-penning-trap",   amount = 1},
      {type = "item", name = "antiproton-penning-trap", amount = 1}
    },
    results = {
      {type = "fluid", name = "antihydrogen", amount = 10}
    },
    main_product = "antihydrogen",
    order = "d[coronal]-h[antihydrogen-synthesis]",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "fill-antimatter-cell",
    categories = {"electromagnetics"},
    enabled = false,
    energy_required = 20,
    ingredients = {
      {type = "item",  name = "magnetic-containment-capsule", amount = 1},
      {type = "item",  name = "unbihexium-clad-plate",        amount = 1},
      {type = "fluid", name = "antihydrogen",                 amount = 100}
    },
    results = {
      {type = "item", name = "antimatter-fuel-cell", amount = 1}
    },
    main_product = "antimatter-fuel-cell",
    allow_productivity = false,
    auto_recycle = false
  },

  -- ==========================================
  -- UNBIHEXIUM PROCESSING
  -- ==========================================
  {
    type = "recipe",
    name = "unbihexium-fluorination",
    categories = {"cryogenics"},
    enabled = false,
    energy_required = 8,
    ingredients = {
      {type = "item",  name = "unbihexite-ore", amount = 4},
      {type = "fluid", name = "fluorine",       amount = 40}
    },
    results = {
      {type = "fluid", name = "unbihexium-hexafluoride", amount = 20},
      {type = "item",  name = "basaltic-slag",           amount = 2}
    },
    main_product = "unbihexium-hexafluoride",
    subgroup = "fluid-recipes",
    order = "z[unbihexium]-a[fluorination]",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "unbihexium-clad-plate",
    categories = {"electromagnetics"},
    enabled = false,
    energy_required = 12,
    ingredients = {
      {type = "fluid", name = "unbihexium-hexafluoride", amount = 20},
      {type = "fluid", name = "ion-beam",                amount = 25},
      {type = "item",  name = "palladium-plate",         amount = 2}
    },
    results = {
      {type = "item",  name = "unbihexium-clad-plate", amount = 2},
      {type = "fluid", name = "fluorine",              amount = 30, ignored_by_productivity = 30}
    },
    main_product = "unbihexium-clad-plate",
    subgroup = "aab-exotic-materials",
    order = "c[unbihexium]-01[unbihexium-clad-plate]",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "unbihexium-nuclei-isolation",
    categories = {"electromagnetics"},
    enabled = false,
    energy_required = 16,
    ingredients = {
      {type = "fluid", name = "unbihexium-hexafluoride", amount = 10},
      {type = "fluid", name = "ion-beam",                amount = 10}
    },
    results = {
      {type = "fluid", name = "unbihexium-nuclei", amount = 1},
      {type = "fluid", name = "fluorine",          amount = 15, ignored_by_productivity = 15}
    },
    main_product = "unbihexium-nuclei",
    subgroup = "aab-exotic-materials",
    order = "c[unbihexium]-02[unbihexium-nuclei-isolation]",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "unbihexium-nuclei-bottling",
    categories = {"electromagnetics"},
    enabled = false,
    energy_required = 8,
    ingredients = {
      {type = "fluid", name = "unbihexium-nuclei", amount = 10},
      {type = "item",  name = "penning-trap",      amount = 1}
    },
    results = {
      {type = "item", name = "unbihexium-penning-trap", amount = 1}
    },
    main_product = "unbihexium-penning-trap",
    subgroup = "fulgora-plasma",
    order = "b[traps]-05a[unbihexium-nuclei-bottling]",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "unbihexium-nuclei-unbottling",
    categories = {"electromagnetics"},
    enabled = false,
    energy_required = 4,
    ingredients = {
      {type = "item", name = "unbihexium-penning-trap", amount = 1}
    },
    results = {
      {type = "fluid", name = "unbihexium-nuclei", amount = 10},
      {type = "item",  name = "penning-trap",      amount = 1}
    },
    main_product = "unbihexium-nuclei",
    subgroup = "fulgora-plasma",
    order = "b[traps]-05b[unbihexium-nuclei-unbottling]",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "unbihexium-positron-sparking",
    categories = {"particle-acceleration"},
    enabled = false,
    energy_required = 200,
    ingredients = {
      {type = "fluid", name = "unbihexium-nuclei", amount = 2}
    },
    results = {
      {type = "fluid", name = "positron", amount = 20}
    },
    main_product = "positron",
    subgroup = "fluid-recipes",
    order = "z[unbihexium]-f[positron-sparking]",
    allow_productivity = true,
    auto_recycle = false
  },

  -- ==========================================
  -- REGOLITH PROCESSING
  -- ==========================================
  {
    type = "recipe",
    name = "regolith-crushing",
    order = "a[regolith]-a[regolith-crushing]",
    subgroup = "space-platform-tiles",
    categories = {"crushing"},
    energy_required = 2,
    ingredients = {
      {type = "item", name = "regolith", amount = 10}
    },
    results = {
      {type = "item", name = "regolith-sand", amount = 8}
    },
    icon = "__advanced-asteroid-belts__/graphics/icons/regolith-sand.png",
    icon_size = 256,
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "regolith-smelting",
    categories = {"smelting"},
    enabled = false,
    energy_required = 3.2,
    ingredients = {
      {type = "item", name = "regolith-sand", amount = 2}
    },
    results = {
      {type = "item", name = "regolith-brick", amount = 1}
    },
    icon = "__advanced-asteroid-belts__/graphics/icons/regolith-brick.png",
    icon_size = 64,
    icon_mipmaps = 4,
    subgroup = "space-platform-tiles",
    order = "a[regolith]-b[brick]",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "regolith-concrete",
    categories = {"metallurgy", "crafting-with-fluid"},
    enabled = false,
    energy_required = 3.2,
    ingredients = {
      {type = "item",  name = "regolith-brick", amount = 4},
      {type = "item",  name = "iron-ore",       amount = 1},
      {type = "fluid", name = "water",          amount = 100}
    },
    results = {
      {type = "item", name = "regolith-concrete", amount = 10}
    },
    icon = "__advanced-asteroid-belts__/graphics/icons/regolith-concrete.png",
    icon_size = 64,
    icon_mipmaps = 4,
    subgroup = "space-platform-tiles",
    order = "b[concrete]-a[normal]",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "regolith-refined-concrete",
    categories = {"metallurgy", "crafting"},
    enabled = false,
    energy_required = 3.2,
    ingredients = {
      {type = "item", name = "regolith-concrete",   amount = 20},
      {type = "item", name = "braided-carbon-tube", amount = 8},
      {type = "item", name = "silicon-carbide",     amount = 10}
    },
    results = {
      {type = "item", name = "regolith-refined-concrete", amount = 10}
    },
    icon = "__advanced-asteroid-belts__/graphics/icons/regolith-refined-concrete.png",
    icon_size = 64,
    icon_mipmaps = 4,
    subgroup = "space-platform-tiles",
    order = "b[concrete]-c[regolith-refined]",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "arc-smelt-regolith",
    categories = {"arc-smelting"},
    enabled = false,
    energy_required = 5,
    ingredients = {
      {type = "item", name = "regolith-sand", amount = 50}
    },
    results = {
      {type = "fluid", name = "molten-regolith", amount = 50},
      {type = "item",  name = "basaltic-slag",   amount = 2}
    },
    main_product = "molten-regolith",
    icon = "__advanced-asteroid-belts__/graphics/icons/arc-smelt-regolith.png",
    icon_size = 256,
    subgroup = "aab-space-fluids",
    order = "c[regolith]-01a[arc-smelt-regolith]",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "separate-molten-regolith",
    categories = {"metallurgy"},
    enabled = false,
    energy_required = 4,
    ingredients = {
      {type = "fluid", name = "molten-regolith", amount = 50}
    },
    results = {
      {type = "fluid", name = "molten-silicon", amount = 25},
      {type = "item",  name = "glass", amount_min = 12, amount_max = 24},
      {type = "item",  name = "stone", amount_min = 4, amount_max = 16},
  	  {type = "item", name = "carbon", amount_min = 2, amount_max = 12}
    },
    main_product = "molten-silicon",
    icon = "__advanced-asteroid-belts__/graphics/icons/molten-regolith.png",
    icon_size = 256,
    subgroup = "aab-space-fluids",
    order = "c[regolith]-01b[separate-molten-regolith]",
    allow_productivity = true,
    auto_recycle = false
  },
				
  -- ==========================================
  -- CLATHRATE HYDRATE PROCESSING
  -- ==========================================
  {
    type = "recipe",
    name = "clathrate-crushing",
    order = "b[clathrate]-a[clathrate-crushing]",
    subgroup = "space-platform-tiles",
    categories = {"crushing"},
    energy_required = 2,
    ingredients = {
      {type = "item", name = "clathrate-hydrate", amount = 10}
    },
    results = {
      {type = "item", name = "ice", amount = 6},
      {type = "item", name = "clathrate-volatile-ice", amount = 2}
    },
    icon = "__advanced-asteroid-belts__/graphics/icons/clathrate-volatile.png",
    icon_size = 256,
    allow_productivity = true,
    auto_recycle = false
  },

  {
    type = "recipe",
    name = "clathrate-volatile-fractionation",
    categories = {"oil-processing"},
    enabled = false,
    energy_required = 5,
    ingredients = {
      {type = "item",  name = "clathrate-volatile-ice", amount = 10},
      {type = "fluid", name = "steam",                  amount = 50}
    },
    results = {
      {type = "fluid", name = "carbon-dioxide", amount = 110},
      {type = "fluid", name = "methane",    amount = 60},
      {type = "fluid", name = "ammonia",        amount = 30}
    },
    icon = "__advanced-asteroid-belts__/graphics/icons/clathrate-volatile.png",
    icon_size = 256,
    subgroup = "fluid-recipes",
    order = "b[clathrate]-b[clathrate-volatile-fractionation]",
    allow_productivity = true,
    auto_recycle = false
  },
		
  -- ==========================================
  -- PROMETHIUM & DIAMOND PROCESSING
  -- ==========================================

  -- 1. Orbital Crushing (Crusher)
  {
    type = "recipe",
    name = "promethium-asteroid-crushing",
    categories = {"crushing"},
    enabled = false,
    energy_required = 4,
    ingredients = {
      {type = "item", name = "promethium-asteroid-chunk", amount = 1}
    },
    results = {
      {type = "item", name = "promethium-shard", amount_min = 1, amount_max = 2, independent_probability = 0.35},
      {type = "item", name = "carbon",           amount_min = 1, amount_max = 3, independent_probability = 0.50}
    },
    main_product = "promethium-shard",
    icon = "__advanced-asteroid-belts__/graphics/icons/promethium-shard.png",
    icon_size = 256,
    subgroup = "space-crushing",
    order = "d[promethium-asteroid-crushing]",
    allow_productivity = true,
    auto_recycle = false
  },

  -- 2. Acid Leaching: Separate Promethium from Clean Diamond (Chemical Plant)
  {
    type = "recipe",
    name = "promethium-acid-leaching",
    categories = {"chemistry"},
    enabled = false,
    energy_required = 5,
    ingredients = {
      {type = "item",  name = "promethium-shard", amount = 4},
      {type = "fluid", name = "sulfuric-acid",    amount = 12}
    },
    results = {
      {type = "item",  name = "diamond-shard",       amount = 4},
      {type = "fluid", name = "promethium-solution", amount = 50}
    },
    main_product = "promethium-solution",
    icon = "__advanced-asteroid-belts__/graphics/icons/promethium-solution.png",
    icon_size = 256,
    subgroup = "aab-exotic-materials",
    order = "a[promethium]-01b[promethium-acid-leaching]",
    allow_productivity = true,
    auto_recycle = false
  },

  -- 3A. Promethium Reduction & Casting (Foundry)
  {
    type = "recipe",
    name = "promethium-plate",
    categories = {"metallurgy"},
    enabled = false,
    energy_required = 6.4,
    ingredients = {
      {type = "fluid", name = "promethium-solution", amount = 100},
      {type = "item",  name = "coal-dust",           amount = 2}
    },
    results = {
      {type = "item",  name = "promethium-plate", amount = 5},
      {type = "fluid", name = "toxic-wastewater", amount = 20}
    },
    main_product = "promethium-plate",
    icon = "__advanced-asteroid-belts__/graphics/icons/promethium-plate.png",
    icon_size = 256,
    subgroup = "aab-exotic-materials",
    order = "a[promethium]-02[promethium-plate]",
    allow_productivity = true,
    auto_recycle = false
  },

  -- 3B. Diamond Milling (Crusher)
  {
    type = "recipe",
    name = "diamond-grit",
    categories = {"crushing"},
    enabled = false,
    energy_required = 3,
    ingredients = {
      {type = "item", name = "diamond-shard", amount = 2}
    },
    results = {
      {type = "item", name = "diamond-grit", amount_min = 8, amount_max = 16}
    },
    main_product = "diamond-grit",
    icon = "__advanced-asteroid-belts__/graphics/icons/diamond-grit.png",
    icon_size = 256,
    subgroup = "aab-exotic-materials",
    order = "b[diamond]-02[diamond-grit]",
    allow_productivity = true,
    auto_recycle = false
  },

  -- 4. Ion Implantation — Replaces Nauvis Breeder Doping (Electromagnetic Plant)
  {
    type = "recipe",
    name = "ion-implanted-silicon-wafer",
    categories = {"electromagnetics"},
    enabled = false,
    energy_required = 4,
    ingredients = {
      {type = "item",  name = "silicon-wafer", amount = 1},
      {type = "fluid", name = "ion-beam",      amount = 10}
    },
    results = {
      {type = "item", name = "purified-silicon-wafer", amount = 1}
    },
    main_product = "purified-silicon-wafer",
    subgroup = "aab-exotic-materials",
    order = "b[diamond]-02b[ion-implanted-silicon-wafer]",
    allow_productivity = true,
    auto_recycle = false
  },

  -- 5. Diamond Seed Deposition — Replaces Gleba Bioculture (Electromagnetic Plant)
  {
    type = "recipe",
    name = "promethium-spin-zero-diamond-substrate",
    categories = {"electromagnetics"},
    enabled = false,
    energy_required = 8,
    ingredients = {
      {type = "item",  name = "purified-silicon-wafer", amount = 1},
      {type = "item",  name = "diamond-grit",           amount = 4},
      {type = "fluid", name = "ion-beam",               amount = 15}
    },
    results = {
      {type = "item", name = "spin-zero-diamond-substrate", amount = 1}
    },
    main_product = "spin-zero-diamond-substrate",
    subgroup = "aab-exotic-materials",
    order = "b[diamond]-02c[promethium-spin-zero-diamond-substrate]",
    allow_productivity = true,
    auto_recycle = false
  },

  -- 6. Platinum Sputtering — Replaces Vulcanus Tungsten Cladding (Electromagnetic Plant)
  {
    type = "recipe",
    name = "platinum-clad-wafer",
    categories = {"electromagnetics"},
    enabled = false,
    energy_required = 8,
    ingredients = {
      {type = "item",  name = "spin-zero-diamond-substrate", amount = 1},
      {type = "item",  name = "platinum-plate",              amount = 1},
      {type = "fluid", name = "ion-beam",                    amount = 15}
    },
    results = {
      {type = "item", name = "platinum-clad-wafer", amount = 1}
    },
    main_product = "platinum-clad-wafer",
    icon = "__advanced-asteroid-belts__/graphics/icons/platinum-clad-wafer.png",
    icon_size = 256,
    subgroup = "aab-exotic-materials",
    order = "b[diamond]-03[platinum-clad-wafer]",
    allow_productivity = true,
    auto_recycle = false
  },

  -- 7. Precision Holmium Etching — Upgrades Fulgora Yield (Electromagnetic Plant)
  {
    type = "recipe",
    name = "craft-platinum-holmium-etched-qubit-array",
    categories = {"electromagnetics"},
    enabled = false,
    energy_required = 15,
    ingredients = {
      {type = "item",  name = "platinum-clad-wafer", amount = 1},
      {type = "item",  name = "holmium-plate",       amount = 4},
      {type = "fluid", name = "deposition-plasma",   amount = 8}
    },
    results = {
      {type = "item", name = "holmium-etched-qubit-array",       amount = 1, independent_probability = 0.75},
	  {type = "item", name = "platinum-clad-wafer", 			 amount = 1, independent_probability = 0.25, ignored_by_productivity = 1}    },
    main_product = "holmium-etched-qubit-array",
    subgroup = "aab-exotic-materials",
    order = "b[diamond]-04[platinum-holmium-etched-qubit-array]",
    allow_productivity = true,
    auto_recycle = false
  },
  
  -- ==========================================
  -- EQUIPMENT & INFRASTRUCTURE
  -- ==========================================
  
  {
    type = "recipe",
    name = "beryllium-thruster",
    enabled = false,
    energy_required = 10,
    ingredients = {
      {type = "item", name = "beryllium-ingot", amount = 50},
      {type = "item", name = "processing-unit", amount = 10},
      {type = "item", name = "pipe",            amount = 15},
      {type = "item", name = "thruster",        amount = 1}
    },
    results = {
      {type = "item", name = "beryllium-thruster", amount = 1}
    },
    subgroup = "space-platform",
    order = "f[thruster]-b"
  },
  {
    type = "recipe",
    name = "large-analysis-building",
    enabled = false,
    energy_required = 3,
    ingredients = {
      {type = "item", name = "lab",              amount = 1},
      {type = "item", name = "advanced-circuit", amount = 25},
      {type = "item", name = "glass",            amount = 25}
    },
    results = {
      {type = "item", name = "large-analysis-building", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "advanced-cargo-bay",
    enabled = false,
    energy_required = 10,
    ingredients = {
      {type = "item", name = "quantum-processor",       amount = 20},
      {type = "item", name = "beryllium-carbide",       amount = 100},
      {type = "item", name = "carbon-fiber",            amount = 20},
      {type = "item", name = "radiation-baffling-tile", amount = 50},
      {type = "item", name = "iridium-clad-plating",    amount = 20}
    },
    results = {
      {type = "item", name = "advanced-cargo-bay", amount = 1}
    },
    subgroup = "space-platform",
    order = "c[cargo-bay]-b[landing-pad-unloading-bay]-b[advanced-cargo-bay]"
  }
})
