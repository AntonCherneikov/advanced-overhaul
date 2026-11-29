-- prototypes/siphoner-emerge.lua
local emerge = require("__advanced-cryogenics__.graphics.entity.floater.floater-emerge-sheets")
local dive = require("__advanced-cryogenics__.graphics.entity.floater.floater-dive-sheets")
local variants = require("__advanced-cryogenics__.prototypes.siphoner-variants")
local util = require("util")

local PATH = "__advanced-cryogenics__/graphics/entity/floater/"
local SOUND_PATH = "__advanced-cryogenics__/sound/"

-- Sound builders matching prototypes/floater-effects.lua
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

-- One layer of a sheet in files (without the layer's suffix) of equal numbers of frames.
local function layer(sheet, files, kind, extra)
  local size = variants.size
  local layout = sheet[kind]
  local filenames = {}
  for k, file in pairs(files) do
    filenames[k] = file .. layout.suffix .. ".png"
  end
  local result =
  {
    filenames = filenames,
    lines_per_file = sheet.frames / #files / sheet.line_length,
    line_length = sheet.line_length,
    width = layout.width,
    height = layout.height,
    scale = layout.scale * size,
    shift = {layout.shift[1] * size, layout.shift[2] * size},
    frame_count = sheet.frames,
    animation_speed = sheet.animation_speed / math.sqrt(size),
    usage = "enemy",
  }
  for key, value in pairs(extra or {}) do
    result[key] = value
  end
  return result
end

local function animation(name, sheet, files)
  return
  {
    type = "animation",
    name = name,
    layers =
    {
      layer(sheet, files, "color"),
      layer(sheet, files, "glow", {draw_as_glow = true, blend_mode = "additive"}),
      layer(sheet, files, "light", {draw_as_light = true}),
      layer(sheet, files, "shadow", {draw_as_shadow = true}),
    }
  }
end

local emerge_files = {}
for k = 0, emerge.frames / emerge.frames_per_file - 1 do
  emerge_files[#emerge_files + 1] = PATH .. "emerge-" .. k
end

-- Water thrown up where something breaks the surface, in the tile's own colours.
local function splash(name, count, spread, speed, sound)
  local function particles(particle, share, tint)
    return
    {
      type = "create-particle",
      repeat_count = math.floor(count * share),
      repeat_count_deviation = math.floor(count * share / 3),
      particle_name = particle,
      apply_tile_tint = tint,
      offset_deviation = {{-spread, -spread * 0.7}, {spread, spread * 0.7}},
      initial_height = 0.05,
      initial_height_deviation = 0.05,
      initial_vertical_speed = speed,
      initial_vertical_speed_deviation = speed * 0.45,
      speed_from_center = speed * 0.3,
      speed_from_center_deviation = speed * 0.2,
      frame_speed = 1,
      frame_speed_deviation = 0,
      tail_length = 10,
      tail_length_deviation = 8,
      tail_width = 1,
    }
  end
  return
  {
    type = "explosion",
    name = name,
    flags = {"not-on-map"},
    hidden = true,
    animations = util.empty_sprite(),
    sound = sound,
    created_effect =
    {
      type = "direct",
      action_delivery =
      {
        type = "instant",
        target_effects =
        {
          particles("tintable-water-particle", 0.6, "primary"),
          particles("tintable-water-particle", 0.2, "secondary"),
          particles("tintable-water-lower-particle", 0.2, "primary"),
        }
      }
    }
  }
end

data:extend
{
  animation("siphoner-emerging", emerge, emerge_files),
  animation("siphoner-diving", dive, {PATH .. "dive"}),
  splash("siphoner-splash", 60, 0.55, 0.12, make_sound("emerge", 3, 0.8, true)),
  splash("siphoner-splash-in", 60, 0.55, 0.12, make_sound("splash-landing", nil, 0.8)),
  splash("siphoner-splash-small", 10, 0.15, 0.07, vanilla_sound("__base__/sound/particles/small-splash", 5, 0.5)),
}