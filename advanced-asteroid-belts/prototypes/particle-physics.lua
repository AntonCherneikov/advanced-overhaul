local util = require("util")

local function to_ingredients(packs)
  local ingredients = {}
  for _, pack in ipairs(packs) do
    table.insert(ingredients, {pack, 1})
  end
  return ingredients
end

local particle_physics_tech_packs = to_ingredients({
  "automation-science-pack",
  "logistic-science-pack",
  "chemical-science-pack",
  "production-science-pack",
  "utility-science-pack",
  "space-science-pack",
  "metallurgic-science-pack",
  "agricultural-science-pack",
  "electromagnetic-science-pack",
  "cryogenic-science-pack"
})

data:extend({
  {
    type = "technology",
    name = "particle-accelerator",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/particle-accelerator.png",
    enabled = false,
    icon_size = 256,
    effects = {
      { type = "unlock-recipe", recipe = "toroidal-coil-section" },
      { type = "unlock-recipe", recipe = "rf-accelerator-cryomodule" },
      { type = "unlock-recipe", recipe = "collider-detector-core" },
      { type = "unlock-recipe", recipe = "collider-shielding-segment" },
	  { type = "unlock-recipe", recipe = "beam-coherence-dataset"},
      { type = "unlock-recipe", recipe = "particle-accelerator" }
    },
    prerequisites = {
      "antiproton-confinement",
      "quantum-processor"
    },
    unit = {
      count = 3500,
      ingredients = particle_physics_tech_packs,
      time = 60
    }
  },
  {
    type = "technology",
    name = "positron-spallation-physics",
    icon = "__advanced-asteroid-belts__/graphics/icons/positron.png",
    icon_size = 256,
    enabled = false,
    effects = {
      { type = "unlock-recipe", recipe = "ion-beam-extraction" },
      { type = "unlock-recipe", recipe = "spallation-target" },
      { type = "unlock-recipe", recipe = "positron-spallation" },
      { type = "unlock-recipe", recipe = "positron-bottling" }
    },
    prerequisites = {
      "particle-accelerator"
    },
    unit = {
      count = 4000,
      ingredients = particle_physics_tech_packs,
      time = 60
    }
  },
  {
    type = "technology",
    name = "unbihexium-processing",
    icon = "__advanced-asteroid-belts__/graphics/icons/unbihexium-clad-plate.png",
    icon_size = 256,
    enabled = false,
    effects = {
      { type = "unlock-recipe", recipe = "unbihexium-fluorination" },
      { type = "unlock-recipe", recipe = "unbihexium-clad-plate" },
      { type = "unlock-recipe", recipe = "unbihexium-nuclei-isolation" },
      { type = "unlock-recipe", recipe = "unbihexium-nuclei-bottling" },
	  { type = "unlock-recipe", recipe = "unbihexium-positron-sparking" },
      { type = "unlock-recipe", recipe = "unbihexium-nuclei-unbottling" }
    },
    prerequisites = {
      "positron-spallation-physics"
    },
    unit = {
      count = 4500,
      ingredients = particle_physics_tech_packs,
      time = 60
    }
  },
  {
    type = "technology",
    name = "antihydrogen-synthesis",
    icon = "__advanced-asteroid-belts__/graphics/icons/antihydrogen.png",
    icon_size = 256,
    enabled = false,
    effects = {
      { type = "unlock-recipe", recipe = "antihydrogen-synthesis" },
      { type = "unlock-recipe", recipe = "fill-antimatter-cell" }
    },
    prerequisites = {
      "antiproton-confinement",
      "positron-spallation-physics",
      "unbihexium-processing"
    },
    unit = {
      count = 5000,
      ingredients = particle_physics_tech_packs,
      time = 60
    }
  }
})