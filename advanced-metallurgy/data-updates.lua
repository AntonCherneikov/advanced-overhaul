-- ============================================================================
-- VANILLA OVERRIDES: Move Iron/Copper Molten Recipes to Arc Furnace
-- ============================================================================
local molten_iron = data.raw.recipe["iron-ore-melting"]
if molten_iron then
	molten_iron.categories = {"arc-smelting"}
    molten_iron.energy_required = 5
    molten_iron.ingredients = {
        {type = "item", name = "iron-ore", amount = 50},
        {type = "item", name = "calcite", amount = 1}
    }
    molten_iron.results = {
        {type = "fluid", name = "molten-iron", amount = 500}
    }
end

local molten_copper = data.raw.recipe["copper-ore-melting"]
if molten_copper then
	molten_copper.categories = {"arc-smelting"}    
	molten_copper.energy_required = 5
    molten_copper.ingredients = {
        {type = "item", name = "copper-ore", amount = 50},
        {type = "item", name = "calcite", amount = 1}
    }
    molten_copper.results = {
        {type = "fluid", name = "molten-copper", amount = 500}
    }
end
-- ============================================================================
-- UPGRADE PLANNER: SOLAR PANELS
-- ============================================================================
local vanilla_solar = data.raw["solar-panel"]["solar-panel"]

if vanilla_solar then
    vanilla_solar.next_upgrade = "tungsten-solar-array"
end

data:extend({
    {
        type = "sound",
        name = "steam-demolisher-attack-warning",
        filename = "__advanced-metallurgy__/sound/steam-demolisher-attack-warning.ogg",
        volume = 0.85,
        aggregation = {
            max_count = 1,
            remove = true
        }
    },
    {
        type = "sound",
        name = "drone-alarm",
        filename = "__advanced-metallurgy__/sound/drone-alarm.ogg",
        volume = 1.0,
        aggregation = {
            max_count = 1,
            remove = true
        }
    }
})

if mods["advanced-cannon-turret"] then
    local heavy_cannon = data.raw.recipe["cannon-turret"]
        if heavy_cannon and heavy_cannon.ingredients then
        table.insert(heavy_cannon.ingredients, {
            type = "item", 
            name = "silicon-carbide", 
            amount = 50
        })
    end
end