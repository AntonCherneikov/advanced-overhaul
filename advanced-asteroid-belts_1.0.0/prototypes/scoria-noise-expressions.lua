data:extend({
  {
    type = "noise-expression",
    name = "scoria_elevation",
	expression = "12 - (sqrt(x*x + y*y) / 320) + multioctave_noise{x = x, y = y, seed0 = map_seed, seed1 = 42, octaves = 2, persistence = 0.5, input_scale = 1/64, output_scale = 2}"
  }
})