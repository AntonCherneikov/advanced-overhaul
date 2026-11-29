data:extend({
    {
        type = "recipe",
        name = "superconducting-accumulator",
        categories = {"electromagnetics"},
        enabled = false, 
        energy_required = 10,
        ingredients = {
            {type = "item", name = "magnetic-field-coil", amount = 8},
            {type = "item", name = "steel-plate", amount = 4},
            {type = "item", name = "supercapacitor", amount = 16}
        },
        results = {
            {type = "item", name = "superconducting-accumulator", amount = 1}
        },
        main_product = "superconducting-accumulator"
    },
	{
        type = "recipe",
        name = "superconducting-pylon",
		categories = {"electromagnetics"},
        enabled = false,
        energy_required = 5,
        ingredients = {
            {type = "item", name = "substation", amount = 1},
            {type = "item", name = "magnetic-field-coil", amount = 2},
            {type = "item", name = "holmium-wire", amount = 10},
            {type = "item", name = "superconductor", amount = 4}
        },
        results = {
            {type = "item", name = "superconducting-pylon", amount = 1}
        }
    },
    {
        type = "recipe",
        name = "holmium-wire",
        categories = {"electromagnetics"},
        enabled = false,
        energy_required = 1.33,
        ingredients = {
            {type = "item", name = "holmium-plate", amount = 4}
        },
        results = {
            {type = "item", name = "holmium-wire", amount = 16}
        },
        subgroup = "fulgora-processes",
        order = "b[holmium]-g[holmium-wire]",
        main_product = "holmium-wire",
        allow_productivity = true 
    },
    {
        type = "recipe",
        name = "magnetic-field-coil",
        categories = {"electromagnetics"},
        enabled = false,
        energy_required = 3.99,
        ingredients = {
            {type = "item", name = "holmium-plate", amount = 1},
            {type = "item", name = "copper-cable", amount = 8},
            {type = "item", name = "holmium-wire", amount = 8}
        },
        results = {
            {type = "item", name = "magnetic-field-coil", amount = 1}
        },
        subgroup = "fulgora-processes",
        order = "b[holmium]-g[magnetic-field-coil]",
        main_product = "magnetic-field-coil",
        allow_productivity = true 
    },
	{
        type = "recipe",
        name = "magnetic-containment-storage-empty",
        categories = {"electromagnetics"},
        enabled = false,
        energy_required = 3.33,
        ingredients = {
            {type = "item", name = "magnetic-field-coil", amount = 3},
            {type = "item", name = "supercapacitor", amount = 2},
            {type = "item", name = "processing-unit", amount = 1},
            {type = "item", name = "steel-plate", amount = 9}
        },
        results = {
            {type = "item", name = "magnetic-containment-storage-empty", amount = 1}
        },
        subgroup = "fulgora-plasma",
        order = "c[magnetic-containment]-a[empty-container]",
        main_product = "magnetic-containment-storage-empty",
        allow_productivity = true 
    },
	{
        type = "recipe",
        name = "mhd-supercritical-steam",
        categories = {"magnetohydrodynamics"},
        enabled = true,
        hide_from_player_crafting = true,
        hidden_in_factoriopedia = false,
        auto_recycle = false,
        energy_required = 5,
        ingredients = {
            {type = "fluid", name = "water", amount = 144}
        },
        results = {
            {type = "fluid", name = "supercritical-steam", amount = 600, temperature = 1000}
        },
        main_product = "supercritical-steam",
        allow_productivity = false
    },
    {
        type = "recipe",
        name = "fill-magnetic-containment-empty",
        categories = {"electromagnetics"},
        auto_recycle = false,
        enabled = false,
        energy_required = 9.99,
        ingredients = {
            {type = "item", name = "magnetic-containment-storage-empty", amount = 1},
            {type = "fluid", name = "raw-arc-plasma", amount = 100}
        },
        results = {
            {type = "item", name = "magnetic-containment-storage-full", amount = 1}
        },
        subgroup = "fulgora-plasma",
        order = "c[magnetic-containment]-b[raw-arc-fill]",
        main_product = "magnetic-containment-storage-full",
        allow_productivity = true 
    },
    {
        type = "recipe",
        name = "empty-magnetic-containment-full",
        categories = {"electromagnetics"},
        auto_recycle = false,
        enabled = false,
        energy_required = 6.66,
        ingredients = {
            {type = "item", name = "magnetic-containment-storage-full", amount = 1}
        },
        results = {
            {type = "fluid", name = "raw-arc-plasma", amount = 100},
            {type = "item", name = "magnetic-containment-storage-empty", amount = 1}
        },
        subgroup = "fulgora-plasma",
        order = "c[magnetic-containment]-c[raw-arc-empty]",
        main_product = "raw-arc-plasma",
        allow_productivity = false 
    },
    {
        type = "recipe",
        name = "fill-deposition-plasma-magnetic-containment-empty",
        categories = {"electromagnetics"},
        auto_recycle = false,
        enabled = false,
        energy_required = 9.99,
        ingredients = {
            {type = "item", name = "magnetic-containment-storage-empty", amount = 1},
            {type = "fluid", name = "deposition-plasma", amount = 100}
        },
        results = {
            {type = "item", name = "deposition-plasma-magnetic-containment-storage-full", amount = 1}
        },
        subgroup = "fulgora-plasma",
        order = "c[magnetic-containment]-d[deposition-fill]",
        main_product = "deposition-plasma-magnetic-containment-storage-full",
        allow_productivity = true 
    },
    {
        type = "recipe",
        name = "empty-deposition-plasma-magnetic-containment-full",
        categories = {"electromagnetics"},
        auto_recycle = false,
        enabled = false,
        energy_required = 6.66,
        ingredients = {
            {type = "item", name = "deposition-plasma-magnetic-containment-storage-full", amount = 1}
        },
        results = {
            {type = "fluid", name = "deposition-plasma", amount = 100},
            {type = "item", name = "magnetic-containment-storage-empty", amount = 1}
        },
        subgroup = "fulgora-plasma",
        order = "c[magnetic-containment]-e[deposition-empty]",
        main_product = "deposition-plasma",
        allow_productivity = false 
    },
    {
        type = "recipe",
        name = "fill-smelting-plasma-magnetic-containment-empty",
        categories = {"electromagnetics"},
        auto_recycle = false,
        enabled = false,
        energy_required = 9.99,
        ingredients = {
            {type = "item", name = "magnetic-containment-storage-empty", amount = 1},
            {type = "fluid", name = "smelting-plasma", amount = 100}
        },
        results = {
            {type = "item", name = "smelting-plasma-magnetic-containment-storage-full", amount = 1}
        },
        subgroup = "fulgora-plasma",
        order = "c[magnetic-containment]-f[smelting-fill]",
        main_product = "smelting-plasma-magnetic-containment-storage-full",
        allow_productivity = true 
    },
    {
        type = "recipe",
        name = "empty-smelting-plasma-magnetic-containment-full",
        categories = {"electromagnetics"},
        auto_recycle = false,
        enabled = false,
        energy_required = 6.66,
        ingredients = {
            {type = "item", name = "smelting-plasma-magnetic-containment-storage-full", amount = 1}
        },
        results = {
            {type = "fluid", name = "smelting-plasma", amount = 100},
            {type = "item", name = "magnetic-containment-storage-empty", amount = 1}
        },
        subgroup = "fulgora-plasma",
        order = "c[magnetic-containment]-g[smelting-empty]",
        main_product = "smelting-plasma",
        allow_productivity = false 
    },
    {
        type = "recipe",
        name = "fill-fusion-magnetic-containment-empty",
        categories = {"electromagnetics"},
        auto_recycle = false,
        enabled = false,
        energy_required = 9.99,
        ingredients = {
            {type = "item", name = "magnetic-containment-storage-empty", amount = 1},
            {type = "fluid", name = "fusion-plasma", amount = 100}
        },
        results = {
            {type = "item", name = "fusion-magnetic-containment-storage-full", amount = 1}
        },
        subgroup = "fulgora-plasma",
        order = "c[magnetic-containment]-h[fusion-fill]",
        main_product = "fusion-magnetic-containment-storage-full",
        allow_productivity = true
    },
	{
        type = "recipe",
        name = "empty-fusion-magnetic-containment-full",
        categories = {"electromagnetics"},
        auto_recycle = false,
        enabled = false,
        energy_required = 6.66,
        ingredients = {
            {type = "item", name = "fusion-magnetic-containment-storage-full", amount = 1}
        },
        results = {
            {type = "fluid", name = "fusion-plasma", amount = 100},
            {type = "item", name = "magnetic-containment-storage-empty", amount = 1}
        },
        subgroup = "fulgora-processes",
        order = "c[magnetic-containment]-i[fusion-empty]",
        main_product = "fusion-plasma",
        allow_productivity = false 
    },
    {
        type = "recipe",
        name = "plasma-ionization",
        categories = {"arc-smelting"},
        enabled = false,
        energy_required = 4,
        surface_conditions = {
            {
                property = "magnetic-field",
                min = 10
            }
        },
        ingredients = {
            {type = "fluid", name = "petroleum-gas", amount = 100}
        },
        results = {
            {type = "fluid", name = "raw-arc-plasma", amount = 100}
        },
        main_product = "raw-arc-plasma", 
        subgroup = "fulgora-plasma",
        order = "a[raw-arc-plasma]",
        allow_decomposition = false,
        always_show_made_in = true
    },
    {
        type = "recipe",
        name = "plasma-vapor-deposition",
        categories = {"arc-smelting"},
        enabled = false,
        energy_required = 4,
        surface_conditions = {
            {
                property = "magnetic-field",
                min = 10
            }
        },
        ingredients = {
            {type = "fluid", name = "methane", amount = 100}
        },
        results = {
            {type = "fluid", name = "deposition-plasma", amount = 100}
        },
        main_product = "deposition-plasma", 
        subgroup = "fulgora-plasma",
        order = "b[deposition-plasma]",
        allow_decomposition = false,
        always_show_made_in = true
    },
    {
        type = "recipe",
        name = "plasma-smelting",
        categories = {"arc-smelting"},
        enabled = false,
        energy_required = 4,
        surface_conditions = {
            {
                property = "magnetic-field",
                min = 10
            }
        },
        ingredients = {
            {type = "fluid", name = "hydrogen", amount = 100}
        },
        results = {
            {type = "fluid", name = "smelting-plasma", amount = 100}
        },
        main_product = "smelting-plasma", 
        subgroup = "fulgora-plasma",
        order = "b[smelting-plasma]",
        allow_decomposition = false,
        always_show_made_in = true
    },
    {
        type = "recipe",
        name = "plasma-incinerator",
        categories = {"electromagnetics"},
        enabled = false,
        energy_required = 0.5,
        ingredients = {
            {type = "item", name = "magnetic-field-coil", amount = 40},
            {type = "item", name = "concrete", amount = 50},
            {type = "item", name = "steel-plate", amount = 50},
            {type = "item", name = "advanced-circuit", amount = 20},
            {type = "item", name = "pipe", amount = 20}
        },
        results = {
            {type = "item", name = "plasma-incinerator", amount = 1}
        },
        main_product = "plasma-incinerator"
    },
	{
        type = "recipe",
        name = "plasma-molten-iron",
        categories = {"arc-smelting"},
        enabled = false,
        energy_required = 3.2,
        ingredients = {
            {type = "item", name = "iron-ore", amount = 50},
            {type = "fluid", name = "smelting-plasma", amount = 25}
        },
        results = {
            {type = "fluid", name = "molten-iron", amount = 500}
        },
        main_product = "molten-iron",
        subgroup = "fulgora-plasma",
        order = "b[arc-smelting]-a[molten-iron]",
        allow_decomposition = false,
        always_show_made_in = true
    },
    {
        type = "recipe",
        name = "plasma-molten-copper",
        categories = {"arc-smelting"},
        enabled = false,
        energy_required = 3.2,
        ingredients = {
            {type = "item", name = "copper-ore", amount = 50},
            {type = "fluid", name = "smelting-plasma", amount = 25}
        },
        results = {
            {type = "fluid", name = "molten-copper", amount = 500}
        },
        main_product = "molten-copper",
        subgroup = "fulgora-plasma",
        order = "b[arc-smelting]-b[molten-copper]",
        allow_decomposition = false,
        always_show_made_in = true
    },

    -- =========================================================================
    -- 2. ADVANCED METALLURGY (STEEL ALLOYING)
    -- =========================================================================
    {
        type = "recipe",
        name = "plasma-molten-steel",
        categories = {"arc-smelting"},
        enabled = false,
        energy_required = 4.8,
        ingredients = {
            {type = "item", name = "iron-ore", amount = 50},
            {type = "item", name = "carbon", amount = 10},
            {type = "fluid", name = "smelting-plasma", amount = 30}
        },
        results = {
            {type = "item", name = "steel-plate", amount = 25}
        },
        main_product = "steel-plate",
        subgroup = "fulgora-plasma",
        order = "b[arc-smelting]-c[molten-steel]",
        allow_decomposition = false,
        always_show_made_in = true
    },
    {
        type = "recipe",
        name = "mass-driver-silo",
        categories = {"crafting"},
        enabled = false, 
        energy_required = 5,
        ingredients = {
            {type = "item", name = "steel-plate", amount = 500},
			{type = "item", name = "beryllium-ingot", amount = 500},
            {type = "item", name = "concrete", amount = 1000},
            {type = "item", name = "magnetic-field-coil", amount = 200},
            {type = "item", name = "invar-accelerator-rail", amount = 10},
            {type = "item", name = "electric-engine-unit", amount = 250}
        },
        results = {
            {type = "item", name = "mass-driver-silo", amount = 1}
        },
        main_product = "mass-driver-silo"
    },
    {
        type = "recipe",
        name = "toroidal-storage-tank",
        categories = {"crafting"},
        enabled = false,
        energy_required = 3,
        ingredients = {
            {type = "item", name = "holmium-plate", amount = 50},
            {type = "item", name = "advanced-circuit", amount = 20},
            {type = "item", name = "magnetic-field-coil", amount = 8},
            {type = "item", name = "concrete", amount = 50}
        },
        results = {
            {type = "item", name = "toroidal-storage-tank", amount = 1}
        },
        main_product = "toroidal-storage-tank"
    },
    {
        type = "recipe",
        name = "cybernetics-facility",
        categories = {"electromagnetics"},
        enabled = false, 
        energy_required = 10,
        ingredients = {
            {type = "item", name = "steel-plate", amount = 100},
            {type = "item", name = "fulgoran-ai-core", amount = 50},
            {type = "item", name = "magnetic-field-coil", amount = 20},
            {type = "item", name = "concrete", amount = 100}
        },
        results = {
            {type = "item", name = "cybernetics-facility", amount = 1}
        },
        main_product = "cybernetics-facility"
    },
    {
        type = "recipe",
        name = "cyber-construction-robot",
        categories = {"cybernetics"},
        enabled = false,
		auto_recycle = false,
        energy_required = 0.5,
        ingredients = {
            {type = "item", name = "flying-robot-frame", amount = 10},
            {type = "item", name = "fulgoran-ai-core", amount = 1}
        },
        results = {
            {type = "item", name = "construction-robot", amount = 10}
        },
        main_product = "construction-robot"
    },
    {
        type = "recipe",
        name = "cyber-logistic-robot",
        categories = {"cybernetics"},
        enabled = false,
		auto_recycle = false,
        energy_required = 0.5,
        ingredients = {
            {type = "item", name = "flying-robot-frame", amount = 10},
            {type = "item", name = "fulgoran-ai-core", amount = 1}
        },
        results = {
            {type = "item", name = "logistic-robot", amount = 10}
        },
        main_product = "logistic-robot"
    },
    {
        type = "recipe",
        name = "cyber-roboport",
        categories = {"cybernetics"},
        enabled = false,
		auto_recycle = false,
        energy_required = 8.0,
        ingredients = {
            {type = "item", name = "steel-plate", amount = 20},
            {type = "item", name = "fiber-optic-cable", amount = 20},
            {type = "item", name = "fulgoran-ai-core", amount = 2}
        },
        results = {
            {type = "item", name = "roboport", amount = 1}
        },
        main_product = "roboport"
    },
    {
        type = "recipe",
        name = "cyber-flying-robot-frame",
        categories = {"cybernetics"},
        enabled = false,
		auto_recycle = false,
        energy_required = 1.0,
        ingredients = {
            {type = "item", name = "electric-engine-unit", amount = 5},
            {type = "item", name = "battery", amount = 5},
            {type = "item", name = "steel-plate", amount = 5},
            {type = "item", name = "fulgoran-ai-core", amount = 1}
        },
        results = {
            {type = "item", name = "flying-robot-frame", amount = 5}
        },
        main_product = "flying-robot-frame"
    },
    {
        type = "recipe",
        name = "cyber-defender-capsule",
        categories = {"cybernetics"},
        enabled = false,
		auto_recycle = false,
        energy_required = 0.5,
        ingredients = {
            {type = "item", name = "firearm-magazine", amount = 5},
            {type = "item", name = "fulgoran-ai-core", amount = 1}
        },
        results = {
            {type = "item", name = "defender-capsule", amount = 5}
        },
        main_product = "defender-capsule"
    },
    {
        type = "recipe",
        name = "cyber-distractor-capsule",
        categories = {"cybernetics"},
        enabled = false,
		auto_recycle = false,
        energy_required = 1.0,
        ingredients = {
            {type = "item", name = "defender-capsule", amount = 3},
            {type = "item", name = "fulgoran-ai-core", amount = 1}
        },
        results = {
            {type = "item", name = "distractor-capsule", amount = 3}
        },
        main_product = "distractor-capsule"
    },
    {
        type = "recipe",
        name = "cyber-destroyer-capsule",
        categories = {"cybernetics"},
        enabled = false,
		auto_recycle = false,
        energy_required = 1.5,
        ingredients = {
            {type = "item", name = "distractor-capsule", amount = 3},
            {type = "item", name = "fulgoran-ai-core", amount = 1}
        },
        results = {
            {type = "item", name = "destroyer-capsule", amount = 3}
        },
        main_product = "destroyer-capsule"
    },
    {
        type = "recipe",
        name = "cyber-capture-robot-rocket",
        categories = {"cybernetics"},
        enabled = false,
		auto_recycle = false,
        energy_required = 1.0,
        ingredients = {
            {type = "item", name = "rocket", amount = 1},
            {type = "item", name = "fulgoran-ai-core", amount = 1}
        },
        results = {
            {type = "item", name = "capture-robot-rocket", amount = 1}
        },
        main_product = "capture-robot-rocket"
    },
    {
        type = "recipe",
        name = "cyber-personal-roboport",
        categories = {"cybernetics"},
        enabled = false,
		auto_recycle = false,
        energy_required = 1.0,
        ingredients = {
            {type = "item", name = "steel-plate", amount = 5},
            {type = "item", name = "battery", amount = 5},
            {type = "item", name = "fulgoran-ai-core", amount = 1}
        },
        results = {
            {type = "item", name = "personal-roboport-equipment", amount = 1}
        },
        main_product = "personal-roboport-equipment"
    },
    {
        type = "recipe",
        name = "cyber-battery-equipment",
        categories = {"cybernetics"},
        enabled = false,
		auto_recycle = false,
        energy_required = 0.5,
        ingredients = {
            {type = "item", name = "battery", amount = 2},
            {type = "item", name = "steel-plate", amount = 2},
            {type = "item", name = "fulgoran-ai-core", amount = 1}
        },
        results = {
            {type = "item", name = "battery-equipment", amount = 1}
        },
        main_product = "battery-equipment"
    },
    {
        type = "recipe",
        name = "cyber-energy-shield",
        categories = {"cybernetics"},
        enabled = false,
		auto_recycle = false,
        energy_required = 0.5,
        ingredients = {
            {type = "item", name = "steel-plate", amount = 5},
            {type = "item", name = "fulgoran-ai-core", amount = 1}
        },
        results = {
            {type = "item", name = "energy-shield-equipment", amount = 1}
        },
        main_product = "energy-shield-equipment"
    },
	{
        type = "recipe",
        name = "cyber-battery-mk2-equipment",
        categories = {"cybernetics"},
        enabled = false,
        auto_recycle = false,
        energy_required = 1.0,
        ingredients = {
            {type = "item", name = "battery-equipment", amount = 5},
            {type = "item", name = "fulgoran-ai-core", amount = 2}
        },
        results = {
            {type = "item", name = "battery-mk2-equipment", amount = 1}
        },
        main_product = "battery-mk2-equipment"
    },
    {
        type = "recipe",
        name = "cyber-battery-mk3-equipment",
        categories = {"cybernetics"},
        enabled = false,
        auto_recycle = false,
        energy_required = 2.0,
        ingredients = {
            {type = "item", name = "battery-mk2-equipment", amount = 5},
            {type = "item", name = "fulgoran-ai-core", amount = 5}
        },
        results = {
            {type = "item", name = "battery-mk3-equipment", amount = 1}
        },
        main_product = "battery-mk3-equipment"
    },
    {
        type = "recipe",
        name = "cyber-personal-roboport-mk2",
        categories = {"cybernetics"},
        enabled = false,
        auto_recycle = false,
        energy_required = 2.0,
        ingredients = {
            {type = "item", name = "personal-roboport-equipment", amount = 2},
            {type = "item", name = "fulgoran-ai-core", amount = 5}
        },
        results = {
            {type = "item", name = "personal-roboport-mk2-equipment", amount = 1}
        },
        main_product = "personal-roboport-mk2-equipment"
    },
    {
        type = "recipe",
        name = "cyber-discharge-defense",
        categories = {"cybernetics"},
        enabled = false,
        auto_recycle = false,
        energy_required = 1.0,
        ingredients = {
            {type = "item", name = "laser-turret", amount = 1},
            {type = "item", name = "steel-plate", amount = 5},
            {type = "item", name = "fulgoran-ai-core", amount = 2}
        },
        results = {
            {type = "item", name = "discharge-defense-equipment", amount = 1}
        },
        main_product = "discharge-defense-equipment"
    },
    {
        type = "recipe",
        name = "cyber-energy-shield-mk2",
        categories = {"cybernetics"},
        enabled = false,
        auto_recycle = false,
        energy_required = 1.0,
        ingredients = {
            {type = "item", name = "energy-shield-equipment", amount = 5},
            {type = "item", name = "fulgoran-ai-core", amount = 2}
        },
        results = {
            {type = "item", name = "energy-shield-mk2-equipment", amount = 1}
        },
        main_product = "energy-shield-mk2-equipment"
    },
    {
        type = "recipe",
        name = "cyber-belt-immunity",
        categories = {"cybernetics"},
        enabled = false,
        auto_recycle = false,
        energy_required = 0.5,
        ingredients = {
            {type = "item", name = "steel-plate", amount = 5},
            {type = "item", name = "fulgoran-ai-core", amount = 1}
        },
        results = {
            {type = "item", name = "belt-immunity-equipment", amount = 1}
        },
        main_product = "belt-immunity-equipment"
    },
    {
        type = "recipe",
        name = "cyber-nightvision",
        categories = {"cybernetics"},
        enabled = false,
        auto_recycle = false,
        energy_required = 0.5,
        ingredients = {
            {type = "item", name = "steel-plate", amount = 2},
            {type = "item", name = "glass", amount = 5},
            {type = "item", name = "fulgoran-ai-core", amount = 1}
        },
        results = {
            {type = "item", name = "night-vision-equipment", amount = 1}
        },
        main_product = "night-vision-equipment"
    },
    {
        type = "recipe",
        name = "cyber-exoskeleton",
        categories = {"cybernetics"},
        enabled = false,
        auto_recycle = false,
        energy_required = 2.0,
        ingredients = {
            {type = "item", name = "electric-engine-unit", amount = 5},
            {type = "item", name = "steel-plate", amount = 10},
            {type = "item", name = "fulgoran-ai-core", amount = 3}
        },
        results = {
            {type = "item", name = "exoskeleton-equipment", amount = 1}
        },
        main_product = "exoskeleton-equipment"
    },
    {
        type = "recipe",
        name = "cyber-toolbelt",
        categories = {"cybernetics"},
        enabled = false,
        auto_recycle = false,
        energy_required = 0.5,
        ingredients = {
            {type = "item", name = "steel-plate", amount = 5},
            {type = "item", name = "fulgoran-ai-core", amount = 1}
        },
        results = {
            {type = "item", name = "toolbelt-equipment", amount = 1}
        },
        main_product = "toolbelt-equipment"
    },
    {
        type = "recipe",
        name = "magnetohydrodynamic-generator",
        categories = {"cybernetics"},
        enabled = false,
        energy_required = 120,
        ingredients = {
            {type = "item", name = "steel-plate", amount = 800},
            {type = "item", name = "concrete", amount = 800},
            {type = "item", name = "holmium-wire", amount = 2000},
            {type = "item", name = "fulgoran-ai-core", amount = 400},
            {type = "item", name = "magnetic-field-coil", amount = 200}
        },
        results = {
            {type = "item", name = "magnetohydrodynamic-generator", amount = 1}
        },
        main_product = "magnetohydrodynamic-generator"
    },
	{
        type = "recipe",
        name = "advanced-roboport",
        categories = {"cybernetics"},
        enabled = false,
        energy_required = 15.0,
        ingredients = {
            {type = "item", name = "roboport", amount = 1},
            {type = "item", name = "magnetic-field-coil", amount = 10},
            {type = "item", name = "fulgoran-ai-core", amount = 5},
            {type = "item", name = "supercapacitor", amount = 20}
        },
        results = {
            {type = "item", name = "advanced-roboport", amount = 1}
        },
        main_product = "advanced-roboport",
		subgroup = "logistic-network",
        order = "c[roboport]-d[advanced-roboport]"
    },
	{
        type = "recipe",
        name = "plasma-duct",
        categories = {"cybernetics","electromagnetics"},
        enabled = false,
        energy_required = 1.5,
        ingredients = {
            {type = "item", name = "pipe", amount = 1},
            {type = "item", name = "magnetic-field-coil", amount = 1},
            {type = "item", name = "holmium-wire", amount = 2}
        },
        results = {
            {type = "item", name = "plasma-duct", amount = 1}
        }
    },
	{
        type = "recipe",
        name = "advanced-electromagnetic-science-pack",
        categories = {"cybernetics"},
        enabled = false,
		energy_required = 30,
		allow_productivity = true, 
		surface_conditions = {
		{ property = "gravity", min = 0, max = 0 } 
		},
		ingredients = {
            {type = "item", name = "fulgoran-ai-core", amount = 1},
            {type = "fluid", name = "raw-arc-plasma", amount = 8},
            {type = "item", name = "holmium-wire", amount = 16}
        },
        results = {
            {type = "item", name = "electromagnetic-science-pack", amount = 10}
        }
    },
	{
        type = "recipe",
        name = "dummy-fulgoran-ai-core",
        categories = {"electromagnetics"},
        enabled = false,
        hidden = true,  
        energy_required = 10,
        ingredients = {
            {type = "item", name = "processing-unit", amount = 16},
            {type = "item", name = "holmium-plate", amount = 8},
            {type = "item", name = "advanced-circuit", amount = 12},
            {type = "item", name = "holmium-wire", amount = 24}
        },
        results = {
            {type = "item", name = "fulgoran-ai-core", amount = 10}
        },
        main_product = "fulgoran-ai-core"
    },
	{
    type = "recipe", 
    name = "magnetic-containment-capsule",
	categories = {"electromagnetics"},
    enabled = false,
    energy_required = 8,
    ingredients = {
      {type="item", name="fulgoran-ai-core", amount=20}, 
      {type="item", name="magnetic-field-coil", amount=10}, 
      {type="item", name="braided-carbon-tube", amount=20},
	  {type="item", name="silicon-carbide", amount=60}
    },
    results = {
      {type="item", name="magnetic-containment-capsule", amount=10}
    },
	main_product = "magnetic-containment-capsule"
  },
  {
    type = "recipe", 
    name = "fill-he3-d-cell",
	categories = {"electromagnetics"},
    enabled = false,
    energy_required = 20,
    ingredients = {
      {type="item", name="magnetic-containment-capsule", amount=1}, 
      {type="fluid", name="deuterium-gas", amount=25}, 
      {type="fluid", name="helium-3-gas", amount=25}
    },
    results = {
      {type="item", name="he3-d-fuel-cell", amount=1}
    },
	main_product = "he3-d-fuel-cell"
  },
  {
    type = "recipe", 
    name = "fill-d-t-cell",
	categories = {"electromagnetics"},
    enabled = false,
    energy_required = 20,
    ingredients = {
      {type="item", name="magnetic-containment-capsule", amount=1}, 
      {type="fluid", name="deuterium-gas", amount=50}, 
      {type="fluid", name="tritium-gas", amount=50}
    },
    results = {
      {type="item", name="d-t-fuel-cell", amount=1}
    },
	main_product = "d-t-fuel-cell"
  }
})


data:extend({
  {
    type = "recipe",
    name = "plasma-ionization-orbit",
    categories = {"arc-smelting"},
    enabled = false,
    energy_required = 4,
    surface_conditions = {
      {
        property = "gravity",
        max = 0
      }
    },
    
    ingredients = {
      {type = "fluid", name = "petroleum-gas", amount = 100}
    },
    results = {
      {type = "fluid", name = "raw-arc-plasma", amount = 100}
    },
    
    main_product = "raw-arc-plasma", 
	subgroup = "fulgora-plasma",
	order = "a[raw-arc-plasma]",
    allow_decomposition = false,
    always_show_made_in = true,
    localised_name = {"recipe-name.plasma-ionization"} 
  }
})

data:extend({
  {
    type = "recipe",
    name = "craft-holmium-etched-qubit-array",
    categories = {"electromagnetics"}, 
    enabled = false, 
    energy_required = 15, 
    ingredients = {
      {type = "item", name = "tungsten-clad-wafer", amount = 1},
      {type = "item", name = "holmium-plate", amount = 4},
	  {type = "fluid", name = "deposition-plasma", amount =  8}
    },
    results = {
      {type = "item", name = "holmium-etched-qubit-array", amount = 1, independent_probability = 0.25},
      {type = "item", name = "holmium-etched-qubit-array-scrap", amount = 1, independent_probability = 0.75}
    },
    main_product = "holmium-etched-qubit-array",
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "recycle-qubit-array-scrap",
    categories = {"recycling"}, 
    enabled = false, 
	energy_required = 2, 
    ingredients = {
      {type = "item", name = "holmium-etched-qubit-array-scrap", amount = 1}
    },
    results = {
      {type = "item", name = "tungsten-clad-wafer", amount = 1},
      {type = "item", name = "holmium-plate", amount = 1}
    },
    main_product = "tungsten-clad-wafer",
    unlock_results = false,
    allow_productivity = false
  }
})

data:extend({
  {
    type = "recipe",
    name = "effluent-pitch-steam-distillation",
    categories = {"oil-processing"},
    icon = "__advanced-electromagnetism__/graphics/icons/effluent-pitch-steam-distallation.png",
    icon_size = 256,
    subgroup = "fluid-recipes",
    order = "a[oil-processing]-e[effluent-steam-distillation]",
    enabled = false,
    energy_required = 40.0,
    ingredients = {
      {type = "fluid", name = "effluent-pitch", amount = 100},
      {type = "fluid", name = "steam", amount = 50}
    },
    results = {
      {type = "fluid", name = "toxic-wastewater", amount = 80, independent_probability = 0.70},
      {type = "fluid", name = "light-oil", amount = 40, independent_probability = 0.80},
      {type = "fluid", name = "crude-oil", amount = 40, independent_probability = 0.60}
    },
    main_product = "toxic-wastewater",
    auto_recycle = false,
    allow_productivity = true
  },
{
    type = "recipe",
    name = "effluent-pitch-magnetic-separation",
    categories = {"electromagnetics"},
    subgroup = "fulgora-processes",
    order = "b[fulgora]-p[effluent-magnetic-separation]",
    enabled = false,
    energy_required = 30.0,
    ingredients = {
      {type = "fluid", name = "effluent-pitch", amount = 100}
    },
    results = {
      {type = "item", name = "scrap", amount = 6, independent_probability = 0.30},
      {type = "item", name = "slag", amount = 12, independent_probability = 0.25},
      {type = "item", name = "bitumen", amount = 8, independent_probability = 0.20},
      {type = "item", name = "ice", amount = 24, independent_probability = 0.15}
    },
    main_product = "slag",
    auto_recycle = false,
    allow_productivity = true
  },
  {
    type = "recipe",
    name = "slag-crushing",
    categories = {"crafting", "crushing"},
    subgroup = "fulgora-processes",
    order = "c[byproduct]-c[slag-crushing]",
    enabled = false,
    energy_required = 2.0,
    ingredients = {
      {type = "item", name = "slag", amount = 2}
    },
    results = {
      {type = "item", name = "stone", amount = 3}
    },
    main_product = "stone",
    auto_recycle = false,
    allow_productivity = true
  }
})

data:extend({
    {
        type = "recipe",
        name = "bituminous-foundation",
        categories = {"crafting"},
        subgroup = "terrain",
        order = "c[landfill]-c[bituminous-foundation]",
        enabled = false,
        energy_required = 4.0,
        ingredients = {
            {type = "item", name = "bitumen", amount = 4},
            {type = "item", name = "slag", amount = 4},
            {type = "item", name = "stone", amount = 2}
        },
        results = {
            {type = "item", name = "bituminous-foundation", amount = 2}
        },
        auto_recycle = false,
        allow_productivity = true
    }
})