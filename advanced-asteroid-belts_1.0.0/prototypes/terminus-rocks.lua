-- terminus-rocks.lua
local rock_tint = {r = 0.25, g = 0.30, b = 0.42, a = 1.0}

local function redirect_rock_graphics(pictures, new_dir)
    if not pictures then return end
    for _, pic in pairs(pictures) do
        if pic.filename then
            local file = string.match(pic.filename, "([^/]+)$") or ""
            pic.filename = new_dir .. "/" .. file
            pic.tint = rock_tint
        end
        if pic.hr_version and pic.hr_version.filename then
            local hr_file = string.match(pic.hr_version.filename, "([^/]+)$") or ""
            pic.hr_version.filename = new_dir .. "/" .. hr_file
            pic.hr_version.tint = rock_tint
        end
    end
end

local terminus_rocks_to_extend = {}

-----------------------------------------------------------
-- 1. THE DECORATIVES (Feathered Scatter)
-----------------------------------------------------------

-- Tiny Rock
if data.raw["optimized-decorative"]["tiny-rock"] then
    local terminus_tiny = table.deepcopy(data.raw["optimized-decorative"]["tiny-rock"])
    terminus_tiny.name = "terminus-tiny-rock"
    redirect_rock_graphics(terminus_tiny.pictures, "__advanced-asteroid-belts__/graphics/entities/scoria/tiny-rock")

    terminus_tiny.autoplace.probability_expression = "max(0, (terminus_elevation - 9.5 + multioctave_noise{x = x, y = y, seed0 = map_seed, seed1 = 101, octaves = 2, persistence = 0.5, input_scale = 1/10, output_scale = 1}) * 0.4)"
    terminus_tiny.autoplace.control = nil
    terminus_tiny.autoplace.peaks = nil

    table.insert(terminus_rocks_to_extend, terminus_tiny)
end

-- Small Rock
if data.raw["optimized-decorative"]["small-rock"] then
    local terminus_small = table.deepcopy(data.raw["optimized-decorative"]["small-rock"])
    terminus_small.name = "terminus-small-rock"
    redirect_rock_graphics(terminus_small.pictures, "__advanced-asteroid-belts__/graphics/entities/scoria/small-rock")

    terminus_small.autoplace.probability_expression = "max(0, (terminus_elevation - 9.8 + multioctave_noise{x = x, y = y, seed0 = map_seed, seed1 = 201, octaves = 2, persistence = 0.5, input_scale = 1/10, output_scale = 1}) * 0.3)"
    terminus_small.autoplace.control = nil
    terminus_small.autoplace.peaks = nil

    table.insert(terminus_rocks_to_extend, terminus_small)
end

-- Medium Rock
local base_medium = data.raw["optimized-decorative"]["medium-rock"] or data.raw["optimized-decorative"]["small-rock"]
if base_medium then
    local terminus_medium = table.deepcopy(base_medium)
    terminus_medium.name = "terminus-medium-rock"
    redirect_rock_graphics(terminus_medium.pictures, "__advanced-asteroid-belts__/graphics/entities/scoria/medium-rock")

    terminus_medium.autoplace.probability_expression = "max(0, (terminus_elevation - 10.2 + multioctave_noise{x = x, y = y, seed0 = map_seed, seed1 = 301, octaves = 2, persistence = 0.5, input_scale = 1/10, output_scale = 1}) * 0.2)"
    terminus_medium.autoplace.control = nil
    terminus_medium.autoplace.peaks = nil

    table.insert(terminus_rocks_to_extend, terminus_medium)
end

-----------------------------------------------------------
-- 2. THE ENTITIES (Big, Huge)
-----------------------------------------------------------

-- Big Rock
if data.raw["simple-entity"]["big-rock"] then
    local terminus_big = table.deepcopy(data.raw["simple-entity"]["big-rock"])
    terminus_big.name = "terminus-big-rock"
    redirect_rock_graphics(terminus_big.pictures, "__advanced-asteroid-belts__/graphics/entities/scoria/big-rock")
    terminus_big.autoplace = { probability_expression = "max(0, (terminus_elevation - 10.5) * 0.03)" }
    terminus_big.map_color = {r = 15, g = 20, b = 30}

    if terminus_big.minable then
        terminus_big.minable.results = {
            {type = "item", name = "regolith", amount_min = 10, amount_max = 20},
            {type = "item", name = "ice", amount_min = 5, amount_max = 10},
            {type = "item", name = "helium-3-crystal", amount = 1, independent_probability = 0.15}
        }
    end

    table.insert(terminus_rocks_to_extend, terminus_big)
end

-- Huge Rock
if data.raw["simple-entity"]["huge-rock"] then
    local terminus_huge = table.deepcopy(data.raw["simple-entity"]["huge-rock"])
    terminus_huge.name = "terminus-huge-rock"
    redirect_rock_graphics(terminus_huge.pictures, "__advanced-asteroid-belts__/graphics/entities/scoria/huge-rock")
    terminus_huge.autoplace = {
        probability_expression = "max(0, (terminus_elevation - 10.5) * 0.015) * (multioctave_noise{x = x, y = y, seed0 = map_seed, seed1 = 801, octaves = 2, persistence = 0.8, input_scale = 1/2, output_scale = 1} > 0)"
    }
    terminus_huge.map_color = {r = 15, g = 20, b = 30}

    if terminus_huge.minable then
        terminus_huge.minable.results = {
            {type = "item", name = "regolith", amount_min = 20, amount_max = 50},
            {type = "item", name = "ice", amount_min = 10, amount_max = 25},
            {type = "item", name = "helium-3-crystal", amount = 1, independent_probability = 0.25}
        }
    end

    table.insert(terminus_rocks_to_extend, terminus_huge)
end

data:extend(terminus_rocks_to_extend)

-- ==========================================================
-- TERMINUS CRATERS
-- ==========================================================
local dust_tint = {r = 0.18, g = 0.22, b = 0.32, a = 0.85}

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
        name = "terminus-crater",
        order = "b[crater]-a[standard]",
        render_layer = "decorative",
        pictures = build_crater_pictures("scoria-crater", 20, 128),
        collision_box = {{-1.5, -1.5}, {1.5, 1.5}},
        autoplace = { probability_expression = "max(0, (terminus_elevation - 9.5) * 0.08)" }
    },
    {
        type = "optimized-decorative",
        name = "terminus-crater-huge",
        order = "b[crater]-b[huge]",
        render_layer = "decorative",
        pictures = build_crater_pictures("scoria-crater-huge", 14, 512),
        collision_box = {{-4, -4}, {4, 4}},
        autoplace = { probability_expression = "max(0, (terminus_elevation - 9.5) * 0.03)" }
    }
})