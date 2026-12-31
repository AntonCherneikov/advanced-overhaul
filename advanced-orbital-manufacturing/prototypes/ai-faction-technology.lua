-- prototypes/ai-faction-technology.lua
-- Sequential heuristic-only technology tree exclusive to aom_ai_faction.
-- Required at the bottom of data-updates.lua so cross-mod secret recipes
-- (such as aom-ai-sic-polymerization) already exist in data.raw.recipe.

local AI_TECH_TIERS = {
  -- Tier 1: Compact He-3 / D-He3 Fusion
  {
    name = "aom-ai-tech-fusion",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/ai-fusion-reactor.png",
    icon_size = 256,
    count = 250,
    time = 30,
    recipes = {
      "aom-ai-he3-fusion",
      "aom-ai-d-he3-fusion"
    }
  },

  -- Tier 2: SiC-Catalyzed Dry Co-Polymerization (Methane + CO2 -> Plastic)
  {
    name = "aom-ai-tech-sic-polymerization",
    icon = "__base__/graphics/technology/plastics.png",
    icon_size = 256,
    tint = { r = 0.45, g = 0.92, b = 1.0, a = 1.0 },
    count = 500,
    time = 30,
    recipes = {
      "aom-ai-sic-polymerization"
    }
  },

  -- Tier 3: Autonomous Mk3 Controller Synthesis (Tensor Shards)
  {
    name = "aom-ai-tech-shard-synthesis",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/orbital-research-laboratory-icon.png",
    icon_size = 256,
    tint = { r = 0.55, g = 0.90, b = 1.0, a = 1.0 },
    count = 1000,
    time = 30,
    recipes = {
      "aom-ai-synth-tensor-stabilization-controller-3",
      "aom-ai-synth-blackbody-harmonic-controller-3",
      "aom-ai-synth-mhd-plasma-controller-3",
      "aom-ai-synth-luminosity-optics-controller-3",
      "aom-ai-synth-quantum-coherence-controller-3",
      "aom-ai-synth-deflector-harmonics-controller-3",
      "aom-ai-synth-neutron-flux-controller-3"
    }
  }

  -- Future tiers (uncomment as you add their secret recipes):
  -- {
  --   name = "aom-ai-tech-photonic-compute",
  --   icon = "__advanced-orbital-manufacturing__/graphics/icons/orbital-research-laboratory-icon.png",
  --   icon_size = 256,
  --   count = 1500,
  --   time = 30,
  --   recipes = { "aom-ai-photonic-processor" }
  -- }
}

local techs_to_extend = {}
local prev_tech_name = nil

for idx, spec in ipairs(AI_TECH_TIERS) do
  local effects = {}
  for _, r_name in ipairs(spec.recipes) do
    if data.raw.recipe[r_name] then
      table.insert(effects, {
        type = "unlock-recipe",
        recipe = r_name
      })
    end
  end

  if #effects > 0 then
    local icon_layer = {
      icon = spec.icon,
      icon_size = spec.icon_size or 256
    }
    if spec.tint then
      icon_layer.tint = spec.tint
    end

    table.insert(techs_to_extend, {
      type = "technology",
      name = spec.name,
      icons = { icon_layer },
      enabled = false,                 -- Invisible to player force; enabled by script on aom_ai_faction
      hidden_in_factoriopedia = true,
      effects = effects,
      prerequisites = prev_tech_name and { prev_tech_name } or {},
      unit = {
        count = spec.count,
        ingredients = {
          { "heuristic-dataset", 1 }
        },
        time = spec.time or 30
      },
      order = string.format("z[aom-ai]-%02d[%s]", idx, spec.name)
    })

    prev_tech_name = spec.name
  end
end

if #techs_to_extend > 0 then
  data:extend(techs_to_extend)
end