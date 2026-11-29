-- scoria-tiles.lua

local tiles = {} 

-- 1. Lowlands/Craters
local scoria_flat = table.deepcopy(data.raw.tile["dust-flat"])
scoria_flat.name = "scoria-dust-flat"
scoria_flat.autoplace = { probability_expression = "10 - abs(scoria_elevation - 8)" }
scoria_flat.map_color = {r = 80, g = 80, b = 80} -- Dark Grey
table.insert(tiles, scoria_flat)

-- 2. Lower Slopes
local scoria_patchy = table.deepcopy(data.raw.tile["dust-patchy"])
scoria_patchy.name = "scoria-dust-patchy"
scoria_patchy.autoplace = { probability_expression = "10 - abs(scoria_elevation - 9.3)" }
scoria_patchy.map_color = {r = 95, g = 95, b = 95} -- Medium-Dark Grey
table.insert(tiles, scoria_patchy)

-- 3. Upper Slopes
local scoria_lumpy = table.deepcopy(data.raw.tile["dust-lumpy"])
scoria_lumpy.name = "scoria-dust-lumpy"
scoria_lumpy.autoplace = { probability_expression = "10 - abs(scoria_elevation - 10.6)" }
scoria_lumpy.map_color = {r = 110, g = 110, b = 110} -- Medium-Light Grey
table.insert(tiles, scoria_lumpy)

-- 4. Ridges/Peaks
local scoria_crests = table.deepcopy(data.raw.tile["dust-crests"])
scoria_crests.name = "scoria-dust-crests"
scoria_crests.autoplace = { probability_expression = "10 - abs(scoria_elevation - 12)" }
scoria_crests.map_color = {r = 125, g = 125, b = 125} -- Light Dusty Grey
table.insert(tiles, scoria_crests)

local scoria_void = table.deepcopy(data.raw.tile["empty-space"])
scoria_void.name = "scoria-void"

-- 5. The Edge of the World (Space)
local scoria_void = table.deepcopy(data.raw.tile["empty-space"])
scoria_void.name = "scoria-void"

scoria_void.autoplace = { 
    probability_expression = "(sqrt(x*x + y*y) - (1250 + multioctave_noise{x = x, y = y, seed0 = map_seed, seed1 = 777, octaves = 3, persistence = 0.6, input_scale = 1/128, output_scale = 150})) * 1000" 
}
table.insert(tiles, scoria_void)
data:extend(tiles)