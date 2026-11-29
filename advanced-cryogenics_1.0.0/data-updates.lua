local util = require("util")

if data.raw["reactor"] and data.raw["reactor"]["heating-tower"] then
    if data.raw["reactor"]["heating-tower"].energy_source then
        data.raw["reactor"]["heating-tower"].energy_source.effectivity = 2.0
    end
end

if data.raw["reactor"]["heating-tower"] and data.raw["reactor"]["heating-tower"].heat_buffer then
    data.raw["reactor"]["heating-tower"].heat_buffer.default_temperature = 60
    data.raw["reactor"]["heating-tower"].heat_buffer.min_working_temperature = 60
end

if data.raw["reactor"]["nuclear-reactor"] then
    data.raw["reactor"]["nuclear-reactor"].heating_radius = 5
end

if data.raw["reactor"]["heating-tower"] then
    data.raw["reactor"]["heating-tower"].heating_radius = 3
end

if data.raw["heat-pipe"]["heat-pipe"] then
  data.raw["heat-pipe"]["heat-pipe"].next_upgrade = "advanced-heat-pipe"
end

-- ============================================================================
-- GLOBAL FUSION RECIPE OVERRIDES
-- ============================================================================

if data.raw.recipe["fusion-generator"] then
    data.raw.recipe["fusion-generator"].ingredients = {
        {type = "item", name = "tungsten-plate", amount = 100},
        {type = "item", name = "silicon-carbide", amount = 50},
        {type = "item", name = "magnetic-field-coil", amount = 40},
        {type = "item", name = "carbon-fiber", amount = 40},
        {type = "item", name = "fiber-optic-cable", amount = 30},
        {type = "item", name = "quantum-processor", amount = 10}
    }
end

if data.raw.recipe["fusion-reactor"] then
    data.raw.recipe["fusion-reactor"].ingredients = {
        {type = "item", name = "refined-concrete", amount = 500},
        {type = "item", name = "tungsten-plate", amount = 250},
        {type = "item", name = "silicon-carbide", amount = 250},
        {type = "item", name = "magnetic-field-coil", amount = 200},
        {type = "item", name = "carbon-fiber", amount = 250},
        {type = "item", name = "fiber-optic-cable", amount = 100},
        {type = "item", name = "quantum-processor", amount = 50}
    }
end

-- ==============================================================================
-- TIER 2 SPACE PLATFORM FOUNDATION RECIPE
-- ==============================================================================
if data.raw.recipe["foundation"] then
  data.raw.recipe["foundation"].categories = {"metallurgy"}
  data.raw.recipe["foundation"].energy_required = 10
  data.raw.recipe["foundation"].allow_productivity = true
  data.raw.recipe["foundation"].ingredients = {
    {type = "item", name = "iridium-clad-plating",    amount = 2},
    {type = "item", name = "beryllium-carbide",       amount = 2},
    {type = "item", name = "carbon-fiber",            amount = 4}, 
    {type = "item", name = "radiation-baffling-tile", amount = 2}
  }
  data.raw.recipe["foundation"].results = {
    {type = "item", name = "foundation", amount = 2}
  }
  data.raw.recipe["foundation"].main_product = "foundation"
end

-- ==============================================================================
-- TIER 2 PLATFORM TILE OVERHAUL (data-updates.lua)
-- ==============================================================================
local foundation_tile = data.raw.tile["foundation"]
local foundation_item = data.raw.item["foundation"]
local sp_tile = data.raw.tile["space-platform-foundation"]

if foundation_tile and sp_tile then
  sp_tile.allows_being_covered = true
  foundation_tile.allows_being_covered = false
  foundation_tile.is_foundation = true

  foundation_tile.weight = 75
  foundation_tile.max_health = 1000

  foundation_tile.layer_group = sp_tile.layer_group
  foundation_tile.layer = (sp_tile.layer or 15) + 1
  foundation_tile.collision_mask = util.table.deepcopy(sp_tile.collision_mask)
  foundation_tile.effect = sp_tile.effect

  foundation_tile.build_animations = util.table.deepcopy(sp_tile.build_animations)
  foundation_tile.build_animations_background = util.table.deepcopy(sp_tile.build_animations_background)
  foundation_tile.built_animation_frame = sp_tile.built_animation_frame
  foundation_tile.dying_explosion = util.table.deepcopy(sp_tile.dying_explosion)

  foundation_tile.transitions = util.table.deepcopy(sp_tile.transitions)
  foundation_tile.transitions_between_transitions = util.table.deepcopy(sp_tile.transitions_between_transitions)
  foundation_tile.transition_merges_with_tile = "space-platform-foundation"

  foundation_tile.walking_sound = sp_tile.walking_sound
  foundation_tile.build_sound = sp_tile.build_sound
end

if foundation_item and foundation_item.place_as_tile then
  foundation_item.weight = 20000
  foundation_item.stack_size = 100
  foundation_item.subgroup = "space-platform"

  foundation_item.place_as_tile = {
    result = "foundation",
    condition_size = 1,
    condition = {layers = {}},
    tile_condition = {
      "empty-space",
      "space-platform-foundation"
    }
  }
end

-- ==============================================================================
-- REMOVE AQUILO AMMONIA FUELS, CRUDE OIL & CLEAN TECH EFFECTS
-- ==============================================================================

local recipes_to_remove = {
  ["ammonia-rocket-fuel"] = true,
  ["solid-fuel-from-ammonia"] = true,
}

for _, tech in pairs(data.raw.technology) do
  if tech.effects then
    for i = #tech.effects, 1, -1 do
      local effect = tech.effects[i]
      if effect.recipe and recipes_to_remove[effect.recipe] then
        table.remove(tech.effects, i)
      end
    end
  end
end

for recipe_name in pairs(recipes_to_remove) do
  data.raw.recipe[recipe_name] = nil
end

local aquilo = data.raw["planet"]["aquilo"]

if aquilo and aquilo.map_gen_settings then
  if aquilo.map_gen_settings.autoplace_controls then
    aquilo.map_gen_settings.autoplace_controls["crude-oil"] = nil
  end

  if aquilo.map_gen_settings.autoplace_settings 
     and aquilo.map_gen_settings.autoplace_settings["entity"] 
     and aquilo.map_gen_settings.autoplace_settings["entity"].settings then
    aquilo.map_gen_settings.autoplace_settings["entity"].settings["crude-oil"] = nil
  end
end

if aquilo and aquilo.map_gen_settings then
  aquilo.map_gen_settings.autoplace_controls = aquilo.map_gen_settings.autoplace_controls or {}
  aquilo.map_gen_settings.autoplace_controls["hydrothermal-slurry-vent"] = {}

  aquilo.map_gen_settings.autoplace_settings = aquilo.map_gen_settings.autoplace_settings or {}
  aquilo.map_gen_settings.autoplace_settings["entity"] = aquilo.map_gen_settings.autoplace_settings["entity"] or {}
  aquilo.map_gen_settings.autoplace_settings["entity"].settings = aquilo.map_gen_settings.autoplace_settings["entity"].settings or {}

  aquilo.map_gen_settings.autoplace_settings["entity"].settings["hydrothermal-slurry-vent"] = {}
end


-- ============================================================================
-- RAILGUN TURRET & AMMO END-GAME OVERHAUL
-- ============================================================================

local turret = data.raw["ammo-turret"]["railgun-turret"]
if turret then
  if turret.attack_parameters then
    turret.attack_parameters.range = 60
  end
  turret.prepare_range = 75
  
  if turret.energy_source then
    turret.energy_source.drain = "2MW"
    turret.energy_source.input_flow_limit = "10MW"
    turret.energy_source.buffer_capacity = "24MJ"
  else
    turret.energy_source = {
      type = "electric",
      usage_priority = "primary-input",
      drain = "2MW",
      input_flow_limit = "10MW",
      buffer_capacity = "24MJ"
    }
  end
end

-- ============================================================================
-- EXTEND RAILGUN AMMO RANGE AND BEAM GRAPHICS
-- ============================================================================

local ammo = data.raw["ammo"]["railgun-ammo"]
if ammo and ammo.ammo_type and ammo.ammo_type.action then
  local actions = ammo.ammo_type.action
  if actions.type then actions = {actions} end 
  
  for _, act in ipairs(actions) do
    if act.type == "line" then
      act.range = 80
    end
  end
end

local beam = data.raw["beam"]["railgun-beam"]
if beam then
  beam.max_length = 80
end

local turret_recipe = data.raw.recipe["railgun-turret"]
if turret_recipe then
  turret_recipe.category = nil
  turret_recipe.categories = {"cryogenics"}
  turret_recipe.ingredients = {
    {type = "item",  name = "invar-accelerator-rail", amount = 1},
    {type = "item",  name = "tungsten-carbide",       amount = 40},
    {type = "item",  name = "quantum-processor",      amount = 20},
    {type = "fluid", name = "fluoroketone-cold",      amount = 50} -- Scaled to 1000 by the 10x multiplier below
  }
end

-- ============================================================================
-- 10X FLUOROKETONE SCALING (CAPTIVE SPAWNER, CRYO SCIENCE, RAILGUNS)
-- ============================================================================

local fluoroketone_10x_recipes = {
  "captive-biter-spawner",
  "cryogenic-science-pack",
  "railgun",
  "railgun-turret"
}

for _, recipe_name in ipairs(fluoroketone_10x_recipes) do
  local recipe = data.raw.recipe[recipe_name]
  if recipe then
    if recipe.ingredients then
      for _, ing in pairs(recipe.ingredients) do
        if ing.type == "fluid" and (ing.name == "fluoroketone-cold" or ing.name == "fluoroketone-hot") then
          ing.amount = ing.amount * 10
        end
      end
    end
    if recipe.results then
      for _, res in pairs(recipe.results) do
        if res.type == "fluid" and (res.name == "fluoroketone-cold" or res.name == "fluoroketone-hot") then
          res.amount = res.amount * 10
          if res.ignored_by_productivity then
            res.ignored_by_productivity = res.ignored_by_productivity * 10
          end
        end
      end
    end
  end
end

local ammo_item = data.raw["ammo"]["railgun-ammo"]
if ammo_item then
  ammo_item.stack_size = 200
end
local ammo_recipe = data.raw.recipe["railgun-ammo"]
if ammo_recipe then
  ammo_recipe.ingredients = {
    {type = "item", name = "steel-plate", amount = 5},
    {type = "item", name = "trace-nickel", amount = 2},
    {type = "item", name = "actinide-tailings", amount = 1}
  }
  
  ammo_recipe.category = nil
  ammo_recipe.categories = {"crafting"}
  ammo_recipe.allow_productivity = true
end

-- ============================================================================
-- RAILGUN TECHNOLOGY UNLOCKS
-- ============================================================================

local railgun_tech = data.raw.technology["railgun"]

if railgun_tech then
  railgun_tech.prerequisites = railgun_tech.prerequisites or {}
  table.insert(railgun_tech.prerequisites, "iridium-composite-armor")

   railgun_tech.effects = railgun_tech.effects or {}
  
  table.insert(railgun_tech.effects, {
    type = "unlock-recipe", 
    recipe = "invar-accelerator-rail"
  })
  
  table.insert(railgun_tech.effects, {
    type = "unlock-recipe", 
    recipe = "conductive-sabot"
  })
end

-- ============================================================================
-- RAILGUN AMMO LOGISTICS OVERHAUL
-- ============================================================================
local vanilla_ammo = data.raw["ammo"]["railgun-ammo"]

-- 1. Create the new "railgun-dart" intermediate
data:extend({
  {
    type = "item",
    name = "railgun-dart",
    -- Steal the vanilla icon for the dart
    icon = vanilla_ammo and vanilla_ammo.icon or "__base__/graphics/icons/railgun-ammo.png",
    icon_size = vanilla_ammo and vanilla_ammo.icon_size or 64,
    icon_mipmaps = vanilla_ammo and vanilla_ammo.icon_mipmaps or 4,
    subgroup = "ammo",
    order = "g[railgun-ammo]-a[dart]",
    stack_size = 200,
    weight = 1000
  },
  {
    type = "recipe",
    name = "railgun-dart",
    categories = {"crafting"},
    enabled = false,
    energy_required = 0.8,
    allow_productivity = true,
    ingredients = {
      {type = "item", name = "uranium-238", amount = 1},
      {type = "item", name = "steel-plate", amount = 1}
    },
    results = {
      {type = "item", name = "railgun-dart", amount = 1}
    },
    main_product = "railgun-dart"
  }
})

-- 2. Update the actual Railgun Ammo to use the dart and sabot
if vanilla_ammo then
  vanilla_ammo.icon = "__advanced-cryogenics__/graphics/icons/railgun-ammo.png"
  vanilla_ammo.icon_size = 256
  vanilla_ammo.icon_mipmaps = nil
  vanilla_ammo.stack_size = 200
  vanilla_ammo.weight = 2000
end

local ammo_recipe = data.raw.recipe["railgun-ammo"]
if ammo_recipe then
  ammo_recipe.category = nil
  ammo_recipe.categories = {"crafting"}
  ammo_recipe.energy_required = 2
  ammo_recipe.ingredients = {
    {type = "item", name = "railgun-dart", amount = 1},
    {type = "item", name = "conductive-sabot", amount = 1}
  }
end

-- 3. Inject the dart recipe into the vanilla Railgun technology
local tech = data.raw.technology["railgun"]
if tech and tech.effects then
  table.insert(tech.effects, {
    type = "unlock-recipe",
    recipe = "railgun-dart"
  })
end

for _, vehicle_type in pairs({"locomotive", "car", "spider-vehicle"}) do
  for _, prototype in pairs(data.raw[vehicle_type] or {}) do
    local burner = prototype.energy_source
    if burner and burner.type == "burner" then
      if (burner.burnt_inventory_size or 0) < 1 then
        burner.burnt_inventory_size = burner.fuel_inventory_size or 1
      end
    end
  end
end


-- ============================================================================
-- IRIDIUM ADDITION TO MECH ARMOR
-- ============================================================================

local mech_armor = data.raw.recipe["mech-armor"]
if mech_armor and mech_armor.ingredients then
  table.insert(mech_armor.ingredients, {
    type = "item",
    name = "iridium-clad-plating",
    amount = 40
  })
end