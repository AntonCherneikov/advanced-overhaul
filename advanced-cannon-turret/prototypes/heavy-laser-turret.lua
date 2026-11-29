local sounds = require("__base__/prototypes/entity/sounds")

-- =========================================================
-- 1. HELPER FUNCTION: THE TURRET SPRITESHEET
-- =========================================================
local function heavy_laser_sheet(inputs)
    return {
        layers = {{
            filename = "__advanced-cannon-turret__/graphics/entity/cannon-turret/heavy-laser-turret-sheet.png",
            priority = "high",
            scale = 0.4,
            width = 256,
            height = 256,
            direction_count = inputs.direction_count and inputs.direction_count or 64,
            frame_count = inputs.frame_count or 1,
            line_length = inputs.line_length and inputs.line_length or 8,
            axially_symmetrical = false,
            run_mode = inputs.run_mode and inputs.run_mode or "forward",
            shift = {0.25, -0.25}
        }}
    }
end

-- =========================================================
-- 2. THE BEAM (Tinting Vanilla Cyan & Fixing Sounds)
-- =========================================================
local heavy_beam = table.deepcopy(data.raw["beam"]["laser-beam"])
heavy_beam.name = "heavy-laser-beam"
heavy_beam.damage_interval = 120

if heavy_beam.action and heavy_beam.action.action_delivery and heavy_beam.action.action_delivery.target_effects then
    heavy_beam.action.action_delivery.target_effects[1].damage.amount = 34
    
    table.insert(heavy_beam.action.action_delivery.target_effects, {
        type = "play-sound",
        sound = { filename = "__base__/sound/fight/robot-explosion-5.ogg", volume = 0.22, speed = 0.8 }
    })
end

heavy_beam.working_sound = {
    sound = {
        filename = "__advanced-cannon-turret__/sounds/heavy-laser-cannon.ogg",
        volume = .2,
        speed = 0.8
    }
}

heavy_beam.start = nil
heavy_beam.ending = nil
heavy_beam.light_animations = nil
heavy_beam.ground_light_animations = nil

heavy_beam.light = {intensity = 0.8, size = 10, color = {r = 0.0, g = 1.0, b = 1.0}} 
local cyan_tint = {r = 0.0, g = 1.0, b = 1.0, a = 1.0}
local function tint_beam(node)
    if type(node) == "table" then
        if node.filename then
            node.tint = cyan_tint
        else
            for _, sub_table in pairs(node) do
                tint_beam(sub_table)
            end
        end
    end
end

if heavy_beam.graphics_set then
    tint_beam(heavy_beam.graphics_set)
end

data:extend({heavy_beam})

-- =========================================================
-- 3. THE TURRET ENTITY
-- =========================================================
local heavy_laser = table.deepcopy(data.raw["electric-turret"]["laser-turret"])
heavy_laser.name = "heavy-laser-turret"
heavy_laser.minable.result = "heavy-laser-turret"
heavy_laser.max_health = 2500
heavy_laser.corpse = "laser-turret-remnants"
heavy_laser.icons = nil
heavy_laser.icon = "__advanced-cannon-turret__/graphics/icons/heavy-laser-turret-icon.png"
heavy_laser.icon_size = 256

heavy_laser.energy_source.buffer_capacity = "10.1MJ"
heavy_laser.energy_source.input_flow_limit = "12MW"
heavy_laser.energy_source.drain = "100kW"
heavy_laser.energy_source.usage_priority = "primary-input"

heavy_laser.graphics_set = {}
heavy_laser.base_picture = nil
heavy_laser.energy_glow_animation = nil
heavy_laser.energy_glow_animation = nil
heavy_laser.water_reflection = nil
heavy_laser.folded_animation = heavy_laser_sheet { direction_count = 8, line_length = 1 }
heavy_laser.preparing_animation = heavy_laser_sheet { direction_count = 8, line_length = 1 }
heavy_laser.prepared_animation = heavy_laser_sheet {}
heavy_laser.folding_animation = heavy_laser_sheet { direction_count = 8, line_length = 1, run_mode = "backward" }
heavy_laser.energy_glow_animation = {
    filename = "__advanced-cannon-turret__/graphics/entity/cannon-turret/heavy-laser-turret-sheet-emission.png",
    priority = "high",
    width = 256,
    height = 256,
    direction_count = 64, 
    frame_count = 1,
    line_length = 8,
    scale = 0.4,
    shift = {0.25, -0.25},
    blend_mode = "additive",
    draw_as_glow = true
}



heavy_laser.attack_parameters.ammo_type.action = {
    type = "direct",
    action_delivery = {
        { type = "beam", beam = "heavy-laser-beam", max_length = 32, duration = 20, source_offset = {0.0, -0.5}, target_offset = {0, -0.7} },
        { type = "beam", beam = "heavy-laser-beam", max_length = 32, duration = 20, source_offset = {0.0, -0.5}, target_offset = {-0.05, -0.7} },
        { type = "beam", beam = "heavy-laser-beam", max_length = 32, duration = 20, source_offset = {0.0, -0.5}, target_offset = {0.05, -0.7} }
    }
}

heavy_laser.attack_parameters.source_offset = {0.0, -0.5}
heavy_laser.attack_parameters.cooldown = 180
heavy_laser.attack_parameters.damage_modifier = 5
heavy_laser.attack_parameters.range = 36
heavy_laser.attack_parameters.min_range = 5,

data:extend({heavy_laser})

-- =========================================================
-- 4. THE ITEM, RECIPE, & TECH
-- =========================================================
local heavy_laser_item = table.deepcopy(data.raw["item"]["laser-turret"])
heavy_laser_item.name = "heavy-laser-turret"
heavy_laser_item.place_result = "heavy-laser-turret"
heavy_laser_item.order = "b[turret]-b[heavy-laser-turret]"

heavy_laser_item.icon = "__advanced-cannon-turret__/graphics/icons/heavy-laser-turret.png"
heavy_laser_item.icon_size = 256
heavy_laser_item.icons = nil

data:extend({heavy_laser_item})

data:extend({
  {
    type = "recipe",
    name = "heavy-laser-turret",
    enabled = false,
    icon = "__advanced-cannon-turret__/graphics/icons/heavy-laser-turret-icon.png",
    icon_size = 256,
    energy_required = 10,
    ingredients = {
      {type = "item", name = "fiber-optic-cable", amount = 80},
      {type = "item", name = "laser-turret", amount = 3},
      {type = "item", name = "steel-plate", amount = 20},
      {type = "item", name = "silicon-wafer", amount = 20}
    },
    results = {{type = "item", name = "heavy-laser-turret", amount = 1}}
  }
})

data:extend({{
    type = "technology",
    name = "heavy-laser-turret", 
    icon_size = 256,
    icon = "__advanced-cannon-turret__/graphics/icons/heavy-laser-turret-tech.png",
    effects = {{
        type = "unlock-recipe",
        recipe = "heavy-laser-turret"
    }},
    prerequisites = {"tank"},
    unit = {
        count = 500,
        ingredients = {
            {"automation-science-pack", 1},
            {"logistic-science-pack", 1}, 
            {"military-science-pack", 1},
            {"chemical-science-pack", 1},
            {"electromagnetic-science-pack", 1}
        },
        time = 30
    },
    order = "b[turret]-b[heavy-laser-turret]" 
}})