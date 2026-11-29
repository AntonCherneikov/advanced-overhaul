-- ====================================================================
-- RECIPE PROTOTYPES
-- ====================================================================
data:extend({
    {
        type = "recipe-category",
        name = "arc-smelting"
    },
    {
        type = "recipe-category",
        name = "cooling"
    },
    -- ==========================================
    -- PHASE 1: Resource Extraction
    -- ==========================================
    {
        type = "recipe",
        name = "direct-leach-yellowcake",
        categories = {"chemistry"},
        enabled = false,
        hide_from_player_crafting = true,
        energy_required = 4,
        auto_recycle = false,
        ingredients = {
            {type = "item",  name = "uranium-ore",   amount = 4},
            {type = "fluid", name = "sulfuric-acid", amount = 20}
        },
        results = {
            {type = "item", name = "yellowcake", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "crush-uranium",
        categories = {"crushing"}, 
        enabled = false,
        hide_from_player_crafting = true,
        energy_required = 2,
        auto_recycle = false,
        icon = "__advanced-nuclear__/graphics/icons/crush-uranium-recipe.png",
        icon_size = 256,
        ingredients = {
            {type = "item", name = "uranium-ore", amount = 1}
        },
        results = {
            {type = "item", name = "crushed-uranium", amount = 1},
            {type = "item", name = "stone",           amount = 10}
        },
        main_product = "crushed-uranium" 
    },
    {
        type = "recipe",
        name = "advanced-leach-yellowcake",
        categories = {"chemistry"},
        enabled = false,
        hide_from_player_crafting = true,
        energy_required = 5,
        auto_recycle = false,
        ingredients = {
            {type = "item",  name = "crushed-uranium", amount = 3},
            {type = "fluid", name = "sulfuric-acid",   amount = 40}
        },
        results = {
            {type = "item", name = "yellowcake", amount = 8}
        }
    },
    {
        type = "recipe",
        name = "enrich-yellowcake",
        categories = {"centrifuging"},
        enabled = false,
        hide_from_player_crafting = false,
        energy_required = 12,
        auto_recycle = false,
        icon = "__advanced-nuclear__/graphics/icons/enrich-yellowcake-recipe.png",
        icon_size = 256,
        allow_productivity = true, 
        ingredients = {
            {type = "item", name = "yellowcake", amount = 2}
        },
        results = {
            {type = "item", name = "uranium-235", amount = 1, independent_probability = 0.01},
            {type = "item", name = "uranium-238", amount = 1, independent_probability = 0.99}
        },
        main_product = "uranium-235" 
    },

    -- ==========================================
    -- ADVANCED UF6 ENRICHMENT CYCLE
    -- ==========================================
    {
        type = "recipe",
        name = "fluorination-uf6",
        categories = {"chemistry"},
        enabled = false,
        hide_from_player_crafting = true,
        energy_required = 5,
        auto_recycle = false,
        icon = "__advanced-nuclear__/graphics/icons/yellowcake-fluorination-recipe.png",
        icon_size = 256,
        ingredients = {
            {type = "item", name = "yellowcake", amount = 1},
            {type = "fluid", name = "fluorine", amount = 50} 
        },
        results = {
            {type = "fluid", name = "uranium-hexafluoride", amount = 50}
        }
    },
    {
        type = "recipe",
        name = "enrich-uf6",
        categories = {"chemistry"},
        enabled = false,
        hide_from_player_crafting = true,
        energy_required = 8, 
        auto_recycle = false,
        icon = "__advanced-nuclear__/graphics/icons/enrich-uf6-recipe.png",
        icon_size = 256,
        allow_productivity = true, 
        ingredients = {
            {type = "fluid", name = "uranium-hexafluoride", amount = 10}
        },
        results = {
            {type = "item", name = "uranium-235", amount = 1, independent_probability = 0.15},
            {type = "item", name = "uranium-238", amount = 1, independent_probability = 0.85}
        },
        main_product = "uranium-235" 
    },

    -- ==========================================
    -- PHASE 2: Fuel Assembly
    -- ==========================================
    {
        type = "recipe",
        name = "craft-fuel-pellets",
        enabled = false,
        order = "a",
        energy_required = 2,
        auto_recycle = false,
        allow_productivity = true, 
        ingredients = {
            {type = "item", name = "uranium-235", amount = 1},
            {type = "item", name = "uranium-238", amount = 19},
            {type = "item", name = "iron-plate",  amount = 10},
            {type = "item", name = "carbon",      amount = 5}
        },
        results = {
            {type = "item", name = "uranium-fuel-pellet", amount = 10}
        }
    },
        {
        type = "recipe",
        name = "craft-fuel-rod",
        enabled = false,
        energy_required = 2,
        auto_recycle = false,
        allow_productivity = true, 
        ingredients = {
            {type = "item", name = "uranium-fuel-pellet", amount = 2},
            {type = "item", name = "steel-plate",         amount = 1}
        },
        results = {
            {type = "item", name = "uranium-fuel-rod", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "uranium-fuel-cell",
        enabled = false,
        energy_required = 5,
        auto_recycle = false,
        allow_productivity = true,
        ingredients = {
            {type = "item", name = "uranium-fuel-rod", amount = 5},
            {type = "item", name = "iron-plate",       amount = 1}
        },
        results = {
            {type = "item", name = "uranium-fuel-cell", amount = 1}
        }
    },

    -- NEPTUNIUM FUEL
    {
        type = "recipe",
        name = "craft-neptunium-fuel-pellets",
        enabled = false,
        energy_required = 2,
        auto_recycle = false,
        allow_productivity = true, 
        ingredients = {
            {type = "item", name = "neptunium-237", amount = 9},
            {type = "item", name = "iron-plate",  amount = 10},
            {type = "item", name = "carbon",      amount = 10}
        },
        results = {
            {type = "item", name = "neptunium-fuel-pellet", amount = 10}
        }
    },
    {
        type = "recipe",
        name = "craft-neptunium-fuel-rod",
        enabled = false,
        energy_required = 2,
        auto_recycle = false,
        allow_productivity = true, 
        ingredients = {
            {type = "item", name = "neptunium-fuel-pellet", amount = 2},
            {type = "item", name = "steel-plate",         amount = 1}
        },
        results = {
            {type = "item", name = "neptunium-fuel-rod", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "neptunium-fuel-cell",
        enabled = false,
        energy_required = 5,
        auto_recycle = false,
        allow_productivity = true,
        ingredients = {
            {type = "item", name = "neptunium-fuel-rod", amount = 5},
            {type = "item", name = "carbon-fiber",        amount = 1}
        },
        results = {
            {type = "item", name = "neptunium-fuel-cell", amount = 1}
        }
    },

    -- ==========================================
    -- RTG HARDWARE
    -- ==========================================
    {
        type = "recipe",
        name = "rtg-equipment",
        enabled = false,
        energy_required = 10,
        ingredients = {
            {type = "item", name = "plutonium-238", amount = 5},
            {type = "item", name = "steel-plate", amount = 10},
            {type = "item", name = "advanced-circuit", amount = 10},
            {type = "item", name = "copper-cable", amount = 20}
        },
        results = {
            {type = "item", name = "rtg-equipment", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "radioisotope-thermoelectric-generator-outpost",
        enabled = false,
        energy_required = 20,
        ingredients = {
            {type = "item", name = "plutonium-238", amount = 10},
            {type = "item", name = "steel-plate", amount = 50},
            {type = "item", name = "copper-plate", amount = 50},
            {type = "item", name = "heat-pipe", amount = 20}
        },
        results = {
            {type = "item", name = "radioisotope-thermoelectric-generator-outpost", amount = 1}
        }
    },

    -- ==========================================
    -- PHASE 3: Waste Storage 
    -- ==========================================
    {
        type = "recipe",
        name = "secure-nuclear-waste-barrel",
        icon_size = 64,
        categories = {"crafting"},
        enabled = false,
        energy_required = 5,
        ingredients = {
            {type = "item", name = "liquid-nuclear-waste-barrel", amount = 8},
            {type = "item", name = "tungsten-carbide",             amount = 4},
            {type = "item", name = "concrete",                     amount = 10}
        },
        results = {
            {type = "item", name = "secure-nuclear-waste-barrel", amount = 1}
        }
    },

    -- ==========================================
    -- PHASE 4: Standard Reprocessing
    -- ==========================================
    {
        type = "recipe",
        name = "reprocess-depleted-cell",
        icon = "__advanced-nuclear__/graphics/icons/depleted-fuel-reprocessing.png",
        icon_size = 256,
        categories = {"chemistry"}, 
        enabled = false,
        hide_from_player_crafting = true,
        energy_required = 10,
        emissions_multiplier = 5.0,
        allow_productivity = true,
        ingredients = {
            {type = "item",  name = "depleted-uranium-fuel-cell", amount = 1},
            {type = "fluid", name = "sulfuric-acid",              amount = 20}
        },
        results = {
            {type = "item",  name = "uranium-238",          amount = 3},
            {type = "item",  name = "plutonium-239",        amount = 2},
            {type = "item",  name = "neptunium-237",        independent_probability = 0.2, amount = 1},
            {type = "fluid", name = "liquid-nuclear-waste", amount = 1000}
        },
        main_product = "plutonium-239"
    },
    {
        type = "recipe",
        name = "reprocess-depleted-neptunium-cell",
        icon = "__advanced-nuclear__/graphics/icons/depleted-neptunium-reprocessing.png",
        icon_size = 256,
        categories = {"chemistry"},
        enabled = false,
        hide_from_player_crafting = true,
        energy_required = 15,
        emissions_multiplier = 5.0,
        allow_productivity = true,
        ingredients = {
            {type = "item",  name = "depleted-neptunium-fuel-cell", amount = 1},
            {type = "fluid", name = "sulfuric-acid",              amount = 30}
        },
        results = {
            {type = "item",  name = "plutonium-238",        amount = 1},
            {type = "fluid", name = "liquid-nuclear-waste", amount = 800}
        },
        main_product = "plutonium-238"
    },
    
    -- ==========================================
    -- PHASE 5: MOX Fuel Assembly & Clean Reprocessing
    -- ==========================================
    {
        type = "recipe",
        name = "plutonium-pellet",
        enabled = false,
        energy_required = 2,
        auto_recycle = false,
        allow_productivity = true,
        ingredients = {
            {type = "item", name = "plutonium-239", amount = 10},
            {type = "item", name = "iron-plate",    amount = 10},
            {type = "item", name = "carbon",        amount = 5}
        },
        results = {
            {type = "item", name = "plutonium-fuel-pellet", amount = 10}
        }
    },
    {
        type = "recipe",
        name = "mox-pellet",
        enabled = false,
        energy_required = 2,
        auto_recycle = false,
        allow_productivity = true,
        ingredients = {
            {type = "item", name = "uranium-fuel-pellet",   amount = 20},
            {type = "item", name = "plutonium-fuel-pellet", amount = 2},
            {type = "item", name = "iron-plate",            amount = 10},
            {type = "item", name = "carbon",                amount = 5}
        },
        results = {
            {type = "item", name = "mox-fuel-pellet", amount = 20}
        }
    },
    {
        type = "recipe",
        name = "craft-mox-fuel-rod",
        enabled = false,
        energy_required = 2,
        auto_recycle = false,
        allow_productivity = true,
        ingredients = {
            {type = "item", name = "mox-fuel-pellet",   amount = 2},
            {type = "item", name = "silicon-carbide", amount = 1}
        },
        results = {
            {type = "item", name = "mox-fuel-rod", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "mox-fuel-cell",
        enabled = false,
        energy_required = 5,
        auto_recycle = false,
        allow_productivity = true,
        ingredients = {
            {type = "item", name = "mox-fuel-rod",   amount = 5},
            {type = "item", name = "tungsten-plate", amount = 1}
        },
        results = {
            {type = "item", name = "mox-fuel-cell", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "reprocess-depleted-mox",
        icon = "__advanced-nuclear__/graphics/icons/depleted-mox-reprocessing.png",
        icon_size = 256,
        categories = {"chemistry"}, 
        enabled = false,
        hide_from_player_crafting = true,
        energy_required = 15,
        emissions_multiplier = 2.0, 
        allow_productivity = true,
        ingredients = {
            {type = "item",  name = "depleted-mox-fuel-cell", amount = 1},
            {type = "fluid", name = "sulfuric-acid",          amount = 20}
        },
        results = {
            {type = "item",  name = "uranium-238",         amount = 12},
            {type = "item",  name = "plutonium-239",       amount = 4},
            {type = "fluid", name = "liquid-nuclear-waste", amount = 200}
        },
        main_product = "plutonium-239"
    },

    -- ==========================================
    -- PHASE 6: Plutonium Weapons
    -- ==========================================
    {
        type = "recipe",
        name = "plutonium-rounds-magazine",
        enabled = false,
        energy_required = 10,
        auto_recycle = false,
        allow_productivity = true,
        ingredients = {
            {type = "item", name = "piercing-rounds-magazine", amount = 1},
            {type = "item", name = "plutonium-fuel-pellet",    amount = 1}
        },
        results = {
            {type = "item", name = "plutonium-rounds-magazine", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "plutonium-cannon-shell",
        enabled = false,
        energy_required = 12,
        auto_recycle = false,
        allow_productivity = true,
        ingredients = {
            {type = "item", name = "cannon-shell",          amount = 1},
            {type = "item", name = "plutonium-fuel-pellet", amount = 1},
            {type = "item", name = "steel-plate",           amount = 2},
            {type = "item", name = "plastic-bar",           amount = 2}
        },
        results = {
            {type = "item", name = "plutonium-cannon-shell", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "explosive-plutonium-cannon-shell",
        enabled = false,
        energy_required = 12,
        auto_recycle = false,
        allow_productivity = true,
        ingredients = {
            {type = "item", name = "explosive-cannon-shell", amount = 1},
            {type = "item", name = "plutonium-fuel-pellet",  amount = 1},
            {type = "item", name = "steel-plate",            amount = 2},
            {type = "item", name = "plastic-bar",            amount = 2}
        },
        results = {
            {type = "item", name = "explosive-plutonium-cannon-shell", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "thermonuclear-bomb",
        enabled = false,
        energy_required = 50,
        auto_recycle = false,
        ingredients = {
            {type = "item", name = "uranium-fuel-pellet",   amount = 100},
			{type = "item", name = "rocket",			    amount = 1},
            {type = "item", name = "plutonium-fuel-pellet", amount = 20},
            {type = "item", name = "bottled-tritium",       amount = 10},
            {type = "item", name = "processing-unit",       amount = 50},
            {type = "item", name = "explosives",            amount = 50}
        },
        results = {
            {type = "item", name = "thermonuclear-bomb", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "thermonuclear-artillery-shell",
        enabled = false, 
        energy_required = 15,
        auto_recycle = false,
        ingredients = {
            {type = "item", name = "thermonuclear-bomb", amount = 1}, 
            {type = "item", name = "artillery-shell", amount = 1}
        },
        results = {
            {type = "item", name = "thermonuclear-artillery-shell", amount = 1}
        }
    },
	{
		type = "recipe",
		name = "antimatter-bomb",
		categories = {"electromagnetics"},
		enabled = false,
		energy_required = 50,
		auto_recycle = false,
		allow_productivity = false,
		ingredients = {
		  {type = "item",  name = "rocket",                amount = 1},
		  {type = "item",  name = "processing-unit",       amount = 50},
		  {type = "item",  name = "industrial-explosives",            amount = 50},
		  {type = "item",  name = "superconductor",		   amount = 2}, 
		  {type = "fluid", name = "antihydrogen",          amount = 10}
		},
		results = {
		  {type = "item", name = "antimatter-bomb", amount = 1}
		},
		main_product = "antimatter-bomb"
    },
    -- ==========================================
    -- GAS BOTTLING & UNBOTTLING
    -- ==========================================
    {
        type = "recipe",
        name = "steel-gas-bottle",
        categories = {"crafting"},
        enabled = false,
        energy_required = 1,
        allow_productivity = true,
        ingredients = {
            {type = "item", name = "steel-plate", amount = 1}
        },
        results = {
            {type = "item", name = "steel-gas-bottle", amount = 5}
        }
    },
    -- UF6
    {
        type = "recipe",
        name = "bottle-uranium-hexafluoride",
        categories = {"crafting-with-fluid"},
        order = "s-a[bottled-uf6]-a",
        enabled = false,
        hide_from_player_crafting = false,
        energy_required = 1,
        ingredients = {
            {type = "fluid", name = "uranium-hexafluoride", amount = 100},
            {type = "item", name = "steel-gas-bottle", amount = 1}
        },
        results = {
            {type = "item", name = "bottled-uranium-hexafluoride", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "empty-bottled-uranium-hexafluoride",
        categories = {"crafting-with-fluid"},
        order = "s-a[bottled-uf6]-b",
        enabled = false,
        hide_from_player_crafting = true,
        energy_required = 0.5,
        icon = "__advanced-nuclear__/graphics/icons/empty-uranium-hexafluoride-gas.png",
        icon_size = 256,
        ingredients = {
            {type = "item", name = "bottled-uranium-hexafluoride", amount = 1}
        },
        results = {
            {type = "fluid", name = "uranium-hexafluoride", amount = 100},
            {type = "item", name = "steel-gas-bottle", amount = 1}
        },
        allow_productivity = false,
        main_product = "uranium-hexafluoride"
    },


    -- ==========================================
    -- THORIUM PROCESSING LOOP
    -- ==========================================
    {
        type = "recipe",
        name = "crude-slurry-washing",
        categories = {"chemistry"}, 
        enabled = false,
        energy_required = 10,
        icon = "__advanced-nuclear__/graphics/icons/crude-slurry-washing-recipe.png",
        icon_size = 256,     
        ingredients = {
            {type = "fluid", name = "mineral-rich-slurry", amount = 50},
            {type = "fluid", name = "water", amount = 50}
        },
        results = {
            {type = "item", name = "silica", amount = 5},
            {type = "item", name = "stone", amount_min = 1, amount_max = 2, independent_probability = 0.40}
        },
        main_product = "silica"
    },
        {
        type = "recipe",
        name = "purified-silicon-smelting",
        categories = {"smelting"},
        enabled = false,
        energy_required = 3.2,
        ingredients = {
    {type = "item", name = "silica", amount = 4}
        },
        results = {
          {type = "item", name = "purified-silicon", amount = 1}
        },
      allow_productivity = true
    },
    {
     type = "recipe",
      name = "carbon-from-wood",
      categories = {"smelting"},
      enabled = false,
      energy_required = 2,
      icon = "__advanced-nuclear__/graphics/icons/carbon-from-wood-recipe.png",
      icon_size = 64,     
      ingredients = {
        {type = "item", name = "wood", amount = 2}
      },
      results = {
        {type = "item", name = "carbon", amount = 1}
      },
      allow_productivity = true
    },
    {
        type = "recipe",
        name = "silicon-wafer",
        categories = {"crafting-with-fluid"}, 
        enabled = false,
        energy_required = 2,
        ingredients = {
          {type = "item", name = "purified-silicon", amount = 10},
          {type = "fluid", name = "water", amount = 10}
        },
        results = {
          {type = "item", name = "silicon-wafer", amount = 8} 
                },
		main_product = "silicon-wafer",
      allow_productivity = true
    },
    {
        type = "recipe",
        name = "fiber-optic-cable",
        categories = {"crafting"},
        enabled = false,
        energy_required = 3.2,
        ingredients = {
          {type = "item", name = "glass", amount = 1},
          {type = "item", name = "copper-cable", amount = 1},
          {type = "item", name = "plastic-bar", amount = 1}
        },
        results = {
          {type = "item", name = "fiber-optic-cable", amount = 2} 
                },
		  main_product = "fiber-optic-cable",
      allow_productivity = true
    },
    {
        type = "recipe",
        name = "gravity-sluicing",
        categories = {"chemistry"},
        enabled = false,
        energy_required = 3,
        icon = "__advanced-nuclear__/graphics/icons/mineral-slurry-gravity-sluicing-recipe.png",
        icon_size = 256,     
        ingredients = {
            {type = "fluid", name = "mineral-rich-slurry", amount = 100}
        },
        results = {
            {type = "item", name = "heavy-mineral-sand", amount = 10},
            {type = "fluid", name = "water", amount = 50} 
        },
        main_product = "heavy-mineral-sand",
        allow_productivity = true
    },
    -- ==========================================
    -- MOD MACHINES & BUILDINGS
    -- ==========================================
    {
        type = "recipe",
        name = "advanced-breeder-reactor",
        enabled = false,
        energy_required = 10,
        ingredients = {
            {type = "item", name = "nuclear-reactor",  amount = 1},
            {type = "item", name = "tungsten-plate",   amount = 100},
            {type = "item", name = "processing-unit",  amount = 100},
            {type = "item", name = "refined-concrete", amount = 200}
        },
        results = {
            {type = "item", name = "advanced-breeder-reactor", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "liquid-centrifuge",
        enabled = false,
        ingredients = {
            {type = "item", name = "steel-plate", amount = 50},
            {type = "item", name = "advanced-circuit", amount = 50},
            {type = "item", name = "pipe", amount = 20},
            {type = "item", name = "centrifuge", amount = 1}
        },
        results = {
            {type = "item", name = "liquid-centrifuge", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "industrial-dredge-pump",
        enabled = false, 
        energy_required = 3.5,
        ingredients = {
            {type = "item", name = "steel-plate", amount = 15},
            {type = "item", name = "iron-gear-wheel", amount = 15},
            {type = "item", name = "pipe", amount = 10},
            {type = "item", name = "electronic-circuit", amount = 5}
        },
        results = {
            {type = "item", name = "industrial-dredge-pump", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "liquid-fluoride-thorium-reactor",
        enabled = false,
        energy_required = 30,
        ingredients = {
            {type = "item", name = "refined-concrete", amount = 1000},
            {type = "item", name = "steel-plate", amount = 200},
            {type = "item", name = "tungsten-plate", amount = 100},
            {type = "item", name = "processing-unit", amount = 50},
            {type = "item", name = "storage-tank", amount = 5},
            {type = "item", name = "low-density-structure", amount = 100}
        },
        results = {
            {type = "item", name = "liquid-fluoride-thorium-reactor", amount = 1}
        }
    }
})

data:extend({
{
    type = "recipe",
    name = "crush-stone-to-sand",
    categories = {"crushing"},
    enabled = true,
    energy_required = 1,
    allow_productivity = true,
    ingredients = {
      {type = "item", name = "stone", amount = 1}
    },
    results = {
      {type = "item", name = "sand", amount = 2} 
    },
    main_product = "sand"
  },
  {
    type = "recipe",
    name = "smelt-glass-from-sand",
    categories = {"smelting"},
    enabled = true,
    energy_required = 2,
	allow_productivity = true, 
    ingredients = {
      {type = "item", name = "sand", amount = 2}
    },
    results = {
      {type = "item", name = "glass", amount = 1}
    },
    main_product = "glass"
  }
})

-- ==============================================================================
-- RECIPE: Cooling Tower Steam Condensation
-- ==============================================================================
data:extend({
  {
    type = "recipe",
    name = "condense-steam",
    categories = {"cooling"}, 
    enabled = false,
    energy_required = 2, 
    ingredients = {
      {type = "fluid", name = "steam", amount = 100}
    },
    results = {
      {type = "fluid", name = "water", amount = 9}
     },
    
    icon = "__base__/graphics/icons/fluid/steam.png",
    icon_size = 64, 
    icon_mipmaps = 4,
    
    subgroup = "fluid-recipes",
    order = "z[condense-steam]",
    hide_from_player_crafting = true 
  },
    {
    type = "recipe",
    name = "condense-low-pressure-steam",
    categories = {"cooling"}, 
    enabled = false,
    energy_required = 2, 
    ingredients = {
      {type = "fluid", name = "low-pressure-steam", amount = 100}
    },
    results = {
      {type = "fluid", name = "water", amount = 9}
     },
    
    icon = "__base__/graphics/icons/fluid/steam.png",
    icon_size = 64, 
    icon_mipmaps = 4,
    
    subgroup = "fluid-recipes",
    order = "z[condense-steam]",
    hide_from_player_crafting = true 
  }
})

-- ==============================================================================
-- RECIPE: Nuclear Cooling Tower (Building)
-- ==============================================================================
data:extend({
  {
    type = "recipe",
    name = "nuclear-cooling-tower",
    enabled = false, -- Set to true if you want to craft it without researching it first
    energy_required = 10, -- Takes 10 seconds to hand-craft
    ingredients = {
      {type = "item", name = "concrete", amount = 200},
      {type = "item", name = "steel-plate", amount = 100},
      {type = "item", name = "pipe", amount = 50},
      {type = "item", name = "iron-gear-wheel", amount = 40}
    },
    results = {
      {type = "item", name = "nuclear-cooling-tower", amount = 1}
    }
  }
})

--- prototypes/recipe.lua

data:extend({
    -- ============================================================================
    -- GREENHOUSE BASICS
    -- ============================================================================
    {
        type = "recipe",
        name = "greenhouse",
        enabled = false,
        energy_required = 5,
        ingredients = {
            {type = "item", name = "electronic-circuit", amount = 3},
            {type = "item", name = "glass", amount = 10},
            {type = "item", name = "steel-plate", amount = 2}
        },
        results = {{type = "item", name = "greenhouse", amount = 1}}
    },
    {
        type = "recipe",
        name = "greenhouse-wood",
        categories = {"growing"},
        enabled = false,
        energy_required = 30,
        allow_productivity = true,
        ingredients = {
            {type = "item", name = "tree-seed", amount = 1},
            {type = "fluid", name = "water", amount = 100}
        },
        results = {{type = "item", name = "wood", amount = 20}}
    },
    {
        type = "recipe",
        name = "seed-extraction",
        categories = {"growing"},
        enabled = false,
        energy_required = 30,
        allow_productivity = true,
        ingredients = {
            {type = "item", name = "wood", amount = 10},
            {type = "fluid", name = "water", amount = 100}
        },
        results = {{type = "item", name = "ironwood-seed", amount = 2}}
    },

    -- ============================================================================
    -- IRONWOOD INDUSTRIAL LOOP
    -- ============================================================================
    -- Phase 1: Aggressive Cultivation
	{
		type = "recipe",
		name = "grow-ironwood",
		categories = {"growing"},
		enabled = false,
		energy_required = 10,
		ingredients = {
			{type = "item", name = "ironwood-seed", amount = 1},
			{type = "fluid", name = "mineral-rich-slurry", amount = 10}
		},
		results = {
			{type = "item", name = "ironwood-log", amount = 10},
			{type = "item", name = "ironwood-seed", amount = 1, independent_probability = 0.1}
		},
		main_product = "ironwood-log",
		allow_productivity = true
	},
    -- Phase 2a: Chipping
    {
        type = "recipe",
        name = "chip-ironwood",
        categories = {"crushing"},
        enabled = false,
        energy_required = 2,
        ingredients = {{type = "item", name = "ironwood-log", amount = 1}},
        results = {{type = "item", name = "wood-chips", amount = 5}},
        allow_productivity = true
    },

    -- Phase 2b: Steam Pressing
    {
        type = "recipe",
        name = "press-lignin-briquette",
        categories = {"crafting-with-fluid"},
        enabled = false,
        energy_required = 3,
        ingredients = {
            {type = "item", name = "wood-chips", amount = 10},
            {type = "fluid", name = "steam", amount = 50}
        },
        results = {{type = "item", name = "lignin-briquette", amount = 1}},
        allow_productivity = true
    },

    -- Phase 3: Pyrolysis
    {
        type = "recipe",
        name = "pyrolysis-lignin",
        categories = {"chemistry"},
        enabled = false,
        energy_required = 5,
        ingredients = {{type = "item", name = "lignin-briquette", amount = 5}},
        results = {
            {type = "item", name = "carbon", amount = 50},
            {type = "fluid", name = "wood-tar", amount = 50},
            {type = "fluid", name = "syngas", amount = 50}
        },
        main_product = "carbon",
        allow_productivity = true
    }
})

data:extend({
  -- 1. Silicon Target Rod Fabrication
  {
    type = "recipe",
    name = "craft-silicon-target-rod",
    categories = {"crafting"},
    subgroup = "an-silicon-purification",
    order = "a[target]-a[rod]",
    enabled = false,
    energy_required = 2,
    allow_productivity = true,
    ingredients = {
      {type = "item", name = "silicon-wafer",      amount = 1},
      {type = "item", name = "fiber-optic-cable", amount = 1},
      {type = "item", name = "steel-plate",       amount = 1}
    },
    results = {
      {type = "item", name = "silicon-target-rod", amount = 1}
    },
    main_product = "silicon-target-rod"
  },

  -- 2. Silicon Target Cell Assembly
  {
    type = "recipe",
    name = "craft-silicon-target-cell",
    categories = {"crafting"},
    subgroup = "an-silicon-purification",
    order = "a[target]-b[cell]",
    enabled = false,
    energy_required = 5,
    allow_productivity = true,
    ingredients = {
      {type = "item", name = "silicon-target-rod", amount = 5},
      {type = "item", name = "steel-plate",        amount = 1}
    },
    results = {
      {type = "item", name = "silicon-target-cell", amount = 1}
    },
    main_product = "silicon-target-cell"
  },

  -- 3. Depleted Silicon Target Cell Reprocessing (Acid Leaching)
  {
    type = "recipe",
    name = "reprocess-depleted-silicon-cell",
    categories = {"chemistry"},
    subgroup = "an-silicon-purification",
    order = "a[target]-c[depleted-cell]",
    enabled = false,
    energy_required = 10,
    allow_productivity = true,
    ingredients = {
      {type = "item",  name = "depleted-silicon-target-cell", amount = 1},
      {type = "fluid", name = "sulfuric-acid",               amount = 20}
    },
    results = {
      {type = "item",  name = "neutron-doped-silicon-wafer", amount = 5},
      {type = "fluid", name = "liquid-nuclear-waste",       amount = 250}
    },
    main_product = "neutron-doped-silicon-wafer"
  },

  -- 4. Thermal Annealing / Purified Silicon Smelting
  {
    type = "recipe",
    name = "smelt-purified-silicon-wafer",
    categories = {"smelting"},
    subgroup = "an-silicon-purification",
    order = "a[target]-d[purified-wafer]",
    enabled = false,
    energy_required = 3.2,
    allow_productivity = true,
    ingredients = {
      {type = "item", name = "neutron-doped-silicon-wafer", amount = 1}
    },
    results = {
      {type = "item", name = "purified-silicon-wafer", amount = 1}
    },
    main_product = "purified-silicon-wafer"
  }
})

data:extend({
  -- PHASE 7: BREEDING RECIPES
  {
    type = "recipe",
    name = "lithium-doped-uranium-fuel-cell",
    categories = {"crafting"},
    enabled = false,
    energy_required = 5,
    ingredients = {
      {type = "item", name = "uranium-fuel-rod", amount = 5},
      {type = "item", name = "lithium-plate", amount = 25}
    },
    results = {
      {type = "item", name = "lithium-doped-uranium-fuel-cell", amount = 1}
    },
    main_product = "lithium-doped-uranium-fuel-cell",
    allow_productivity = false
  },
  {
    type = "recipe",
    name = "lithium-doped-mox-fuel-cell",
    categories = {"crafting"},
    enabled = false,
    energy_required = 5,
    ingredients = {
      {type = "item", name = "mox-fuel-rod", amount = 5},
      {type = "item", name = "lithium-plate", amount = 50}
    },
    results = {
      {type = "item", name = "lithium-doped-mox-fuel-cell", amount = 1}
    },
    main_product = "lithium-doped-mox-fuel-cell",
    allow_productivity = false
  },
  {
    type = "recipe",
    name = "arc-extract-tritium-uranium",
    categories = {"arc-smelting"},
    enabled = false,
    energy_required = 15,
	subgroup = "nuclear-gases",
	order = "t[tritium]-a",
    ingredients = {
      {type = "item", name = "depleted-lithium-doped-uranium-fuel-cell", amount = 1}
    },
    results = {
      {type = "fluid", name = "tritium-gas", amount = 100},
      {type = "item", name = "iron-plate", amount = 1}
    },
    main_product = "tritium-gas",
    allow_productivity = false
  },
  {
    type = "recipe",
    name = "arc-extract-tritium-mox",
    categories = {"arc-smelting"},
    enabled = false,
    energy_required = 20,
	subgroup = "nuclear-gases",
	order = "t[tritium]-b",
    ingredients = {
      {type = "item", name = "depleted-lithium-doped-mox-fuel-cell", amount = 1}
    },
    results = {
      {type = "fluid", name = "tritium-gas", amount = 500},
      {type = "item", name = "tungsten-plate", amount = 1}
    },
    main_product = "tritium-gas",
    allow_productivity = false
  },
  
  -- BOTTLING
  {
    type = "recipe",
    name = "fill-bottle-tritium",
    categories = {"crafting-with-fluid"},
    enabled = false,
    energy_required = 15,
    ingredients = {
      {type = "fluid", name = "tritium-gas", amount = 100},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    },
    results = {
      {type = "item", name = "bottled-tritium", amount = 1}
    },
    main_product = "bottled-tritium",
    allow_productivity = false
  },
  {
    type = "recipe",
    name = "empty-bottled-tritium-gas",
    categories = {"crafting-with-fluid"},
    enabled = false,
    energy_required = 0.5,
	subgroup = "nuclear-gases",
	order = "t[tritium]-e",
    ingredients = {
      {type = "item", name = "bottled-tritium", amount = 1}
    },
    results = {
      {type = "fluid", name = "tritium-gas", amount = 100},
      {type = "item", name = "steel-gas-bottle", amount = 1}
    },
    main_product = "tritium-gas",
    allow_productivity = false
  }
})

data:extend({
  {
    type = "recipe",
    name = "condenser-turbine",
    enabled = false,
    energy_required = 5,
    ingredients = {
      {type = "item", name = "steam-turbine", amount = 1},
      {type = "item", name = "tungsten-plate", amount = 10},
      {type = "item", name = "pipe", amount = 10}
    },
    results = {
      {type = "item", name = "condenser-turbine", amount = 1}
    }
  }
})