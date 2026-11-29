local util = require("util")

local sheets =
{
  ["heating-tower"] =
  {
    [140] =
    {
      frames = 48,
      line_length = 8,
      animation_speed = 0.5000,
      end_offset = {-0.0094, -1.6709},
      color = {suffix = "", width = 168, height = 312, scale = 0.5, shift = {-0.2723, -2.4410}},
      glow = {suffix = "-glow", width = 168, height = 312, scale = 0.5, shift = {-0.2723, -2.4410}},
      light = {suffix = "-light", width = 84, height = 156, scale = 1.0, shift = {-0.2723, -2.4410}},
      shadow = {suffix = "-shadow", width = 286, height = 244, scale = 0.5, shift = {1.6725, -0.5010}},
    },
  },
  ["nuclear-reactor"] =
  {
    [140] =
    {
      frames = 48,
      line_length = 8,
      animation_speed = 0.5000,
      end_offset = {-0.0096, -1.9644},
      color = {suffix = "", width = 232, height = 332, scale = 0.5, shift = {-0.1162, -2.4632}},
      glow = {suffix = "-glow", width = 232, height = 332, scale = 0.5, shift = {-0.1162, -2.4632}},
      light = {suffix = "-light", width = 116, height = 166, scale = 1.0, shift = {-0.1162, -2.4632}},
      shadow = {suffix = "-shadow", width = 312, height = 216, scale = 0.5, shift = {1.0770, -0.8333}},
    },
  },
}

-- 6x6 LFTR: Pretend to be a nuclear-reactor, nudged ~0.35 tiles North
sheets["liquid-fluoride-thorium-reactor"] = util.table.deepcopy(sheets["nuclear-reactor"])
sheets["liquid-fluoride-thorium-reactor"][140].sprite_name = "nuclear-reactor"
sheets["liquid-fluoride-thorium-reactor"][140].end_offset = {-0.0096, -2.4544}
sheets["liquid-fluoride-thorium-reactor"][140].color.shift = {-0.1162, -2.8132}
sheets["liquid-fluoride-thorium-reactor"][140].glow.shift = {-0.1162, -2.8132}
sheets["liquid-fluoride-thorium-reactor"][140].light.shift = {-0.1162, -2.8132}
sheets["liquid-fluoride-thorium-reactor"][140].shadow.shift = {1.0770, -1.1833}

-- 3x3 LBTR: Pretend to be a nuclear-reactor with 3x3 vertical offsets
sheets["liquid-fluoride-burner-reactor"] = util.table.deepcopy(sheets["nuclear-reactor"])
sheets["liquid-fluoride-burner-reactor"][140].sprite_name = "nuclear-reactor"
sheets["liquid-fluoride-burner-reactor"][140].end_offset = {-0.0096, -1.2500}
sheets["liquid-fluoride-burner-reactor"][140].color.shift = {-0.1162, -1.5000}
sheets["liquid-fluoride-burner-reactor"][140].glow.shift = {-0.1162, -1.5000}
sheets["liquid-fluoride-burner-reactor"][140].light.shift = {-0.1162, -1.5000}
sheets["liquid-fluoride-burner-reactor"][140].shadow.shift = {1.0770, -0.3500}

return sheets