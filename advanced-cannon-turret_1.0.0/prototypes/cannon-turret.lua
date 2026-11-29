local function cannon_turret_sheet(inputs)
    return {
        layers = {{
            filename = "__advanced-cannon-turret__/graphics/entity/cannon-turret/cannon-turret-sheet.png",
            priority = "medium",
            scale = 0.75,
            width = 128,
            height = 128,
            direction_count = inputs.direction_count or 64,
            frame_count = 1,
            line_length = inputs.line_length or 8,
            axially_symmetrical = false,
            run_mode = inputs.run_mode or "forward",
            shift = {0.35, -0.5}
        }}
    }
end

local sounds = require("__base__/prototypes/entity/sounds")

local gun_turret_item = data.raw["item"] and data.raw["item"]["gun-turret"]
local gun_turret_recipe = data.raw["recipe"] and data.raw["recipe"]["gun-turret"]
local turret_item_subgroup = (gun_turret_item and gun_turret_item.subgroup) or "defensive-structure"
local turret_recipe_subgroup = (gun_turret_recipe and gun_turret_recipe.subgroup) or turret_item_subgroup

local turret_order = "b[turret]-b[cannon-turret]"

data:extend({{
    type = "item",
    name = "cannon-turret",
    icon = "__advanced-cannon-turret__/graphics/icons/cannon-turret-icon.png",
    icon_size = 64,
    subgroup = turret_item_subgroup,
    order = turret_order,
    place_result = "cannon-turret",
    stack_size = 10
}})

data:extend({{
    type = "technology",
    name = "cannon-turret",
    icon_size = 128,
    icon_mipmaps = 4,
    icon = "__advanced-cannon-turret__/graphics/icons/cannon-turret-tech.png",
    effects = {{
        type = "unlock-recipe",
        recipe = "cannon-turret"
    }},
    prerequisites = {"tank"},
    unit = {
        count = 500,
        ingredients = {
            {"automation-science-pack", 1},
            {"logistic-science-pack", 1}, 
            {"military-science-pack", 1},
            {"chemical-science-pack", 1},
            {"metallurgic-science-pack", 1}
        },
        time = 30
    },
    order = turret_order
}})

data:extend({{
    type = "recipe",
    name = "cannon-turret",
    icon = "__advanced-cannon-turret__/graphics/icons/cannon-turret-icon.png",
    icon_size = 64,
    subgroup = turret_recipe_subgroup,
    order = turret_order,
    enabled = false,
    energy_required = 20,
    ingredients = {
        {type = "item", name = "engine-unit", amount = 8}, 
        {type = "item", name = "tungsten-plate", amount = 40}, 
        {type = "item", name = "advanced-circuit", amount = 8}
    },
    results = {{
        type = "item",
        name = "cannon-turret",
        amount = 1
    }}
}})

data:extend({{
    type = "ammo-turret",
    name = "cannon-turret",
    icon = "__advanced-cannon-turret__/graphics/icons/cannon-turret-icon.png",
    icon_size = 64,
    flags = {"placeable-player", "player-creation", "building-direction-8-way"},
    minable = {
        mining_time = 1,
        result = "cannon-turret"
    },
    max_health = 1500,
    corpse = "medium-remnants",
    collision_box = {{-0.7, -0.7}, {0.7, 0.7}},
    selection_box = {{-1, -1}, {1, 1}},
    rotation_speed = 0.0025,
    preparing_speed = 0.08,
    folding_speed = 0.08,
    dying_explosion = "medium-explosion",
    inventory_size = 1,
    automated_ammo_count = 6,
    attacking_speed = 0.5,
    preparing_sound = sounds.gun_turret_activate,
    folding_sound = sounds.gun_turret_deactivate,
    alert_when_attacking = true,
    open_sound = sounds.machine_open,
    close_sound = sounds.machine_close,
    turret_base_has_direction = true,
    graphics_set = {},
    folded_animation = cannon_turret_sheet {
        direction_count = 8,
        line_length = 1
    },
    preparing_animation = cannon_turret_sheet {
        direction_count = 8,
        line_length = 1
    },
    prepared_animation = cannon_turret_sheet {},
    attacking_animation = cannon_turret_sheet {},
    folding_animation = cannon_turret_sheet {
        direction_count = 8,
        line_length = 1,
        run_mode = "backward"
    },
    vehicle_impact_sound = sounds.generic_impact,
    attack_parameters = {
        type = "projectile",
        ammo_category = "cannon-shell",
        cooldown = 90,
        lead_target_for_projectile_speed = 1, 
        rotate_penalty = 1,
        projectile_creation_distance = 1.39375,
        projectile_center = {0.1, -0.0875},
        damage_modifier = 1,
        shell_particle = {
            name = "shell-particle",
            direction_deviation = 0.1,
            speed = 0.1,
            speed_deviation = 0.03,
            center = {-0.0625, 0},
            creation_distance = -1.925,
            starting_frame_speed = 0.2,
            starting_frame_speed_deviation = 0.1
        },
        range = 30,
        min_range = 5,
        sound = sounds.tank_gunshot
    },
    call_for_help_radius = 46
}})