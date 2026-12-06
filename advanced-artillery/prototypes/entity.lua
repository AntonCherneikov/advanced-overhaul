-- ============================================================================
-- 1. NAPALM FIRE (CONSOLIDATED LIFETIME & SMOKE TUNING)
-- ============================================================================
local base_fire = data.raw["fire"]["fire-flame"]
if base_fire then
  local napalm = table.deepcopy(base_fire)
  napalm.name = "napalm-fire"
  napalm.damage_per_tick = {amount = 15, type = "fire"}

  local lifetime_multiplier = 27
  if napalm.maximum_life_ticks then
    napalm.maximum_life_ticks = napalm.maximum_life_ticks * lifetime_multiplier
  end
  if napalm.initial_lifetime then
    napalm.initial_lifetime = napalm.initial_lifetime * lifetime_multiplier
  end
  if napalm.fade_out_duration then
    napalm.fade_out_duration = napalm.fade_out_duration * lifetime_multiplier
  end

  if napalm.smoke then
    for _, sm in pairs(napalm.smoke) do
      sm.frequency = (sm.frequency or 1) * 3
      if sm.deviation then
        local dx = sm.deviation[1] or sm.deviation.x or 0
        local dy = sm.deviation[2] or sm.deviation.y or 0
        sm.deviation = {dx * 2, dy * 2}
      end
    end
  end

  data:extend({napalm})
end

-- ============================================================================
-- 2. ARTILLERY PROJECTILES (NATIVE C++ SPLASH DAMAGE WHERE POSSIBLE)
-- Note: Custom scaled explosions (artillery-emp-nuke-explosion,
-- artillery-mini-nuke-explosion, tungsten-artillery-explosion) and the
-- 100-tile EMP shockwave rings are created in data-final-fixes.lua.
-- ============================================================================
local function area_damage_effect(radius, amount, damage_type)
  return {
    type = "nested-result",
    action = {
      type = "area",
      radius = radius,
      action_delivery = {
        type = "instant",
        target_effects = {
          {type = "damage", damage = {amount = amount, type = damage_type}}
        }
      }
    }
  }
end

local function make_artillery_projectile(name, target_effects)
  local proj = table.deepcopy(data.raw["artillery-projectile"]["artillery-projectile"])
  proj.name = name .. "-artillery-projectile"
  proj.action = {
    type = "direct",
    action_delivery = {
      type = "instant",
      target_effects = target_effects
    }
  }
  return proj
end

data:extend({
  -- Tungsten: 100% native C++ (zero Lua overhead on impact)
  make_artillery_projectile("tungsten", {
    {type = "damage", damage = {amount = 10000, type = "physical"}},
    {type = "create-entity", entity_name = "tungsten-artillery-explosion"},
    area_damage_effect(6, 50000, "physical")
  }),

  -- Cluster: C++ blast + Lua submunition fan-out
  make_artillery_projectile("cluster", {
    {type = "script", effect_id = "cluster_artillery"},
    {type = "damage", damage = {amount = 10000, type = "physical"}},
    {type = "create-entity", entity_name = "big-artillery-explosion"},
    area_damage_effect(15, 2500, "physical")
  }),

  -- Chemical: C++ direct acid + Lua nest bonus & poison clouds/DoTs
  make_artillery_projectile("chemical", {
    {type = "script", effect_id = "chemical_artillery"},
    {type = "damage", damage = {amount = 10000, type = "physical"}},
    area_damage_effect(2, 10000, "acid")
  }),

  -- EMP: C++ electric mini-nuke + expanding cyan shockwave + Lua blackout/drain
  make_artillery_projectile("emp", {
    {type = "script", effect_id = "emp_artillery"},
    {type = "damage", damage = {amount = 10000, type = "electric"}},
    {type = "create-entity", entity_name = "big-artillery-explosion"},
    {type = "create-entity", entity_name = "artillery-emp-nuke-explosion"},
    area_damage_effect(5, 7500, "explosion"),
    area_damage_effect(15, 500, "explosion")
  }),

  -- Plague: C++ direct acid + Lua nest bonus, plague clouds & force conversion
  make_artillery_projectile("plague", {
    {type = "script", effect_id = "plague_artillery"},
    {type = "damage", damage = {amount = 10000, type = "physical"}},
    area_damage_effect(2, 10000, "acid")
  }),

  -- Napalm: C++ fire blast + Lua jittered napalm fire field
  make_artillery_projectile("napalm", {
    {type = "script", effect_id = "napalm_artillery"},
    {type = "damage", damage = {amount = 10000, type = "physical"}},
    {type = "create-entity", entity_name = "big-artillery-explosion"},
    area_damage_effect(2, 10000, "fire"),
    area_damage_effect(15, 300, "fire")
  }),

  -- Nuclear: 100% native C++ tactical mini-nuke (renamed to avoid Mushroom Cloud hijack)
  make_artillery_projectile("tactical-nuclear", {
    {type = "damage", damage = {amount = 10000, type = "explosion"}},
    {type = "create-entity", entity_name = "big-artillery-explosion"},
    {type = "create-entity", entity_name = "artillery-mini-nuke-explosion"},
    area_damage_effect(8, 15000, "explosion"),
    area_damage_effect(25, 1000, "explosion")
  })
})

-- ============================================================================
-- 3. HIDDEN EMP GRID DRAIN (C++ NATIVE POWER NETWORK SURGE SINK)
-- ============================================================================
local base_eei = data.raw["electric-energy-interface"]["electric-energy-interface"]
if base_eei then
  local emp_drain = table.deepcopy(base_eei)
  emp_drain.name = "emp-grid-drain"
  emp_drain.flags = {
    "not-on-map", "not-blueprintable", "not-deconstructable",
    "placeable-off-grid", "not-flammable", "not-in-kill-statistics"
  }
  emp_drain.hidden = true
  emp_drain.selectable_in_game = false
  emp_drain.minable = nil
  emp_drain.corpse = nil
  emp_drain.picture = nil
  emp_drain.pictures = nil
  emp_drain.animation = nil
  emp_drain.collision_mask = {layers = {}}
  emp_drain.collision_box = {{0, 0}, {0, 0}}
  emp_drain.gui_mode = "none"
  emp_drain.energy_source = {
    type = "electric",
    buffer_capacity = "50GJ",
    usage_priority = "primary-input",
    input_flow_limit = "50GW",
    output_flow_limit = "0W"
  }
  emp_drain.energy_usage = "50GW"
  emp_drain.energy_production = "0W"
  data:extend({emp_drain})
end