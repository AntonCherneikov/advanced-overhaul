local util = require("util")

local scrap_path = "__advanced-electromagnetism__/graphics/scrap-asteroids/"

local scrap_variants = {
    { name = "booster",      file = "booster-scrap.png",     width = 256, height = 256 },
    { name = "cargo",        file = "cargo-scrap.png",       width = 512, height = 256 },
    { name = "core",         file = "core-scrap.png",        width = 256, height = 256 },
    { name = "engine",       file = "engine-scrap.png",      width = 256, height = 256 },
    { name = "probe",        file = "probe-scrap.png",       width = 256, height = 256 },
    { name = "ring",         file = "ring-scrap.png",        width = 512, height = 256 },
    { name = "satellite",    file = "satellite-scrap.png",   width = 256, height = 256 },
    { name = "solar-array",  file = "solar-array-scrap.png", width = 256, height = 256 },
    { name = "storage",      file = "storage-scrap.png",     width = 256, height = 256 },
    { name = "thruster",     file = "thruster-scrap.png",    width = 256, height = 256 },
    { name = "biolab",       file = "biolab-scrap.png",      width = 256, height = 256 }
}

local chunk_variants = {
    "01", "02", "03", "04", "06", "07", "08", 
    "09", "10", "11", "12", "13", "14", "15"
}

-- ==========================================
-- 1. CREATE THE INVENTORY ITEMS
-- ==========================================
local small_scrap_asteroid_item = util.table.deepcopy(data.raw.item["metallic-asteroid-chunk"])
small_scrap_asteroid_item.name = "small-scrap-asteroid"
small_scrap_asteroid_item.icon = "__advanced-electromagnetism__/graphics/scrap-asteroids/core-scrap.png"
small_scrap_asteroid_item.icon_size = 256
small_scrap_asteroid_item.icons = nil
small_scrap_asteroid_item.pictures = nil
small_scrap_asteroid_item.order = "c[scrap]-b[small]"

local scrap_chunk_item = util.table.deepcopy(data.raw.item["metallic-asteroid-chunk"])
scrap_chunk_item.name = "scrap-asteroid-chunk"
scrap_chunk_item.icon = "__advanced-electromagnetism__/graphics/scrap-asteroids/asteroid-satellite-small-colour-13.png"
scrap_chunk_item.icon_size = 128
scrap_chunk_item.icons = nil
scrap_chunk_item.pictures = nil
scrap_chunk_item.order = "c[scrap]-a[chunk]"

-- ==========================================
-- 2. CREATE THE HARVESTABLE TRASH CHUNK ENTITIES
-- ==========================================
local scrap_chunk = util.table.deepcopy(data.raw["asteroid-chunk"]["metallic-asteroid-chunk"])
scrap_chunk.name = "scrap-asteroid-chunk"
scrap_chunk.icon = "__advanced-electromagnetism__/graphics/scrap-asteroids/asteroid-satellite-small-colour-13.png"
scrap_chunk.icon_size = 128
scrap_chunk.icons = nil
scrap_chunk.order = "c[scrap]-a[chunk]"

scrap_chunk.minable = {
    mining_time = 0.2,
    result = "scrap-asteroid-chunk"
}

scrap_chunk.graphics_set = {
    rotation_speed = 0.005, 
    randomize_rotation_speed = true,
    normal_strength = 1.2,
    light_width = 0,
    brightness = 1.3,
    specular_strength = 2,
    specular_power = 2,
    specular_purity = 0,
    sss_contrast = 1,
    sss_amount = 0, 
    ambient_light = {0.1, 0.1, 0.1},
    lights = {
        { color = {0.96,1,0.99}, direction = {0.7,0.6,-1} },
        { color = {0.57,0.33,0.23}, direction = {-0.72,-0.46,1} },
        { color = {0.1,0.1,0.1}, direction = {-0.4,-0.25,-0.5} }
    },
    variations = {}
}

for i, suffix in ipairs(chunk_variants) do
    local map_index = ((i - 1) % 5) + 1
    local map_index_str = string.format("%02d", map_index)

    table.insert(scrap_chunk.graphics_set.variations, {
        color_texture = {
            filename = scrap_path .. "asteroid-satellite-small-colour-" .. suffix .. ".png",
            width = 128,
            height = 128,
            scale = 0.5 
        },
        shadow_shift = { 0.15, 0.15 },
        normal_map = {
            filename = "__space-age__/graphics/entity/asteroid/metallic/small/asteroid-metallic-small-normal-" .. map_index_str .. ".png",
            premul_alpha = false,
            size = 128,
            scale = 0.5 
        },
        roughness_map = {
            filename = "__space-age__/graphics/entity/asteroid/metallic/small/asteroid-metallic-small-roughness-" .. map_index_str .. ".png",
            premul_alpha = false,
            size = 128,
            scale = 0.5 
        }
    })
end

-- ==========================================
-- 3. CREATE THE THREAT ASTEROIDS
-- ==========================================
local scrap_asteroid = util.table.deepcopy(data.raw["asteroid"]["small-metallic-asteroid"])
scrap_asteroid.name = "small-scrap-asteroid"
scrap_asteroid.icon = "__advanced-electromagnetism__/graphics/scrap-asteroids/core-scrap.png"
scrap_asteroid.icon_size = 256
scrap_asteroid.icons = nil
scrap_asteroid.order = "c[scrap]-b[small]"

scrap_asteroid.minable = nil
scrap_asteroid.overkill_fraction = 1000

scrap_asteroid.dying_trigger_effect = {
    {
        type = "create-asteroid-chunk",
        asteroid_name = "scrap-asteroid-chunk",
        offset_deviation = {{-0.75, -0.75}, {0.75, 0.75}},
        offsets = {
            {-0.5, -0.5},
            {0.5, 0.5},
            {-0.5, 0.5},
            {0.5, -0.5},
            {0.0, -0.6},
            {0.0, 0.6}
        }
    },
    {
        type = "create-explosion",
        entity_name = "destroyer-robot-explosion"
    }
}

scrap_asteroid.collision_box = {{-0.8, -0.8}, {0.8, 0.8}}
scrap_asteroid.selection_box = {{-0.8, -0.8}, {0.8, 0.8}}

scrap_asteroid.graphics_set = {
    rotation_speed = 0.002, 
    randomize_rotation_speed = true,
    normal_strength = 1.2,
    light_width = 0,
    brightness = 1.3,
    specular_strength = 2,
    specular_power = 2,
    specular_purity = 0,
    sss_contrast = 1,
    sss_amount = 0, 
    ambient_light = {0.1, 0.1, 0.1},
    lights = {
        { color = {0.96,1,0.99}, direction = {0.7,0.6,-1} },
        { color = {0.57,0.33,0.23}, direction = {-0.72,-0.46,1} },
        { color = {0.1,0.1,0.1}, direction = {-0.4,-0.25,-0.5} }
    },
    variations = {}
}

for i, scrap in ipairs(scrap_variants) do
    local color_scale = (scrap.width == 512) and 0.25 or 0.5
    local map_scale = 1.0 
    
    local map_index = ((i - 1) % 5) + 1
    local map_index_str = string.format("%02d", map_index)

    table.insert(scrap_asteroid.graphics_set.variations, {
        color_texture = {
            filename = scrap_path .. scrap.file,
            width = scrap.width,
            height = scrap.height,
            scale = color_scale 
        },
        shadow_shift = { 0.5, 0.5 },
        normal_map = {
            filename = "__space-age__/graphics/entity/asteroid/metallic/small/asteroid-metallic-small-normal-" .. map_index_str .. ".png",
            premul_alpha = false,
            size = 128,
            scale = map_scale 
        },
        roughness_map = {
            filename = "__space-age__/graphics/entity/asteroid/metallic/small/asteroid-metallic-small-roughness-" .. map_index_str .. ".png",
            premul_alpha = false,
            size = 128,
            scale = map_scale 
        }
    })
end

-- ==========================================
-- 4. CREATE THE CRUSHING RECIPE
-- ==========================================
local crush_scrap_chunk_recipe = {
    type = "recipe",
    name = "crush-scrap-asteroid-chunk",
    categories = {"crushing"},             
    subgroup = "space-crushing",       
    order = "a[scrap]-a[crush]",
    auto_recycle = false,
    enabled = true,                    
    energy_required = 2.0,             
    ingredients = {
        {type = "item", name = "scrap-asteroid-chunk", amount = 1}
    },
    results = {
        {type = "item", name = "scrap", amount_min = 10, amount_max = 30},
		{type = "item", name = "fulgoran-ai-core", amount_min = 8, amount_max = 16}
    },
	icon = "__advanced-electromagnetism__/graphics/scrap-asteroids/scrap-crushing.png",
    icon_size = 64,
	icon_mipnmaps = 4,
    allow_productivity = true          
}

-- ==========================================
-- 5. EXTEND DATA
-- ==========================================
data:extend({
    small_scrap_asteroid_item,
    scrap_chunk_item,
    scrap_chunk, 
    scrap_asteroid,
    crush_scrap_chunk_recipe
})