-- prototypes/siphoner-perch.lua
local perch = require("__advanced-cryogenics__.graphics.entity.floater.floater-perch-sheets")
local util = require("util")
local unperch = require("__advanced-cryogenics__.graphics.entity.floater.floater-unperch-sheets")
local variants = require("__advanced-cryogenics__.prototypes.siphoner-variants")

local PATH = "__advanced-cryogenics__/graphics/entity/floater/"
local PERCENT = math.floor(variants.size * 100 + 0.5)

local function layer(sheet, kind, files, count, extra)
  local size = variants.size
  local layout = sheet[kind]
  local filenames = {}
  for k, file in pairs(files) do
    filenames[k] = file .. layout.suffix .. ".png"
  end
  local per_file = count / #files
  local result =
  {
    filenames = filenames,
    lines_per_file = per_file / sheet.line_length,
    line_length = sheet.line_length,
    width = layout.width,
    height = layout.height,
    scale = layout.scale * size,
    shift = {layout.shift[1] * size, layout.shift[2] * size},
    frame_count = count,
    animation_speed = sheet.animation_speed / math.sqrt(size),
    usage = "enemy",
  }
  for key, value in pairs(extra or {}) do
    result[key] = value
  end
  return result
end

local function animation(name, sheet, files, count)
  return
  {
    type = "animation",
    name = name,
    layers =
    {
      layer(sheet, "color", files, count),
      layer(sheet, "glow", files, count, {draw_as_glow = true, blend_mode = "additive"}),
      layer(sheet, "light", files, count, {draw_as_light = true}),
      layer(sheet, "shadow", files, count, {draw_as_shadow = true}),
    }
  }
end

local prototypes = {}
for entity, sizes in pairs(perch) do
  local sheet = sizes[PERCENT]
  local file_entity = sheet.sprite_name or entity
  local file = PATH .. "perch-" .. file_entity .. "-" .. PERCENT
  local land = {}
  for k = 0, sheet.land_frames / sheet.frames_per_file - 1 do
    land[#land + 1] = file .. "-land-" .. k
  end
  prototypes[#prototypes + 1] = animation("siphoner-landing-" .. entity, sheet, land, sheet.land_frames)
  prototypes[#prototypes + 1] = animation("siphoner-perched-" .. entity, sheet, {file .. "-perched"}, sheet.perched_frames)
  local off = unperch[entity] and unperch[entity][PERCENT]
  if off then
    local off_file_entity = off.sprite_name or entity
    prototypes[#prototypes + 1] = animation(
      "siphoner-unperching-" .. entity,
      off,
      {PATH .. "unperch-" .. off_file_entity .. "-" .. PERCENT},
      off.frames
    )
  end
end

prototypes[#prototypes + 1] =
{
  type = "simple-entity-with-force",
  name = "siphoner-perched",
  localised_name = {"entity-name.siphoner"},
  localised_description = {"entity-description.siphoner"},
  icon = PATH .. "floater-icon.png",
  flags = {
    "placeable-neutral",
    "placeable-enemy",
    "placeable-off-grid",
    "not-on-map",
    "not-repairable",
    "not-blueprintable",
    "not-deconstructable",
    "not-flammable",
    "no-copy-paste",
    "breaths-air"
  },
  is_military_target = true,
  allow_run_time_change_of_is_military_target = false,
  hidden_in_factoriopedia = true,
	max_health = 4200,
	healing_per_tick = 4200 / 60 / 60,
	corpse = {"siphoner-corpse", "siphoner-corpse-sinking"},
	dying_explosion = "siphoner-death",
	resistances =
    {
      {type = "physical", decrease = 25, percent = 60},
      {type = "laser",    percent = 80},
      {type = "electric", percent = 65},
      {type = "explosion", decrease = 25, percent = 70},
      {type = "fire",     percent = -25},
      {type = "impact",   decrease = 50, percent = 75}
    },
  collision_box = {{-0.4, -0.4}, {0.4, 0.4}},
  collision_mask = {layers = {}},
  selection_box = {{-0.7, -0.7}, {0.7, 0.7}},
  sticker_box = {{-0.4, -0.4}, {0.4, 0.4}},
  selection_priority = 60,
  picture = util.empty_sprite(),
}

data:extend(prototypes)