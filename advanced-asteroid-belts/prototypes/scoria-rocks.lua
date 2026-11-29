-- scoria-rocks.lua
local function redirect_rock_graphics(pictures, new_dir)
    if not pictures then return end
    for _, pic in pairs(pictures) do
        if pic.filename then
            local file = string.match(pic.filename, "([^/]+)$") or ""
            pic.filename = new_dir .. "/" .. file
        end
        if pic.hr_version and pic.hr_version.filename then
            local hr_file = string.match(pic.hr_version.filename, "([^/]+)$") or ""
            pic.hr_version.filename = new_dir .. "/" .. hr_file
        end
    end
end

local scoria_rocks_to_extend = {}

-----------------------------------------------------------
-- 1. THE DECORATIVES (Feathered Scatter)
-----------------------------------------------------------

-- Tiny Rock (Widest scatter, bleeds far into the lower plains)
if data.raw["optimized-decorative"]["tiny-rock"] then
    local scoria_tiny = table.deepcopy(data.raw["optimized-decorative"]["tiny-rock"])
    scoria_tiny.name = "scoria-tiny-rock"
    redirect_rock_graphics(scoria_tiny.pictures, "__advanced-asteroid-belts__/graphics/entities/scoria/tiny-rock")
    
    scoria_tiny.autoplace.probability_expression = "max(0, (scoria_elevation - 9.5 + multioctave_noise{x = x, y = y, seed0 = map_seed, seed1 = 100, octaves = 2, persistence = 0.5, input_scale = 1/10, output_scale = 1}) * 0.4)" 
    scoria_tiny.autoplace.control = nil
    scoria_tiny.autoplace.peaks = nil
    
    table.insert(scoria_rocks_to_extend, scoria_tiny)
end

-- Small Rock (Medium scatter, hugs the lower ridges)
if data.raw["optimized-decorative"]["small-rock"] then
    local scoria_small = table.deepcopy(data.raw["optimized-decorative"]["small-rock"])
    scoria_small.name = "scoria-small-rock"
    redirect_rock_graphics(scoria_small.pictures, "__advanced-asteroid-belts__/graphics/entities/scoria/small-rock")
    
    scoria_small.autoplace.probability_expression = "max(0, (scoria_elevation - 9.8 + multioctave_noise{x = x, y = y, seed0 = map_seed, seed1 = 200, octaves = 2, persistence = 0.5, input_scale = 1/10, output_scale = 1}) * 0.3)" 
    scoria_small.autoplace.control = nil
    scoria_small.autoplace.peaks = nil
    
    table.insert(scoria_rocks_to_extend, scoria_small)
end

-- Medium Rock (Tighter scatter, stays closer to the peaks)
local base_medium = data.raw["optimized-decorative"]["medium-rock"] or data.raw["optimized-decorative"]["small-rock"]
if base_medium then
    local scoria_medium = table.deepcopy(base_medium)
    scoria_medium.name = "scoria-medium-rock"
    redirect_rock_graphics(scoria_medium.pictures, "__advanced-asteroid-belts__/graphics/entities/scoria/medium-rock")
    
    scoria_medium.autoplace.probability_expression = "max(0, (scoria_elevation - 10.2 + multioctave_noise{x = x, y = y, seed0 = map_seed, seed1 = 300, octaves = 2, persistence = 0.5, input_scale = 1/10, output_scale = 1}) * 0.2)" 
    scoria_medium.autoplace.control = nil
    scoria_medium.autoplace.peaks = nil
    
    table.insert(scoria_rocks_to_extend, scoria_medium)
end

-----------------------------------------------------------
-- 2. THE ENTITIES (Big, Huge)
-----------------------------------------------------------

-- Big Rock
if data.raw["simple-entity"]["big-rock"] then
    local scoria_big = table.deepcopy(data.raw["simple-entity"]["big-rock"])
    scoria_big.name = "scoria-big-rock"
    redirect_rock_graphics(scoria_big.pictures, "__advanced-asteroid-belts__/graphics/entities/scoria/big-rock")
    scoria_big.autoplace = { probability_expression = "max(0, (scoria_elevation - 10.5) * 0.03)" }
    scoria_big.map_color = {r = 65, g = 65, b = 65} 
    
    if scoria_big.minable then
        scoria_big.minable.results = {
            {type = "item", name = "regolith", amount_min = 10, amount_max = 20}
        }
    end
    
    table.insert(scoria_rocks_to_extend, scoria_big)
end

-- Huge Rock
if data.raw["simple-entity"]["huge-rock"] then
    local scoria_huge = table.deepcopy(data.raw["simple-entity"]["huge-rock"])
    scoria_huge.name = "scoria-huge-rock"
    redirect_rock_graphics(scoria_huge.pictures, "__advanced-asteroid-belts__/graphics/entities/scoria/huge-rock")
    scoria_huge.autoplace = { 
        probability_expression = "max(0, (scoria_elevation - 10.5) * 0.015) * (multioctave_noise{x = x, y = y, seed0 = map_seed, seed1 = 800, octaves = 2, persistence = 0.8, input_scale = 1/2, output_scale = 1} > 0)"
    }
    scoria_huge.map_color = {r = 65, g = 65, b = 65} 
    
    if scoria_huge.minable then
        scoria_huge.minable.results = {
            {type = "item", name = "regolith", amount_min = 20, amount_max = 50} 
        }
    end
    
    table.insert(scoria_rocks_to_extend, scoria_huge)
end

data:extend(scoria_rocks_to_extend)

local util = require("util")

-- ==========================================================
-- SCORIA CRATERS (Custom Built Prototypes)
-- ==========================================================
local dust_tint = {r = 0.6, g = 0.6, b = 0.6, a = 0.8}

local function build_crater_pictures(prefix, count, size)
    local pics = {}
    for i = 1, count do
        local num_str = string.format("%02d", i)
        table.insert(pics, {
            filename = "__advanced-asteroid-belts__/graphics/decoratives/" .. prefix .. "-" .. num_str .. ".png",
            width = size,
            height = size,
            tint = dust_tint
        })
    end
    return pics
end

data:extend({
    {
        type = "optimized-decorative",
        name = "scoria-crater",
        order = "b[crater]-a[standard]",
        render_layer = "decorative", 
        pictures = build_crater_pictures("scoria-crater", 20, 128),
        collision_box = {{-1.5, -1.5}, {1.5, 1.5}}, 
        autoplace = { probability_expression = "max(0, (scoria_elevation - 9.5) * 0.08)" }
    },
    
    {
        type = "optimized-decorative",
        name = "scoria-crater-huge",
        order = "b[crater]-b[huge]",
        render_layer = "decorative",
        pictures = build_crater_pictures("scoria-crater-huge", 14, 512),
        collision_box = {{-4, -4}, {4, 4}}, 
        autoplace = { probability_expression = "max(0, (scoria_elevation - 9.5) * 0.03)" }
    }
})