local util = require("util")

-- ==========================================
-- 1. HELPER: ASTEROID CHUNKS (Items & Space Entities)
-- ==========================================
local function make_chunk_prototypes(name, icon_filename, order_letter, base_vanilla_type)
    local item = {
        type = "item",
        name = name,
        icon = "__advanced-asteroid-belts__/graphics/icons/" .. icon_filename,
        icon_size = 512, 
        pictures = {
            {
                filename = "__advanced-asteroid-belts__/graphics/icons/" .. icon_filename,
                width = 512,
                height = 512,
                scale = 0.0625 
            }
        },
        subgroup = "space-material", 
        order = "a[asteroid-chunk]-" .. order_letter .. "[" .. name .. "]",
        stack_size = 12,
        weight = 2000, 
    }

    local chunk = util.table.deepcopy(data.raw["asteroid-chunk"][base_vanilla_type .. "-asteroid-chunk"])
    chunk.name = name
    chunk.icon = item.icon
    chunk.icon_size = item.icon_size
    chunk.minable.result = name
    
    if chunk.graphics_set and chunk.graphics_set.variations then
        for _, variation in ipairs(chunk.graphics_set.variations) do
            -- Overwrite the color layer with your AI image
            variation.color_texture = {
                filename = "__advanced-asteroid-belts__/graphics/icons/" .. icon_filename,
                width = 512,
                height = 512,
                direction_count = 1,
                scale = 0.0625
            }
            -- We leave variation.normal_map and variation.roughness_map completely untouched, 
            -- so it continues using the vanilla space-age maps!
        end
    end

    return item, chunk
end

-- ==========================================
-- 2. HELPER: REMAP DEATH TRIGGERS
-- ==========================================
local function remap_asteroid_spawns(tbl, base_type, new_type, chunk_name)
    for k, v in pairs(tbl) do
        if type(v) == "string" then
            if v == "small-" .. base_type .. "-asteroid" then
                tbl[k] = "small-" .. new_type .. "-asteroid"
            elseif v == "medium-" .. base_type .. "-asteroid" then
                tbl[k] = "medium-" .. new_type .. "-asteroid"
            elseif v == "big-" .. base_type .. "-asteroid" then
                tbl[k] = "big-" .. new_type .. "-asteroid"
            elseif v == "huge-" .. base_type .. "-asteroid" then
                tbl[k] = "big-" .. new_type .. "-asteroid"
            elseif v == base_type .. "-asteroid-chunk" then
                tbl[k] = chunk_name
            end
        elseif type(v) == "table" then
            remap_asteroid_spawns(v, base_type, new_type, chunk_name)
        end
    end
end

-- ==========================================
-- 3. HELPER: ASTEROID ENTITIES (The Rocks)
-- ==========================================
local function make_asteroid_rock(size, ore_name, base_vanilla_type, drop_chunk, variations_list)
    local ast = util.table.deepcopy(data.raw["asteroid"][size .. "-" .. base_vanilla_type .. "-asteroid"])
    
    ast.name = size .. "-" .. ore_name .. "-asteroid"
    remap_asteroid_spawns(ast, base_vanilla_type, ore_name, drop_chunk)
    
	if size == "small" then
        ast.max_health = 200
    elseif size == "medium" then
        ast.max_health = 800
    elseif size == "big" then
        ast.max_health = 4000
    end
	
    local scale_val = 0.5 
    if size == "medium" then scale_val = 0.25 end
    if size == "small" then scale_val = 0.25 end
    
    local compiled_variations = {}
    local vanilla_variations = ast.graphics_set.variations -- Hold onto the deepcopied vanilla variations
    
    for i, filename in ipairs(variations_list) do
        -- Grab the matching vanilla variation (fallback to #1 if we have more custom images than vanilla)
        local base_var = vanilla_variations[i] or vanilla_variations[1]
        
        local custom_color_layer = {
            filename = "__advanced-asteroid-belts__/graphics/entities/asteroids/" .. filename,
            width = 512,
            height = 512,
            direction_count = 1,
            scale = scale_val
        }
        
        table.insert(compiled_variations, {
            color_texture = custom_color_layer,
            normal_map = base_var.normal_map,
            roughness_map = base_var.roughness_map,
            shadow_shift = base_var.shadow_shift or {0, 0}
        })
    end
    
    ast.graphics_set.variations = compiled_variations
    
    ast.graphics_set.rotation_speed = 0.001 
    ast.graphics_set.randomize_rotation_speed = true
    ast.graphics_set.normal_strength = 1.2
    ast.graphics_set.brightness = 1.3
    ast.graphics_set.specular_strength = 2
    ast.graphics_set.specular_power = 2
    
    return ast
end
local iridium_item, iridium_chunk = make_chunk_prototypes("iridium-asteroid-chunk", "iridium-chunk.png", "d", "metallic")
local beryllium_item, beryllium_chunk = make_chunk_prototypes("beryllium-asteroid-chunk", "beryllium-chunk.png", "e", "carbonic")
local pegmatite_item, pegmatite_chunk = make_chunk_prototypes("pegmatite-asteroid-chunk", "pegmatite-chunk.png", "f", "oxide")

data:extend({
    -- ==========================================
    -- GENERATE CHUNKS & ITEMS
    -- ==========================================
    iridium_item,
    iridium_chunk,
    beryllium_item,
    beryllium_chunk,
    pegmatite_item,
    pegmatite_chunk,

    -- ==========================================
    -- GENERATE IRIDIUM ROCKS
    -- ==========================================
    make_asteroid_rock("small", "iridium", "metallic", "iridium-asteroid-chunk", {
        "small-iridium-asteroid-1.png",
        "small-iridium-asteroid-2.png" 
    }),
    make_asteroid_rock("medium", "iridium", "metallic", "iridium-asteroid-chunk", {
        "medium-iridium-asteroid-1.png",
        "medium-iridium-asteroid-2.png"
    }),
    make_asteroid_rock("big", "iridium", "metallic", "iridium-asteroid-chunk", {
        "big-iridium-asteroid-1.png",
        "big-iridium-asteroid-2.png"
    }),

    -- ==========================================
    -- GENERATE BERYLLIUM ROCKS
    -- ==========================================
    make_asteroid_rock("small", "beryllium", "oxide", "beryllium-asteroid-chunk", {
        "small-beryllium-asteroid-1.png",
        "small-beryllium-asteroid-2.png"
    }),
    make_asteroid_rock("medium", "beryllium", "oxide", "beryllium-asteroid-chunk", {
        "medium-beryllium-asteroid-1.png",
        "medium-beryllium-asteroid-2.png"
    }),
    make_asteroid_rock("big", "beryllium", "oxide", "beryllium-asteroid-chunk", {
        "big-beryllium-asteroid-1.png",
        "big-beryllium-asteroid-2.png"
    }),

    -- ==========================================
    -- GENERATE PEGMATITE ROCKS
    -- ==========================================
    make_asteroid_rock("small", "pegmatite", "carbonic", "pegmatite-asteroid-chunk", {
        "small-pegmatite-asteroid-1.png",
        "small-pegmatite-asteroid-2.png"
    }),
    make_asteroid_rock("medium", "pegmatite", "carbonic", "pegmatite-asteroid-chunk", {
        "medium-pegmatite-asteroid-1.png",
        "medium-pegmatite-asteroid-2.png"
    }),
    make_asteroid_rock("big", "pegmatite", "carbonic", "pegmatite-asteroid-chunk", {
        "big-pegmatite-asteroid-1.png",
        "big-pegmatite-asteroid-2.png"
    })
})