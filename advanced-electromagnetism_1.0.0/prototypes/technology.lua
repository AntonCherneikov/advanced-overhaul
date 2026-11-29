if data.raw["technology"]["recycling"] then
  local tech = data.raw["technology"]["recycling"]
  tech.effects = tech.effects or {}
  table.insert(tech.effects, {type = "unlock-recipe", recipe = "effluent-pitch-steam-distillation"})
  table.insert(tech.effects, {type = "unlock-recipe", recipe = "effluent-pitch-magnetic-separation"})
  table.insert(tech.effects, {type = "unlock-recipe", recipe = "slag-crushing"})
end

data:extend({
    -- ==========================================
    -- 1. ADVANCED ELECTROMAGNETISM
    -- ==========================================
    {
        type = "technology",
        name = "magnetic-energy-storage",
        icon = "__advanced-electromagnetism__/graphics/entity/superconducting-accumulator/superconducting-accumulator.png",
        icon_size = 512,
        prerequisites = {
            "electric-energy-accumulators",
            "electromagnetic-science-pack"
        },
        unit = {
            count = 500,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1},
                {"electromagnetic-science-pack", 1}
            },
            time = 45
        },
        effects = {
            {type = "unlock-recipe", recipe = "superconducting-accumulator"},
			{type = "unlock-recipe", recipe = "superconducting-pylon"},
            {type = "unlock-recipe", recipe = "holmium-wire"},
            {type = "unlock-recipe", recipe = "magnetic-field-coil"}
        },
        order = "e-a-c"
    },
    {
        type = "technology",
        name = "plasma-generation",
        icon = "__advanced-electromagnetism__/graphics/icons/raw-arc-plasma.png", 
        icon_size = 128,
        icon_mipmaps = 4,
        prerequisites = {
            "space-science-pack", 
            "electromagnetic-science-pack"
        }, 
        unit = {
            count = 1000,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1},
                {"electromagnetic-science-pack", 1}
            },
            time = 60
        },
        effects = {
            {type = "unlock-recipe", recipe = "plasma-ionization"},
            {type = "unlock-recipe", recipe = "plasma-incinerator"},
			{type = "unlock-recipe", recipe = "plasma-duct" },
            {type = "unlock-recipe", recipe = "magnetic-containment-storage-empty"},
            {type = "unlock-recipe", recipe = "fill-magnetic-containment-empty"},
			{type = "unlock-recipe", recipe = "plasma-ionization-orbit"},
            {type = "unlock-recipe", recipe = "empty-magnetic-containment-full"}
        },
        order = "c-a"
    },
	    {
        type = "technology",
        name = "advanced-plasma-generation",
        icon = "__advanced-electromagnetism__/graphics/icons/deposition-plasma.png", 
        icon_size = 128,
        icon_mipmaps = 4,
        prerequisites = {
            "plasma-generation", 
            "electromagnetic-science-pack"
        }, 
        unit = {
            count = 1000,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1},
                {"electromagnetic-science-pack", 1}
            },
            time = 60
        },
		effects = {
			{type = "unlock-recipe", recipe = "plasma-vapor-deposition"},
			{type = "unlock-recipe", recipe = "plasma-smelting"},
			{type = "unlock-recipe", recipe = "fill-deposition-plasma-magnetic-containment-empty"},
			{type = "unlock-recipe", recipe = "empty-deposition-plasma-magnetic-containment-full"},
			{type = "unlock-recipe", recipe = "fill-smelting-plasma-magnetic-containment-empty"},
			{type = "unlock-recipe", recipe = "empty-smelting-plasma-magnetic-containment-full"}
		},
        order = "c-a"
    },
    {
        type = "technology",
        name = "mass-driver",
        icon = "__advanced-electromagnetism__/graphics/icons/massdriver-rocket-silo.png", 
        icon_size = 256,
        prerequisites = {
            "magnetic-energy-storage", 
            "railgun"
        },
        unit = {
            count = 2000, 
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1},
                {"electromagnetic-science-pack", 1},
                {"cryogenic-science-pack", 1}
            },
            time = 60
        },
        effects = {
            {type = "unlock-recipe", recipe = "mass-driver-silo"},
            {type = "unlock-recipe", recipe = "mass-driver-energy-charge"}
        }
    },

    -- ==========================================
    -- 2. TOROIDAL PLASMA CONTAINMENT
    -- ==========================================
    {
        type = "technology",
        name = "toroidal-plasma-containment",
        icon = "__advanced_industrial_storage_tank__/graphics/icons/toroidal-storage-tank.png",
        icon_size = 64,
        prerequisites = {"plasma-generation"}, 
        unit = {
            count = 500,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"electromagnetic-science-pack", 1}                  
            },
            time = 45
        },
        effects = {
            {type = "unlock-recipe", recipe = "toroidal-storage-tank"}
        }
    },

    -- ==========================================
    -- 3. CYBERNETICS
    -- ==========================================
    {
        type = "technology",
        name = "cybernetics",
        icon = "__advanced-electromagnetism__/graphics/entity/cybernetics-facility/cybernetics-facility-icon-big.png",
        icon_size = 640,
        prerequisites = {"plasma-generation"}, 
        unit = {
            count = 1000,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1},
                {"electromagnetic-science-pack", 1}
            },
            time = 45
        },
        effects = {
            {type = "unlock-recipe", recipe = "cybernetics-facility"},
            {type = "unlock-recipe", recipe = "cyber-construction-robot"},
            {type = "unlock-recipe", recipe = "cyber-logistic-robot"},
            {type = "unlock-recipe", recipe = "cyber-flying-robot-frame"},
            
            -- Stationary Network
            {type = "unlock-recipe", recipe = "cyber-roboport"},

            -- Capsules & Rockets
            {type = "unlock-recipe", recipe = "cyber-defender-capsule"},
            {type = "unlock-recipe", recipe = "cyber-distractor-capsule"},
            {type = "unlock-recipe", recipe = "cyber-destroyer-capsule"},
            {type = "unlock-recipe", recipe = "cyber-capture-robot-rocket"},

            -- Personal Defense & Augments
            {type = "unlock-recipe", recipe = "cyber-energy-shield"},
            {type = "unlock-recipe", recipe = "cyber-discharge-defense"},
            {type = "unlock-recipe", recipe = "cyber-belt-immunity"},
            {type = "unlock-recipe", recipe = "cyber-nightvision"},
            {type = "unlock-recipe", recipe = "cyber-exoskeleton"},
            {type = "unlock-recipe", recipe = "cyber-toolbelt"},

            -- Personal Roboports & Batteries
            {type = "unlock-recipe", recipe = "cyber-personal-roboport"},
            {type = "unlock-recipe", recipe = "cyber-battery-equipment"},
			
			-- Advanced Electromagnetic Science Pack
			{type = "unlock-recipe", recipe = "advanced-electromagnetic-science-pack"}
        },
        order = "c-a"
    },
    {
        type = "technology",
        name = "cyber-cargo-capacity-4",
        icon = "__base__/graphics/technology/worker-robots-storage.png",
        icon_size = 256,
        prerequisites = {"cybernetics", "worker-robots-storage-3"},
        unit = {
            count = 500,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1},
                {"electromagnetic-science-pack", 1}
            },
            time = 45
        },
        effects = {
            {type = "worker-robot-storage", modifier = 1}
        },
        upgrade = true
    },
	{
        type = "technology",
        name = "cyber-energy-shield-mk3",
        icon = "__advanced-electromagnetism__/graphics/icons/energy-shield-mk3-tech.png",
        icon_size = 256,
		icon_mipmaps = 4,
        prerequisites = {"cybernetics", "energy-shield-mk2-equipment"},
        unit = {
            count = 1000,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1},
                {"electromagnetic-science-pack", 1}
            },
            time = 45
        },
        effects = {
            {type = "unlock-recipe", recipe = "cyber-energy-shield-mk3"}
        },
        order = "c-a"
    },
    {
        type = "technology",
        name = "cyber-cargo-capacity-5",
        icon = "__base__/graphics/technology/worker-robots-storage.png",
        icon_size = 256,
        prerequisites = {"cyber-cargo-capacity-4"},
        unit = {
            count = 1000,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1},
                {"electromagnetic-science-pack", 1}
            },
            time = 60
        },
        effects = {
            {type = "worker-robot-storage", modifier = 1}
        },
        upgrade = true
    },
    {
        type = "technology",
        name = "magnetohydrodynamics",
        icon = "__advanced-electromagnetism__/graphics/entity/magnetohydrodynamic-generator/research-center-icon-big.png",
        icon_size = 640,
        prerequisites = {"toroidal-plasma-containment"}, 
        unit = {
            count = 1500,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1},
                {"electromagnetic-science-pack", 1}
            },
            time = 60
        },
        effects = {
            {type = "unlock-recipe", recipe = "magnetohydrodynamic-generator"}
        },
        order = "c-a"
    },
	{
        type = "technology",
        name = "cyber-personal-roboport-mk3",
        icon = "__advanced-electromagnetism__/graphics/equipment/personal-roboport-mk3-equipment.png",
        icon_size = 512,
        prerequisites = {"cybernetics", "personal-roboport-mk2-equipment"},
        unit = {
            count = 1000,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1},
                {"electromagnetic-science-pack", 1}
            },
            time = 45
        },
        effects = {
            {type = "unlock-recipe", recipe = "cyber-personal-roboport-mk3"}
        },
        order = "c-a"
    }
})

-- ==========================================
-- 4. CYBERNETIC BATTERY SCALING
-- ==========================================
local battery_techs = {}

for i = 1, 4 do
    table.insert(battery_techs, {
        type = "technology",
        name = "cyber-battery-optimization-" .. i,
        icon = "__advanced-electromagnetism__/graphics/icons/worker-robot-battery.png",
        icon_size = 256,
        prerequisites = i == 1 and {"cybernetics"} or {"cyber-battery-optimization-" .. (i - 1)},
        unit = {
            count = 100 * (2 ^ (i - 1)),
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1},
                {"electromagnetic-science-pack", 1}
            },
            time = 30
        },
        effects = {
            {type = "worker-robot-battery", modifier = 0.2}
        },
        upgrade = true
    })
end

table.insert(battery_techs, {
    type = "technology",
    name = "cyber-battery-optimization-5",
    icon = "__advanced-electromagnetism__/graphics/icons/worker-robot-battery.png",
    icon_size = 256,
    prerequisites = {"cyber-battery-optimization-4"},
    unit = {
        count_formula = "100 * 2^(L-2)",
        ingredients = {
            {"automation-science-pack", 1},
            {"logistic-science-pack", 1},
            {"chemical-science-pack", 1},
            {"production-science-pack", 1},
            {"utility-science-pack", 1},
            {"space-science-pack", 1},
            {"electromagnetic-science-pack", 1}
        },
        time = 60
    },
    effects = {
        {type = "worker-robot-battery", modifier = 0.2}
    },
    max_level = "infinite",
    upgrade = true
})

data:extend(battery_techs)

data:extend({
    {
        type = "technology",
        name = "advanced-roboport",
        icon = "__advanced-electromagnetism__/graphics/icons/advanced-roboport-icon.png",
        icon_size = 128,
        prerequisites = {"cybernetics"},
        unit = {
            count = 1500,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1},
                {"electromagnetic-science-pack", 1}
            },
            time = 60
        },
        effects = {
            {type = "unlock-recipe", recipe = "advanced-roboport"}
        },
        order = "c-a"
    }
})

data:extend({
  {
    type = "technology",
    name = "holmium-etched-qubit-array",
    icon = "__advanced-electromagnetism__/graphics/icons/holmium-etched-qubit-array.png",
    icon_size = 256,
    prerequisites = {"tungsten-clad-wafer", "magnetohydrodynamics", "recycling","advanced-plasma-generation"},
    effects = {
      {type = "unlock-recipe", recipe = "craft-holmium-etched-qubit-array"},
      {type = "unlock-recipe", recipe = "recycle-qubit-array-scrap"}
    },
    unit = {
      count = 2000,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"electromagnetic-science-pack", 1}
      },
      time = 60
    },
    order = "c-d"
  }
})

data:extend({
  {
    type = "technology",
    name = "fusion-plasma-magnetic-storage",
    icon = "__advanced-electromagnetism__/graphics/icons/fusion-magnetic-containment-storage-full.png",
    icon_size = 256,
    prerequisites = {"fusion-reactor", "magnetohydrodynamics", "recycling"},
    effects = {
      {type = "unlock-recipe", recipe = "fill-fusion-magnetic-containment-empty"},
	  {type = "unlock-recipe", recipe = "empty-fusion-magnetic-containment-full"}
    },
    unit = {
      count = 2500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"electromagnetic-science-pack", 1}
      },
      time = 60
    },
    order = "c-d"
  }
})

data:extend({
  {
    type = "technology",
    name = "bituminous-foundation",
    icon = "__advanced-electromagnetism__/graphics/icons/bituminous-foundation.png",
    icon_size = 256,
    prerequisites = {"rail-support-foundations", "recycling"},
    effects = {
      {type = "unlock-recipe", recipe = "bituminous-foundation"}
    },
    unit = {
      count = 1000,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"electromagnetic-science-pack", 1}
      },
      time = 60
    },
    order = "c-d"
  }
})

