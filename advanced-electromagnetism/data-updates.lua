local util = require("util")

for _, tile in pairs(data.raw["tile"]) do
    if tile.fluid == "heavy-oil" then
        tile.fluid = "effluent-pitch"
    end
end

local scrap_recipe = data.raw.recipe["scrap-recycling"]
if scrap_recipe and scrap_recipe.results then
    local solid_fuel_entry = nil

    for i = #scrap_recipe.results, 1, -1 do
        local result = scrap_recipe.results[i]
        local item_name = result.name or result[1]
        if item_name == "solid-fuel" then
            result.independent_probability = 1 / 7
            result.probability = nil
            solid_fuel_entry = table.remove(scrap_recipe.results, i)
            break
        end
    end

    if solid_fuel_entry then
        table.insert(scrap_recipe.results, math.max(1, #scrap_recipe.results - 1), solid_fuel_entry)
    end
end

local vault = data.raw["simple-entity"]["fulgoran-ruin-vault"]
if vault then
    vault.minable = nil
    vault.max_health = 1000000
    vault.healing_per_tick = 1000000 / 60
end

local function scale_action_damage(action, mult)
    if not action then return end
    local actions = action.type and { action } or action
    for _, act in pairs(actions) do
        if type(act) == "table" and act.action_delivery then
            local deliveries = act.action_delivery.type and { act.action_delivery } or act.action_delivery
            for _, delivery in pairs(deliveries) do
                if type(delivery) == "table" and delivery.target_effects then
                    local effects = delivery.target_effects.type and { delivery.target_effects } or delivery.target_effects
                    for _, effect in pairs(effects) do
                        if type(effect) == "table" and effect.type == "damage" and effect.damage then
                            effect.damage.amount = (effect.damage.amount or 0) * mult
                        end
                    end
                end
            end
        end
    end
end

local rogue_stats = {
    ["defender"]   = { name = "aem-rogue-defender",   hp = 3000, ttl = 10800, dmg_mult = 0.2, orbit = 10, sep = 1.5 },
    ["distractor"] = { name = "aem-rogue-distractor", hp = 6000, ttl = 14400, dmg_mult = 0.2, orbit = 16, sep = 2.0 },
    ["destroyer"]  = { name = "aem-rogue-destroyer",  hp = 4500, ttl = 14400, dmg_mult = 0.2, orbit = 24, sep = 3.0 }
}

for base_name, stats in pairs(rogue_stats) do
    local bot = util.table.deepcopy(data.raw["combat-robot"][base_name])
    if bot then
        bot.name = stats.name
        bot.max_health = stats.hp
        bot.time_to_live = stats.ttl
        bot.range_from_player = stats.orbit
        bot.separation_range = stats.sep
        bot.resistances = {
            { type = "fire",     percent = 90 },
            { type = "laser",    percent = 75 },
            { type = "physical", percent = 50 }
        }

        if bot.attack_parameters and bot.attack_parameters.ammo_type then
            scale_action_damage(bot.attack_parameters.ammo_type.action, stats.dmg_mult)
        end

        local emerge_proj = {
            type = "projectile",
            name = stats.name .. "-emerge",
            flags = { "not-on-map" },
            hidden = true,
            acceleration = 0.01,
            max_speed = 0.05,
            action = {
                type = "direct",
                action_delivery = {
                    type = "instant",
                    target_effects = {
                        { type = "create-entity", entity_name = stats.name, trigger_created_entity = true }
                    }
                }
            },
            animation = util.table.deepcopy(bot.idle)
        }

        data:extend({ bot, emerge_proj })
    end
end

data:extend({
    {
        type = "sound",
        name = "drone-swarm-warning",
        filename = "__advanced-electromagnetism__/sound/drone-swarm-warning.ogg",
        volume = 0.85,
        aggregation = {
            max_count = 1,
            remove = true
        }
    },
    {
        type = "sound",
        name = "aem-drone-alarm",
        filename = "__advanced-electromagnetism__/sound/drone-alarm.ogg",
        volume = 1.0,
        aggregation = {
            max_count = 1,
            remove = true
        }
    }
})

local cyber_vanilla_counterparts = {
    "cyber-construction-robot",
    "cyber-logistic-robot",
    "cyber-roboport",
    "cyber-flying-robot-frame",
    "cyber-defender-capsule",
    "cyber-distractor-capsule",
    "cyber-destroyer-capsule",
    "cyber-capture-robot-rocket",
    "cyber-personal-roboport",
    "cyber-battery-equipment",
    "cyber-energy-shield",
    "cyber-battery-mk2-equipment",
    "cyber-battery-mk3-equipment",
    "cyber-personal-roboport-mk2",
    "cyber-personal-roboport-mk3",
    "cyber-discharge-defense",
    "cyber-energy-shield-mk2",
    "cyber-belt-immunity",
    "cyber-nightvision",
    "cyber-exoskeleton",
    "cyber-toolbelt"
}

for _, recipe_name in pairs(cyber_vanilla_counterparts) do
    if data.raw.recipe[recipe_name] then
        data.raw.recipe[recipe_name].hide_from_player_crafting = true
    end
end

local qm3 = data.raw.recipe["quality-module-3"]
if qm3 and qm3.ingredients then
    table.insert(qm3.ingredients, {
        type = "item",
        name = "fulgoran-ai-core",
        amount = 20
    })
end

if mods["advanced-cannon-turret"] then
    local heavy_laser = data.raw.recipe["heavy-laser-turret"]
    if heavy_laser and heavy_laser.ingredients then
        table.insert(heavy_laser.ingredients, {
            type = "item",
            name = "magnetic-containment-storage-full",
            amount = 1
        })
    end
end

-- ==============================================================================
-- FULGORA BOOTSTRAP: RUIN LOOT TABLE UPDATE
-- ==============================================================================

local ruin_bootstrap_loot = {
    ["fulgoran-ruin-colossal"] = {
        { type = "item", name = "processing-unit", amount_min = 6,  amount_max = 10 },
        { type = "item", name = "concrete",        amount_min = 20, amount_max = 30 }
    },
    ["fulgoran-ruin-stonehenge"] = {
        { type = "item", name = "processing-unit", amount_min = 4,  amount_max = 8 },
        { type = "item", name = "concrete",        amount_min = 15, amount_max = 25 }
    },
    ["fulgoran-ruin-huge"] = {
        { type = "item", name = "processing-unit", amount_min = 3,  amount_max = 6 },
        { type = "item", name = "concrete",        amount_min = 10, amount_max = 20 }
    },
    ["fulgoran-ruin-big"] = {
        { type = "item", name = "processing-unit", amount_min = 1,  amount_max = 3 },
        { type = "item", name = "concrete",        amount_min = 5,  amount_max = 10 }
    }
}

for ruin_name, bonus_drops in pairs(ruin_bootstrap_loot) do
    local ruin = data.raw["simple-entity"][ruin_name] or data.raw["lightning-attractor"][ruin_name]

    if ruin and ruin.minable then
        if not ruin.minable.results then
            ruin.minable.results = {}
            if ruin.minable.result then
                table.insert(ruin.minable.results, {
                    type = "item",
                    name = ruin.minable.result,
                    amount = ruin.minable.count or 1
                })
                ruin.minable.result = nil
                ruin.minable.count = nil
            end
        end

        for _, drop in ipairs(bonus_drops) do
            table.insert(ruin.minable.results, drop)
        end
    end
end

-- ==============================================================================
-- FUSION POWER REBALANCING (10x/10)
-- ==============================================================================

local plasma = data.raw.fluid["fusion-plasma"]
if plasma then
    plasma.subgroup = "fulgora-plasma"
    plasma.order = "f[fusion-plasma]"
    plasma.heat_capacity = "2.5J"
    plasma.fuel_value = "26MJ"
end

local reactor = data.raw["fusion-reactor"]["fusion-reactor"]
if reactor then
    reactor.max_fluid_usage = 40 / 60
    reactor.input_fluid_box.volume = 200
    reactor.output_fluid_box.volume = 200
end

local generator = data.raw["fusion-generator"]["fusion-generator"]
if generator then
    generator.max_fluid_usage = 20 / 60
    generator.input_fluid_box.volume = 50
    generator.output_fluid_box.volume = 50
end

local fk_recipe = data.raw.recipe["fluoroketone"]
if fk_recipe and fk_recipe.results then
    for _, res in pairs(fk_recipe.results) do
        if res.name == "fluoroketone-hot" then
            res.amount = 500
        end
    end
end

local fk_cooling = data.raw.recipe["fluoroketone-cooling"]
if fk_cooling then
    fk_cooling.ingredients = {
        { type = "fluid", name = "fluoroketone-hot", amount = 100, ignored_by_stats = 100 }
    }
    fk_cooling.results = {
        {
            type = "fluid",
            name = "fluoroketone-cold",
            amount = 100,
            temperature = -150,
            ignored_by_stats = 100,
            ignored_by_productivity = 100
        }
    }
end