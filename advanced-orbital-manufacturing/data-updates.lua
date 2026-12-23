-- =========================================================================
-- 1. ALLOW ALL LABS (INCLUDING BIOLABS) TO ACCEPT HEURISTIC DATASETS
-- =========================================================================
for _, lab in pairs(data.raw.lab) do
  if lab.inputs then
    local has_dataset = false
    for _, input in ipairs(lab.inputs) do
      if input == "heuristic-dataset" then
        has_dataset = true
        break
      end
    end
    if not has_dataset then
      table.insert(lab.inputs, "heuristic-dataset")
    end
  end
end

-- =========================================================================
-- 2. OVERWRITE SPACE AGE RESEARCH PRODUCTIVITY TO BE COMPUTE-EXCLUSIVE
-- =========================================================================
local research_prod = data.raw.technology["research-productivity"]
if research_prod then
  research_prod.prerequisites = {"compute-array"}
  research_prod.unit = {
    count_formula = "1.5^(L-1)*1000",
    ingredients = {
      {"heuristic-dataset", 1}
    },
    time = 60
  }
end

-- =========================================================================
-- 3. ADD QUANTUM COHERENCE TO QUANTUM STABILIZERS
-- =========================================================================

local qs = data.raw["assembling-machine"]["quantum-stabilizer"]
if qs then
  qs.module_slots = 2
  qs.allowed_effects = {"consumption", "speed", "productivity"}
  qs.allowed_module_categories = {"quantum-coherence"}
end

-- =========================================================================
-- 4. REACTOR CONTROLLER DATASET UNLOCKS
-- =========================================================================
local REACTOR_DATASET_UNLOCKS = {
  ["fusion-reactor"]                = "plasma-dynamics-dataset",
  ["advanced-breeder-reactor-tech"] = "neutron-flux-dataset"
}

for tech_name, recipe_name in pairs(REACTOR_DATASET_UNLOCKS) do
  local tech = data.raw.technology[tech_name]
  if tech and data.raw.recipe[recipe_name] then
    tech.effects = tech.effects or {}
    local already_added = false
    for _, effect in ipairs(tech.effects) do
      if effect.type == "unlock-recipe" and effect.recipe == recipe_name then
        already_added = true
        break
      end
    end
    if not already_added then
      table.insert(tech.effects, {
        type = "unlock-recipe",
        recipe = recipe_name
      })
    end
  end
end