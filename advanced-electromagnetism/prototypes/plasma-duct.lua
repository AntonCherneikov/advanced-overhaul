local item_sounds = require("__base__.prototypes.item_sounds")

--- @param i integer
local function make_visualization(i)
    return
    {
        filename = "__base__/graphics/entity/pipe/visualization.png",
        priority = "extra-high",
        x = i * 64,
        size = 64,
        scale = 0.5,
        flags = { "icon" },
    }
end

--- @param i integer
local function make_disabled_visualization(i)
    return
    {
      filename = "__base__/graphics/entity/pipe/disabled-visualization.png",
      priority = "extra-high",
      x = i * 64,
      size = 64,
      scale = 0.5,
      flags = {"icon"},
    }
  end

local plasmaductpictures = function()
return
{
    straight_vertical_single =
    {
    filename = "__advanced-electromagnetism__/graphics/entity/plasma-duct/plasma-duct-straight-vertical-single.png",
    priority = "extra-high",
    width = 128,
    height = 128,
    scale = 0.5
    },
    straight_vertical =
    {
    filename = "__advanced-electromagnetism__/graphics/entity/plasma-duct/plasma-duct-straight-vertical.png",
    priority = "extra-high",
    width = 128,
    height = 128,
    scale = 0.5
    },
    straight_vertical_window =
    {
    filename = "__advanced-electromagnetism__/graphics/entity/plasma-duct/plasma-duct-straight-vertical-window.png",
    priority = "extra-high",
    width = 128,
    height = 128,
    scale = 0.5
    },
    straight_horizontal_window =
    {
    filename = "__advanced-electromagnetism__/graphics/entity/plasma-duct/plasma-duct-straight-horizontal-window.png",
    priority = "extra-high",
    width = 128,
    height = 128,
    scale = 0.5
    },
    straight_horizontal =
    {
    filename = "__advanced-electromagnetism__/graphics/entity/plasma-duct/plasma-duct-straight-horizontal.png",
    priority = "extra-high",
    width = 128,
    height = 128,
    scale = 0.5
    },
    corner_up_right =
    {
    filename = "__advanced-electromagnetism__/graphics/entity/plasma-duct/plasma-duct-corner-up-right.png",
    priority = "extra-high",
    width = 128,
    height = 128,
    scale = 0.5
    },
    corner_up_left =
    {
    filename = "__advanced-electromagnetism__/graphics/entity/plasma-duct/plasma-duct-corner-up-left.png",
    priority = "extra-high",
    width = 128,
    height = 128,
    scale = 0.5
    },
    corner_down_right =
    {
    filename = "__advanced-electromagnetism__/graphics/entity/plasma-duct/plasma-duct-corner-down-right.png",
    priority = "extra-high",
    width = 128,
    height = 128,
    scale = 0.5
    },
    corner_down_left =
    {
    filename = "__advanced-electromagnetism__/graphics/entity/plasma-duct/plasma-duct-corner-down-left.png",
    priority = "extra-high",
    width = 128,
    height = 128,
    scale = 0.5
    },
    t_up =
    {
    filename = "__advanced-electromagnetism__/graphics/entity/plasma-duct/plasma-duct-t-up.png",
    priority = "extra-high",
    width = 128,
    height = 128,
    scale = 0.5
    },
    t_down =
    {
    filename = "__advanced-electromagnetism__/graphics/entity/plasma-duct/plasma-duct-t-down.png",
    priority = "extra-high",
    width = 128,
    height = 128,
    scale = 0.5
    },
    t_right =
    {
    filename = "__advanced-electromagnetism__/graphics/entity/plasma-duct/plasma-duct-t-right.png",
    priority = "extra-high",
    width = 128,
    height = 128,
    scale = 0.5
    },
    t_left =
    {
    filename = "__advanced-electromagnetism__/graphics/entity/plasma-duct/plasma-duct-t-left.png",
    priority = "extra-high",
    width = 128,
    height = 128,
    scale = 0.5
    },
    cross =
    {
    filename = "__advanced-electromagnetism__/graphics/entity/plasma-duct/plasma-duct-cross.png",
    priority = "extra-high",
    width = 128,
    height = 128,
    scale = 0.5
    },
    ending_up =
    {
    filename = "__advanced-electromagnetism__/graphics/entity/plasma-duct/plasma-duct-ending-up.png",
    priority = "extra-high",
    width = 128,
    height = 128,
    scale = 0.5
    },
    ending_down =
    {
    filename = "__advanced-electromagnetism__/graphics/entity/plasma-duct/plasma-duct-ending-down.png",
    priority = "extra-high",
    width = 128,
    height = 128,
    scale = 0.5
    },
    ending_right =
    {
    filename = "__advanced-electromagnetism__/graphics/entity/plasma-duct/plasma-duct-ending-right.png",
    priority = "extra-high",
    width = 128,
    height = 128,
    scale = 0.5
    },
    ending_left =
    {
    filename = "__advanced-electromagnetism__/graphics/entity/plasma-duct/plasma-duct-ending-left.png",
    priority = "extra-high",
    width = 128,
    height = 128,
    scale = 0.5
    },
    straight_vertical_single_visualization = make_visualization(0),
    straight_vertical_visualization = make_visualization(5),
    straight_vertical_window_visualization = make_visualization(5),
    straight_horizontal_window_visualization = make_visualization(10),
    straight_horizontal_visualization = make_visualization(10),
    corner_up_right_visualization = make_visualization(3),
    corner_up_left_visualization = make_visualization(9),
    corner_down_right_visualization = make_visualization(6),
    corner_down_left_visualization = make_visualization(12),
    t_up_visualization = make_visualization(11),
    t_down_visualization = make_visualization(14),
    t_right_visualization = make_visualization(7),
    t_left_visualization = make_visualization(13),
    cross_visualization = make_visualization(15),
    ending_up_visualization = make_visualization(1),
    ending_down_visualization = make_visualization(4),
    ending_right_visualization = make_visualization(2),
    ending_left_visualization = make_visualization(8),
    straight_vertical_single_disabled_visualization = make_disabled_visualization(0),
    straight_vertical_disabled_visualization = make_disabled_visualization(5),
    straight_vertical_window_disabled_visualization = make_disabled_visualization(5),
    straight_horizontal_window_disabled_visualization = make_disabled_visualization(10),
    straight_horizontal_disabled_visualization = make_disabled_visualization(10),
    corner_up_right_disabled_visualization = make_disabled_visualization(3),
    corner_up_left_disabled_visualization = make_disabled_visualization(9),
    corner_down_right_disabled_visualization = make_disabled_visualization(6),
    corner_down_left_disabled_visualization = make_disabled_visualization(12),
    t_up_disabled_visualization = make_disabled_visualization(11),
    t_down_disabled_visualization = make_disabled_visualization(14),
    t_right_disabled_visualization = make_disabled_visualization(7),
    t_left_disabled_visualization = make_disabled_visualization(13),
    cross_disabled_visualization = make_disabled_visualization(15),
    ending_up_disabled_visualization = make_disabled_visualization(1),
    ending_down_disabled_visualization = make_disabled_visualization(4),
    ending_right_disabled_visualization = make_disabled_visualization(2),
    ending_left_disabled_visualization = make_disabled_visualization(8),
    horizontal_window_background =
    {
    filename = "__advanced-electromagnetism__/graphics/entity/plasma-duct/plasma-duct-horizontal-window-background.png",
    priority = "extra-high",
    width = 128,
    height = 128,
    scale = 0.5
    },
    vertical_window_background =
    {
    filename = "__advanced-electromagnetism__/graphics/entity/plasma-duct/plasma-duct-vertical-window-background.png",
    priority = "extra-high",
    width = 128,
    height = 128,
    scale = 0.5
    },
    fluid_background =
    {
    filename = "__base__/graphics/entity/pipe/fluid-background.png",
    priority = "extra-high",
    width = 64,
    height = 40,
    scale = 0.5
    },
    low_temperature_flow =
    {
    filename = "__base__/graphics/entity/pipe/fluid-flow-low-temperature.png",
    priority = "extra-high",
    width = 160,
    height = 18
    },
    middle_temperature_flow =
    {
    filename = "__base__/graphics/entity/pipe/fluid-flow-medium-temperature.png",
    priority = "extra-high",
    width = 160,
    height = 18
    },
    high_temperature_flow =
    {
    filename = "__base__/graphics/entity/pipe/fluid-flow-high-temperature.png",
    priority = "extra-high",
    width = 160,
    height = 18
    },
    gas_flow =
    {
    filename = "__base__/graphics/entity/pipe/steam.png",
    priority = "extra-high",
    line_length = 10,
    width = 48,
    height = 30,
    frame_count = 60
    }
}
end

if mods["plasma-duct"] then
  data.raw["item"]["plasma-duct"] = nil
  data.raw["pipe"]["plasma-duct"] = nil
end

data:extend({
    {
        type = "item",
        name = "plasma-duct",
        icon = "__advanced-electromagnetism__/graphics/icons/plasma-duct-icon.png",
        icon_size = 256,
        subgroup = "energy",
        order = "g[fusion-energy]-b[plasma-duct]",
        inventory_move_sound = item_sounds.metal_small_inventory_move,
        pick_sound = item_sounds.metal_small_inventory_pickup,
        drop_sound = item_sounds.metal_small_inventory_move,
        place_result = "plasma-duct",
        stack_size = 50,
        weight = 20 * kg,
    },
    {
        type = "pipe",
        name = "plasma-duct",
        icon = "__advanced-electromagnetism__/graphics/icons/plasma-duct-icon.png",
        icon_size = 256,
        flags = { "placeable-player", "player-creation" },
        minable = { mining_time = 0.8, result = "plasma-duct" },
        fast_replaceable_group = "plasma-duct",
        fluid_box = {
            volume = 1,
            pipe_covers = nil,
            max_pipeline_extent = 2000,
            pipe_connections = {
                { direction = defines.direction.north, connection_category = {"fusion-reactor", "fusion-generator"}, position = { 0, 0 } },
                { direction = defines.direction.east,  connection_category = {"fusion-reactor", "fusion-generator"}, position = { 0, 0 } },
                { direction = defines.direction.south, connection_category = {"fusion-reactor", "fusion-generator"}, position = { 0, 0 } },
                { direction = defines.direction.west,  connection_category = {"fusion-reactor", "fusion-generator"}, position = { 0, 0 } },
            },
            hide_connection_info = true
        },
        max_health = 450,
        corpse = "small-remnants",
        dying_explosion = "pipe-explosion",
        remove_decoratives = "true",
        resistances =
        {
          {
            type = "fire",
            percent = 90
          },
          {
            type = "explosion",
            percent = 30
          },
          {
            type = "impact",
            percent = 40
          }
        },        
        working_sound = {
            sound = { { filename = "__base__/sound/pipe.ogg", volume = 0.25 } },
            match_volume_to_activity = true,
            max_sounds_per_type = 3,
        },
        vehicle_impact_sound = { filename = "__base__/sound/car-metal-impact.ogg", volume = 0.65 },
        impact_category = "metal",

        collision_box = { { -0.3, -0.3 }, { 0.3, 0.3 } },
        selection_box = { { -0.5, -0.5 }, { 0.5, 0.5 } },

        pictures = plasmaductpictures(),

        window_bounding_box = { { 0, 0 }, { 0, 0 } },
        flow_length_in_ticks = 360,

        horizontal_window_bounding_box = { { -0.25, -0.28125 }, { 0.25, 0.15625 } },
        vertical_window_bounding_box = { { -0.28125, -0.5 }, { 0.03125, 0.125 } }
    }
})