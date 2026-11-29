-- ============================================================================
-- 1. ENSURE CUSTOM RAILGUN DAMAGE TYPE EXISTS
-- ============================================================================
if not data.raw["damage-type"]["railgun-piercing"] then
  data:extend({{ type = "damage-type", name = "railgun-piercing" }})
end

-- ============================================================================
-- 2. SET MINIMUM FIRING DISTANCE ON RAILGUN TURRET (18 TILES)
-- ============================================================================
local railgun_turret = data.raw["ammo-turret"]["railgun-turret"]
if railgun_turret and railgun_turret.attack_parameters then
  railgun_turret.attack_parameters.min_range = 18
end

-- ============================================================================
-- 3. CREATE RAILGUN-SAFE ANTIMATTER EXPLOSION & MICRONUKE SUB-PROJECTILE
-- ============================================================================
local am_explosion_name = "big-artillery-explosion" -- Safe fallback if advanced-nuclear isn't loaded

if data.raw["explosion"]["antimatter-bigass-explosion"] then
  local am_railgun_exp = table.deepcopy(data.raw["explosion"]["antimatter-bigass-explosion"])
  am_railgun_exp.name = "antimatter-railgun-explosion"

  -- Scale down slightly from the 36-tile bomb sprite (1.8 -> 1.0) for railgun impacts
  if am_railgun_exp.animations then
    for _, anim in ipairs(am_railgun_exp.animations) do
      anim.scale = 1.0
      anim.shift = {0, -1.5}
    end
  end

  if am_railgun_exp.light then
    am_railgun_exp.light.size = 45
  end

  data:extend({am_railgun_exp})
  am_explosion_name = "antimatter-railgun-explosion"
end

data:extend({
  {
    type = "projectile",
    name = "antimatter-railgun-micronuke-projectile",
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
            entity_name = am_explosion_name
          },
          {
            type = "nested-result",
            action = {
              type = "area",
              radius = 12,
              force = "not-friend",
              action_delivery = {
                type = "instant",
                target_effects = {
                  {
                    type = "damage",
                    damage = {amount = 6000, type = "railgun-piercing"}
                  }
                }
              }
            }
          }
        }
      }
    }
  }
})

-- ============================================================================
-- 4. SYNC & INJECT IMPACT EFFECTS FOR NUCLEAR AND ANTIMATTER RAILGUN AMMO
-- ============================================================================
local base_ammo = data.raw["ammo"]["railgun-ammo"]
local nuke_ammo = data.raw["ammo"]["nuclear-railgun-ammo"]
local am_ammo   = data.raw["ammo"]["antimatter-railgun-ammo"]

-- Ensure base railgun-ammo ignores friendly structures along its line
if base_ammo and base_ammo.ammo_type and base_ammo.ammo_type.action then
  local base_actions = base_ammo.ammo_type.action
  if base_actions.type then base_actions = {base_actions} end
  for _, act in pairs(base_actions) do
    if act.type == "line" then
      act.force = "not-friend"
    end
  end
end

local function inject_railgun_effects(ammo_proto, effects_to_add)
  if not ammo_proto then return end

  -- Sync ammo_type from railgun-ammo in case data-updates.lua modified range/actions
  if base_ammo and base_ammo.ammo_type then
    ammo_proto.ammo_type = table.deepcopy(base_ammo.ammo_type)
  end

  if not (ammo_proto.ammo_type and ammo_proto.ammo_type.action) then return end

  local actions = ammo_proto.ammo_type.action
  if actions.type then actions = {actions} end

  for _, act in pairs(actions) do
    if act.type == "line" then
      act.range = 60
      act.force = "not-friend"
    end

    if act.action_delivery then
      local deliveries = act.action_delivery
      if deliveries.type then deliveries = {deliveries} end

      for _, delivery in pairs(deliveries) do
        if delivery.type == "line" then
          delivery.range = 60
        end
        delivery.target_effects = delivery.target_effects or {}
        if delivery.target_effects.type then
          delivery.target_effects = {delivery.target_effects}
        end
        for _, eff in ipairs(effects_to_add) do
          table.insert(delivery.target_effects, table.deepcopy(eff))
        end
      end
    end
  end
end

-- A. Nuclear Railgun Ammo (Dusty Asteroid-Grey 6-tile AoE)
inject_railgun_effects(nuke_ammo, {
  {
    type = "create-entity",
    entity_name = "big-artillery-explosion"
  },
  {
    type = "nested-result",
    action = {
      type = "area",
      radius = 6,
      force = "not-friend",
      action_delivery = {
        type = "instant",
        target_effects = {
          {
            type = "damage",
            damage = {amount = 2000, type = "railgun-piercing"}
          },
          {
            type = "create-trivial-smoke",
            smoke_name = "artillery-smoke",
            repeat_count = 15,
            offset_deviation = {{-2, -2}, {2, 2}},
            speed_from_center = 0.08
          }
        }
      }
    }
  }
})

-- B. Antimatter Railgun Ammo (Purple Antimatter Blast + 16-tile AoE + Rolling Ripple)
inject_railgun_effects(am_ammo, {
  {
    type = "create-entity",
    entity_name = am_explosion_name
  },
  {
    type = "nested-result",
    action = {
      type = "area",
      radius = 16,
      force = "not-friend",
      action_delivery = {
        type = "instant",
        target_effects = {
          {
            type = "damage",
            damage = {amount = 10000, type = "railgun-piercing"}
          }
        }
      }
    }
  },
  {
    type = "script",
    effect_id = "antimatter-railgun-barrage"
  }
})

-- ============================================================================
-- 5. ISOLATE RAILGUN DAMAGE TO PREVENT FRIENDLY FIRE
-- ============================================================================
local function isolate_railgun_damage(tab)
  if type(tab) ~= "table" then return end
  for _, v in pairs(tab) do
    if type(v) == "table" then
      if v.type == "damage" and v.damage and type(v.damage) == "table" then
        v.damage.type = "railgun-piercing"
      end
      isolate_railgun_damage(v)
    end
  end
end

local railgun_prototypes = {
  data.raw["ammo"]["railgun-ammo"],
  data.raw["ammo"]["nuclear-railgun-ammo"],
  data.raw["ammo"]["antimatter-railgun-ammo"],
  data.raw["projectile"]["antimatter-railgun-micronuke-projectile"],
  data.raw["beam"]["railgun-beam"],
  data.raw["explosion"]["railgun-beam"],
  data.raw["projectile"]["railgun-projectile"],
  data.raw["ammo-turret"]["railgun-turret"]
}

for _, prototype in pairs(railgun_prototypes) do
  isolate_railgun_damage(prototype)
end

-- ============================================================================
-- 6. GLOBAL TURRET & PLATFORM IMMUNITY TO RAILGUN FRIENDLY FIRE
-- ============================================================================
local turret_classes = {
  "ammo-turret",
  "electric-turret",
  "fluid-turret",
  "artillery-turret",
  "transport-belt",
  "asteroid-collector",
  "loader-1x1",
  "inserter",
  "roboport",
  "wall"
}

for _, class in pairs(turret_classes) do
  if data.raw[class] then
    for _, turret in pairs(data.raw[class]) do
      turret.resistances = turret.resistances or {}
      table.insert(turret.resistances, {
        type = "railgun-piercing",
        percent = 100
      })
    end
  end
end