-- Written by tools/render_sprites.py floater-emerge: the floater emerging from the ocean (frames, in files of
-- frames_per_file), facing south, drawn at the unit's position. Sizes, shifts and offsets are at the floater's size 1
-- (prototypes/floater-emerge.lua scales them). Its frame f is the cruise loop's frame f mod loop_frames, so it
-- ends on the cruise loop. Where things break the water (frames and offsets from the unit's position, tiles):
-- breach, the bell; crown, its underside; tips, each arm's tip ({frame, x, y}, in frame order), for the game's
-- splashes.
return
{
  frames = 144,
  loop_frames = 48,
  frames_per_file = 48,
  line_length = 8,
  animation_speed = 0.5000, -- Frames per tick at size 1.
  breach = {frame = 24, offset = {0.1674, -0.4339}},
  crown = {frame = 44, offset = {0.0696, -0.2298}},
  tips = {{79, -0.2319, -0.4500}, {79, -0.1341, -0.1902}, {82, -0.0732, 0.2317}, {82, 0.0967, -0.1878}, {83, -0.1022, 0.2053}, {83, -0.4514, -0.2929}, {86, 0.5817, -0.2131}, {88, -0.4487, -0.2353}},
  color = {suffix = "", width = 334, height = 362, scale = 0.5, shift = {0.0000, -0.7944}},
  glow = {suffix = "-glow", width = 334, height = 362, scale = 0.5, shift = {0.0000, -0.7944}},
  light = {suffix = "-light", width = 167, height = 181, scale = 1.0, shift = {0.0000, -0.7944}},
  shadow = {suffix = "-shadow", width = 274, height = 118, scale = 0.5, shift = {1.3569, -0.0469}},
}
