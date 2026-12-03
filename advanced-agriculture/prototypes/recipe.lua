data:extend({
  -- ============================================================================
  -- 1. BASE AGRICULTURE & EMULSION PROCESSING
  -- ============================================================================
  {
    type = "recipe",
    name = "slipstack-emulsion-processing",
    categories = {"organic"},
    enabled = false,
    icon = "__advanced-agriculture__/graphics/icons/slipstack-emulsion.png",
    icon_size = 256,
    energy_required = 3.0,
    ingredients = {
      {type = "item", name = "slipstack-polyp", amount = 2}
    },
    results = {
      {type = "fluid", name = "slipstack-emulsion", amount = 50},
      {type = "item", name = "slipstack-seed", amount = 1, independent_probability = 0.1}
    },
    subgroup = "agriculture-processes",
    order = "c[emulsion]-01[slipstack-emulsion-processing]",
    main_product = "slipstack-emulsion",
    allow_productivity = true 
  },
  {
    type = "recipe",
    name = "advanced-slipstack-emulsion-processing",
    categories = {"biochemical-processing"},
    enabled = false,
    icon = "__advanced-agriculture__/graphics/icons/slipstack-emulsion.png",
    icon_size = 256,
    energy_required = 4.0,
    ingredients = {
      {type = "item", name = "slipstack-polyp", amount = 1}
    },
    results = {
      {type = "fluid", name = "slipstack-emulsion", amount = 12},
      {type = "item", name = "slipstack-seed", amount_min = 10, amount_max = 18}
    },
    subgroup = "agriculture-processes",
    order = "c[emulsion]-02[advanced-slipstack-emulsion-processing]",
    main_product = "slipstack-emulsion",
    allow_productivity = true 
  },
  {
    type = "recipe",
    name = "advanced-yumako-mash-processing",
    categories = {"biochemical-processing"},
    enabled = false,
    icon = "__space-age__/graphics/icons/yumako-mash.png",
    icon_size = 64,
    icon_mipmaps = 4,
    energy_required = 1.33,
    ingredients = {
      {type = "item", name = "yumako", amount = 4}
    },
    results = {
      {type = "fluid", name = "yumako-slurry", amount = 4},
      {type = "item", name = "yumako-seed", amount_min = 3, amount_max = 6}
    },
    subgroup = "agriculture-processes",
    order = "a[seeds]-c[yumako-seed]",
    main_product = "yumako-seed",
    allow_productivity = true 
  },
  {
    type = "recipe",
    name = "advanced-jellynut-jelly-processing",
    categories = {"biochemical-processing"},
    enabled = false,
    icon = "__space-age__/graphics/icons/jelly.png",
    icon_size = 64,
    icon_mipmaps = 4,
    energy_required = 2.0,
    ingredients = {
      {type = "item", name = "jellynut", amount = 6}
    },
    results = {
      {type = "fluid", name = "jellynut-suspension", amount = 6},
      {type = "item", name = "jellynut-seed", amount_min = 6, amount_max = 14}
    },
    subgroup = "agriculture-processes",
    order = "a[seeds]-c[jelly]",
    main_product = "jellynut-seed",
    allow_productivity = true 
  },
  {
    type = "recipe",
    name = "emulsion-to-nutrients",
    categories = {"biochemical-processing"},
    enabled = false,
    icon = "__advanced-agriculture__/graphics/icons/nutrients-from-emulsion.png",
    icon_size = 256,
    energy_required = 2.0,
    ingredients = {
      {type = "fluid", name = "slipstack-emulsion", amount = 20}
    },
    results = {
      {type = "item", name = "nutrients", amount_min = 2, amount_max = 10}
    },
    main_product = "nutrients",
    allow_productivity = true
  },

  -- ============================================================================
  -- 2. FLUID LOOPS: GELS, BIOCULTURE & BIOMASS
  -- ============================================================================
  {
    type = "recipe",
    name = "nutrient-gel",
    categories = {"bioincubation"},
    icon = "__advanced-agriculture__/graphics/icons/nutrient-gel.png",
    icon_size = 256,
    energy_required = 3,
    emissions_multiplier = 2,
    ingredients = {
      {type = "fluid", name = "slipstack-emulsion", amount = 50},
      {type = "item", name = "nutrients", amount = 5}
    },
    results = {
      {type = "fluid", name = "nutrient-gel", amount_min = 40, amount_max = 60}
    },
    main_product = "nutrient-gel",
    enabled = false
  },
  {
    type = "recipe",
    name = "nutrient-gel-container",
    categories = {"biochemical-processing","chemistry"},
    icon = "__advanced-agriculture__/graphics/icons/nutrient-gel-container.png",
    icon_size = 256,
    energy_required = 2,
    ingredients = {
      {type = "fluid", name = "nutrient-gel", amount = 50},
      {type = "item", name = "speciman-container", amount = 1}
    },
    results = {
      {type = "item", name = "nutrient-gel-container", amount = 1}
    },
    main_product = "nutrient-gel-container",
    enabled = false
  },
  {
    type = "recipe",
    name = "bioculture",
    categories = {"bioincubation"},
    icon = "__advanced-agriculture__/graphics/icons/gestational-bioculture.png",
    icon_size = 256,
    energy_required = 4,
    emissions_multiplier = 4,
	auto_recycle = false,
    subgroup = "aa-bio-containers",
    order = "a[containers]-03b[bioculture]",
    ingredients = {
      {type = "item", name = "nutrient-gel-container", amount = 1},
      {type = "item", name = "spoilage", amount = 5}
    },
    results = {
      {type = "fluid", name = "bioculture", amount_min = 40, amount_max = 60},
      {type = "item", name = "speciman-container", amount = 1}
    },
    main_product = "bioculture",
    enabled = false
  },
  {
    type = "recipe",
    name = "gestational-bioculture-container",
    categories = {"biochemical-processing","chemistry"},
    icon = "__advanced-agriculture__/graphics/icons/gestational-bioculture-container.png",
    icon_size = 256,
    energy_required = 5,
    ingredients = {
      {type = "fluid", name = "bioculture", amount = 50},
      {type = "item", name = "speciman-container", amount = 1}
    },
    results = {
      {type = "item", name = "gestational-bioculture-container", amount = 1}
    },
    main_product = "gestational-bioculture-container",
    enabled = false
  },
  {
    type = "recipe",
    name = "biomass-container",
    categories = {"biochemical-processing","chemistry"},
    icon = "__advanced-agriculture__/graphics/icons/biomass-container.png",
    icon_size = 256,
    energy_required = 5,
    ingredients = {
      {type = "fluid", name = "biomass", amount = 50},
      {type = "item", name = "speciman-container", amount = 1}
    },
    results = {
      {type = "item", name = "biomass-container", amount = 1}
    },
    main_product = "biomass-container",
    enabled = false
  },
  {
    type = "recipe",
    name = "biomass-from-bioflux",
    categories = {"bioincubation"},
    icon = "__advanced-agriculture__/graphics/icons/biomass-from-bioflux.png",
    icon_size = 128,
    energy_required = 5,
    emissions_multiplier = 10,
    ingredients = {
      {type = "item", name = "gestational-bioculture-container", amount = 1},
      {type = "item", name = "bioflux", amount = 1}
    },
    results = {
      {type = "fluid", name = "biomass", amount_min = 80, amount_max = 120},
      {type = "fluid", name = "nutrient-gel", amount_min = 15, amount_max = 35}
    },
    main_product = "biomass",
    enabled = false
  },
  {
    type = "recipe",
    name = "biomass-from-emulsion",
    categories = {"bioincubation"},
    icon = "__advanced-agriculture__/graphics/icons/biomass-from-emulsion.png",
    icon_size = 128,
    energy_required = 5,
    emissions_multiplier = 4,
    ingredients = {
      {type = "item", name = "gestational-bioculture-container", amount = 1},
      {type = "fluid", name = "slipstack-emulsion", amount = 500}
    },
    results = {
      {type = "fluid", name = "biomass", amount_min = 30, amount_max = 70}, 
      {type = "fluid", name = "spoiled-bioculture-gel", amount_min = 10, amount_max = 20, independent_probability = 0.1}
    },
    main_product = "biomass",
    enabled = false
  },
  {
    type = "recipe",
    name = "biomass-from-yumako",
    categories = {"bioincubation"},
    icon = "__advanced-agriculture__/graphics/icons/biomass-from-yumako-mash.png",
    icon_size = 128,
    energy_required = 8,
    emissions_multiplier = 6,
    ingredients = {
      {type = "item", name = "gestational-bioculture-container", amount = 1},
      {type = "item", name = "yumako-mash", amount = 50}
    },
    results = {
      {type = "fluid", name = "biomass", amount_min = 10, amount_max = 30},
      {type = "item", name = "spoilage", amount_min = 10, amount_max = 20, independent_probability = 0.1}
    },
    main_product = "biomass",
    enabled = false
  },
  {
    type = "recipe",
    name = "biomass-from-jelly",
    categories = {"bioincubation"},
    icon = "__advanced-agriculture__/graphics/icons/biomass-from-jellynut-jelly.png",
    icon_size = 128,
    energy_required = 8,
    emissions_multiplier = 6,
    ingredients = {
      {type = "item", name = "gestational-bioculture-container", amount = 1},
      {type = "item", name = "jelly", amount = 50}
    },
    results = {
      {type = "fluid", name = "biomass", amount_min = 10, amount_max = 30},
      {type = "item", name = "spoilage", amount_min = 10, amount_max = 20, independent_probability = 0.1}
    },
    main_product = "biomass",
    enabled = false
  },

  -- ============================================================================
  -- 3. WASTE RECLAMATION & SPOILAGE LOOPS
  -- ============================================================================
  {
    type = "recipe",
    name = "spoiled-bioculture-container",
    categories = {"biochemical-processing"},
    icon = "__advanced-agriculture__/graphics/icons/spoiled-bioculture-container.png",
    icon_size = 256,
    energy_required = 2,
    ingredients = {
      {type = "fluid", name = "spoiled-bioculture-gel", amount = 50},
      {type = "item", name = "speciman-container", amount = 1}
    },
    results = {
      {type = "item", name = "spoiled-bioculture-container", amount = 1}
    },
    main_product = "spoiled-bioculture-container",
    enabled = false
  },
  {
    type = "recipe",
    name = "reclaim-spoiled-container",
    categories = {"chemistry"},
    icon = "__advanced-agriculture__/graphics/icons/spoiled-bioculture-container.png", 
    icon_size = 256,
    energy_required = 1,
	auto_recycle = false,
    ingredients = {
      {type = "item", name = "spoiled-bioculture-container", amount = 1}
    },
    results = {
      {type = "fluid", name = "spoiled-bioculture-gel", amount_min = 15, amount_max = 50},
      {type = "item", name = "speciman-container", amount = 1}
    },
    main_product = "spoiled-bioculture-gel",
    enabled = false
  },
  {
    type = "recipe",
    name = "coagulate-spoiled-gel",
    categories = {"biochemical-processing"},
    icon = "__space-age__/graphics/icons/spoilage.png",
    icon_size = 64,
    energy_required = 2,
    ingredients = {
      {type = "fluid", name = "spoiled-bioculture-gel", amount = 50}
    },
    results = {
      {type = "item", name = "spoilage", amount_min = 15, amount_max = 125} 
    },
    main_product = "spoilage",
    enabled = false
  },

  -- ============================================================================
  -- 4. INCUBATION & FAUNA (WRIGGLERS & PENTAPODS)
  -- ============================================================================
  {
    type = "recipe",
    name = "pentapod-egg-speciman-container",
    categories = {"bioincubation"},
    icon = "__advanced-agriculture__/graphics/icons/pentapod-egg-speciman-container.png",
    icon_size = 256,
    energy_required = 5,
    emissions_multiplier = 10,
    ingredients = {
      {type = "item", name = "gestational-bioculture-container", amount = 1},
      {type = "item", name = "pentapod-egg", amount = 1}
    },
    results = {
      {type = "item", name = "pentapod-egg-speciman-container", amount = 1}
    },
    main_product = "pentapod-egg-speciman-container",
    enabled = false
  },
  {
    type = "recipe",
    name = "biomass-from-pentapod-egg-speciman-container",
    categories = {"bioincubation"},
    icon = "__advanced-agriculture__/graphics/icons/biomass-from-wriggler-speciman.png",
    icon_size = 128,
    energy_required = 5,
    emissions_multiplier = 20,
    ingredients = {
      {type = "item", name = "gestational-bioculture-container", amount = 1},
      {type = "item", name = "wriggler-speciman-container", amount = 1}
    },
    results = {
      {type = "fluid", name = "biomass", amount_min = 600, amount_max = 900},
      {type = "fluid", name = "spoiled-bioculture-gel", amount_min = 65, amount_max = 100}
    },
    main_product = "biomass",
    enabled = false
  },

  -- ============================================================================
  -- 5. CHITIN PROCESSING & BIOMECHANICAL MATERIALS
  -- ============================================================================
  {
    type = "recipe",
    name = "crush-stomper-chitin",
    categories = {"crushing"},
    enabled = false,
    energy_required = 1,
    ingredients = {
      {type = "item", name = "stomper-chitin", amount = 1}
    },
    results = {
      {type = "item", name = "crushed-chitin", amount_min = 1, amount_max = 4},
      {type = "item", name = "spoilage", amount = 6, independent_probability = 0.1}
    },
    main_product = "crushed-chitin",
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "chitin-processing",
    categories = {"chemistry"},
    enabled = false,
    energy_required = 3.0,
    ingredients = {
      {type = "item", name = "stomper-chitin", amount = 1},
      {type = "fluid", name = "sulfuric-acid", amount = 25}
    },
    results = {
      {type = "item", name = "demineralized-chitin", amount = 1},
      {type = "fluid", name = "toxic-wastewater", amount = 25} 
    },
    main_product = "demineralized-chitin",
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "chitin-plate-processing",
    categories = {"metallurgy"},
    enabled = false,
    energy_required = 3.0,
    ingredients = {
      {type = "item", name = "demineralized-chitin", amount = 1},
      {type = "item", name = "quicklime", amount = 1},
      {type = "fluid", name = "steam", amount = 10}
    },
    results = {
      {type = "item", name = "processed-chitin-plate", amount_min = 1, amount_max = 3},
      {type = "fluid", name = "toxic-wastewater", amount_min = 15, amount_max = 35}
    },
    main_product = "processed-chitin-plate",
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "stomper-chitin-cultivation",
    categories = {"bioincubation"},
    enabled = false,
    energy_required = 12.0,
    emissions_multiplier = 2,
    ingredients = {
      {type = "item", name = "stomper-chitin", amount = 10},
      {type = "fluid", name = "bioculture", amount = 100} 
    },
    results = {
      {type = "item", name = "stomper-chitin", amount_min = 10, amount_max = 16},
      {type = "fluid", name = "spoiled-bioculture-gel", amount_min = 40, amount_max = 80}
    },
    main_product = "stomper-chitin",
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "braided-carbon-tube",
    categories = {"crafting"},
    enabled = false,
    icon = "__advanced-agriculture__/graphics/icons/braided-carbon-tube.png",
    icon_size = 256,
    subgroup = "aa-bio-materials",
    order = "a[bio-materials]-05[braided-carbon-tube]",
    energy_required = 3.0,
    ingredients = {
      {type = "item", name = "carbon-fiber", amount = 2},
      {type = "item", name = "plastic-bar", amount = 1}
    },
    results = {
      {type = "item", name = "braided-carbon-tube", amount = 1}
    },
    main_product = "braided-carbon-tube",
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "pneumatic-artificial-muscle",
    categories = {"organic", "bioincubation"},
    enabled = false,
    icon = "__advanced-agriculture__/graphics/icons/pneumatic-artificial-muscle.png",
    icon_size = 256, 
    icon_mipmaps = 1,
    energy_required = 1.5,
    emissions_multiplier = 2,
    ingredients = {
      {type = "fluid", name = "bioculture", amount = 12},
      {type = "item", name = "jelly", amount = 4},
      {type = "item", name = "braided-carbon-tube", amount = 4}
    },
    results = {
      {type = "item", name = "pneumatic-artificial-muscle", amount = 2, independent_probability = 0.8},
      {type = "item", name = "spoilage", amount = 6, independent_probability = 0.1}
    },
    subgroup = "aa-bio-materials",
    order = "a[bio-materials]-06[pneumatic-artificial-muscle]",
    main_product = "pneumatic-artificial-muscle",
    allow_productivity = true 
  },

  -- ============================================================================
  -- 6. SILICA, BACTERIA & TERRAIN GENERATION
  -- ============================================================================
  {
    type = "recipe",
    name = "crushing-silica",
    categories = {"crushing"},
    enabled = false,
    icon = "__advanced-agriculture__/graphics/icons/diatomaceous-earth.png",
    icon_size = 256, 
    icon_mipmaps = 1,
    energy_required = 2,
    ingredients = {
      {type = "item", name = "silica", amount = 2}
    },
    results = {
      {type = "item", name = "diatomaceous-earth", amount_min = 1, amount_max = 6, independent_probability = 0.5}
    },
    subgroup = "agriculture-processes",
    order = "c[fruits]-e[crushing-silica]",
    main_product = "diatomaceous-earth", 
    allow_productivity = true 
  },
  {
    type = "recipe",
    name = "process-silicate-frustule",
    categories = {"crushing"},
    enabled = false,
    energy_required = 3.5,
    subgroup = "agriculture-processes",
    order = "c[fruits]-d[process-frustules]",
    ingredients = {
      {type = "item", name = "silicate-frustule", amount = 2}
    },
    results = {
      {type = "item", name = "stone", amount_min = 12, amount_max = 24},
      {type = "item", name = "silica", amount_min = 6, amount_max = 18}
    },
    main_product = "silica",
    allow_productivity = true,
    icon = "__advanced-agriculture__/graphics/icons/silicate-frustules.png",
    icon_size = 64, 
    icon_mipmaps = 4
  },
  {
    type = "recipe",
    name = "silicate-bacteria",
    categories = {"organic", "crafting-with-fluid"},
    enabled = false,
    icon = "__advanced-agriculture__/graphics/icons/silicate-bacteria.png",
    icon_size = 64, 
    icon_mipmaps = 4,
    energy_required = 1,
    ingredients = {
      {type = "fluid", name = "slipstack-emulsion", amount = 50}
    },
    results = {
      {type = "item", name = "spoilage", amount = 12},
      {type = "item", name = "silica-rich-bacteria", amount = 1, independent_probability = 0.2}
    },
    subgroup = "agriculture-processes",
    order = "a[bacteria]-a1[silicate-bacteria]",
    main_product = "silica-rich-bacteria",
    allow_productivity = true 
  },
  {
    type = "recipe",
    name = "silica-bacteria-cultivation",
    categories = {"organic","bioincubation"},
    enabled = false,
    icon = "__advanced-agriculture__/graphics/icons/stone-bacteria-cultivation.png",
    icon_size = 64,
    subgroup = "agriculture-processes",
    order = "a[bacteria]-a2[silica-bacteria-cultivation]",
    energy_required = 3.0,
    emissions_multiplier = 1,
    ingredients = {
      {type = "item", name = "silica-rich-bacteria", amount = 1},
      {type = "item", name = "bioflux", amount = 1}
    },
    results = {
      {type = "item", name = "silica-rich-bacteria", amount = 4}
    },
    main_product = "silica-rich-bacteria",
    allow_productivity = true
  },
  
  -- ============================================================================
  -- 7. LATE GAME BIOMECHANICAL STRUCTURES & EQUIPMENT
  -- ============================================================================
  {
    type = "recipe",
    name = "speciman-container",
    enabled = false,
    energy_required = 2,
    ingredients = {
      {type = "item", name = "glass", amount = 6}, 
      {type = "item", name = "iron-plate", amount = 2}
    },
    results = {
      {type = "item", name = "speciman-container", amount = 4}
    },
    main_product = "speciman-container",
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "biochemical-reactor",
    enabled = false,
    energy_required = 10,
    ingredients = {
      {type = "item", name = "steel-plate", amount = 50},
      {type = "item", name = "processing-unit", amount = 10},
      {type = "item", name = "concrete", amount = 50},
      {type = "item", name = "carbon", amount = 40} 
    },
    results = {
      {type = "item", name = "biochemical-reactor", amount = 1}
    },
    main_product = "biochemical-reactor"
  },
  {
    type = "recipe",
    name = "bioincubator",
    enabled = false,
    energy_required = 10,
    ingredients = {
      {type = "item", name = "steel-plate", amount = 50},
      {type = "item", name = "processing-unit", amount = 20},
      {type = "item", name = "concrete", amount = 20},
      {type = "item", name = "glass", amount = 40},
      {type = "item", name = "pentapod-egg", amount = 4}
    },
    results = {
      {type = "item", name = "bioincubator", amount = 1}
    },
    main_product = "bioincubator"
  },
  {
    type = "recipe",
    name = "chitin-plate-space-platform",
    categories = {"bioincubation", "organic"},
    enabled = false,
    icon = "__advanced-agriculture__/graphics/icons/chitin-plate-space-platform.png",
    icon_size = 64, 
    icon_mipmaps = 4,
    energy_required = 1,
    ingredients = {
      {type = "fluid", name = "bioculture", amount = 200},
      {type = "item", name = "processed-chitin-plate", amount = 200},
      {type = "item", name = "braided-carbon-tube", amount = 100}
    },
    results = {
      {type = "item", name = "space-platform-foundation", amount_min = 12, amount_max = 24}
    },
    subgroup = "aa-bio-materials",
    order = "a[bio-materials]-04b[chitin-plate-space-platform]",
    main_product = "space-platform-foundation",
    allow_productivity = true 
  },
  {
    type = "recipe",
    name = "biomechanical-exoskeleton-equipment",
    categories = {"bioincubation","organic"},
    enabled = false,
    energy_required = 10,
    ingredients = {
      {type = "item", name = "exoskeleton-equipment", amount = 1},
      {type = "item", name = "pneumatic-artificial-muscle", amount = 18},
      {type = "item", name = "biomass-container", amount = 4} 
    },
    results = {
      {type = "item", name = "biomechanical-exoskeleton-equipment", amount = 1}
    },
    main_product = "biomechanical-exoskeleton-equipment"
  },
  {
    type = "recipe",
    name = "spin-zero-diamond-substrate",
    categories = {"bioincubation","organic"},
    enabled = false,
    energy_required = 10,
    ingredients = {
      {type = "item", name = "purified-silicon-wafer", amount = 1},
      {type = "item", name = "carbon-fiber", amount = 4},
      {type = "fluid", name = "bioculture", amount = 100} 
    },
    results = {
      {type = "item", name = "spin-zero-diamond-substrate", amount = 1},
	  {type = "fluid", name = "spoiled-bioculture-gel", amount = 100}
    },
    main_product = "spin-zero-diamond-substrate"
  },
  {
    type = "recipe",
    name = "advanced-agricultural-science-pack",
    enabled = false, 
    categories = {"bioincubation"}, 
    energy_required = 30,
    allow_productivity = true, 
    surface_conditions = {
      { property = "gravity", min = 0, max = 0 } 
    },
    ingredients = {
      {type = "item", name = "pneumatic-artificial-muscle", amount = 2},
      {type = "fluid", name = "biomass", amount = 20},
      {type = "item", name = "diatomaceous-earth", amount = 10}
    },
    results = {
      {type = "item", name = "agricultural-science-pack", amount = 10}
    },
    main_product = "agricultural-science-pack"
  },

  -- ============================================================================
  -- 8. BIOLOGICAL PETROCHEMICALS & REFINING
  -- ============================================================================
  {
    type = "recipe",
    name = "lipophilic-bacteria",
    categories = {"bioincubation"},
    icon = "__advanced-agriculture__/graphics/icons/lipophilic-bacteria.png",
    icon_size = 256,
    energy_required = 5,
    ingredients = {
      {type = "fluid", name = "slipstack-emulsion", amount = 25},
      {type = "fluid", name = "bioculture", amount = 10},
      {type = "item",  name = "spoilage", amount = 2}
    },
    results = {
      {type = "item", name = "lipophilic-bacteria", amount_min = 1, amount_max =4}
    },
    main_product = "lipophilic-bacteria",
    enabled = false
  },
  {
    type = "recipe",
    name = "bio-crude-oil",
    categories = {"biochemical-processing"},
    icon = "__advanced-agriculture__/graphics/icons/bio-crude-oil.png",
    icon_size = 256,
    energy_required = 4,
    ingredients = {
      {type = "item",  name = "lipid-synthesizing-bacteria", amount = 1},
      {type = "fluid", name = "spoiled-bioculture-gel", amount = 100},
      {type = "fluid", name = "steam", amount = 50}
    },
    results = {
      {type = "fluid", name = "bio-crude-oil", amount_min = 80, amount_max = 120},
      {type = "item",  name = "lipid-synthesizing-bacteria", amount_min = 1, amount_max = 3, independent_probability = 0.75}
    },
    main_product = "bio-crude-oil",
    enabled = false
  },
  {
    type = "recipe",
    name = "lipolytic-bacteria",
    categories = {"bioincubation"},
    icon = "__advanced-agriculture__/graphics/icons/lipolytic-bacteria.png",
    icon_size = 256,
    energy_required = 5,
    ingredients = {
      {type = "fluid", name = "bio-crude-oil", amount = 50},
      {type = "item",  name = "nutrients", amount = 10}
    },
    results = {
      {type = "item", name = "lipolytic-bacteria", amount_min = 1, amount_max = 10}
    },
    main_product = "lipolytic-bacteria",
    enabled = false
  },
  {
    type = "recipe",
    name = "heavy-oil-digest",
    categories = {"biochemical-processing"},
    icon = "__advanced-agriculture__/graphics/icons/heavy-oil-digest.png",
    icon_size = 128,
    energy_required = 3,
    ingredients = {
      {type = "fluid", name = "bio-crude-oil", amount = 100},
      {type = "item",  name = "lipolytic-bacteria", amount = 1}
    },
    results = {
      {type = "fluid", name = "heavy-oil", amount = 60},
      {type = "fluid", name = "spoiled-bioculture-gel", amount = 40},
      {type = "item",  name = "lipolytic-bacteria", amount = 1, independent_probability= 0.8}
    },
    main_product = "heavy-oil",
    enabled = false
  },
  {
    type = "recipe",
    name = "light-oil-digest",
    categories = {"biochemical-processing"},
    icon = "__advanced-agriculture__/graphics/icons/light-oil-digest.png",
    icon_size = 128,
    energy_required = 3,
    ingredients = {
      {type = "fluid", name = "bio-crude-oil", amount = 100},
      {type = "fluid", name = "steam", amount = 50},
      {type = "item",  name = "lipolytic-bacteria", amount = 1}
    },
    results = {
      {type = "fluid", name = "light-oil", amount = 75},
      {type = "fluid", name = "spoiled-bioculture-gel", amount = 75},
      {type = "item",  name = "lipolytic-bacteria", amount = 1, independent_probability = 0.5}
    },
    main_product = "light-oil",
    enabled = false
  },
  {
    type = "recipe",
    name = "petroleum-gas-digest",
    categories = {"biochemical-processing"},
    icon = "__advanced-agriculture__/graphics/icons/petroleum-gas-digest.png",
    icon_size = 128,
    energy_required = 3,
    ingredients = {
      {type = "fluid", name = "bio-crude-oil", amount = 100},
      {type = "fluid", name = "water", amount = 100},
      {type = "item",  name = "lipolytic-bacteria", amount = 1}
    },
    results = {
      {type = "fluid", name = "petroleum-gas", amount = 85},
      {type = "fluid", name = "spoiled-bioculture-gel", amount = 120},
      {type = "item",  name = "lipolytic-bacteria", amount = 1, independent_probability = 0.2}
    },
    main_product = "petroleum-gas",
    enabled = false
  },
  {
    type = "recipe",
    name = "anaerobic-spoilage-digestion",
    categories = {"biochemical-processing"},
    energy_required = 30,
    ingredients = {
      {type = "item",  name = "spoilage", amount = 20},
      {type = "fluid", name = "nutrient-gel",    amount = 50}
    },
    results = {
      {type = "fluid", name = "methane", amount = 50},
      {type = "item",  name = "carbon",  amount = 2},
      {type = "item",  name = "sulfur",  amount = 1}
    },
    main_product = "methane",
    enabled = false
  },

  -- ============================================================================
  -- 9. MILITARY & DEFENSE
  -- ============================================================================
  {
    type = "recipe",
    name = "biomechanical-flamethrower-turret",
    categories = {"bioincubation", "organic"},
    energy_required = 5,
    ingredients = {
      {type = "item", name = "flamethrower-turret", amount = 1},
      {type = "item", name = "pneumatic-artificial-muscle", amount = 10},
      {type = "item", name = "biomass-container", amount = 2},
      {type = "item", name = "processed-chitin-plate", amount = 5}
    },
    results = {
      {type = "item", name = "biomechanical-flamethrower-turret", amount = 1}
    },
    main_product = "biomechanical-flamethrower-turret",
    enabled = false
  },
  {
    type = "recipe",
    name = "plague-capsule",
    enabled = false,
    categories = {"bioincubation", "organic"},
    energy_required = 2,
    ingredients = {
      {type = "item", name = "biomass-container", amount = 1},
      {type = "item", name = "jelly", amount = 5},
      {type = "item", name = "carbon", amount = 2}
    },
    results = {
      {type = "item", name = "plague-capsule", amount = 1}
    },
    main_product = "plague-capsule"
  }
})