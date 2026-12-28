local vanilla_fuels = {
  "solid-fuel-from-light-oil",
  "solid-fuel-from-heavy-oil",
  "solid-fuel-from-petroleum-gas",
  "rocket-fuel"
					  }
for _, recipe_name in pairs(vanilla_fuels) do
  
  local custom_fuel = table.deepcopy(data.raw.recipe[recipe_name])
  custom_fuel.name = "advanced-" .. recipe_name
  custom_fuel.categories = {"fuel-refining"}
  data:extend({custom_fuel})
end

data:extend({
  {
    type = "recipe",
    name = "advanced-fuel-refinery",
    enabled = false,
    energy_required = 5,
    ingredients = {
      {type = "item", name = "steel-plate", amount = 10},
      {type = "item", name = "electronic-circuit", amount = 5},
      {type = "item", name = "pipe", amount = 5}
    },
    results = {{type = "item", name = "advanced-fuel-refinery", amount = 1}}
  }
})
data:extend({
  {
    type = "recipe",
    name = "advanced-hydrocracking-liquid",
    categories = {"fuel-refining"}, 
    enabled = false,
    energy_required = 8,
    ingredients = {
      {type = "fluid", name = "heavy-oil", amount = 50},
      {type = "fluid", name = "steam", amount = 50},
      {type = "item", name = "tungsten-oxide", amount = 5}
    },
    results = {
      {type = "fluid", name = "WO3-oxidizer", amount = 50},
      {type = "item", name = "tungsten-oxide", amount = 5, independent_probability = 0.20} 
    },
    main_product = "WO3-oxidizer",
    icon = "__advanced-fuel-refinery__/graphics/icons/WO3-oxidizer.png",
    icon_size = 256,
    subgroup = "fluid-recipes",
    order = "b[fluid-chemistry]-e[WO3-oxidizer]"
  },
  {
    type = "recipe",
    name = "thruster-oxidizer-propellant-canister",
    categories = {"fuel-refining"}, 
    enabled = false,
    energy_required = 50,
    ingredients = {
      {type = "item", name = "propellant-canister", amount = 1},
      {type = "fluid", name = "WO3-oxidizer", amount = 1000}
    },        
    results = {
      {type = "item", name = "thruster-oxidizer-propellant-canister", amount = 1}
    },
    main_product = "thruster-oxidizer-propellant-canister",
    allow_productivity = false
  },
  {
    type = "recipe",
    name = "empty-thruster-oxidizer-propellant-canister",
    categories = {"fuel-refining"}, 
    enabled = false,
	hide_from_player_crafting = true,
	subgroup = "advanced-fuels",
	order = "e[decant-oxidizer]",
    energy_required = 5,
    ingredients = {
      {type = "item", name = "thruster-oxidizer-propellant-canister", amount = 1}
    },        
    results = {
      {type = "item", name = "propellant-canister", amount = 1},
      {type = "fluid", name = "thruster-oxidizer", amount = 1000}
    },
    main_product = "thruster-oxidizer",
	icon = "__advanced-fuel-refinery__/graphics/icons/decant-thruster-oxidizer-propellant-canister.png",
    icon_size = 256,
    allow_productivity = false,
	auto_recycle = false
  },
  {
    type = "recipe",
    name = "propellant-canister",
    categories = {"crafting", "metallurgy"},
    enabled = false,
    energy_required = 5,
    ingredients = {
      {type = "item", name = "steel-plate", amount = 1},
      {type = "item", name = "plastic-bar", amount = 3}
    },        
    results = {
      {type = "item", name = "propellant-canister", amount = 1}
    },
    main_product = "propellant-canister",
    allow_productivity = false,
	auto_recycle = false
  },
  {
    type = "recipe",
	name = "thruster-fuel-propellant-canister",
    categories = {"fuel-refining"}, 
    enabled = false,
    energy_required = 50,
    ingredients = {
      {type = "item", name = "propellant-canister", amount = 1},
      {type = "fluid", name = "liquid-rocket-fuel", amount = 1000}
    },        
    results = {
      {type = "item", name = "thruster-fuel-propellant-canister", amount = 1}
    },
    main_product = "thruster-fuel-propellant-canister",
    allow_productivity = false,
	auto_recycle = false
  },
  {
    type = "recipe",
    name = "empty-thruster-fuel-propellant-canister",
    categories = {"fuel-refining"}, 
    enabled = false,
	hide_from_player_crafting = true,
	subgroup = "advanced-fuels",
	order = "e[decant-fuel]",
    energy_required = 5,
    ingredients = {
      {type = "item", name = "thruster-fuel-propellant-canister", amount = 1}
    },        
    results = {
      {type = "item", name = "propellant-canister", amount = 1},
      {type = "fluid", name = "thruster-fuel", amount = 1000}
    },
    main_product = "thruster-fuel",
	icon = "__advanced-fuel-refinery__/graphics/icons/decant-thruster-fuel-propellant-canister.png",
    icon_size = 256,
    allow_productivity = false
  },
  {
    type = "recipe",
    name = "liquid-rocket-fuel",
    categories = {"fuel-refining"}, 
    enabled = false,
    energy_required = 5,
    ingredients = {
      {type = "item", name = "solid-fuel", amount = 10},
      {type = "fluid", name = "light-oil", amount = 25}
    },        
    results = {
      {type = "fluid", name = "liquid-rocket-fuel", amount = 50}
    },
    main_product = "liquid-rocket-fuel",
	icon = "__advanced-fuel-refinery__/graphics/icons/thruster-fuel.png",
    icon_size = 64,
    allow_productivity = true
  }
})

data:extend({
  -- 1. Industrial Solid Fuel (Petcoke)
  {
    type = "recipe",
    name = "industrial-solid-fuel",
    categories = {"fuel-refining"}, 
    enabled = false,
    energy_required = 5,
    ingredients = {
      {type = "fluid", name = "heavy-oil", amount = 50},
      {type = "fluid", name = "steam", amount = 50}
    },
    results = {
      {type = "item", name = "solid-fuel", amount = 10},
      {type = "fluid", name = "petroleum-gas", amount = 20}
    },
	main_product = "solid-fuel",
	icon = "__advanced-fuel-refinery__/graphics/icons/industrial-solid-fuel.png",
    icon_size = 64,
    allow_productivity = true
  },
  
  -- 2. Synthetic Solid Fuel (Coal Briquettes)
  {
    type = "recipe",
    name = "synthetic-solid-fuel",
    categories = {"fuel-refining"}, 
    enabled = false,
    energy_required = 5,
    ingredients = {
      {type = "item", name = "coal", amount = 10},
      {type = "fluid", name = "wood-tar", amount = 20}
    },
    results = {
      {type = "item", name = "solid-fuel", amount = 5}
    },
	main_product = "solid-fuel",
	icon = "__advanced-fuel-refinery__/graphics/icons/synthetic-solid-fuel.png",
    icon_size = 64,
    allow_productivity = true
  },

  -- 3. RP-1 (Liquid Rocket Propellant)
  {
    type = "recipe",
    name = "rp-1-rocket-fuel",
    categories = {"fuel-refining"}, 
    enabled = false,
    energy_required = 8,
    ingredients = {
      {type = "fluid", name = "light-oil", amount = 50},
      {type = "fluid", name = "sulfuric-acid", amount = 10}
    },
    results = {
      {type = "fluid", name = "liquid-rocket-fuel", amount = 50},
      {type = "fluid", name = "toxic-wastewater", amount = 10}
    },
    main_product = "liquid-rocket-fuel",
	icon = "__advanced-fuel-refinery__/graphics/icons/rp-1-rocket-fuel.png",
    icon_size = 64,
    allow_productivity = true
  },
})

data:extend({
  -- ==========================================
  -- LIQUID OXYGEN (LOX) PACKAGING
  -- ==========================================
  {
    type = "recipe",
    name = "lox-propellant-canister",
    categories = {"fuel-refining"}, 
    enabled = false,
    energy_required = 5,
    ingredients = {
      {type = "item", name = "propellant-canister", amount = 1},
      {type = "fluid", name = "liquid-oxygen", amount = 1000}
    },        
    results = {
      {type = "item", name = "lox-propellant-canister", amount = 1}
    },
    main_product = "lox-propellant-canister",
    allow_productivity = false,
	auto_recycle = false
  },
  {
    type = "recipe",
    name = "empty-lox-propellant-canister",
    categories = {"fuel-refining"}, 
    enabled = false,
	hide_from_player_crafting = true,
	subgroup = "advanced-fuels",
	order = "e[decant-lox]",
    energy_required = 5,
    ingredients = {
      {type = "item", name = "lox-propellant-canister", amount = 1}
    },        
    results = {
      {type = "item", name = "propellant-canister", amount = 1},
      {type = "fluid", name = "liquid-oxygen", amount = 1000}
    },
    main_product = "liquid-oxygen",
	icon = "__advanced-fuel-refinery__/graphics/icons/decant-lox-propellant-canister.png",
    icon_size = 256,
    allow_productivity = false
  },
  -- ==========================================
  -- METHALOX PACKAGING
  -- ==========================================
  {
    type = "recipe",
    name = "methalox-propellant-canister",
    categories = {"fuel-refining"}, 
    enabled = false,
    energy_required = 5,
    ingredients = {
      {type = "item", name = "propellant-canister", amount = 1},
      {type = "fluid", name = "methalox", amount = 1000}
    },        
    results = {
      {type = "item", name = "methalox-propellant-canister", amount = 1}
    },
    main_product = "methalox-propellant-canister",
    allow_productivity = false,
	auto_recycle = false
  },
  {
    type = "recipe",
    name = "empty-methalox-propellant-canister",
    categories = {"fuel-refining"}, 
    enabled = false,
	hide_from_player_crafting = true,
	subgroup = "advanced-fuels",
	order = "e[decant-methalox]",
    energy_required = 5,
    ingredients = {
      {type = "item", name = "methalox-propellant-canister", amount = 1}
    },        
    results = {
      {type = "item", name = "propellant-canister", amount = 1},
      {type = "fluid", name = "methalox", amount = 1000}
    },
    main_product = "methalox",
	icon = "__advanced-fuel-refinery__/graphics/icons/decant-methalox-propellant-canister.png",
    icon_size = 256,
    allow_productivity = false
  },
  -- ==========================================
  -- METALLIC HYDROGEN PACKAGING
  -- ==========================================
  {
    type = "recipe",
    name = "metallic-hydrogen-propellant-canister",
    categories = {"fuel-refining"}, 
    enabled = false,
    energy_required = 50,
    ingredients = {
      {type = "item", name = "propellant-canister", amount = 1},
      {type = "fluid", name = "metallic-hydrogen", amount = 1000}
    },
    results = {
      {type = "item", name = "metallic-hydrogen-propellant-canister", amount = 1}
    },
    main_product = "metallic-hydrogen-propellant-canister",
    subgroup = "advanced-fuels",
    order = "a[canisters]-h[metallic-hydrogen-propellant-canister]",
    allow_productivity = false
  },
  {
    type = "recipe",
    name = "empty-metallic-hydrogen-propellant-canister",
    categories = {"fuel-refining"}, 
    enabled = false,
    energy_required = 5,
    ingredients = {
      {type = "item", name = "metallic-hydrogen-propellant-canister", amount = 1}
    },
    results = {
      {type = "item", name = "propellant-canister", amount = 1},
      {type = "fluid", name = "metallic-hydrogen", amount = 1000}
    },
    main_product = "metallic-hydrogen",
    icon = "__advanced-fuel-refinery__/graphics/icons/decant-metallic-hydrogen-propellant-canister.png",
    icon_size = 256,
    subgroup = "advanced-fuels",
    order = "b[decant]-h[empty-metallic-hydrogen-propellant-canister]",
    allow_productivity = false
  },
  -- ==========================================
  -- LIQUID HYDROGEN PACKAGING
  -- ==========================================
  {
    type = "recipe",
    name = "liquid-hydrogen-propellant-canister",
    categories = {"fuel-refining"}, 
    enabled = false,
    energy_required = 5,
    ingredients = {
      {type = "item", name = "propellant-canister", amount = 1},
      {type = "fluid", name = "liquid-hydrogen", amount = 1000}
    },        
    results = {
      {type = "item", name = "liquid-hydrogen-propellant-canister", amount = 1}
    },
    main_product = "liquid-hydrogen-propellant-canister",
    allow_productivity = false,
	auto_recycle = false
  },
  {
    type = "recipe",
    name = "empty-liquid-hydrogen-propellant-canister",
    categories = {"fuel-refining"}, 
	hide_from_player_crafting = true,
	subgroup = "advanced-fuels",
	order = "e[decant-lh]",
    enabled = false,
    energy_required = 5,
    ingredients = {
      {type = "item", name = "liquid-hydrogen-propellant-canister", amount = 1}
    },        
    results = {
      {type = "item", name = "propellant-canister", amount = 1},
      {type = "fluid", name = "liquid-hydrogen", amount = 1000}
    },
    main_product = "liquid-hydrogen",
	icon = "__advanced-fuel-refinery__/graphics/icons/decant-liquid-hydrogen-propellant-canister.png",
    icon_size = 256,
    allow_productivity = false
  }
})

data:extend({
  -- 1. Baseline: Water Flash-Boiling (Advanced Fuel Refinery)
  {
    type = "recipe",
    name = "reaction-mass-from-water",
    categories = {"fuel-refining"}, 
    subgroup = "advanced-fuels",
    order = "e[reaction-mass]-a[water]",
    enabled = false,
    energy_required = 2.0,
    ingredients = {
      {type = "fluid", name = "water", amount = 100}
    },
    results = {
      {type = "fluid", name = "reaction-mass", amount = 100}
    },
    main_product = "reaction-mass",
    allow_productivity = false,
    always_show_made_in = true
  },

  -- 2. Advanced: Ammonia Dissociation (Aquilo / Coriolis Asteroids)
  {
    type = "recipe",
    name = "reaction-mass-from-ammonia",
    categories = {"fuel-refining"}, 
    subgroup = "advanced-fuels",
    order = "e[reaction-mass]-b[ammonia]",
    enabled = false,
    energy_required = 2.0,
    ingredients = {
      {type = "fluid", name = "ammonia", amount = 50}
    },
    results = {
      {type = "fluid", name = "reaction-mass", amount = 100}
    },
    main_product = "reaction-mass",
    allow_productivity = false,
    always_show_made_in = true
  },

  -- 3. Superconducting Loop: Fluoroketone Expansion
  {
    type = "recipe",
    name = "reaction-mass-from-fluoroketone",
    categories = {"fuel-refining"}, 
    subgroup = "advanced-fuels",
    order = "e[reaction-mass]-c[fluoroketone]",
    enabled = false,
    energy_required = 3.0,
    ingredients = {
      {type = "fluid", name = "fluoroketone-cold", amount = 250}
    },
    results = {
      {type = "fluid", name = "reaction-mass", amount = 1000}
    },
    main_product = "reaction-mass",
    allow_productivity = false,
    always_show_made_in = true
  }
})
