local util = require("util")

local sheets =
{
  ["heating-tower"] =
  {
    [140] =
    {
      land_frames = 48,
      perched_frames = 48,
      frames_per_file = 48,
      line_length = 8,
      animation_speed = 0.5000,
      start_offset = {0.0000, -1.6631},
      color = {suffix = "", width = 158, height = 300, scale = 0.5, shift = {-0.1942, -2.4722}},
      glow = {suffix = "-glow", width = 158, height = 300, scale = 0.5, shift = {-0.1942, -2.4722}},
      light = {suffix = "-light", width = 79, height = 150, scale = 1.0, shift = {-0.1942, -2.4722}},
      shadow = {suffix = "-shadow", width = 274, height = 224, scale = 0.5, shift = {1.6256, -0.3448}},
    },
  },
  ["nuclear-reactor"] =
  {
    [140] =
    {
      land_frames = 48,
      perched_frames = 48,
      frames_per_file = 48,
      line_length = 8,
      animation_speed = 0.5000,
      start_offset = {0.0000, -1.9551},
      color = {suffix = "", width = 148, height = 334, scale = 0.5, shift = {-0.1162, -2.4163}},
      glow = {suffix = "-glow", width = 148, height = 334, scale = 0.5, shift = {-0.1162, -2.4163}},
      light = {suffix = "-light", width = 74, height = 167, scale = 1.0, shift = {-0.1162, -2.4163}},
      shadow = {suffix = "-shadow", width = 272, height = 202, scale = 0.5, shift = {1.1551, -0.7240}},
    },
  },
}

-- 6x6 LFTR: Pretend to be a nuclear-reactor, nudged ~0.35 tiles North
sheets["liquid-fluoride-thorium-reactor"] = util.table.deepcopy(sheets["nuclear-reactor"])
sheets["liquid-fluoride-thorium-reactor"][140].sprite_name = "nuclear-reactor"
sheets["liquid-fluoride-thorium-reactor"][140].start_offset = {0.0000, -2.4451}
sheets["liquid-fluoride-thorium-reactor"][140].color.shift = {-0.1162, -2.7663}
sheets["liquid-fluoride-thorium-reactor"][140].glow.shift = {-0.1162, -2.7663}
sheets["liquid-fluoride-thorium-reactor"][140].light.shift = {-0.1162, -2.7663}
sheets["liquid-fluoride-thorium-reactor"][140].shadow.shift = {1.1551, -1.0740}

-- 3x3 LBTR: Pretend to be a nuclear-reactor with 3x3 vertical offsets
sheets["liquid-fluoride-burner-reactor"] = util.table.deepcopy(sheets["nuclear-reactor"])
sheets["liquid-fluoride-burner-reactor"][140].sprite_name = "nuclear-reactor"
sheets["liquid-fluoride-burner-reactor"][140].start_offset = {0.0000, -1.2500}
sheets["liquid-fluoride-burner-reactor"][140].color.shift = {-0.1162, -1.5000}
sheets["liquid-fluoride-burner-reactor"][140].glow.shift = {-0.1162, -1.5000}
sheets["liquid-fluoride-burner-reactor"][140].light.shift = {-0.1162, -1.5000}
sheets["liquid-fluoride-burner-reactor"][140].shadow.shift = {1.1551, -0.3500}

return sheets