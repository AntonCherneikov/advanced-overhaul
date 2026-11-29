local util = require("util")
local graphics_path = "__advanced-asteroid-belts__/graphics/entities/large-analysis-building/"

return {
    on_animation = {
        layers = {
            {
                filename = graphics_path.."base.png",
                scale = 0.5,
                width = 448,
                height = 448,
				frame_count = 1,
                animation_speed = 0.5,
                repeat_count = 120,
            },
			{
                filename = graphics_path.."shadow.png",
                shift = util.by_pixel(59, 1),
                scale = 0.5,
                width = 448,
                height = 448,
                frame_count = 1,
                animation_speed = 0.5,
                draw_as_shadow = true,
                repeat_count = 120, 
            },
            {
                filename = graphics_path.."lab-light.png",
                blend_mode = "additive-soft",
                scale = 0.5,
                width = 216,
                height = 194,
                line_length = 10,
                lines_per_file = 3,
                frame_count = 30,
                shift = util.by_pixel_hr(-1, 6),
                draw_as_glow = true,
                repeat_count = 4,
            },
            {
                filename = graphics_path.."fan.png",
                scale = 0.5,
                width = 70,
                height = 58,
                line_length = 6,
                frame_count = 60,
                repeat_count = 2,
                shift = util.by_pixel_hr(-62, -147),
            },
            {
                filename = graphics_path.."small-fan.png",
                scale = 0.33,
                width = 37,
                height = 25,
                line_length = 8,
                lines_per_file = 1,
                frame_count = 8,
                repeat_count = 15,
                shift = util.by_pixel_hr(41, 24),
            },
            {
                filename = graphics_path.."chemical-plant-liquid-west.png",
                scale = 0.5,
                width = 74,
                height = 36,
                line_length = 6,
                lines_per_file = 4,
                frame_count = 24,
                shift = util.by_pixel_hr(50, 105),
                tint = { r = 0.41568627450980394, g = 0.7137254901960784, b = 0.9058823529411765, a = 1 },
                repeat_count = 5,
            },
        },
    },
    
    off_animation = {
        layers = {
            {
                filename = graphics_path.."base.png",
                scale = 0.5,
                width = 448,
                height = 448,
            },
			{
                filename = graphics_path.."shadow.png",
                shift = util.by_pixel(59, 1),
                scale = 0.5,
                width = 448,
                height = 448,
                draw_as_shadow = true,
            },
            {
                filename = graphics_path.."fan.png",
                scale = 0.5,
                width = 70,
                height = 58,
                shift = util.by_pixel_hr(-62, -147),
            },
            {
                filename = graphics_path.."small-fan.png",
                scale = 0.33,
                width = 37,
                height = 25,
                shift = util.by_pixel_hr(41, 24),
            },
            {
                filename = graphics_path.."chemical-plant-liquid-west.png",
                scale = 0.5,
                width = 74,
                height = 36,
                shift = util.by_pixel_hr(50, 105),
                tint = { r = 0.41568627450980394, g = 0.7137254901960784, b = 0.9058823529411765, a = 1 },
            },
        }
    },
    
    stateless_visualisation = {
        animation = {
            scale = 0.285,
            filename = graphics_path.."15-rocket-silo-turbine.png",
            width = 54,
            height = 88,
            line_length = 8,
            lines_per_file = 4,
            frame_count = 32,
            shift = util.by_pixel_hr(-110, 124),
            animation_speed = 0.25,
        },
    }
}