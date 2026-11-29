local util = require("util")

local regolith_concrete = util.table.deepcopy(data.raw.tile["concrete"])
regolith_concrete.name = "regolith-concrete"
regolith_concrete.minable.result = "regolith-concrete"

regolith_concrete.map_color = {r = 100, g = 100, b = 100}

-- ==========================================================
-- THE RECURSIVE TILE SWAPPER
-- ==========================================================
local function swap_tile_graphics(node)
    for k, v in pairs(node) do
        if type(v) == "string" and string.find(v, "__base__/graphics/terrain/concrete") then
            
            if not string.find(v, "normal") and not string.find(v, "roughness") then
                
                local file = string.match(v, "([^/]+)$") or ""
                
                file = string.gsub(file, "^hr%-", "")
                
                file = string.gsub(file, "concrete", "regolith-concrete")
                
                node[k] = "__advanced-asteroid-belts__/graphics/tiles/" .. file
            end
            
        elseif type(v) == "table" then
            swap_tile_graphics(v)
        end
    end
end

-- Scrub the deep-copied tile and inject your graphics
swap_tile_graphics(regolith_concrete)

data:extend({regolith_concrete})

-- ==========================================================
-- REGOLITH REFINED CONCRETE
-- ==========================================================
local regolith_refined = util.table.deepcopy(data.raw.tile["refined-concrete"])
regolith_refined.name = "regolith-refined-concrete"

regolith_refined.minable.result = "regolith-refined-concrete"

regolith_refined.map_color = {r = 130, g = 130, b = 130}

-- ==========================================================
-- THE RECURSIVE TINTER
-- ==========================================================
local function apply_tint_recursive(node, tint_color)
    for k, v in pairs(node) do
        if type(v) == "table" then
            if v.filename and type(v.filename) == "string" then
                v.tint = tint_color
            end
            apply_tint_recursive(v, tint_color)
        end
    end
end

local refined_tint = {r = 0.55, g = 0.6, b = 0.65, a = 1.0}

if regolith_refined.variants then
    apply_tint_recursive(regolith_refined.variants, refined_tint)
end

data:extend({regolith_refined})