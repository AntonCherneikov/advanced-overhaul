-- AAB data-updates.lua
local util = require("util")

-- ==========================================
-- GLOBAL ASTEROID TUNING KNOBS
-- ==========================================
local PARKED_MULT     = 1.0    -- Multiplier for all parked asteroid belts / orbits
local TRANSIT_NERF    = 0.002  -- Deep-space stepped routes (Trojan belts, Terminus, Edge)
local TAPER_NERF      = 0.05   -- Mid-range tapered routes (Nauvian Ring / Scoria / Coriolis)
local MOON_HOP_NERF   = 0.05   -- Short Coriolis moon hops (Aquilo, Scoria)
local SCRAP_RING_MULT = 1.0    -- Fulgora Kessler Ring (1.0 = full original density)
-- ==========================================
-- SPAWN HELPER FUNCTIONS
-- ==========================================
local function get_vanilla_spawns(planet1, planet2)
    local conn = data.raw["space-connection"][planet1 .. "-" .. planet2] or
                 data.raw["space-connection"][planet2 .. "-" .. planet1]
    if conn and conn.asteroid_spawn_definitions then
        return util.table.deepcopy(conn.asteroid_spawn_definitions)
    end
    return {}
end

local function make_parked_spawns(base_list)
    local result = util.table.deepcopy(base_list)
    for _, spawn in pairs(result) do
        spawn.probability = (spawn.probability or 0.01) * PARKED_MULT
        spawn.angle_when_stopped = 0.5
    end
    return result
end

-- Flat density across short moon hops
local function generate_flat_spawns(flat_list, nerf)
    local mult = nerf or MOON_HOP_NERF
    local formatted_spawns = {}

    for _, item in ipairs(flat_list) do
        local prob = (item.probability or 0.01) * mult
        table.insert(formatted_spawns, {
            type = item.type,
            asteroid = item.asteroid,
            spawn_points = {
                { distance = 0.0, probability = prob, speed = item.speed },
                { distance = 1.0, probability = prob, speed = item.speed }
            }
        })
    end

    return formatted_spawns
end

-- Tapers asteroid density down to zero as you approach destination
local function generate_tapered_spawns(flat_list, nerf)
    local mult = nerf or TAPER_NERF
    local formatted_spawns = {}

    for _, item in ipairs(flat_list) do
        local prob = (item.probability or 0.01) * mult
        table.insert(formatted_spawns, {
            type = item.type,
            asteroid = item.asteroid,
            spawn_points = {
                { distance = 0.0, probability = prob,       speed = item.speed },
                { distance = 0.5, probability = prob,       speed = item.speed },
                { distance = 0.8, probability = prob * 0.2, speed = item.speed },
                { distance = 1.0, probability = 0.0,        speed = item.speed }
            }
        })
    end

    return formatted_spawns
end

-- Stepped deep-space route curve (mild departure, quiet mid-cruise, intense arrival)
local function generate_trojan_route(parked_table, nerf)
    local mult = nerf or TRANSIT_NERF
    local route_spawns = {}

    for _, item in pairs(parked_table) do
        local base_prob = item.probability or 0.01
        local base_speed = item.speed or 0.1
        local adjusted_prob = base_prob * mult

        table.insert(route_spawns, {
            type = item.type,
            asteroid = item.asteroid,
            spawn_points = {
                { distance = 0.00, probability = adjusted_prob * 0.12, speed = base_speed },
                { distance = 0.20, probability = adjusted_prob * 0.12, speed = base_speed },
                { distance = 0.21, probability = adjusted_prob * 0.02, speed = base_speed },
                { distance = 0.65, probability = adjusted_prob * 0.02, speed = base_speed },
                { distance = 0.66, probability = adjusted_prob * 0.25, speed = base_speed },
                { distance = 0.80, probability = adjusted_prob * 0.25, speed = base_speed },
                { distance = 0.81, probability = adjusted_prob * 0.75, speed = base_speed },
                { distance = 0.88, probability = adjusted_prob * 0.75, speed = base_speed },
                { distance = 0.89, probability = adjusted_prob * 1.00, speed = base_speed },
                { distance = 1.00, probability = adjusted_prob * 1.00, speed = base_speed }
            }
        })
    end

    return route_spawns
end

local function buff_meteor_defenses(asteroid_name)
    local ast = data.raw["asteroid"][asteroid_name]
    if ast then
        ast.max_health = (ast.max_health or 100) * 2
        ast.resistances = ast.resistances or {}
        table.insert(ast.resistances, {
            type = "laser",
            percent = 75
        })
    end
end

-- ==========================================
-- TECH PREREQUISITES & MOON SCALING
-- ==========================================
local edge_tech = data.raw["technology"]["stellar-discovery-solar-system-edge"]
if edge_tech then
    edge_tech.prerequisites = edge_tech.prerequisites or {}
    table.insert(edge_tech.prerequisites, "discovery-terminus")
end

local moons = {"fulgora", "aquilo"}
local scale_factor = 0.66
for _, moon_name in pairs(moons) do
    local moon = data.raw["planet"][moon_name]
    if moon and moon.magnitude then
        moon.magnitude = moon.magnitude * scale_factor
    end
end

-- ==========================================
-- PARKED BELT & ROUTE BASE SPAWN TABLES
-- ==========================================
local icarus_spawns = {
    { type = "asteroid-chunk", asteroid = "metallic-asteroid-chunk",  probability = 0.0375, speed = 0.1 },
    { type = "asteroid-chunk", asteroid = "carbonic-asteroid-chunk",  probability = 0.0100, speed = 0.1 },
    { type = "asteroid-chunk", asteroid = "oxide-asteroid-chunk",     probability = 0.0025, speed = 0.1 },
    { type = "asteroid-chunk", asteroid = "pegmatite-asteroid-chunk", probability = 0.0050, speed = 0.1 },
    { type = "entity", asteroid = "small-metallic-asteroid",   probability = 0.025, speed = 0.1 },
    { type = "entity", asteroid = "medium-metallic-asteroid",  probability = 0.015, speed = 0.1 },
    { type = "entity", asteroid = "small-carbonic-asteroid",   probability = 0.008, speed = 0.1 },
    { type = "entity", asteroid = "medium-carbonic-asteroid",  probability = 0.004, speed = 0.1 },
    { type = "entity", asteroid = "small-pegmatite-asteroid",  probability = 0.032, speed = 0.1 },
    { type = "entity", asteroid = "medium-pegmatite-asteroid", probability = 0.016, speed = 0.1 },
    { type = "entity", asteroid = "small-oxide-asteroid",      probability = 0.003, speed = 0.1 },
    { type = "entity", asteroid = "small-iridium-asteroid",    probability = 0.006, speed = 0.1 }
}

local nauvian_spawns = {
    { type = "asteroid-chunk", asteroid = "metallic-asteroid-chunk",  probability = 0.0275, speed = 0.01 },
    { type = "asteroid-chunk", asteroid = "carbonic-asteroid-chunk",  probability = 0.0250, speed = 0.01 },
    { type = "asteroid-chunk", asteroid = "oxide-asteroid-chunk",     probability = 0.0225, speed = 0.01 },
    { type = "entity", asteroid = "small-carbonic-asteroid",  probability = 0.015, speed = 0.1 },
    { type = "entity", asteroid = "medium-carbonic-asteroid", probability = 0.008, speed = 0.1 },
    { type = "entity", asteroid = "small-metallic-asteroid",  probability = 0.010, speed = 0.1 },
    { type = "entity", asteroid = "medium-metallic-asteroid", probability = 0.008, speed = 0.1 },
    { type = "entity", asteroid = "small-oxide-asteroid",     probability = 0.010, speed = 0.1 },
    { type = "entity", asteroid = "medium-oxide-asteroid",    probability = 0.008, speed = 0.1 },
    { type = "entity", asteroid = "small-beryllium-asteroid", probability = 0.001, speed = 0.1 },
    { type = "asteroid-chunk", asteroid = "iridium-asteroid-chunk",   probability = 0.002, speed = 0.1 },
    { type = "asteroid-chunk", asteroid = "beryllium-asteroid-chunk", probability = 0.002, speed = 0.1 }
}

local deep_space_spawns = {
    { type = "asteroid-chunk", asteroid = "metallic-asteroid-chunk",  probability = 0.02,  speed = 0.1 },
    { type = "asteroid-chunk", asteroid = "carbonic-asteroid-chunk",  probability = 0.02,  speed = 0.1 },
    { type = "asteroid-chunk", asteroid = "oxide-asteroid-chunk",     probability = 0.02,  speed = 0.1 },
    { type = "entity", asteroid = "medium-metallic-asteroid", probability = 0.01, speed = 0.1 },
    { type = "entity", asteroid = "huge-metallic-asteroid",   probability = 0.01, speed = 0.1 },
    { type = "entity", asteroid = "medium-carbonic-asteroid", probability = 0.01, speed = 0.1 },
    { type = "entity", asteroid = "huge-carbonic-asteroid",   probability = 0.01, speed = 0.1 },
    { type = "entity", asteroid = "medium-oxide-asteroid",    probability = 0.01, speed = 0.1 },
    { type = "entity", asteroid = "huge-oxide-asteroid",      probability = 0.01, speed = 0.1 },
    { type = "asteroid-chunk", asteroid = "iridium-asteroid-chunk",   probability = 0.002, speed = 0.1 },
    { type = "asteroid-chunk", asteroid = "beryllium-asteroid-chunk", probability = 0.002, speed = 0.1 }
}

-- Iliad Cluster (Beryllium Rich, Very Dangerous)
local iliad_spawns = {
    { type = "asteroid-chunk", asteroid = "metallic-asteroid-chunk",  probability = 0.20,  speed = 0.1 },
    { type = "asteroid-chunk", asteroid = "carbonic-asteroid-chunk",  probability = 0.20,  speed = 0.1 },
    { type = "asteroid-chunk", asteroid = "oxide-asteroid-chunk",     probability = 0.20,  speed = 0.1 },
    { type = "asteroid-chunk", asteroid = "beryllium-asteroid-chunk", probability = 0.375, speed = 0.1 },
    { type = "entity", asteroid = "medium-metallic-asteroid",  probability = 0.01,  speed = 0.1 },
    { type = "entity", asteroid = "huge-metallic-asteroid",    probability = 0.01,  speed = 0.1 },
    { type = "entity", asteroid = "medium-carbonic-asteroid",  probability = 0.01,  speed = 0.1 },
    { type = "entity", asteroid = "huge-carbonic-asteroid",    probability = 0.005, speed = 0.05 },
    { type = "entity", asteroid = "medium-oxide-asteroid",     probability = 0.01,  speed = 0.1 },
    { type = "entity", asteroid = "huge-oxide-asteroid",       probability = 0.005, speed = 0.05 },
    { type = "entity", asteroid = "small-beryllium-asteroid",  probability = 0.015, speed = 0.1 },
    { type = "entity", asteroid = "medium-beryllium-asteroid", probability = 0.02,  speed = 0.1 },
    { type = "entity", asteroid = "big-beryllium-asteroid",    probability = 0.03,  speed = 0.1 }
}

-- Achaean Drift (Iridium Rich, Very Dangerous)
local achaean_spawns = {
    { type = "asteroid-chunk", asteroid = "metallic-asteroid-chunk", probability = 0.20,  speed = 0.1 },
    { type = "asteroid-chunk", asteroid = "carbonic-asteroid-chunk", probability = 0.20,  speed = 0.1 },
    { type = "asteroid-chunk", asteroid = "oxide-asteroid-chunk",    probability = 0.20,  speed = 0.1 },
    { type = "asteroid-chunk", asteroid = "iridium-asteroid-chunk",  probability = 0.375, speed = 0.1 },
    { type = "entity", asteroid = "medium-metallic-asteroid", probability = 0.01,  speed = 0.1 },
    { type = "entity", asteroid = "huge-metallic-asteroid",   probability = 0.01,  speed = 0.1 },
    { type = "entity", asteroid = "medium-carbonic-asteroid", probability = 0.01,  speed = 0.1 },
    { type = "entity", asteroid = "huge-carbonic-asteroid",   probability = 0.005, speed = 0.05 },
    { type = "entity", asteroid = "medium-oxide-asteroid",    probability = 0.01,  speed = 0.1 },
    { type = "entity", asteroid = "huge-oxide-asteroid",      probability = 0.005, speed = 0.05 },
    { type = "entity", asteroid = "small-iridium-asteroid",   probability = 0.015, speed = 0.1 },
    { type = "entity", asteroid = "medium-iridium-asteroid",  probability = 0.02,  speed = 0.1 },
    { type = "entity", asteroid = "big-iridium-asteroid",     probability = 0.03,  speed = 0.1 }
}

-- Coriolis Route Base Tables (moved from Coriolis mod)
local nauvian_coriolis_spawns = {
    { type = "asteroid-chunk", asteroid = "metallic-asteroid-chunk", probability = 0.0125, speed = 0.01 },
    { type = "asteroid-chunk", asteroid = "carbonic-asteroid-chunk", probability = 0.0250, speed = 0.01 },
    { type = "asteroid-chunk", asteroid = "oxide-asteroid-chunk",    probability = 0.0120, speed = 0.01 },
    { type = "entity", asteroid = "small-carbonic-asteroid",  probability = 0.012, speed = 0.1 },
    { type = "entity", asteroid = "medium-carbonic-asteroid", probability = 0.008, speed = 0.1 },
    { type = "entity", asteroid = "small-metallic-asteroid",  probability = 0.008, speed = 0.1 },
    { type = "entity", asteroid = "medium-metallic-asteroid", probability = 0.005, speed = 0.1 },
    { type = "entity", asteroid = "small-oxide-asteroid",     probability = 0.016, speed = 0.1 },
    { type = "entity", asteroid = "medium-oxide-asteroid",    probability = 0.012, speed = 0.1 },
    { type = "entity", asteroid = "big-oxide-asteroid",       probability = 0.001, speed = 0.05 }
}

local coriolis_aquilo_spawns = {
    { type = "asteroid-chunk", asteroid = "metallic-asteroid-chunk", probability = 0.0125, speed = 0.01 },
    { type = "asteroid-chunk", asteroid = "carbonic-asteroid-chunk", probability = 0.0250, speed = 0.01 },
    { type = "asteroid-chunk", asteroid = "oxide-asteroid-chunk",    probability = 0.0120, speed = 0.01 },
    { type = "entity", asteroid = "small-carbonic-asteroid",  probability = 0.012, speed = 0.1 },
    { type = "entity", asteroid = "medium-carbonic-asteroid", probability = 0.008, speed = 0.1 },
    { type = "entity", asteroid = "big-carbonic-asteroid",    probability = 0.002, speed = 0.05 },
    { type = "entity", asteroid = "small-metallic-asteroid",  probability = 0.008, speed = 0.1 },
    { type = "entity", asteroid = "medium-metallic-asteroid", probability = 0.005, speed = 0.1 },
    { type = "entity", asteroid = "big-metallic-asteroid",    probability = 0.002, speed = 0.05 },
    { type = "entity", asteroid = "small-oxide-asteroid",     probability = 0.016, speed = 0.1 },
    { type = "entity", asteroid = "medium-oxide-asteroid",    probability = 0.012, speed = 0.1 },
    { type = "entity", asteroid = "big-oxide-asteroid",       probability = 0.005, speed = 0.05 }
}

local coriolis_terminus_spawns = {
    { type = "asteroid-chunk", asteroid = "metallic-asteroid-chunk", probability = 0.20,  speed = 0.1 },
    { type = "asteroid-chunk", asteroid = "carbonic-asteroid-chunk", probability = 0.20,  speed = 0.1 },
    { type = "asteroid-chunk", asteroid = "oxide-asteroid-chunk",    probability = 0.20,  speed = 0.1 },
    { type = "asteroid-chunk", asteroid = "iridium-asteroid-chunk",  probability = 0.375, speed = 0.1 },
    { type = "entity", asteroid = "medium-metallic-asteroid", probability = 0.01,  speed = 0.1 },
    { type = "entity", asteroid = "huge-metallic-asteroid",   probability = 0.01,  speed = 0.1 },
    { type = "entity", asteroid = "medium-carbonic-asteroid", probability = 0.01,  speed = 0.1 },
    { type = "entity", asteroid = "huge-carbonic-asteroid",   probability = 0.005, speed = 0.05 },
    { type = "entity", asteroid = "medium-oxide-asteroid",    probability = 0.01,  speed = 0.1 },
    { type = "entity", asteroid = "huge-oxide-asteroid",      probability = 0.005, speed = 0.05 },
    { type = "entity", asteroid = "small-iridium-asteroid",   probability = 0.015, speed = 0.1 },
    { type = "entity", asteroid = "medium-iridium-asteroid",  probability = 0.02,  speed = 0.1 },
	{ type = "entity", asteroid = "small-beryllium-asteroid",  probability = 0.015, speed = 0.1 },
    { type = "entity", asteroid = "medium-beryllium-asteroid", probability = 0.02,  speed = 0.1 }
}

-- ==========================================
-- APPLY PARKED ORBIT SPAWNS
-- ==========================================
if data.raw["space-location"]["icarus-expanse"] then
    data.raw["space-location"]["icarus-expanse"].asteroid_spawn_definitions = make_parked_spawns(icarus_spawns)
end
if data.raw["space-location"]["nauvian-ring"] then
    data.raw["space-location"]["nauvian-ring"].asteroid_spawn_definitions = make_parked_spawns(nauvian_spawns)
end
if data.raw["planet"]["scoria"] then
    data.raw["planet"]["scoria"].asteroid_spawn_definitions = make_parked_spawns(nauvian_spawns)
end
if data.raw["space-location"]["achaean-drift"] then
    data.raw["space-location"]["achaean-drift"].asteroid_spawn_definitions = make_parked_spawns(achaean_spawns)
end
if data.raw["space-location"]["iliad-cluster"] then
    data.raw["space-location"]["iliad-cluster"].asteroid_spawn_definitions = make_parked_spawns(iliad_spawns)
end
if data.raw["planet"]["terminus"] then
    data.raw["planet"]["terminus"].asteroid_spawn_definitions = make_parked_spawns(deep_space_spawns)
end

-- ==========================================
-- APPLY ALL SPACE CONNECTION SPAWNS (AAB + CORIOLIS)
-- ==========================================
-- Inner Belt Routes
if data.raw["space-connection"]["vulcanus-to-icarus-expanse"] then
    data.raw["space-connection"]["vulcanus-to-icarus-expanse"].asteroid_spawn_definitions = get_vanilla_spawns("vulcanus", "gleba")
end
if data.raw["space-connection"]["nauvis-to-nauvian-ring"] then
    data.raw["space-connection"]["nauvis-to-nauvian-ring"].asteroid_spawn_definitions = generate_tapered_spawns(nauvian_spawns)
end
if data.raw["space-connection"]["gleba-to-nauvian-ring"] then
    data.raw["space-connection"]["gleba-to-nauvian-ring"].asteroid_spawn_definitions = generate_tapered_spawns(nauvian_spawns)
end
if data.raw["space-connection"]["scoria-to-nauvian-ring"] then
    data.raw["space-connection"]["scoria-to-nauvian-ring"].asteroid_spawn_definitions = generate_flat_spawns(nauvian_spawns)
end

-- Coriolis Transit & Moon Routes
if data.raw["space-connection"]["nauvian-ring-coriolis"] then
    data.raw["space-connection"]["nauvian-ring-coriolis"].asteroid_spawn_definitions = generate_tapered_spawns(nauvian_coriolis_spawns)
end
if data.raw["space-connection"]["coriolis-to-scoria"] then
    data.raw["space-connection"]["coriolis-to-scoria"].asteroid_spawn_definitions = generate_tapered_spawns(nauvian_coriolis_spawns)
end
if data.raw["space-connection"]["coriolis-aquilo"] then
    data.raw["space-connection"]["coriolis-aquilo"].asteroid_spawn_definitions = generate_flat_spawns(coriolis_aquilo_spawns)
end
if data.raw["space-connection"]["coriolis-fulgora"] then
    local fulgora_spawns = {}
    if data.raw["asteroid"]["small-scrap-asteroid"] then
        table.insert(fulgora_spawns, {
            type = "entity",
            asteroid = "small-scrap-asteroid",
            spawn_points = {
                { distance = 0.0, probability = 0.00 * SCRAP_RING_MULT, speed = 0.2 },
                { distance = 0.5, probability = 0.01 * SCRAP_RING_MULT, speed = 0.2 },
                { distance = 0.8, probability = 0.08 * SCRAP_RING_MULT, speed = 0.2 },
                { distance = 0.9, probability = 0.15 * SCRAP_RING_MULT, speed = 0.2 },
                { distance = 1.0, probability = 0.25 * SCRAP_RING_MULT, speed = 0.2 }
            }
        })
    end
    data.raw["space-connection"]["coriolis-fulgora"].asteroid_spawn_definitions = fulgora_spawns
end

-- Outer Trojan & Deep Space Routes
if data.raw["space-connection"]["coriolis-to-achaean-drift"] then
    data.raw["space-connection"]["coriolis-to-achaean-drift"].asteroid_spawn_definitions = generate_trojan_route(achaean_spawns)
end
if data.raw["space-connection"]["coriolis-to-iliad-cluster"] then
    data.raw["space-connection"]["coriolis-to-iliad-cluster"].asteroid_spawn_definitions = generate_trojan_route(iliad_spawns)
end
if data.raw["space-connection"]["coriolis-terminus"] then
    data.raw["space-connection"]["coriolis-terminus"].asteroid_spawn_definitions = generate_trojan_route(coriolis_terminus_spawns)
end
if data.raw["space-connection"]["terminus-to-solar-system-edge"] then
    data.raw["space-connection"]["terminus-to-solar-system-edge"].asteroid_spawn_definitions = generate_trojan_route(deep_space_spawns)
end

-- ==========================================
-- SEVER REMAINING VANILLA ROUTES
-- ==========================================
local severed_routes = {
    { node1 = "nauvis", node2 = "fulgora" },
    { node1 = "gleba",  node2 = "fulgora" },
    { node1 = "gleba",  node2 = "aquilo" },
    { node1 = "aquilo", node2 = "solar-system-edge" }
}

for connection_name, connection in pairs(data.raw["space-connection"]) do
    for _, pair in ipairs(severed_routes) do
        if (connection.from == pair.node1 and connection.to == pair.node2) or
           (connection.from == pair.node2 and connection.to == pair.node1) then
            data.raw["space-connection"][connection_name] = nil
        end
    end
end

-- ==========================================
-- METEOR STORM DEFENSES, RECIPES & STACK SIZES
-- ==========================================
local storm_meteors = {
    "small-metallic-asteroid",
    "small-carbonic-asteroid",
    "small-oxide-asteroid"
}

for _, name in pairs(storm_meteors) do
    buff_meteor_defenses(name)
end

if data.raw["recipe"]["advanced-breeder-reactor"] then
    table.insert(
        data.raw["recipe"]["advanced-breeder-reactor"].ingredients,
        { type = "item", name = "beryllium-carbide", amount = 250 }
    )
end

if data.raw["recipe"]["neptunium-fuel-cell"] then
    table.insert(
        data.raw["recipe"]["neptunium-fuel-cell"].ingredients,
        { type = "item", name = "beryllium-carbide", amount = 6 }
    )
end

local custom_stack_size = settings.startup["asteroid-chunk-stack-size"].value

local chunk_list = {
    "metallic-asteroid-chunk",
    "carbonic-asteroid-chunk",
    "oxide-asteroid-chunk",
    "promethium-asteroid-chunk",
    "iridium-asteroid-chunk",
    "beryllium-asteroid-chunk"
}

if mods["advanced-electromagnetism"] then
    table.insert(chunk_list, "scrap-asteroid-chunk")
end

for _, item in pairs(chunk_list) do
    if data.raw["item"][item] then
        data.raw["item"][item].stack_size = custom_stack_size
    end
end

-- ============================================================================
-- CONVERT ASTEROID BELTS TO ORBITAL PLANETS (AT THE VERY END OF DATA-UPDATES)
-- ============================================================================
local belt_names = {
    "icarus-expanse",
    "nauvian-ring",
    "achaean-drift",
    "iliad-cluster"
}

for _, name in ipairs(belt_names) do
    local loc = data.raw["space-location"][name]
    if loc then
        local belt_planet = util.table.deepcopy(loc)
        belt_planet.type = "planet"
        belt_planet.map_gen_settings = nil
        data:extend({ belt_planet })
        data.raw["space-location"][name] = nil
    end
end