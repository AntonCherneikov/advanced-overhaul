-- prototypes/siphoner.lua
local sheets = require("__advanced-cryogenics__.graphics.entity.floater.floater-sheets")
local variants = require("__advanced-cryogenics__.prototypes.siphoner-variants")
local smoke_animations = require("__base__.prototypes.entity.smoke-animations")

local HEIGHT = 2.1 -- How high the body floats at size 1, in tiles on screen
local DRIFT_SPEED = 0.05 -- Tiles a tick (3 a second): slower than a walking engineer
local FLEE_SPEED = 0.09 -- Shot, it makes off at this, easing back to its drift over FLEE_TIME ticks
local FLEE_TIME = 6 * 60
local LEG_SPEED = 1 -- Scales the legs' stepping
local PATH = "__advanced-cryogenics__/graphics/entity/floater/"
local SOUND_PATH = "__advanced-cryogenics__/sound/"

-- Builds sound variations from your sound/ folder (.ogg files)
local function make_sound(prefix, count, volume, zero_padded, max_per_type)
  local variations = {}
  for i = 1, count do
    local num = zero_padded and string.format("%02d", i) or tostring(i)
    variations[#variations + 1] = {
      filename = SOUND_PATH .. prefix .. "-" .. num .. ".ogg",
      volume = volume
    }
  end
  local result = {variations = variations}
  if max_per_type then
    result.aggregation = {max_count = max_per_type, remove = true, count_already_playing = true}
  end
  return result
end

local function sound_proto(name, definition)
  local result = {type = "sound", name = name}
  for key, value in pairs(definition) do
    result[key] = value
  end
  return result
end

-- Register "siphoner-puff" and "siphoner-idle" sound prototypes
local puff_sound = sound_proto("siphoner-puff", make_sound("thrust-puff", 4, 0.45, true, 3))
local IDLE = make_sound("idle", 6, 0.5, false)
local idle_sound = sound_proto("siphoner-idle", IDLE)
local emerge_sound = sound_proto("siphoner-emerge", make_sound("emerge", 3, 0.8, true, 2))

local function layer(kind, variant, extra)
  local size, first = variant.size, variant.first
  local sheet = sheets[kind]
  local filenames = {}
  for d = 0, sheets.directions - 1 do
    filenames[#filenames + 1] = PATH .. "floater-" .. d .. sheet.suffix .. ".png"
  end
  local sequence = {}
  for i = 0, sheets.frames - 1 do
    sequence[#sequence + 1] = (first + i) % sheets.frames + 1
  end
  local result =
  {
    filenames = filenames,
    lines_per_file = sheets.frames / sheets.line_length,
    line_length = sheets.line_length,
    width = sheet.width,
    height = sheet.height,
    scale = sheet.scale * size,
    frame_count = sheets.frames,
    frame_sequence = sequence,
    direction_count = sheets.directions,
    animation_speed = variants.animation_speed(variant),
    shift = {(sheet.shift[1] - (kind == "shadow" and HEIGHT or 0)) * size, (sheet.shift[2] + (kind == "shadow" and 0 or HEIGHT)) * size},
    usage = "enemy",
  }
  for key, value in pairs(extra or {}) do
    result[key] = value
  end
  return result
end

local leg =
{
  type = "spider-leg",
  name = "siphoner-leg",
  hidden = true,
  localised_name = {"entity-name.siphoner"},
  icon = PATH .. "floater-icon.png",
  flags = {"not-repairable", "not-on-map"},
  collision_box = {{-0.05, -0.05}, {0.05, 0.05}},
  selection_box = {{-0.1, -0.1}, {0.1, 0.1}},
  selectable_in_game = false,
  collision_mask = {layers = {}}, -- It flies: its "feet" can stand on anything.
  max_health = 100,
  target_position_randomisation_distance = 0.25,
  minimal_step_size = 1,
  stretch_force_scalar = 0.001, -- They barely pull (it must be above 0): the torso sets the pace.
  knee_height = 1,
  knee_distance_factor = 0.5,
  initial_movement_speed = 0.06 * LEG_SPEED,
  movement_acceleration = 0.03 * LEG_SPEED,
  base_position_selection_distance = 3,
  movement_based_position_selection_distance = 2,
  walking_sound_volume_modifier = 0,
}

local drift =
{
  type = "sticker",
  name = "siphoner-drift",
  hidden = true,
  flags = {"not-on-map"},
  duration_in_ticks = 60 * 60 * 60 * 24 * 365,
  target_movement_max = DRIFT_SPEED,
}

local flee =
{
  type = "sticker",
  name = "siphoner-flee",
  hidden = true,
  flags = {"not-on-map"},
  duration_in_ticks = FLEE_TIME,
  target_movement_max_from = FLEE_SPEED,
  target_movement_max_to = DRIFT_SPEED,
}

local puff = smoke_animations.trivial_smoke
{
  name = "siphoner-puff",
  color = {0.48, 0.58, 0.66, 0.55},
  duration = 120,
  fade_in_duration = 3,
  fade_away_duration = 90,
  spread_duration = 120,
  start_scale = 0.3,
  end_scale = 1.1,
  affected_by_wind = false,
}

local leg_ground = {{0, -2}, {1.75, 1}, {-1.75, 1}}

-- Notice puff_sound and idle_sound are included in the prototypes list here!
local prototypes = {leg, drift, flee, puff, puff_sound, idle_sound}
for k = 1, variants.count do
  local variant = variants.get(k)
  local size = variant.size
  local legs = {}
  for i, ground in pairs(leg_ground) do
    legs[i] = {leg = "siphoner-leg", mount_position = {0, 0}, ground_position = {ground[1] * size, ground[2] * size},
               walking_group = i}
  end
  prototypes[#prototypes + 1] =
  {
    type = "spider-unit",
    name = variant.name,
    localised_name = {"entity-name.siphoner"},
    localised_description = {"entity-description.siphoner"},
    icon = PATH .. "floater-icon.png",
    flags = {"placeable-player", "placeable-enemy", "placeable-off-grid", "breaths-air", "not-repairable"},
    is_military_target = true,
    hidden_in_factoriopedia = k > 1,
    factoriopedia_alternative = k > 1 and "siphoner" or nil,
    subgroup = "enemies",
    order = "ofenhocker-siphoner-" .. string.format("%02d", k),
	max_health = 4200,
    healing_per_tick = 4200 / 60 / 60,
    corpse = {"siphoner-corpse", "siphoner-corpse-sinking"},
    dying_explosion = "siphoner-death",
	resistances =
    {
      {type = "physical", decrease = 25, percent = 60},
      {type = "laser",    decrease = 60, percent = 95},
      {type = "electric", percent = 65},
      {type = "explosion", decrease = 25, percent = 70},
      {type = "fire",     percent = -25},
      {type = "impact",   decrease = 50, percent = 75}
    },
    collision_box = {{-0.6 * size, -0.6 * size}, {0.6 * size, 0.6 * size}},
    selection_box = {{-0.85 * size, -1.0 * size}, {0.85 * size, 0.9 * size}},
    sticker_box = {{-0.6 * size, -0.8 * size}, {0.6 * size, 0.6 * size}},
    drawing_box_vertical_extension = 3 * size,
    height = HEIGHT * size,
    torso_bob_speed = 0,
    torso_rotation_speed = 0.08,
    graphics_set =
    {
      render_layer = "air-object",
      base_render_layer = "object",
      animation =
      {
        layers =
        {
          layer("color", variant),
          layer("glow", variant, {draw_as_glow = true, blend_mode = "additive"}),
          layer("light", variant, {draw_as_light = true}),
        }
      },
      base_animation = layer("base", variant),
      shadow_animation = layer("shadow", variant, {draw_as_shadow = true}),
    },
    spider_engine = {walking_group_overlap = 0.5, legs = legs},
    attack_parameters =
    {
      type = "projectile",
      range = 0.5,
      cooldown = 600,
      ammo_category = "melee",
      ammo_type = {action = {type = "direct", action_delivery = {type = "instant"}}},
    },
    vision_distance = 10,
    distraction_cooldown = 30,
    ai_settings = {destroy_when_commands_fail = false, allow_try_return_to_spawner = false, size_in_group = 2},
    working_sound =
    {
      sound = IDLE,
      probability = 1 / (10 * 60),
      max_sounds_per_prototype = 2,
    },
    damaged_trigger_effect =
    {
      {type = "play-sound", sound = make_sound("hurt", 2, 0.7, false, 1)},
    },
    created_effect =
    {
      type = "direct",
      action_delivery =
      {
        type = "instant",
        target_effects =
        {
          {type = "create-sticker", sticker = "siphoner-drift", show_in_tooltip = false},
          {type = "script", effect_id = "siphoner-created"},
        }
      }
    },
  }
end

data:extend(prototypes)