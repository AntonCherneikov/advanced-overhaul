-- Written by tools/render_sprites.py floater-sink: the floater dying over water and sinking out of sight, a file
-- per direction (north first, clockwise) and layer, from the unit's position on the water's surface; its last
-- frames are empty. Sizes and shifts are at the floater's size 1 (prototypes/floater-death.lua scales them).
-- entry_frame: the bell goes into the water.
return
{
  frames = 60,
  directions = 4,
  line_length = 10,
  animation_speed = 0.5000, -- Frames per tick at size 1.
  entry_frame = 25,
  color = {suffix = "", width = 334, height = 402, scale = 0.5, shift = {0.0000, -0.5288}},
  glow = {suffix = "-glow", width = 334, height = 402, scale = 0.5, shift = {0.0000, -0.5288}},
  light = {suffix = "-light", width = 167, height = 201, scale = 1.0, shift = {0.0000, -0.5288}},
  shadow = {suffix = "-shadow", width = 312, height = 138, scale = 0.5, shift = {1.0288, 0.0000}},
}
