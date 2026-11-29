{
  graphics_set = {
    animation = {
      layers = {
        {
          animation_speed = 0.3,
          scale = 0.5,
          filenames = {
            "integration-patch.png",
          },
          blend_mode = "normal",
          width = 384,
          height = 448,
          line_length = 1,
          lines_per_file = 1,
          frame_count = 1,
          shift = util.by_pixel_hr(-32, -12),
        },
        {
          animation_speed = 0.3,
          scale = 0.5,
          filenames = {
            "cooling-tower-base.png",
          },
          blend_mode = "normal",
          width = 384,
          height = 448,
          line_length = 1,
          lines_per_file = 1,
          frame_count = 1,
          shift = util.by_pixel_hr(0, -12),
        },
        {
          animation_speed = 0.3,
          scale = 0.5,
          filenames = {
            "central-fan.png",
          },
          blend_mode = "normal",
          width = 96,
          height = 64,
          line_length = 8,
          lines_per_file = 2,
          frame_count = 16,
          shift = util.by_pixel_hr(0, -57),
        },
        {
          animation_speed = 0.3,
          scale = 0.5,
          filenames = {
            "small-fan.png",
          },
          blend_mode = "normal",
          width = 38,
          height = 32,
          line_length = 8,
          lines_per_file = 2,
          frame_count = 16,
          shift = util.by_pixel_hr(134, -141),
        },
        {
          animation_speed = 0.3,
          scale = 0.5,
          filenames = {
            "shadow.png",
          },
          blend_mode = "normal",
          width = 640,
          height = 384,
          line_length = 1,
          lines_per_file = 1,
          frame_count = 1,
          shift = util.by_pixel_hr(128, 0),
          draw_as_shadow = true,
        },
      },
    },
  },
  fluid_boxes = {
    {
      pipe_covers = pipecoverspictures(),
      pipe_picture = {
        north = {
          layers = {
          },
        },
        east = {
          layers = {
            {
              scale = 0.5,
              filename = "pipe-E.png",
              blend_mode = "normal",
              width = 64,
              height = 128,
              shift = util.by_pixel_hr(-64, -12),
              position = { 0, 0 },
            },
          },
        },
        south = {
          layers = {
            {
              scale = 0.5,
              filename = "pipe-S.png",
              blend_mode = "normal",
              width = 128,
              height = 128,
              shift = util.by_pixel_hr(16, -68),
              position = { 0, 0 },
            },
          },
        },
        west = {
          layers = {
            {
              scale = 0.5,
              filename = "pipe-W.png",
              blend_mode = "normal",
              width = 96,
              height = 96,
              shift = util.by_pixel_hr(64, -12),
              position = { 0, 0 },
            },
          },
        },
      },
      pipe_connections = {
        {
          direction = defines.direction.north,
          position = { 0, -2 },
        },
        {
          direction = defines.direction.west,
          position = { -2, 0 },
        },
        {
          direction = defines.direction.east,
          position = { 2, 0 },
        },
        {
          direction = defines.direction.south,
          position = { 0, 2 },
        },
      },
      secondary_draw_orders = {
        north = -1,
      },
    },
  },
}