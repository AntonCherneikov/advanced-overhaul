-- Written by tools/render_sprites.py floater: the floater's torso sheets, a file per direction (north first,
-- clockwise) and layer. color, glow and light are the upper body (the bell and what hangs from its rim), base the
-- lower (the arms, web and claws), drawn under the upper where entities in front of it hide it. Shifts are in
-- tiles from the point under the creature (prototypes/floater.lua raises them to the torso's height).
return
{
  frames = 48,
  directions = 32,
  line_length = 8,
  animation_speed = 0.5000, -- Frames per tick: the loop is 1.60 s.
  color = {suffix = "", width = 136, height = 128, scale = 0.5, shift = {0.0000, -2.0288}},
  base = {suffix = "-base", width = 168, height = 202, scale = 0.5, shift = {0.0000, -0.8256}},
  glow = {suffix = "-glow", width = 136, height = 128, scale = 0.5, shift = {0.0000, -2.0288}},
  light = {suffix = "-light", width = 80, height = 78, scale = 1.0, shift = {0.0000, -2.1538}},
  shadow = {suffix = "-shadow", width = 290, height = 120, scale = 0.5, shift = {1.2006, 0.0000}},
  -- Where its jets puff gas, on frame puff_frame of the loop: floater units at size 1 from the point under the
  -- creature, +y ahead of it and +z up (a point shows (y + z) / sqrt(2) tiles up the screen, by the size).
  puff_frame = 5,
  puffs = {{-0.669, -0.633, 2.843}, {0.826, -0.602, 2.793}},
}
