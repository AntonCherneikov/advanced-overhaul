-- prototypes/siphoner-death.lua
local sheet = require("__advanced-cryogenics__.graphics.entity.floater.floater-death-sheets")
local sink = require("__advanced-cryogenics__.graphics.entity.floater.floater-sink-sheets")
local variants = require("__advanced-cryogenics__.prototypes.siphoner-variants")
local util = require("util")

local PATH = "__advanced-cryogenics__/graphics/entity/floater/"
local SOUND_PATH = "__advanced-cryogenics__/sound/"
local SPEED = sheet.animation_speed / math.sqrt(variants.size) -- Frames a tick, as the siphoner's own loop plays.
local CENTRE = {{-0.05, -0.05}, {0.05, 0.05}} -- The corpses' collision box: the tile under the centre decides.

-- Helpers matching prototypes/floater-effects.lua
local function make_sound(prefix, count, volume, zero_padded)
  if not count then
    return {filename = SOUND_PATH .. prefix .. ".ogg", volume = volume}
  end
  local variations = {}
  for i = 1, count do
    local num = zero_padded and string.format("%02d", i) or tostring(i)
    variations[#variations + 1] = {
      filename = SOUND_PATH .. prefix .. "-" .. num .. ".ogg",
      volume = volume
    }
  end
  return {variations = variations}
end

local function vanilla_sound(prefix, count, volume)
  local variations = {}
  for i = 1, count do
    variations[#variations + 1] = {
      filename = prefix .. "-" .. i .. ".ogg",
      volume = volume
    }
  end
  return {variations = variations}
end

local function particles(particle, count, height, speed, radius, tint_color, tile_tint)
  local result =
  {
    type = "create-particle",
    repeat_count = count,
    repeat_count_deviation = math.floor(count / 3),
    particle_name = particle,
    offset_deviation = {{-radius, -radius * 0.7}, {radius, radius * 0.7}},
    initial_height = height,
    initial_height_deviation = height * 0.5,
    initial_vertical_speed = speed,
    initial_vertical_speed_deviation = speed * 0.45,
    speed_from_center = speed * 0.4,
    speed_from_center_deviation = speed * 0.25,
    frame_speed = 1,
    frame_speed_deviation = 0,
    tail_length = 8,
    tail_length_deviation = 5,
    tail_width = 1,
  }
  if tint_color then
    result.tint = tint_color
  end
  if tile_tint then
    result.apply_tile_tint = tile_tint
  end
  return result
end

local function gel(count, speed, radius)
  -- Splashes translucent blue-cyan bioluminescent gel when killed
  return particles("tintable-water-particle", count, 1.8, speed, radius, {0.35, 0.65, 0.95, 0.85}, nil)
end

local function layer(sheet_data, name, kind, extra)
  local size = variants.size
  local layout = sheet_data[kind]
  local filenames = {}
  for d = 0, sheet_data.directions - 1 do
    filenames[#filenames + 1] = PATH .. name .. "-" .. d .. layout.suffix .. ".png"
  end
  local result =
  {
    filenames = filenames,
    lines_per_file = sheet_data.frames / sheet_data.line_length,
    line_length = sheet_data.line_length,
    width = layout.width,
    height = layout.height,
    scale = layout.scale * size,
    shift = {layout.shift[1] * size, layout.shift[2] * size},
    frame_count = sheet_data.frames,
    direction_count = sheet_data.directions,
    usage = "enemy",
  }
  for key, value in pairs(extra or {}) do
    result[key] = value
  end
  return result
end

local function animation(sheet_data, name)
  return
  {
    layers =
    {
      layer(sheet_data, name, "color"),
      layer(sheet_data, name, "glow", {draw_as_glow = true, blend_mode = "additive"}),
      layer(sheet_data, name, "light", {draw_as_light = true}),
      layer(sheet_data, name, "shadow", {draw_as_shadow = true}),
    }
  }
end

local function corpse(name, sheet_data, extra)
  local result =
  {
    type = "corpse",
    name = name,
    localised_name = {"entity-name.siphoner-corpse"},
    icon = PATH .. "floater-icon.png",
    flags = {"placeable-neutral", "placeable-off-grid", "not-on-map"},
    hidden_in_factoriopedia = true,
    subgroup = "corpses",
    selection_box = {{-1.2, -1.2}, {1.2, 1.2}},
    selectable_in_game = false,
    collision_box = CENTRE,
    dying_speed = SPEED / sheet_data.frames,
  }
  for key, value in pairs(extra) do
    result[key] = value
  end
  return result
end

data:extend
{
  corpse("siphoner-corpse", sheet,
  {
    order = "c[corpse]-d[siphoner]-a",
    collision_mask = {layers = {water_tile = true}, colliding_with_tiles_only = true},
    time_before_removed = 60 * 60 * 5,
    final_render_layer = "lower-object-above-shadow",
    animation = animation(sheet, "death"),
  }),
  corpse("siphoner-corpse-sinking", sink,
  {
    order = "c[corpse]-d[siphoner]-b",
    collision_mask = {layers = {ground_tile = true}, colliding_with_tiles_only = true},
    time_before_removed = math.ceil(sink.frames / SPEED) + 30,
    animation = animation(sink, "sink"),
  }),
  {
    type = "delayed-active-trigger",
    name = "siphoner-thud",
    delay = math.ceil(sheet.landing_frame / SPEED),
    action =
    {
      type = "direct",
      action_delivery =
      {
        type = "instant",
        target_effects =
        {
          particles("tintable-water-particle", 30, 0.05, 0.08, 1.0, nil, "primary"),
          particles("tintable-water-particle", 12, 0.05, 0.06, 1.0, nil, "secondary"),
          {type = "play-sound", sound = make_sound("splash-landing", nil, 0.8)},
        }
      }
    },
  },
  {
    type = "explosion",
    name = "siphoner-death",
    flags = {"not-on-map"},
    hidden = true,
    animations = util.empty_sprite(),
    sound = vanilla_sound("__base__/sound/particles/medium-gore", 5, 0.8),
    created_effect =
    {
      {
        type = "direct",
        action_delivery =
        {
          type = "instant",
          target_effects = {
            gel(24, 0.06, 0.6),
            {type = "play-sound", sound = make_sound("hurt", 2, 0.9)}
          }
        }
      },
      {
        type = "direct",
        action_delivery = {type = "delayed", delayed_trigger = "siphoner-thud"}
      },
    }
  },
}