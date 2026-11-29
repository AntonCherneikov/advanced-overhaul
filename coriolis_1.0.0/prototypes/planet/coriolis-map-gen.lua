data:extend({
  {
    type = "noise-expression",
    name = "coriolis_tilted_x",
    expression = "x * 0.96 + y * 0.25"
  },
  {
    type = "noise-expression",
    name = "coriolis_tilted_y",
    expression = "y * 0.96 - x * 0.25"
  },
  {
    type = "noise-expression",
    name = "coriolis_wobble_x",
    expression = "multioctave_noise{x = coriolis_tilted_x, y = coriolis_tilted_y, seed0 = map_seed, seed1 = 1000, octaves = 3, persistence = 0.65, input_scale = 1/100, output_scale = 25}"
  },
  {
    type = "noise-expression",
    name = "coriolis_wobble_y",
    expression = "multioctave_noise{x = coriolis_tilted_x, y = coriolis_tilted_y, seed0 = map_seed, seed1 = 2000, octaves = 3, persistence = 0.65, input_scale = 1/100, output_scale = 25}"
  },
  {
    type = "noise-expression",
    name = "coriolis_band_noise",
    expression = "multioctave_noise{x = (coriolis_tilted_x + coriolis_wobble_x) * 0.002, y = (coriolis_tilted_y + coriolis_wobble_y) * 0.02, seed0 = map_seed, seed1 = 3000, octaves = 4, persistence = 0.6, input_scale = 1, output_scale = 1}"
  },
  {
    type = "noise-expression",
    name = "coriolis_co2_noise",
    expression = "multioctave_noise{x = (coriolis_tilted_x + coriolis_wobble_x) * 0.005, y = (coriolis_tilted_y + coriolis_wobble_y) * 0.05, seed0 = map_seed, seed1 = 7777, octaves = 4, persistence = 0.7, input_scale = 1, output_scale = 1}"
  },
  {
    type = "noise-expression",
    name = "coriolis_blend_noise",
    expression = "multioctave_noise{x = x, y = y, seed0 = map_seed, seed1 = 5555, octaves = 3, persistence = 0.7, input_scale = 1/5, output_scale = 15}"
  },
  {
    type = "noise-expression",
    name = "coriolis_atmosphere_prob",
    expression = "10"
  },
  {
    type = "noise-expression",
    name = "coriolis_hydrogen_prob",
    expression = "-coriolis_band_noise * 100 - 10 + coriolis_blend_noise"
  },
  {
    type = "noise-expression",
    name = "coriolis_helium_prob",
    expression = "coriolis_band_noise * 100 - 70 + coriolis_blend_noise"
  },
  {
    type = "noise-expression",
    name = "coriolis_co2_prob",
    expression = "(coriolis_co2_noise > 0.75) * 1000"
  }
})