-- terminus-noise-expressions.lua
data:extend({
  {
    type = "noise-expression",
    name = "terminus_dist",
    expression = "sqrt(x * x + y * y)"
  },

  {
    type = "noise-expression",
    name = "terminus_wx",
    expression = "x + multioctave_noise{x = x, y = y, seed0 = map_seed, seed1 = 4210, octaves = 2, persistence = 0.5, input_scale = 1/45, output_scale = 20}"
  },
  {
    type = "noise-expression",
    name = "terminus_wy",
    expression = "y + multioctave_noise{x = x, y = y, seed0 = map_seed, seed1 = 4211, octaves = 2, persistence = 0.5, input_scale = 1/45, output_scale = 20}"
  },

{
    type = "noise-expression",
    name = "terminus_voronoi",
    expression = "voronoi_pyramid_noise{x = terminus_wx, y = terminus_wy, seed0 = map_seed, seed1 = 4201, grid_size = 210, distance_type = 2, jitter = 0.8}"
  },

  {
    type = "noise-expression",
    name = "terminus_size_mod",
    expression = "clamp(0.75 + basis_noise{x = x, y = y, seed0 = map_seed, seed1 = 4205, input_scale = 1/320, output_scale = 1.1}, 0.0, 1.45)"
  },

  {
    type = "noise-expression",
    name = "terminus_starter_island",
    expression = "12.0 - (terminus_dist / 18) + multioctave_noise{x = x, y = y, seed0 = map_seed, seed1 = 101, octaves = 2, persistence = 0.5, input_scale = 1/24, output_scale = 1.0}"
  },

  {
    type = "noise-expression",
    name = "terminus_island_mask",
    expression = "max(0, (125 - terminus_dist) / 8) + max(0, (terminus_dist - 1250) / 20)"
  },

  {
    type = "noise-expression",
    name = "terminus_outer_islands",
    expression = "min(12.2, 8.0 + ((terminus_voronoi * terminus_size_mod) - 0.16) * 14.0) - terminus_island_mask"
  },

  {
    type = "noise-expression",
    name = "terminus_elevation",
    expression = "max(terminus_starter_island, terminus_outer_islands)"
  }
})