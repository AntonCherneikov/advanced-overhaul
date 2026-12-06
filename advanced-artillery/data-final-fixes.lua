-- ============================================================================
-- 1. CUSTOM SCALED EXPLOSION PROTOTYPES (RUN LATE TO PRESERVE EXACT SCALE)
-- ============================================================================
local function scale_vector(vec, factor)
  if type(vec) ~= "table" then return vec end
  local x = vec[1] or vec.x or 0
  local y = vec[2] or vec.y or 0
  return {x * factor, y * factor}
end

local function modify_animation_graphics(tab, new_scale, tint_color)
  if type(tab) ~= "table" then return end

  if tab.filename or tab.filenames or (tab.width and tab.height) then
    if new_scale then
      tab.scale = (tab.scale or 1) * new_scale
      if tab.shift and type(tab.shift) == "table" then
        tab.shift = scale_vector(tab.shift, new_scale)
      end
    end

    if tint_color then
      tab.tint = tint_color
      tab.apply_runtime_tint = true
      if tab.blend_mode == "additive" or tab.blend_mode == "additive-soft" then
        tab.blend_mode = "normal"
      end
    end
  end

  for key, value in pairs(tab) do
    if type(value) == "table" and key ~= "tint" and key ~= "shift" and key ~= "stripes" then
      if not (value[1] and type(value[1]) ~= "table") then
        modify_animation_graphics(value, new_scale, tint_color)
      end
    end
  end
end

local function modify_explosion_graphics(proto, new_scale, tint_color)
  if type(proto) ~= "table" then return end
  if proto.animations then
    modify_animation_graphics(proto.animations, new_scale, tint_color)
  end
end

local explosions = {}

local base_nuke_exp = data.raw["explosion"]["nuke-explosion"]
if base_nuke_exp then
  local emp_nuke = table.deepcopy(base_nuke_exp)
  emp_nuke.name = "artillery-emp-nuke-explosion"
  emp_nuke.created_effect = nil
  modify_explosion_graphics(emp_nuke, 0.5, {r = 0.2, g = 0.5, b = 0.6, a = 1.0})
  if emp_nuke.light then
    emp_nuke.light.color = {r = 0.1, g = 0.5, b = 0.7}
  end
  table.insert(explosions, emp_nuke)

  local mini_nuke = table.deepcopy(base_nuke_exp)
  mini_nuke.name = "artillery-mini-nuke-explosion"
  mini_nuke.created_effect = nil
  modify_explosion_graphics(mini_nuke, 0.66, nil)
  table.insert(explosions, mini_nuke)
end

local base_massive_exp = data.raw["explosion"]["massive-explosion"]
if base_massive_exp then
  local tungsten_exp = table.deepcopy(base_massive_exp)
  tungsten_exp.name = "tungsten-artillery-explosion"
  modify_explosion_graphics(tungsten_exp, 1.5, {r = 0.6, g = 0.5, b = 0.4, a = 1.0})
  table.insert(explosions, tungsten_exp)
end

if #explosions > 0 then
  data:extend(explosions)
end

-- ============================================================================
-- 1b. EXPANDING DUST SHOCKWAVES + ROLLING DAMAGE WAVE (EMP & MINI-NUKE, 100% C++)
-- ============================================================================
local WAVE_SCALE = 1.4 -- Moving ring puff thickness (ending unchanged)

local WAVE_TINT       = {r = 0.58, g = 0.46, b = 0.34, a = 0.80}
local WAKE_MID_TINT   = {r = 0.46, g = 0.36, b = 0.25, a = 0.48}
local WAKE_CLUMP_TINT = {r = 0.34, g = 0.26, b = 0.18, a = 0.62}
local WAKE_WISP_TINT  = {r = 0.60, g = 0.50, b = 0.38, a = 0.32}

local SHOCKWAVE_TARGETS = {
  ["emp-artillery-projectile"] = {
    id = "emp",
    radius = 24,
    speed = 0.45,
    count = 128,
    gust_count = 42,
    gust_dist_dev = 8,
    damage = 2000,
    damage_steps = 5,
    damage_type = "explosion"
  },
  ["tactical-nuclear-artillery-projectile"] = {
    id = "nuclear",
    radius = 15,
    speed = 0.45,
    count = 80,
    gust_count = 26,
    gust_dist_dev = 5,
    damage = 2000,
    damage_steps = 5,
    damage_type = "explosion"
  },
  ["napalm-artillery-projectile"] = {
    id = "napalm",
    radius = 18,
    speed = 0.45,
    count = 96,
    gust_count = 30,
    gust_dist_dev = 6,
    damage = 1000,
    damage_steps = 5,
    damage_type = "fire"
  }
}

local function prepare_wavelet_animation(tab, scale_mult, tint_color)
  if type(tab) ~= "table" then return end
  if tab.filename or tab.filenames or (tab.width and tab.height) then
    if scale_mult and scale_mult ~= 1 then
      tab.scale = (tab.scale or 1) * scale_mult
      if tab.shift and type(tab.shift) == "table" then
        tab.shift = scale_vector(tab.shift, scale_mult)
      end
    end
    if tint_color then
      tab.tint = tint_color
      tab.apply_runtime_tint = false
      if tab.blend_mode == "additive" or tab.blend_mode == "additive-soft" then
        tab.blend_mode = "normal"
      end
    end
  end
  for key, value in pairs(tab) do
    if type(value) == "table" and key ~= "tint" and key ~= "shift" and key ~= "stripes" then
      if not (value[1] and type(value[1]) ~= "table") then
        prepare_wavelet_animation(value, scale_mult, tint_color)
      end
    end
  end
end

local function clear_animation_tints(tab)
  if type(tab) ~= "table" then return end
  if tab.filename or tab.filenames or (tab.width and tab.height) then
    tab.tint = nil
    tab.apply_runtime_tint = false
    if tab.blend_mode == "additive" or tab.blend_mode == "additive-soft" then
      tab.blend_mode = "normal"
    end
  end
  for key, value in pairs(tab) do
    if type(value) == "table" and key ~= "stripes" then
      if not (value[1] and type(value[1]) ~= "table") then
        clear_animation_tints(value)
      end
    end
  end
end

local function find_demolisher_cloud_base()
  local smokes = data.raw["smoke-with-trigger"]
  if not smokes then return nil end

  local fallback_ash = nil
  for name, proto in pairs(smokes) do
    if string.find(name, "demolisher", 1, true) and string.find(name, "ash", 1, true) then
      if string.find(name, "small", 1, true) or string.find(name, "visual", 1, true) then
        return proto
      end
      fallback_ash = fallback_ash or proto
    elseif string.find(name, "ash%-cloud") then
      fallback_ash = fallback_ash or proto
    end
  end

  if fallback_ash then return fallback_ash end
  return smokes["poison-cloud-visual-dummy"] or smokes["poison-cloud"]
end

local function make_wake_smoke(base, name, color, duration, fade_away, start_scale, end_scale, slow_down)
  local s = table.deepcopy(base)
  s.name = name
  s.color = color
  s.affected_by_wind = true
  s.show_when_smoke_off = true
  s.duration = duration
  s.fade_in_duration = 8
  s.fade_away_duration = fade_away
  s.spread_duration = math.floor(duration * 0.6)
  s.start_scale = start_scale
  s.end_scale = end_scale
  s.movement_slow_down_factor = slow_down
  if s.animation then clear_animation_tints(s.animation) end
  return s
end

local shockwave_prototypes = {}
local base_cloud = find_demolisher_cloud_base()

if base_cloud then
  local source_anim = base_cloud.animation or (base_cloud.animations and base_cloud.animations[1])
  if source_anim and source_anim[1] then
    source_anim = source_anim[1]
  end

  if source_anim then
    local fade_scale = (base_cloud.end_scale or 1) * 0.85

    local ring_smoke_config = nil
    local gust_smoke_config = nil
    local base_wake = data.raw["trivial-smoke"]
      and (data.raw["trivial-smoke"]["light-smoke"] or data.raw["trivial-smoke"]["smoke-fast"])
    if base_wake then
      table.insert(shockwave_prototypes, make_wake_smoke(
        base_wake, "artillery-shockwave-wake-mid", WAKE_MID_TINT, 75, 50, 0.55, 1.65, 0.94
      ))
      table.insert(shockwave_prototypes, make_wake_smoke(
        base_wake, "artillery-shockwave-wake-clump", WAKE_CLUMP_TINT, 115, 75, 0.90, 2.35, 0.91
      ))
      table.insert(shockwave_prototypes, make_wake_smoke(
        base_wake, "artillery-shockwave-wake-wisp", WAKE_WISP_TINT, 48, 32, 0.35, 1.15, 0.96
      ))

      ring_smoke_config = {
        {
          name = "artillery-shockwave-wake-mid",
          deviation = {2.6, 2.6},
          frequency = 0.045,
          position = {0, 0},
          starting_frame = 10,
          starting_frame_deviation = 20,
          starting_frame_speed_deviation = 0.15,
          starting_vertical_speed = 0.008,
          starting_vertical_speed_deviation = 0.025
        },
        {
          name = "artillery-shockwave-wake-wisp",
          deviation = {3.4, 3.4},
          frequency = 0.035,
          position = {0, 0},
          starting_frame = 10,
          starting_frame_deviation = 20,
          starting_frame_speed_deviation = 0.20,
          starting_vertical_speed = 0.014,
          starting_vertical_speed_deviation = 0.035
        }
      }

      gust_smoke_config = {
        {
          name = "artillery-shockwave-wake-clump",
          deviation = {4.0, 4.0},
          frequency = 0.18,
          position = {0, 0},
          starting_frame = 10,
          starting_frame_deviation = 20,
          starting_frame_speed_deviation = 0.15,
          starting_vertical_speed = 0.005,
          starting_vertical_speed_deviation = 0.02
        },
        {
          name = "artillery-shockwave-wake-wisp",
          deviation = {3.2, 3.2},
          frequency = 0.12,
          position = {0, 0},
          starting_frame = 10,
          starting_frame_deviation = 20,
          starting_vertical_speed = 0.015,
          starting_vertical_speed_deviation = 0.03
        }
      }
    end

    local dust_fade = table.deepcopy(base_cloud)
    dust_fade.name = "artillery-shockwave-fade"
    dust_fade.flags = {"not-on-map"}
    dust_fade.hidden = true
    dust_fade.action = nil
    dust_fade.created_effect = nil
    dust_fade.working_sound = nil
    dust_fade.sound = nil
    dust_fade.affected_by_wind = false
    dust_fade.show_when_smoke_off = true
    dust_fade.cyclic = true
    dust_fade.duration = 35
    dust_fade.fade_in_duration = 1
    dust_fade.fade_away_duration = 30
    dust_fade.spread_duration = 20
    dust_fade.start_scale = fade_scale
    dust_fade.end_scale = fade_scale * 1.25
    if WAVE_TINT then
      dust_fade.color = WAVE_TINT
      if dust_fade.animation then clear_animation_tints(dust_fade.animation) end
      if dust_fade.animations then clear_animation_tints(dust_fade.animations) end
    end

    local wavelet_anim = table.deepcopy(source_anim)
    prepare_wavelet_animation(wavelet_anim, fade_scale * WAVE_SCALE, WAVE_TINT)

    local dust_wavelet = {
      type = "projectile",
      name = "artillery-shockwave-wavelet",
      flags = {"not-on-map"},
      hidden = true,
      acceleration = 0,
      rotatable = false,
      animation = wavelet_anim,
      smoke = ring_smoke_config,
      action = {
        type = "direct",
        action_delivery = {
          type = "instant",
          target_effects = {
            {
              type = "create-entity",
              entity_name = "artillery-shockwave-fade"
            }
          }
        }
      }
    }

    table.insert(shockwave_prototypes, dust_fade)
    table.insert(shockwave_prototypes, dust_wavelet)

    if gust_smoke_config then
      table.insert(shockwave_prototypes, {
        type = "projectile",
        name = "artillery-shockwave-gust",
        flags = {"not-on-map"},
        hidden = true,
        acceleration = 0,
        animation = nil,
        shadow = nil,
        smoke = gust_smoke_config
      })
    end

    for proj_name, cfg in pairs(SHOCKWAVE_TARGETS) do
      local proj = data.raw["artillery-projectile"][proj_name]
      local effects = proj and proj.action and proj.action.action_delivery
        and proj.action.action_delivery.target_effects

      if effects then
        local layers = {
          {speed = cfg.speed,        dist_dev = 1.5},
          {speed = cfg.speed * 0.87, dist_dev = 2.0}
        }

        for _, layer in ipairs(layers) do
          table.insert(effects, {
            type = "nested-result",
            action = {
              type = "cluster",
              cluster_count = cfg.count,
              distance = cfg.radius,
              distance_deviation = layer.dist_dev,
              action_delivery = {
                type = "projectile",
                projectile = "artillery-shockwave-wavelet",
                starting_speed = layer.speed,
                starting_speed_deviation = 0.04
              }
            }
          })
        end

        if gust_smoke_config then
          table.insert(effects, {
            type = "nested-result",
            action = {
              type = "cluster",
              cluster_count = cfg.gust_count,
              distance = cfg.radius * 0.78,
              distance_deviation = cfg.gust_dist_dev,
              action_delivery = {
                type = "projectile",
                projectile = "artillery-shockwave-gust",
                starting_speed = cfg.speed * 0.65,
                starting_speed_deviation = 0.16
              }
            }
          })
        end

        if cfg.damage and cfg.damage > 0 then
          local steps = cfg.damage_steps or 5
          local step_damage = cfg.damage / steps
          local total_ticks = cfg.radius / cfg.speed

          for s = 1, steps do
            local trig_name = cfg.id .. "-shockwave-damage-" .. s
            local step_delay = math.max(1, math.floor((total_ticks * s / steps) + 0.5))
            local step_radius = cfg.radius * (s / steps)

            table.insert(shockwave_prototypes, {
              type = "delayed-active-trigger",
              name = trig_name,
              delay = step_delay,
              cancel_when_source_is_destroyed = false,
              action = {
                type = "area",
                radius = step_radius,
                action_delivery = {
                  type = "instant",
                  target_effects = {
                    {
                      type = "damage",
                      damage = {amount = step_damage, type = cfg.damage_type or "explosion"}
                    }
                  }
                }
              }
            })

            table.insert(effects, {
              type = "nested-result",
              action = {
                type = "direct",
                action_delivery = {
                  type = "delayed",
                  delayed_trigger = trig_name
                }
              }
            })
          end
        end
      end
    end

    if #shockwave_prototypes > 0 then
      data:extend(shockwave_prototypes)
    end
  end
end

-- ============================================================================
-- 2. BITER SPAWNER & WORM 300% HEALTH BUFF (CATCHES MODDED ENEMIES TOO)
-- ============================================================================
for _, spawner in pairs(data.raw["unit-spawner"]) do
  if spawner.max_health then
    spawner.max_health = spawner.max_health * 3
  end
end

for _, turret in pairs(data.raw["turret"]) do
  if string.find(turret.name, "worm") and turret.max_health then
    turret.max_health = turret.max_health * 3
  end
end

-- ============================================================================
-- 3. CROSS-MOD COMPATIBILITY: ADVANCED AGRICULTURE
-- ============================================================================
if mods["advanced-agriculture"] then
  local plague_recipe = data.raw.recipe["plague-artillery-shell"]
  if plague_recipe and plague_recipe.ingredients then
    for i = #plague_recipe.ingredients, 1, -1 do
      local ingredient = plague_recipe.ingredients[i]
      local ingredient_name = ingredient.name or ingredient[1]
      if ingredient_name == "biter-egg" then
        table.remove(plague_recipe.ingredients, i)
      end
    end
    table.insert(plague_recipe.ingredients, {type = "item", name = "biomass-container", amount = 2})
  end
end

-- ============================================================================
-- 4. CROSS-MOD COMPATIBILITY: ADVANCED NUCLEAR (URANIUM FUEL PELLETS)
-- ============================================================================
if mods["advanced-nuclear"] then
  local target_shells = {"nuclear-artillery-shell", "emp-artillery-shell"}

  for _, shell_name in ipairs(target_shells) do
    local recipe = data.raw.recipe[shell_name]
    if recipe and recipe.ingredients then
      local swapped = false
      for i, ingredient in ipairs(recipe.ingredients) do
        local item_name = ingredient.name or ingredient[1]
        if item_name == "uranium-235" or item_name == "uranium-ore" then
          recipe.ingredients[i] = {type = "item", name = "uranium-fuel-pellet", amount = 2}
          swapped = true
          break
        end
      end

      if not swapped then
        table.insert(recipe.ingredients, {type = "item", name = "uranium-fuel-pellet", amount = 2})
      end
    end
  end
end