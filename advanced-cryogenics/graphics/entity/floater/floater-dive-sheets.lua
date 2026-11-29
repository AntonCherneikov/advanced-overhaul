-- Written by tools/render_sprites.py floater-dive: the floater diving into the ocean (frames, one file), from the
-- cruise loop facing south (its frame f < loop_frames is the cruise loop's frame f), drawn at the unit's position;
-- its last frames are empty. Sizes, shifts and offsets are at the floater's size 1 (prototypes/floater-emerge.lua
-- scales them). Where things go into the water (frames and offsets from the unit's position, tiles): entry, the
-- bell; under, its top (the water closing over it); tips, each arm's tip ({frame, x, y}, in frame order), for the
-- game's splashes.
return
{
  frames = 72,
  loop_frames = 48,
  line_length = 8,
  animation_speed = 0.5000, -- Frames per tick at size 1.
  entry = {frame = 23, offset = {0.0000, 0.3408}},
  under = {frame = 28, offset = {0.0000, 0.5681}},
  tips = {{11, -0.8018, -0.5824}, {12, 0.1856, 0.5090}, {12, 0.9342, -0.8148}, {13, 0.1391, 0.4529}, {13, -0.1589, -0.6386}, {15, 0.7306, -0.9750}, {15, -0.1234, -0.5258}, {16, 0.5697, -0.6661}},
  color = {suffix = "", width = 334, height = 418, scale = 0.5, shift = {0.0000, -0.3725}},
  glow = {suffix = "-glow", width = 334, height = 418, scale = 0.5, shift = {0.0000, -0.3725}},
  light = {suffix = "-light", width = 167, height = 209, scale = 1.0, shift = {0.0000, -0.3725}},
  shadow = {suffix = "-shadow", width = 270, height = 140, scale = 0.5, shift = {1.1538, -0.0625}},
}
