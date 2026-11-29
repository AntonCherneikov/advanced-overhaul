-- Written by tools/render_sprites.py floater-death: the floater dying, a file per direction (north first,
-- clockwise) and layer, from the unit's position on the ground; its last frame is the corpse. Sizes and shifts
-- are at the floater's size 1 (prototypes/floater-death.lua scales them). landing_frame: the bell hits the
-- ground.
return
{
  frames = 40,
  directions = 4,
  line_length = 8,
  animation_speed = 0.5000, -- Frames per tick at size 1.
  landing_frame = 25,
  color = {suffix = "", width = 190, height = 306, scale = 0.5, shift = {0.0000, -1.2788}},
  glow = {suffix = "-glow", width = 190, height = 306, scale = 0.5, shift = {0.0000, -1.2788}},
  light = {suffix = "-light", width = 95, height = 153, scale = 1.0, shift = {0.0000, -1.2788}},
  shadow = {suffix = "-shadow", width = 328, height = 142, scale = 0.5, shift = {1.0913, 0.0000}},
}
