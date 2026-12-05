-- ==============================================================================
-- HELPER: Safely buff damage in any action / final_action table
-- ==============================================================================
local function buff_action_damage(action_root, multiplier)
  if not action_root then return end
  local actions = action_root[1] and action_root or {action_root}

  for _, action in pairs(actions) do
    if action.action_delivery then
      local deliveries = action.action_delivery[1] and action.action_delivery or {action.action_delivery}
      for _, delivery in pairs(deliveries) do
        if delivery.target_effects then
          local effects = delivery.target_effects[1] and delivery.target_effects or {delivery.target_effects}
          for _, effect in pairs(effects) do
            if effect.type == "damage" and effect.damage and effect.damage.amount then
              effect.damage.amount = effect.damage.amount * multiplier
            elseif effect.type == "nested-result" and effect.action then
              buff_action_damage(effect.action, multiplier)
            end
          end
        end
      end
    end
  end
end

-- ==============================================================================
-- 1. PLUTONIUM ROUNDS MAGAZINE (Hitscan — damage lives on the ammo item)
-- ==============================================================================
local plut_ammo = table.deepcopy(data.raw.ammo["uranium-rounds-magazine"])
plut_ammo.name = "plutonium-rounds-magazine"
plut_ammo.icons = {{icon = "__base__/graphics/icons/uranium-rounds-magazine.png", icon_size = 64, icon_mipmaps = 4, tint = {r=0, g=1, b=1, a=1}}}
plut_ammo.subgroup = "ammo"
plut_ammo.order = data.raw.ammo["uranium-rounds-magazine"].order .. "-z-plutonium"
buff_action_damage(plut_ammo.ammo_type and plut_ammo.ammo_type.action, 1.5)

-- ==============================================================================
-- 2. PLUTONIUM CANNON SHELL & PROJECTILE
-- ==============================================================================
local plut_shell_proj = table.deepcopy(data.raw.projectile["uranium-cannon-projectile"])
plut_shell_proj.name = "plutonium-cannon-projectile"
buff_action_damage(plut_shell_proj.action, 1.5)
buff_action_damage(plut_shell_proj.final_action, 1.5)

local plut_shell = table.deepcopy(data.raw.ammo["uranium-cannon-shell"])
plut_shell.name = "plutonium-cannon-shell"
plut_shell.icons = {{icon = "__base__/graphics/icons/uranium-cannon-shell.png", icon_size = 64, icon_mipmaps = 4, tint = {r=0, g=1, b=1, a=1}}}
plut_shell.subgroup = "ammo"
plut_shell.order = data.raw.ammo["uranium-cannon-shell"].order .. "-z-plutonium"
plut_shell.ammo_type.action.action_delivery.projectile = "plutonium-cannon-projectile"

-- ==============================================================================
-- 3. EXPLOSIVE PLUTONIUM CANNON SHELL & PROJECTILE
-- ==============================================================================
local expl_plut_shell_proj = table.deepcopy(data.raw.projectile["explosive-uranium-cannon-projectile"])
expl_plut_shell_proj.name = "explosive-plutonium-cannon-projectile"
buff_action_damage(expl_plut_shell_proj.action, 1.5)
buff_action_damage(expl_plut_shell_proj.final_action, 1.5)

local expl_plut_shell = table.deepcopy(data.raw.ammo["explosive-uranium-cannon-shell"])
expl_plut_shell.name = "explosive-plutonium-cannon-shell"
expl_plut_shell.icons = {{icon = "__base__/graphics/icons/explosive-uranium-cannon-shell.png", icon_size = 64, icon_mipmaps = 4, tint = {r=0, g=1, b=1, a=1}}}
expl_plut_shell.subgroup = "ammo"
expl_plut_shell.order = data.raw.ammo["explosive-uranium-cannon-shell"].order .. "-z-plutonium"
expl_plut_shell.ammo_type.action.action_delivery.projectile = "explosive-plutonium-cannon-projectile"

-- ==============================================================================
-- 4. THERMONUCLEAR BOMB & ROCKET PROJECTILE
-- (Blast radius & damage are injected in data-final-fixes.lua for Mushroom Cloud)
-- ==============================================================================
local thermo_rocket = table.deepcopy(data.raw.projectile["atomic-rocket"])
thermo_rocket.name = "thermonuclear-rocket"

local thermo_bomb = table.deepcopy(data.raw.ammo["atomic-bomb"])
thermo_bomb.name = "thermonuclear-bomb"
thermo_bomb.icons = {{icon = "__base__/graphics/icons/atomic-bomb.png", icon_size = 64, icon_mipmaps = 4, tint = {r=0.1, g=1.0, b=0.3, a=1}}}
thermo_bomb.subgroup = "ammo"
thermo_bomb.order = data.raw.ammo["atomic-bomb"].order .. "-z-thermonuclear"
thermo_bomb.ammo_type.action.action_delivery.projectile = "thermonuclear-rocket"

-- ==============================================================================
-- 5. THERMONUCLEAR ARTILLERY SHELL (Item)
-- (Projectile lives in entity.lua or can be moved here; blast is in data-final-fixes.lua)
-- ==============================================================================
local thermo_artillery_item = table.deepcopy(data.raw.ammo["artillery-shell"])
thermo_artillery_item.name = "thermonuclear-artillery-shell"
thermo_artillery_item.icons = {{icon = "__advanced-nuclear__/graphics/icons/thermonuclear-artillery-shell.png", icon_size = 256, icon_mipmaps = 4}}
thermo_artillery_item.ammo_type.action.action_delivery.projectile = "thermonuclear-artillery-projectile"

if mods["advanced-artillery"] then
  thermo_artillery_item.subgroup = "advanced-artillery-shells"
  thermo_artillery_item.order = "z[thermonuclear]"
else
  thermo_artillery_item.subgroup = "ammo"
  thermo_artillery_item.order = data.raw.ammo["artillery-shell"].order .. "-z-thermonuclear"
end

-- ==============================================================================
-- 6. ANTIMATTER EXPLOSION, BOMB, MAIN PROJECTILE & MICRONUKE SUB-PROJECTILE
-- ==============================================================================
local antimatter_sound = data.raw["explosion"]["nuke-explosion"]
  and table.deepcopy(data.raw["explosion"]["nuke-explosion"].sound)
  or nil

if antimatter_sound then
  antimatter_sound.aggregation = {
    max_count = 4,
    remove = true,
    count_already_playing = true
  }
end

local antimatter_bigass_explosion = {
  type = "explosion",
  name = "antimatter-bigass-explosion",
  flags = {"not-on-map"},
  hidden = true,
  subgroup = "explosions",
  animations = {
    {
      width = 324,
      height = 416,
      frame_count = 36,
      animation_speed = 0.5,
      scale = 1.8,       -- Scaled up to match the 36-tile kill radius
      shift = {0, -2.7}, -- Keeps the base anchored on the impact point
      stripes = {
        {
          filename = "__advanced-nuclear__/graphics/entity/bigass-antimatter-explosion/antimatter-bigass-explosion.png",
          width_in_frames = 6,
          height_in_frames = 3
        },
        {
          filename = "__advanced-nuclear__/graphics/entity/bigass-antimatter-explosion/antimatter-bigass-explosion-2.png",
          width_in_frames = 6,
          height_in_frames = 3
        }
      }
    }
  },
  light = {
    intensity = 2.0,
    size = 75,
    color = {r = 0.70, g = 0.15, b = 1.0}
  },
  sound = antimatter_sound
}

local antimatter_micronuke_proj = {
  type = "projectile",
  name = "antimatter-micronuke-projectile",
  flags = {"not-on-map"},
  hidden = true,
  acceleration = 0.01,
  animation = nil,
  shadow = nil,
  action = {
    type = "direct",
    action_delivery = {
      type = "instant",
      target_effects = {
        {
          type = "create-entity",
          entity_name = "antimatter-bigass-explosion"
        },
        {
          type = "create-entity",
          entity_name = "big-scorchmark-tintable",
          check_buildability = true
        },
        {
          type = "destroy-cliffs",
          radius = 24,
          explosion_at_trigger = "explosion"
        },
        {
          type = "nested-result",
          action = {
            type = "area",
            radius = 36,
            action_delivery = {
              type = "instant",
              target_effects = {
                {
                  type = "damage",
                  damage = {amount = 10000, type = "explosion"}
                }
              }
            }
          }
        }
      }
    }
  }
}

local antimatter_proj = table.deepcopy(data.raw.projectile["atomic-rocket"])
antimatter_proj.name = "antimatter-bomb-projectile"
antimatter_proj.acceleration = 0.015
antimatter_proj.action = {
  type = "direct",
  action_delivery = {
    type = "instant",
    target_effects = {
      {
        type = "create-entity",
        entity_name = "antimatter-bigass-explosion"
      },
      {
        type = "nested-result",
        action = {
          type = "area",
          radius = 36,
          action_delivery = {
            type = "instant",
            target_effects = {
              {
                type = "damage",
                damage = {amount = 10000, type = "explosion"}
              }
            }
          }
        }
      },
      {
        type = "script",
        effect_id = "antimatter-micronuke-barrage"
      }
    }
  }
}

local antimatter_bomb = table.deepcopy(data.raw.ammo["atomic-bomb"])
antimatter_bomb.name = "antimatter-bomb"
antimatter_bomb.icons = nil
antimatter_bomb.icon = "__advanced-nuclear__/graphics/icons/antimatter-bomb.png"
antimatter_bomb.icon_size = 64
antimatter_bomb.icon_mipmaps = 4
antimatter_bomb.subgroup = "ammo"
antimatter_bomb.order = data.raw.ammo["atomic-bomb"].order .. "-zz-antimatter"
antimatter_bomb.stack_size = 10
antimatter_bomb.weight = 100 * kg
antimatter_bomb.ammo_type.action.action_delivery.projectile = "antimatter-bomb-projectile"
antimatter_bomb.ammo_type.range_modifier = 3.5 
antimatter_bomb.ammo_type.action.action_delivery.starting_speed = 0.15 

-- ==============================================================================
-- REGISTER ALL NUCLEAR WEAPONS
-- ==============================================================================
data:extend({
  plut_ammo,
  plut_shell_proj,
  plut_shell,
  expl_plut_shell_proj,
  expl_plut_shell,
  thermo_rocket,
  thermo_bomb,
  thermo_artillery_item,
  antimatter_bigass_explosion,
  antimatter_micronuke_proj,
  antimatter_proj,
  antimatter_bomb
})