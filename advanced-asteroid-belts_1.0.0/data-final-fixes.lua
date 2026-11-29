local solar_system_edge = data.raw["space-location"]["solar-system-edge"]
local shattered_planet = data.raw["space-location"]["shattered-planet"]
local promethium_science = data.raw["recipe"]["promethium-science-pack"]

if solar_system_edge then
    solar_system_edge.distance = 80 
end

if shattered_planet then
    shattered_planet.distance = 95 
end

if promethium_science then
  promethium_science.surface_conditions = {
    {
      property = "gravity",
      min = 0,
      max = 3
    }
  }
end