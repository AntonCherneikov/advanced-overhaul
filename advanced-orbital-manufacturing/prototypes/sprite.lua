local gfx_path = "__advanced-orbital-manufacturing__/graphics/entity/field-projector/"
local snd_path = "__advanced-orbital-manufacturing__/sound/field-projector/"

data:extend({
  {
    type = "sprite",
    name = "field-projector-shield-dome",
    filename = gfx_path .. "field-projector-shield.png",
    priority = "extra-high-no-scale",
    width = 1024,
    height = 1024,
    blend_mode = "additive-soft",
    flags = {"linear-magnification", "linear-minification"}
  },
  {
    type = "sprite",
    name = "field-projector-shield-impact",
    filename = gfx_path .. "field-projector-impact.png",
    priority = "extra-high-no-scale",
    width = 256,
    height = 256,
    blend_mode = "additive",
    flags = {"linear-magnification", "linear-minification"}
  },
  {
    type = "sprite",
    name = "field-projector-shield-arc",
    filename = gfx_path .. "field-projector-shield-arc.png",
    priority = "extra-high-no-scale",
    width = 1024,
    height = 1024,
    blend_mode = "additive-soft",
    flags = {"linear-magnification", "linear-minification"}
  },
  {
    type = "sprite",
    name = "planetary-field-projector-shield-arc",
    filename = "__advanced-orbital-manufacturing__/graphics/entity/planetary-field-projector/field-projector-shield-arc.png",
    priority = "extra-high-no-scale",
    width = 1024,
    height = 1024,
    blend_mode = "additive-soft",
    flags = {"linear-magnification", "linear-minification"}
  },
  {
    type = "sound",
    name = "field-projector-impact-sound",
    filename = snd_path .. "field-impact.ogg",
    volume = 1.0,
    audible_distance_modifier = 2.5,
    aggregation = {
      max_count = 5,
      remove = true,
      count_already_playing = true
    }
  },
  {
    type = "sound",
    name = "field-projector-overload-sound",
    filename = "__space-age__/sound/entity/electromagnetic-plant/electromagnetic-plant-cooldown.ogg",
    volume = 0.85,
    speed = 0.85
  },
  {
    type = "sound",
    name = "field-projector-reboot-sound",
    filename = "__space-age__/sound/entity/electromagnetic-plant/electromagnetic-plant-warmup.ogg",
    volume = 0.85,
    speed = 0.85
  },
  {
    type = "sound",
    name = "field-projector-warning-sound",
	filename = "__advanced-orbital-manufacturing__/sound/field-projector/ship-alarm.ogg",
    volume = 2.5,
    speed = 1.0,
    audible_distance_modifier = 2.5,
    aggregation = {
      max_count = 1,
      remove = true,
      count_already_playing = true
    }
  }
})