local util = require("util")
local space_age_item_sounds = require("__space-age__.prototypes.item_sounds")

-- ============================================================================
-- 0. CUSTOM SUBGROUPS
-- ============================================================================
data:extend({
  {
    type = "item-subgroup",
    name = "aa-bio-containers",
    group = "intermediate-products",
    order = "m-b[aa-bio-containers]"
  },
  {
    type = "item-subgroup",
    name = "aa-bio-materials",
    group = "intermediate-products",
    order = "m-c[aa-bio-materials]"
  }
})

-- ============================================================================
-- 1. VANILLA OVERRIDES
-- ============================================================================
local wild_slipstack = data.raw["tree"]["slipstack"] or data.raw["plant"]["slipstack"]
if wild_slipstack and wild_slipstack.minable then
  wild_slipstack.minable.results = {
    {type = "item", name = "slipstack-polyp", amount = 50},
    {type = "item", name = "stone", amount = 10}
  }
end

-- Override vanilla items to fit perfectly into your new visual sequence
local carbon_fiber = data.raw["item"]["carbon-fiber"]
if carbon_fiber then
  carbon_fiber.subgroup = "aa-bio-materials"
  carbon_fiber.order = "a[bio-materials]-07[carbon-fiber]"
end

local pentapod_egg = data.raw["item"]["pentapod-egg"]
if pentapod_egg then
  pentapod_egg.subgroup = "aa-bio-materials"
  pentapod_egg.order = "a[bio-materials]-08[pentapod-egg]"
end

local bio_exo_item = table.deepcopy(data.raw["item"]["exoskeleton-equipment"])
bio_exo_item.name = "biomechanical-exoskeleton-equipment"
bio_exo_item.place_as_equipment_result = "biomechanical-exoskeleton-equipment"
bio_exo_item.icons = nil
bio_exo_item.subgroup = "utility-equipment"
bio_exo_item.order = "d[exoskeleton]-b[biomechanical-exoskeleton]"
bio_exo_item.icon = "__advanced-agriculture__/graphics/icons/biomechanical-exoskeleton-icon.png"
bio_exo_item.icon_size = 64

local purple_cloud = table.deepcopy(data.raw["smoke-with-trigger"]["poison-cloud"])
purple_cloud.name = "purple-plague-cloud"
purple_cloud.action = nil
local deep_purple = {r = 1, g = 0, b = 1, a = 0.8}
if purple_cloud.animation then
  purple_cloud.animation.tint = deep_purple
  if purple_cloud.animation.hr_version then
    purple_cloud.animation.hr_version.tint = deep_purple
  end
end
purple_cloud.map_color = deep_purple
local custom_radius = 15
purple_cloud.particle_spread = { custom_radius * 1.05, custom_radius * 0.6 * 1.05 }
purple_cloud.particle_count = 35

local plague_projectile = {
  type = "projectile",
  name = "plague-capsule-projectile",
  flags = {"not-on-map"},
  acceleration = 0.005,
  action = {
    type = "direct",
    action_delivery = {
      type = "instant",
      target_effects = {
        {
          type = "create-entity",
          entity_name = "purple-plague-cloud",
          repeat_count = 5,
          offset_deviation = {{-6, -6}, {6, 6}},
          initial_height = 0.2
        },
        {
          type = "script",
          effect_id = "plague-capsule-blast"
        }
      }
    }
  },
  animation = {
    filename = "__base__/graphics/entity/poison-capsule/poison-capsule.png",
    frame_count = 1,
    width = 32,
    height = 32,
    priority = "high"
  }
}

local bio_flamethrower_item = table.deepcopy(data.raw["item"]["flamethrower-turret"])
bio_flamethrower_item.name = "biomechanical-flamethrower-turret"
bio_flamethrower_item.place_result = "biomechanical-flamethrower-turret"
bio_flamethrower_item.order = "b[turret]-d[biomechanical-flamethrower-turret]"
bio_flamethrower_item.icons = nil
bio_flamethrower_item.icon = "__advanced-agriculture__/graphics/icons/biomechanical-flamethrower-turret.png"
bio_flamethrower_item.icon_size = 256
bio_flamethrower_item.icon_mipmaps = 1

-- ============================================================================
-- 2. MAIN DATA REGISTRY (Injects everything into the engine)
-- ============================================================================
data:extend({
  -- ---------------------------------------------------------
  -- CLONED ITEMS
  -- ---------------------------------------------------------
  bio_exo_item,
  purple_cloud,
  plague_projectile,
  bio_flamethrower_item,

  -- ---------------------------------------------------------
  -- 1. BACTERIA
  -- ---------------------------------------------------------
  {
    type = "item",
    name = "silica-rich-bacteria",
    icon = "__advanced-agriculture__/graphics/icons/silicate-bacteria.png",
    icon_size = 64,
    icon_mipmaps = 1,
    subgroup = "agriculture-processes",
    order = "a[bacteria]-a[silica-rich]",
    stack_size = 50,
    weight = 0.5 * kg,
    spoil_ticks = 3600,
    spoil_result = "silicate-frustule"
  },
  {
    type = "item",
    name = "lipophilic-bacteria",
    icon = "__advanced-agriculture__/graphics/icons/lipophilic-bacteria.png",
    icon_size = 256,
    subgroup = "agriculture-processes",
    order = "a[bacteria]-b[lipophilic]",
    stack_size = 50,
    fuel_categories = {"chemical"},
    fuel_value = "0.2MJ",
    weight = 0.5 * kg,
    spoil_ticks = 18000,
    spoil_result = "lipid-synthesizing-bacteria"
  },
  {
    type = "item",
    name = "lipid-synthesizing-bacteria",
    icon = "__advanced-agriculture__/graphics/icons/lipid-synthesizing-bacteria.png",
    icon_size = 256,
    subgroup = "agriculture-processes",
    order = "a[bacteria]-c[lipid-synthesizing]",
    stack_size = 50,
    weight = 0.5 * kg,
    fuel_categories = {"chemical"},
    fuel_value = "0.2MJ",
    spoil_ticks = 36000,
    spoil_result = "lipolytic-bacteria"
  },
  {
    type = "item",
    name = "lipolytic-bacteria",
    icon = "__advanced-agriculture__/graphics/icons/lipolytic-bacteria.png",
    icon_size = 256,
    subgroup = "agriculture-processes",
    order = "a[bacteria]-d[lipolytic]",
    stack_size = 50,
    weight = 0.5 * kg,
    fuel_categories = {"chemical"},
    fuel_value = "0.2MJ",
    spoil_ticks = 36000,
    spoil_result = "spoilage"
  },

  -- ---------------------------------------------------------
  -- 2. SEEDS
  -- ---------------------------------------------------------
  {
    type = "item",
    name = "slipstack-seed",
    icon = "__advanced-agriculture__/graphics/icons/slipstack-seed.png",
    icon_size = 64,
    subgroup = "agriculture-processes",
    order = "b[seeds]-a[slipstack]",
    plant_result = "slipstack-plant",
    place_result = "slipstack-plant",
    inventory_move_sound = space_age_item_sounds.agriculture_inventory_move,
    pick_sound = space_age_item_sounds.agriculture_inventory_pickup,
    drop_sound = space_age_item_sounds.agriculture_inventory_move,
    stack_size = 10,
    default_import_location = "gleba",
    weight = 10 * kg,
    fuel_categories = {"chemical"},
    fuel_value = "4MJ"
  },

  -- ---------------------------------------------------------
  -- 3. FRUITS & FLORA BYPRODUCTS
  -- ---------------------------------------------------------
  {
    type = "item",
    name = "slipstack-polyp",
    icon = "__advanced-agriculture__/graphics/icons/slipstack-polyp.png",
    icon_size = 256,
    subgroup = "agriculture-processes",
    order = "c[fruits]-a[slipstack-polyp]",
    stack_size = 50,
    spoil_ticks = 360000,
    spoil_result = "spoilage",
    weight = 0.5 * kg,
    fuel_categories = {"chemical"},
    fuel_value = "20MJ"
  },
  {
    type = "item",
    name = "silicate-frustule",
    icon = "__advanced-agriculture__/graphics/icons/silicate-frustules.png",
    icon_size = 64,
    icon_mipmaps = 4,
    subgroup = "agriculture-processes",
    order = "c[fruits]-b[silicate-frustule]",
    stack_size = 50,
    weight = 1 * kg,
  },
  {
    type = "item",
    name = "diatomaceous-earth",
    icon = "__advanced-agriculture__/graphics/icons/diatomaceous-earth.png",
    icon_size = 256,
    icon_mipmaps = 1,
    subgroup = "agriculture-processes",
    order = "c[fruits]-c[diatomaceous-earth]",
    stack_size = 200,
    weight = 0.5 * kg,
  },

  -- ---------------------------------------------------------
  -- 4. CONTAINERS
  -- ---------------------------------------------------------
  {
    type = "item",
    name = "speciman-container",
    icon = "__advanced-agriculture__/graphics/icons/speciman-container.png",
    icon_size = 256,
    icon_mipmaps = 1,
    subgroup = "aa-bio-containers",
    order = "a[containers]-01[speciman-container]",
    stack_size = 20,
    weight = 1 * kg
  },
  {
    type = "item",
    name = "nutrient-gel-container",
    icon = "__advanced-agriculture__/graphics/icons/nutrient-gel-container.png",
    icon_size = 256,
    icon_mipmaps = 1,
    subgroup = "aa-bio-containers",
    order = "a[containers]-02[nutrient-gel]",
    stack_size = 20,
    weight = 2 * kg
  },
  {
    type = "item",
    name = "gestational-bioculture-container",
    icon = "__advanced-agriculture__/graphics/icons/gestational-bioculture-container.png",
    icon_size = 256,
    icon_mipmaps = 1,
    subgroup = "aa-bio-containers",
    order = "a[containers]-03[gestational]",
    spoil_ticks = 10800,
    spoil_result = "spoiled-bioculture-container",
    stack_size = 20,
    weight = 2 * kg
  },
  {
    type = "item",
    name = "spoiled-bioculture-container",
    icon = "__advanced-agriculture__/graphics/icons/spoiled-bioculture-container.png",
    icon_size = 256,
    icon_mipmaps = 1,
    subgroup = "aa-bio-containers",
    order = "a[containers]-04[spoiled]",
    stack_size = 20,
    weight = 2 * kg
  },
  {
    type = "item",
    name = "biomass-container",
    icon = "__advanced-agriculture__/graphics/icons/biomass-container.png",
    icon_size = 256,
    icon_mipmaps = 1,
    subgroup = "aa-bio-containers",
    order = "a[containers]-05[biomass]",
    stack_size = 20,
    weight = 2 * kg
  },
  {
    type = "item",
    name = "pentapod-egg-speciman-container",
    icon = "__advanced-agriculture__/graphics/icons/pentapod-egg-speciman-container.png",
    icon_size = 256,
    icon_mipmaps = 1,
    subgroup = "aa-bio-containers",
    order = "a[containers]-06[pentapod-egg]",
    spoil_ticks = 72000,
    spoil_result = "wriggler-speciman-container",
    stack_size = 20,
    weight = 2 * kg,
  },
  {
    type = "item",
    name = "wriggler-speciman-container",
    icon = "__advanced-agriculture__/graphics/icons/wriggler-speciman-container.png",
    icon_size = 256,
    icon_mipmaps = 1,
    subgroup = "aa-bio-containers",
    order = "a[containers]-07[wriggler]",
    stack_size = 20,
    weight = 2 * kg,
    spoil_ticks = 10800,
    spoil_to_trigger_result = {
      items_per_trigger = 1,
      trigger = {
        type = "direct",
        action_delivery = {
          type = "instant",
          source_effects = {
            {
              type = "create-entity",
              entity_name = "big-wriggler-pentapod-premature",
              affects_target = true,
              show_in_tooltip = true,
              show_details_in_tooltip = false,
              as_enemy = true,
              find_non_colliding_position = true,
              abort_if_over_space = true,
              offset_deviation = {{-5, -5}, {5, 5}},
              non_colliding_fail_result = {
                type = "direct",
                action_delivery = {
                  type = "instant",
                  source_effects = {
                    {
                      type = "create-entity",
                      entity_name = "big-wriggler-pentapod-premature",
                      affects_target = true,
                      show_in_tooltip = false,
                      as_enemy = true,
                      offset_deviation = {{-1, -1}, {1, 1}}
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  },

  -- ---------------------------------------------------------
  -- 5. TRUE INTERMEDIATES
  -- ---------------------------------------------------------
  {
    type = "item",
    name = "stomper-chitin",
    icon = "__advanced-agriculture__/graphics/icons/stomper-chitin.png",
    icon_size = 256,
    icon_mipmaps = 1,
    subgroup = "aa-bio-materials",
    order = "a[bio-materials]-01[stomper-chitin]",
    stack_size = 50,
    weight = 10 * kg,
    fuel_categories = {"chemical"},
    fuel_value = "50MJ"
  },
  {
    type = "item",
    name = "crushed-chitin",
    icon = "__advanced-agriculture__/graphics/icons/crushed-chitin.png",
    icon_size = 256,
    icon_mipmaps = 1,
    subgroup = "aa-bio-materials",
    order = "a[bio-materials]-02[crushed-chitin]",
    stack_size = 200,
    fuel_categories = {"chemical"},
    fuel_value = "2MJ",
    weight = 1 * kg
  },
  {
    type = "item",
    name = "demineralized-chitin",
    icon = "__advanced-agriculture__/graphics/icons/demineralized-chitin.png",
    icon_size = 256,
    icon_mipmaps = 1,
    subgroup = "aa-bio-materials",
    order = "a[bio-materials]-03[demineralized-chitin]",
    stack_size = 50,
    weight = 2 * kg,
  },
  {
    type = "item",
    name = "braided-carbon-tube",
    icon = "__advanced-agriculture__/graphics/icons/braided-carbon-tube.png",
    icon_size = 256,
    icon_mipmaps = 1,
    subgroup = "aa-bio-materials",
    order = "a[bio-materials]-05[braided-carbon-tube]",
    stack_size = 100,
    weight = 1 * kg
  },
  {
    type = "item",
    name = "pneumatic-artificial-muscle",
    icon = "__advanced-agriculture__/graphics/icons/pneumatic-artificial-muscle.png",
    icon_size = 256,
    icon_mipmaps = 1,
    subgroup = "aa-bio-materials",
    order = "a[bio-materials]-06[pneumatic-artificial-muscle]",
    stack_size = 50,
    weight = 2 * kg,
  },
  {
    type = "item",
    name = "processed-chitin-plate",
    icon = "__advanced-agriculture__/graphics/icons/processed-chitin-plate.png",
    icon_size = 256,
    icon_mipmaps = 1,
    subgroup = "aa-bio-materials",
    order = "a[bio-materials]-04[processed-chitin-plate]",
    stack_size = 100,
    weight = 2 * kg
  },
  {
    type = "item",
    name = "spin-zero-diamond-substrate",
    icon = "__advanced-agriculture__/graphics/icons/spin-zero-diamond-substrate.png",
    icon_size = 256,
    subgroup = "aa-bio-materials",
    order = "a[bio-materials]-09[spin-zero-diamond-substrate]",
    stack_size = 100,
    weight = 0.5 * kg
  },

  -- ---------------------------------------------------------
  -- 6. MACHINES, TERRAIN, AND CAPSULES
  -- ---------------------------------------------------------
  {
    type = "item",
    name = "biochemical-reactor",
    icon = "__advanced-agriculture__/graphics/icons/biochemical-reactor.png",
    icon_size = 64,
    icon_mipmaps = 1,
    subgroup = "production-machine",
    order = "e[bio]-b[biochemical-reactor]",
    place_result = "biochemical-reactor",
    stack_size = 10,
    weight = 50 * kg
  },
  {
    type = "item",
    name = "bioincubator",
    icon = "__advanced-agriculture__/graphics/entity/bioincubator/base.png",
    icon_size = 450,
    subgroup = "production-machine",
    order = "e[bio]-c[bioincubator]",
    place_result = "bioincubator",
    stack_size = 10,
    weight = 50 * kg
  },
  {
    type = "capsule",
    name = "plague-capsule",
    icon = "__advanced-agriculture__/graphics/icons/plague-capsule.png",
    icon_size = 256,
    icon_mipmaps = 1,
    capsule_action = {
      type = "throw",
      attack_parameters = {
        type = "projectile",
        ammo_category = "capsule",
        cooldown = 45,
        projectile_creation_distance = 0.9,
        range = 45,
        ammo_type = {
          category = "capsule",
          target_type = "position",
          action = {
            type = "direct",
            action_delivery = {
              type = "projectile",
              projectile = "plague-capsule-projectile",
              starting_speed = 0.6
            }
          }
        }
      }
    },
    subgroup = "capsule",
    order = "c[plague-capsule]",
    stack_size = 100,
    weight = 5 * kg,
  }
})