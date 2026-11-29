-- Written by tools/render_sprites.py floater-static: the static charge's sparks on a perched floater and the entity
-- it sits on, per entity and floater size (percent), glow and light layers only, from the entity's position: the
-- sizzling loop (sizzle_frames; its frame f goes with the perched loop's frame f) and the crack (crack_frames,
-- started with the perched loop's frame 0). The bolt leaves on the crack's strike_frame from bolt_from: the
-- entity-to-crown vector (tiles, at the floater's size). Sizes and shifts are at the floater's size 1
-- (prototypes/floater-static.lua scales them).
return
{
  ["heating-tower"] =
  {
    [140] =
    {
      sizzle_frames = 48,
      crack_frames = 24,
      strike_frame = 14,
      line_length = 8,
      animation_speed = 0.5000, -- Frames per tick at size 1.
      bolt_from = {-0.5529, -3.5707},
      glow = {suffix = "-glow", width = 158, height = 300, scale = 0.5, shift = {-0.1942, -2.4722}},
      light = {suffix = "-light", width = 79, height = 150, scale = 1.0, shift = {-0.1942, -2.4722}},
    },
  },
  ["nuclear-reactor"] =
  {
    [140] =
    {
      sizzle_frames = 48,
      crack_frames = 24,
      strike_frame = 14,
      line_length = 8,
      animation_speed = 0.5000, -- Frames per tick at size 1.
      bolt_from = {-0.1390, -2.8629},
      glow = {suffix = "-glow", width = 148, height = 334, scale = 0.5, shift = {-0.1162, -2.4163}},
      light = {suffix = "-light", width = 74, height = 167, scale = 1.0, shift = {-0.1162, -2.4163}},
    },
  },
}
