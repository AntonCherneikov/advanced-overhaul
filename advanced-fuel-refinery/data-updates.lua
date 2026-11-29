local function configure_chemical_thruster(thruster_entity)
  if not thruster_entity then return end

  thruster_entity.fuel_fluid_box.filter = nil
  thruster_entity.oxidizer_fluid_box.filter = nil

  for _, conn in pairs(thruster_entity.fuel_fluid_box.pipe_connections) do
    conn.connection_category = {"default"}
  end
  for _, conn in pairs(thruster_entity.oxidizer_fluid_box.pipe_connections) do
    conn.connection_category = {"default"}
  end
end

configure_chemical_thruster(data.raw["thruster"]["thruster"])

configure_chemical_thruster(data.raw["thruster"]["beryllium-thruster"])

local tech = data.raw["technology"]["magnetic-pinch-thruster"]
if tech then
  tech.effects = tech.effects or {}
  
  table.insert(tech.effects, {
    type = "unlock-recipe",
    recipe = "reaction-mass-from-water"
  })
  
  if data.raw.recipe["reaction-mass-from-ammonia"] then
    table.insert(tech.effects, {
      type = "unlock-recipe",
      recipe = "reaction-mass-from-ammonia"
    })
  end

  if data.raw.recipe["reaction-mass-from-fluoroketone"] then
    table.insert(tech.effects, {
      type = "unlock-recipe",
      recipe = "reaction-mass-from-fluoroketone"
    })
  end
end