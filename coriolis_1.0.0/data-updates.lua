-- coriolis data-updates.lua

-- ==========================================
-- 1. CLUSTER THE ORBITS (MOON ILLUSION)
-- ==========================================
if data.raw.planet["fulgora"] then
  data.raw.planet["fulgora"].orbit = nil
  data.raw.planet["fulgora"].distance = 34
  data.raw.planet["fulgora"].orientation = 0.24
end

if data.raw.planet["aquilo"] then
  data.raw.planet["aquilo"].orbit = nil
  data.raw.planet["aquilo"].distance = 36
  data.raw.planet["aquilo"].orientation = 0.26
end

-- ==========================================
-- 2. SEVER VANILLA ROUTES
-- ==========================================
local connections_to_delete = {}

for name, connection in pairs(data.raw["space-connection"]) do
  if connection.from == "fulgora" or connection.to == "fulgora" or
     connection.from == "aquilo" or connection.to == "aquilo" then
    table.insert(connections_to_delete, name)
  end
end

for _, name in ipairs(connections_to_delete) do
  data.raw["space-connection"][name] = nil
end

-- ==========================================
-- 3. CREATE EXCLUSIVE CORIOLIS ROUTES
--    (Asteroid spawns are populated by Advanced Asteroid Belts)
-- ==========================================
data:extend({
  {
    type = "space-connection",
    name = "nauvian-ring-coriolis",
    icon = "__coriolis__/graphics/icons/coriolis.png",
    icon_size = 64,
    subgroup = "planet-connections",
    from = "nauvian-ring",
    to = "coriolis",
    length = 60000,
    asteroid_spawn_definitions = {}
  },
  {
    type = "space-connection",
    name = "coriolis-terminus",
    icon = "__coriolis__/graphics/icons/coriolis.png",
    icon_size = 64,
    subgroup = "planet-connections",
    from = "coriolis",
    to = "terminus",
    length = 80000,
    asteroid_spawn_definitions = {}
  },
  {
    type = "space-connection",
    name = "coriolis-fulgora",
    icon = "__coriolis__/graphics/icons/coriolis.png",
    icon_size = 64,
    subgroup = "planet-connections",
    from = "coriolis",
    to = "fulgora",
    length = 4000,
    asteroid_spawn_definitions = {}
  },
  {
    type = "space-connection",
    name = "coriolis-aquilo",
    icon = "__coriolis__/graphics/icons/coriolis.png",
    icon_size = 64,
    subgroup = "planet-connections",
    from = "coriolis",
    to = "aquilo",
    length = 2500,
    asteroid_spawn_definitions = {}
  }
})