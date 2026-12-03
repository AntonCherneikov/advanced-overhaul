local item_sounds = require("__base__.prototypes.item_sounds")
local graphics = "__advanced-metallurgy__/graphics"
local sic_tint = {r = 0.282, g = 0.330, b = 0.362, a = 1.0}
-- ============================================================================
-- 1. DEEPCOPIES & MODIFICATIONS (Ammo, Vehicles, Tools)
-- ============================================================================

-- Silicon Carbide High-Pressure Storage Tank
local sic_tank_item = table.deepcopy(data.raw["item"]["storage-tank"])
sic_tank_item.name = "sic-high-pressure-storage-tank"
sic_tank_item.place_result = "sic-high-pressure-storage-tank"
sic_tank_item.order = "b[fluid]-c1[sic-high-pressure-storage-tank]"

sic_tank_item.icons = {
  { 
    icon = sic_tank_item.icon, 
    icon_size = sic_tank_item.icon_size, 
    icon_mipmaps = sic_tank_item.icon_mipmaps, 
    tint = sic_tint 
  }
}

sic_tank_item.icon = nil
sic_tank_item.icon_size = nil
sic_tank_item.icon_mipmaps = nil

-- Tungsten Carbide Rounds Magazine
local tungsten_magazine = table.deepcopy(data.raw["ammo"]["uranium-rounds-magazine"])
tungsten_magazine.name = "tungsten-carbide-rounds-magazine"
tungsten_magazine.icon = graphics .. "/icons/tungsten-carbide-magazine-rounds.png"
tungsten_magazine.icon_size = 64 
tungsten_magazine.icons = nil
tungsten_magazine.pictures = nil
tungsten_magazine.stack_size = 100
tungsten_magazine.order = "a[basic-clips]-d[tungsten-carbide-rounds-magazine]"
tungsten_magazine.weight = 500

if tungsten_magazine.ammo_type and tungsten_magazine.ammo_type.action and tungsten_magazine.ammo_type.action.action_delivery and tungsten_magazine.ammo_type.action.action_delivery.target_effects then
  for _, effect in pairs(tungsten_magazine.ammo_type.action.action_delivery.target_effects) do
    if effect.type == "damage" and effect.damage then
      effect.damage.amount = 22
    end
  end
end

-- Tungsten Carbide Cannon Projectile
local tungsten_projectile = table.deepcopy(data.raw["projectile"]["cannon-projectile"])
tungsten_projectile.name = "tungsten-carbide-cannon-projectile"
tungsten_projectile.force_condition = "not-friend"
tungsten_projectile.piercing_damage = 10000
tungsten_projectile.final_action = nil

if tungsten_projectile.action and tungsten_projectile.action.action_delivery and tungsten_projectile.action.action_delivery.target_effects then
  local filtered_effects = {}
  for _, effect in pairs(tungsten_projectile.action.action_delivery.target_effects) do
    if effect.type == "damage" and effect.damage then
      if effect.damage.type == "physical" then
        effect.damage.amount = 1200
        table.insert(filtered_effects, effect)
      end
    else
      table.insert(filtered_effects, effect)
    end
  end
  tungsten_projectile.action.action_delivery.target_effects = filtered_effects
end

-- Tungsten Carbide Cannon Shell
local tungsten_shell = table.deepcopy(data.raw["ammo"]["cannon-shell"])
tungsten_shell.name = "tungsten-carbide-cannon-shell"
tungsten_shell.icon = graphics .. "/icons/tungsten-carbide-cannon-shell.png"
tungsten_shell.icon_size = 64
tungsten_shell.order = "d[cannon-shell]-c[tungsten-carbide-cannon-shell]"
tungsten_shell.icon_mipmaps = 4
tungsten_shell.icons = nil
tungsten_shell.ammo_type.action.action_delivery.projectile = "tungsten-carbide-cannon-projectile"

-- Heavy Machine Gun
local heavy_machine_gun = table.deepcopy(data.raw["gun"]["submachine-gun"])
heavy_machine_gun.name = "heavy-machine-gun"
heavy_machine_gun.icon = graphics .. "/icons/heavymachinegun.png" 
heavy_machine_gun.icon_size = 256
heavy_machine_gun.order = "a[basic-clips]-d[heavy-machine-gun]"
heavy_machine_gun.attack_parameters.cooldown = 14
heavy_machine_gun.attack_parameters.damage_modifier = 4
heavy_machine_gun.attack_parameters.range = 24
heavy_machine_gun.attack_parameters.sound = {
  { filename = "__base__/sound/fight/heavy-gunshot-1.ogg", volume = 0.7 },
  { filename = "__base__/sound/fight/heavy-gunshot-2.ogg", volume = 0.7 },
  { filename = "__base__/sound/fight/heavy-gunshot-3.ogg", volume = 0.7 },
  { filename = "__base__/sound/fight/heavy-gunshot-4.ogg", volume = 0.7 }
}

-- Ablative Armor Repair Pack
local ablative_armor_repair_pack = table.deepcopy(data.raw["repair-tool"]["repair-pack"])
ablative_armor_repair_pack.name = "ablative-armor-repair-pack"
ablative_armor_repair_pack.icon = graphics .. "/icons/ablative-armor-repair-pack.png"
ablative_armor_repair_pack.icon_size = 512
ablative_armor_repair_pack.icon_mipmaps = 1
ablative_armor_repair_pack.subgroup = "tool"
ablative_armor_repair_pack.order = "b[repair]-b[ablative-armor]"
ablative_armor_repair_pack.speed = ablative_armor_repair_pack.speed * 2
ablative_armor_repair_pack.durability = (ablative_armor_repair_pack.durability or 300) * 2
ablative_armor_repair_pack.stack_size = 100
ablative_armor_repair_pack.weight = 2500


-- ============================================================================
-- 2. MASTER DATA INJECTION (New Items)
-- ============================================================================
data:extend({
  -- Modified Vanilla Deepcopies
  sic_tank_item,
  tungsten_magazine,
  tungsten_projectile,
  tungsten_shell,
  heavy_machine_gun,
  ablative_armor_repair_pack,

  -- --------------------------------------------------------------------------
  -- RESOURCES & INTERMEDIATES
  -- --------------------------------------------------------------------------
  {
    type = "item",
    name = "vitrified-pegmatite",
    icon = graphics .. "/icons/vitrified-pegmatite.png",
    icon_size = 256,
    subgroup = "raw-resource",
    order = "c[vitrified-pegmatite]",
    stack_size = 50,
    weight = 2 * kg,
  },
  {
    type = "item",
    name = "core-extractor",
    icon = "__advanced-metallurgy__/graphics/icons/core-extractor.png",
    icon_size = 640,
    subgroup = "extraction-machine",
    order = "a[items]-d[core-extractor]",
    place_result = "core-extractor",
    stack_size = 5,
    weight = 1000000
  },
  {
    type = "item",
    name = "silicon-carbide",
    icon = graphics .. "/icons/silicon-carbide.png",
    icon_size = 64,
    subgroup = "vulcanus-processes",
    order = "c[tungsten]-d[silicon-carbide]",
    stack_size = 50,
    weight = 1000.0
  },
  {
    type = "item",
    name = "industrial-ceramic-gear",
    icon = graphics .. "/icons/industrial-ceramic-gear.png",
    icon_size = 256,
    subgroup = "vulcanus-processes",
    order = "c[tungsten]-e[industrial-ceramic-gear]",
    stack_size = 50,
    weight = 1000.0
  },
  {
    type = "item",
    name = "basaltic-slag",
    icon = graphics .. "/icons/basaltic-slag.png",
    icon_size = 256,
    subgroup = "vulcanus-processes",
    order = "c[tungsten]-b[basaltic-slag]",
    stack_size = 50,
    weight = 2 * kg,
  },
  {
    type = "item",
    name = "tungsten-oxide",
    icon = graphics .. "/icons/tungsten-oxide.png",
    icon_size = 256,
    subgroup = "vulcanus-processes",
    order = "c[tungsten]-f[tungsten-oxide]",
    stack_size = 100,
    weight = 500.0
  },
  {
    type = "item",
    name = "tungsten-nanopowder",
    icon = graphics .. "/icons/tungsten-nanopowder.png",
    icon_size = 256,
    subgroup = "vulcanus-processes",
    order = "c[tungsten]-g[tungsten-nanopowder]",
    stack_size = 100,
    weight = 500.0
  },
  {
    type = "item",
    name = "quicklime",
    icon = graphics .. "/icons/quicklime.png",
    icon_size = 256,
    subgroup = "vulcanus-processes",
    order = "a[melting]-q[quicklime]",
    stack_size = 50,
    weight = 1 * kg,
  },
  {
    type = "item",
    name = "coal-dust",
    icon = graphics .. "/icons/coal-dust.png",
    icon_size = 256,
    subgroup = "raw-resource",
    order = "c[coal]-d[dust]",
    stack_size = 100,
    weight = 1 * kg,
  },
  {
    type = "item",
    name = "WO3-liquid-fuel",
    icon = graphics .. "/icons/liquid-fuel.png",
    icon_size = 256,
    subgroup = "vulcanus-processes",
    order = "r[liquid-fuel]",
    stack_size = 20,
	fuel_categories = {"chemical"},
    fuel_value = "40MJ",
    fuel_acceleration_multiplier = 2.5,
    fuel_top_speed_multiplier = 1.5,
    fuel_glow_color = {r = 1, g = 0.5, b = 0},
    weight = 5000.0
  },

  -- --------------------------------------------------------------------------
  -- BUILDINGS, LOGISTICS & FOUNDATIONS
  -- --------------------------------------------------------------------------
  {
    type = "item",
    name = "geothermal-reactor",
    icon = graphics .. "/icons/geothermal-reactor-icon.png",
    icon_size = 384,
    subgroup = "energy",
    order = "f[nuclear-energy]-a[geothermal-reactor]",
    place_result = "geothermal-reactor",
    stack_size = 5,
    weight = 200 * kg,
  },
  {
    type = "item",
    name = "supercritical-steam-generator",
    icon = graphics .. "/icons/supercrit-steam-gen.png",
    icon_size = 256,
    subgroup = "energy",
    order = "f[nuclear-energy]-b[supercritical-steam-generator]",
    place_result = "supercritical-steam-generator",
    stack_size = 20,
    weight = 50 * kg,
  },
  {
    type = "item",
    name = "arc-furnace",
    icon = graphics .. "/icons/arc-furnace-icon.png",
    icon_size = 64,
    subgroup = "smelting-machine",
    order = "e[arc-furnace]",
    place_result = "arc-furnace",
    stack_size = 10,
    weight = 100 * kg,
  },
  {
    type = "item",
    name = "sic-high-pressure-pipe",
    icons = {{ icon = data.raw["pipe"]["pipe"].icon, icon_size = 64, tint = sic_tint }},
    subgroup = "energy-pipe-distribution",
    order = "b[pipe]-d[sic-pipe]",
    place_result = "sic-high-pressure-pipe",
    stack_size = 100,
    weight = 2 * kg,
  },
  {
    type = "item",
    name = "sic-high-pressure-underground-pipe",
    icons = {{ icon = data.raw["pipe-to-ground"]["pipe-to-ground"].icon, icon_size = 64, tint = sic_tint }},
    subgroup = "energy-pipe-distribution",
    order = "b[pipe]-e[sic-pipe-underground]",
    place_result = "sic-high-pressure-underground-pipe",
    stack_size = 50,
    weight = 5 * kg,
  },
  {
    type = "item",
    name = "basaltic-foundation",
    icon = graphics .. "/icons/basaltic-foundation-icon.png", 
    icon_size = 64,
    flags = {},
    subgroup = "terrain",
    order = "b[concrete]-c[basaltic-foundation]",
    stack_size = 1000,
    weight = 5000, 
    place_as_tile = {
      result = "basaltic-foundation",
      condition_size = 1,
      condition = {
        layers = {
          ground_tile = true
        }
      }
    }
  },

  -- --------------------------------------------------------------------------
  -- ARMOR & UTILITY
  -- --------------------------------------------------------------------------
  {
    type = "item",
    name = "ablative-armor",
    icon = graphics .. "/icons/ablative-armor.png",
    icon_size = 512,
    subgroup = "vulcanus-processes",
    order = "c[tungsten]-h[ablative-armor]",
    stack_size = 50,
    weight = 1000.0
  },
  {
    type = "item",
    name = "spaceship-ablative-armor",
    icon = graphics .. "/icons/spaceship-ablative-armor.png",
    subgroup = "space-platform",
    order = "g[hull]-a[spaceship-ablative-armor]",
    inventory_move_sound = item_sounds.turret_inventory_move,
    pick_sound = item_sounds.turret_inventory_pickup,
    drop_sound = item_sounds.turret_inventory_move,
    place_result = "spaceship-ablative-armor",
    stack_size = 100,
    icon_size = 256,
    weight = 10 * kg
  },
  {
    type = "item",
    name = "personal-ablative-armor",
    icon = graphics .. "/icons/personal-ablative-armor.png",
    icon_size = 500,
    icon_mipmaps = 1,
    place_as_equipment_result = "personal-ablative-armor",
    subgroup = "military-equipment",
    order = "a[shield]-b[personal-ablative-armor]",
    stack_size = 10,
    weight = 20 * kg,
  }
})

data:extend({
  {
    type = "item",
    name = "tungsten-kinetic-accumulator",
    icon = "__advanced-metallurgy__/graphics/entity/tungsten-kinetic-accumulator/tungsten-kinetic-accumulator.png",
    icon_size = 512,
    subgroup = "energy",
    order = "e[accumulator]-c[tungsten-kinetic-accumulator]",
    place_result = "tungsten-kinetic-accumulator",
    stack_size = 20,
    weight = 200 * kg
  }
})

local advanced_solar_item = table.deepcopy(data.raw["item"]["solar-panel"])
advanced_solar_item.name = "tungsten-solar-array"
advanced_solar_item.place_result = "tungsten-solar-array"
advanced_solar_item.order = "d[solar-panel]-b[tungsten-solar-array]"
advanced_solar_item.icon = nil 
advanced_solar_item.weight = 50000
advanced_solar_item.icons = {
  {
    icon = "__base__/graphics/icons/solar-panel.png",
    icon_size = 64,
    icon_mipmaps = 4,
    tint = {r = 0.8, g = 0.8, b = 0.6, a = 1}
  }
}
data:extend({advanced_solar_item})

-- ============================================================================
-- SILICON CARBIDE ADVANCED STORAGE TANK
-- ============================================================================
if data.raw["item"]["advanced-industrial-storage-tank"] then
  local sic_tint = {r = 0.282, g = 0.330, b = 0.362, a = 1.0}

  local sic_adv_tank_item = table.deepcopy(data.raw["item"]["advanced-industrial-storage-tank"])
  
  if sic_adv_tank_item then
    sic_adv_tank_item.name = "sic-advanced-industrial-storage-tank"
    sic_adv_tank_item.place_result = "sic-advanced-industrial-storage-tank"
    sic_adv_tank_item.order = "b[fluid]-c2[sic-advanced-industrial-storage-tank]"
    
    sic_adv_tank_item.icons = {
      { 
        icon = sic_adv_tank_item.icon, 
        icon_size = sic_adv_tank_item.icon_size, 
        icon_mipmaps = sic_adv_tank_item.icon_mipmaps, 
        tint = sic_tint 
      }
    }
    
    sic_adv_tank_item.icon = nil
    sic_adv_tank_item.icon_size = nil
    sic_adv_tank_item.icon_mipmaps = nil

    data:extend({sic_adv_tank_item})
  end
end

-- ============================================================================
-- TUNGSTEN-NANOPARTICLE CLAD WAFER
-- ============================================================================
data:extend({
  {
    type = "item",
	name = "tungsten-clad-wafer",
    icon = "__advanced-metallurgy__/graphics/icons/tungsten-clad-wafer.png",
    icon_size = 256,
    subgroup = "vulcanus-processes",
    order = "e[intermediates]-09[tungsten-clad-wafer]",
    stack_size = 100,
	weight = 500
  }
})