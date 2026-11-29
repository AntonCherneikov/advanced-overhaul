local util = require("util")

data:extend({
  -- =========================================================================
  -- 1. PARTICLE ACCELERATOR REMNANTS & WRECK
  -- =========================================================================
  {
    type = "corpse",
    name = "particle-accelerator-remnants",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/particle-accelerator.png",
    icon_size = 256,
    flags = {"placeable-neutral", "not-on-map"},
    hidden_in_factoriopedia = true,
    subgroup = "remnants",
    order = "a[remnants]-b[building]-z[particle-accelerator]",
    selection_box = {{-32.0, -32.0}, {32.0, 32.0}},
    tile_width = 64,
    tile_height = 64,
    selectable_in_game = false,
    time_before_removed = 60 * 60 * 60,
    final_render_layer = "remnants",
    remove_on_tile_placement = false,
    animation = {
      layers = {
        {
          filename = "__advanced-orbital-manufacturing__/graphics/entity/particle-accelerator/particle-accelerator-remnants.png",
          priority = "high",
          width = 2048,
          height = 2048,
          frame_count = 1,
          line_length = 1,
          scale = 1.1,
          shift = util.by_pixel(0, 0)
        },
        {
          filename = "__advanced-orbital-manufacturing__/graphics/entity/particle-accelerator/particle-accelerator-shadow.png",
          priority = "high",
          width = 2048,
          height = 2048,
          frame_count = 1,
          line_length = 1,
          scale = 1.1,
          draw_as_shadow = true,
          shift = util.by_pixel(0, 0)
        }
      }
    }
  },
  {
    type = "simple-entity",
    name = "wrecked-particle-accelerator",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/particle-accelerator.png",
    icon_size = 256,
    flags = {"placeable-neutral", "player-creation", "not-repairable"},
    subgroup = "remnants",
    order = "a[remnants]-b[building]-z[wrecked-particle-accelerator]",

    collision_box = {{-31.8, -31.8}, {31.8, 31.8}},
    selection_box = {{-32.0, -32.0}, {32.0, 32.0}},
    tile_width = 64,
    tile_height = 64,

    max_health = 5000,
    render_layer = "object",

    minable = {
      mining_time = 15,
      results = {
        {type = "item", name = "fiber-optic-cable",      amount_min = 200, amount_max = 560,  independent_probability = 0.85},
        {type = "item", name = "invar-accelerator-rail", amount_min = 60,  amount_max = 168,  independent_probability = 0.80},
        {type = "item", name = "silicon-carbide",        amount_min = 100, amount_max = 280,  independent_probability = 0.75},
        {type = "item", name = "magnetic-field-coil",    amount_min = 200, amount_max = 560,  independent_probability = 0.75},
        {type = "item", name = "braided-carbon-tube",    amount_min = 100, amount_max = 280,  independent_probability = 0.70},
        {type = "item", name = "quantum-processor",      amount_min = 25,  amount_max = 70,   independent_probability = 0.50},
        {type = "item", name = "refined-concrete",       amount_min = 500, amount_max = 1400, independent_probability = 0.90}
      }
    },

    picture = {
      layers = {
        {
          filename = "__advanced-orbital-manufacturing__/graphics/entity/particle-accelerator/particle-accelerator-remnants.png",
          priority = "high",
          width = 2048,
          height = 2048,
          scale = 1.1,
          shift = util.by_pixel(0, 0)
        },
        {
          filename = "__advanced-orbital-manufacturing__/graphics/entity/particle-accelerator/particle-accelerator-shadow.png",
          priority = "high",
          width = 2048,
          height = 2048,
          scale = 1.1,
          draw_as_shadow = true,
          shift = util.by_pixel(0, 0)
        }
      }
    }
  },

  -- =========================================================================
  -- 2. PULSE-DISCHARGE ACCUMULATOR REMNANTS
  -- =========================================================================
  {
    type = "corpse",
    name = "pulse-discharge-accumulator-remnants",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/pulse-discharge-accumulator.png",
    icon_size = 256,
    flags = {"placeable-neutral", "not-on-map"},
    hidden_in_factoriopedia = true,
    subgroup = "remnants",
    order = "a[remnants]-b[building]-z[pulse-discharge-accumulator]",
    selection_box = {{-2.0, -2.0}, {2.0, 2.0}},
    tile_width = 4,
    tile_height = 4,
    selectable_in_game = false,
    time_before_removed = 60 * 60 * 15,
    final_render_layer = "remnants",
    remove_on_tile_placement = false,
    animation = {
      layers = {
        {
          filename = "__advanced-orbital-manufacturing__/graphics/entity/pulse-discharge-accumulator/pulse-discharge-accumulator-remnants.png",
          priority = "extra-high",
          width = 1024,
          height = 1024,
          frame_count = 1,
          line_length = 1,
          scale = 0.145,
          shift = util.by_pixel(0, -6)
        },
        {
          filename = "__advanced-orbital-manufacturing__/graphics/entity/pulse-discharge-accumulator/pulse-discharge-accumulator-shadow.png",
          priority = "extra-high",
          width = 1245,
          height = 955,
          frame_count = 1,
          line_length = 1,
          scale = 0.145,
          draw_as_shadow = true,
          shift = util.by_pixel(16, 0)
        }
      }
    }
  }
})