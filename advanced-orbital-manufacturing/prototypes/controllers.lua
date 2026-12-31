local item_sounds = require("__base__.prototypes.item_sounds")

local ICON_PATH = "__advanced-orbital-manufacturing__/graphics/icons/"

local low_gravity_condition = {
  {
    property = "gravity",
    min = 0,
    max = 3
  }
}

-- ===========================================================================
-- SHARED HELPERS
-- ===========================================================================

local function make_dataset_item(name, order)
  return {
    type = "tool",
    name = name,
    icon = ICON_PATH .. name .. ".png",
    icon_size = 256,
    subgroup = "orbital-manufacturing-datasets",
    order = order,
    inventory_move_sound = item_sounds.science_inventory_move,
    pick_sound = item_sounds.science_inventory_pickup,
    drop_sound = item_sounds.science_inventory_move,
    stack_size = 200,
    weight = 1 * kg,
    durability = 1,
    durability_description_key = "description.science-pack-remaining-amount-key",
    factoriopedia_durability_description_key = "description.factoriopedia-science-pack-remaining-amount-key",
    durability_description_value = "description.science-pack-remaining-amount-value"
  }
end

local function make_dataset_recipe(name)
  return {
    type = "recipe",
    name = name,
    categories = {"compute"},
    enabled = false,
    energy_required = 15,
    ingredients = {
      {type = "item",  name = "solid-state-storage-matrix", amount = 1},
      {type = "item",  name = "heuristic-dataset",          amount = 2},
      {type = "fluid", name = "water",                      amount = 260}
    },
    results = {
      {type = "item", name = name, amount = 1}
    },
    main_product = name,
    allow_productivity = false,
    auto_recycle = false
  }
end

local TIER_SUBGROUPS = {
  [1] = "orbital-manufacturing-controllers",
  [2] = "orbital-manufacturing-controllers-2",
  [3] = "orbital-manufacturing-controllers-3"
}

local function make_controller_item(family_key, order_prefix, tier, effect)
  local name = family_key .. "-controller-" .. tier
  return {
    type = "module",
    name = name,
    icon = ICON_PATH .. name .. ".png",
    icon_size = 256,
    subgroup = TIER_SUBGROUPS[tier],
    order = order_prefix .. "-mk" .. tier,
    inventory_move_sound = item_sounds.electric_small_inventory_move,
    pick_sound = item_sounds.electric_small_inventory_pickup,
    drop_sound = item_sounds.electric_small_inventory_move,
    category = family_key,
    tier = tier,
    effect = effect or {},
    stack_size = 20,
    weight = 50 * kg
  }
end

local function make_controller_recipe(name, energy_required, ingredients)
  return {
    type = "recipe",
    name = name,
    categories = {"cybernetics"},
    enabled = false,
    energy_required = energy_required,
    surface_conditions = low_gravity_condition,
    ingredients = ingredients,
    results = {
      {type = "item", name = name,                         amount = 1},
      {type = "item", name = "solid-state-storage-matrix", amount_min = 26, amount_max = 34},
      {type = "item", name = "depleted-storage-matrix",    amount_min = 10, amount_max = 16}
    },
    main_product = name,
    allow_productivity = false,
    auto_recycle = false
  }
end

local function make_controller_tech(family_key, tier, prereqs, count, ingredients)
  local ctrl_name = family_key .. "-controller-" .. tier
  return {
    type = "technology",
    name = family_key .. "-" .. tier,
    icon = ICON_PATH .. ctrl_name .. ".png",
    icon_size = 256,
    effects = {
      { type = "unlock-recipe", recipe = ctrl_name }
    },
    prerequisites = prereqs,
    unit = {
      count = count,
      ingredients = ingredients,
      time = 60
    }
  }
end

-- ===========================================================================
-- 0. SPACE TAB SUBGROUPS, CUSTOM INPUT & MODULE CATEGORIES
-- ===========================================================================
local prototypes_list = {
  {
    type = "item-subgroup",
    name = "orbital-manufacturing-datasets",
    group = "space",
    order = "y-d[orbital-manufacturing-datasets]"
  },
  {
    type = "item-subgroup",
    name = "orbital-manufacturing-controllers",
    group = "space",
    order = "y-e-a[orbital-manufacturing-controllers-mk1]"
  },
  {
    type = "item-subgroup",
    name = "orbital-manufacturing-controllers-2",
    group = "space",
    order = "y-e-b[orbital-manufacturing-controllers-mk2]"
  },
  {
    type = "item-subgroup",
    name = "orbital-manufacturing-controllers-3",
    group = "space",
    order = "y-e-c[orbital-manufacturing-controllers-mk3]"
  },
  {
    type = "custom-input",
    name = "aom-open-field-projector",
    key_sequence = "",
    linked_game_control = "open-gui"
  }
}

-- ===========================================================================
-- 1. MASTER CONTROLLER FAMILY TABLE (All 7 Families, Mk1–Mk3)
-- ===========================================================================
local CONTROLLER_FAMILIES = {
  {
    key          = "tensor-stabilization",
    order        = "a[tensor-stabilization]",
    dataset      = "metric-stability-dataset",
    dataset_ord  = "b[metric-stability-dataset]",
    mk1_prereq   = "subspace-vacuum-squeezing",
    mk1_hardware = {
      {type = "item", name = "quantum-processor",     amount = 20},
      {type = "item", name = "fulgoran-ai-core",      amount = 2},
      {type = "item", name = "fiber-optic-cable",     amount = 40},
      {type = "item", name = "unbihexium-clad-plate", amount = 8}
    },
    mk2_hardware = {
      {type = "item", name = "fulgoran-ai-core",      amount = 2},
      {type = "item", name = "unbihexium-clad-plate", amount = 12}
    },
    mk3_hardware = {
      {type = "item", name = "fiber-optic-cable",     amount = 80},
      {type = "item", name = "unbihexium-clad-plate", amount = 20}
    }
  },
  {
    key          = "luminosity-optics",
    order        = "b[luminosity-optics]",
    dataset      = "beam-coherence-dataset",
    dataset_ord  = "c[beam-coherence-dataset]",
    mk1_prereq   = "particle-accelerator",
    effects      = {
      [1] = { speed = 0.50, productivity = 0.35, consumption = 1.25 },
      [2] = { speed = 0.90, productivity = 0.60, consumption = 2.00 },
      [3] = { speed = 1.40, productivity = 0.90, consumption = 3.00 }
    },
    mk1_hardware = {
      {type = "item", name = "quantum-processor",     amount = 20},
      {type = "item", name = "fiber-optic-cable",     amount = 60},
      {type = "item", name = "beryllium-carbide",     amount = 16},
      {type = "item", name = "unbihexium-clad-plate", amount = 8}
    },
    mk2_hardware = {
      {type = "item", name = "beryllium-carbide",     amount = 24},
      {type = "item", name = "unbihexium-clad-plate", amount = 12}
    },
    mk3_hardware = {
      {type = "item", name = "fiber-optic-cable",     amount = 80},
      {type = "item", name = "beryllium-carbide",     amount = 40}
    }
  },
  {
    key          = "blackbody-harmonic",
    order        = "c[blackbody-harmonic]",
    dataset      = "thermal-emissivity-dataset",
    dataset_ord  = "d[thermal-emissivity-dataset]",
    mk1_prereq   = "radiative-thermal-manifold",
    mk1_hardware = {
      {type = "item", name = "quantum-processor",     amount = 16},
      {type = "item", name = "tungsten-carbide",      amount = 30},
      {type = "item", name = "braided-carbon-tube",   amount = 20},
      {type = "item", name = "unbihexium-clad-plate", amount = 8}
    },
    mk2_hardware = {
      {type = "item", name = "braided-carbon-tube",   amount = 30},
      {type = "item", name = "unbihexium-clad-plate", amount = 12}
    },
    mk3_hardware = {
      {type = "item", name = "tungsten-carbide",      amount = 60},
      {type = "item", name = "braided-carbon-tube",   amount = 40}
    }
  },
  {
    key          = "quantum-coherence",
    order        = "d[quantum-coherence]",
    dataset      = "decoherence-model-dataset",
    dataset_ord  = "e[decoherence-model-dataset]",
    mk1_prereq   = "antiproton-confinement",
    effects      = {
      [1] = { speed = 0.30, productivity = 0.25, consumption = -0.20 },
      [2] = { speed = 0.55, productivity = 0.45, consumption = -0.35 },
      [3] = { speed = 0.85, productivity = 0.70, consumption = -0.50 }
    },
    mk1_hardware = {
      {type = "item", name = "quantum-processor",     amount = 20},
      {type = "item", name = "superconductor",        amount = 24},
      {type = "item", name = "fulgoran-ai-core",      amount = 2},
      {type = "item", name = "unbihexium-clad-plate", amount = 8}
    },
    mk2_hardware = {
      {type = "item", name = "superconductor",        amount = 32},
      {type = "item", name = "unbihexium-clad-plate", amount = 12}
    },
    mk3_hardware = {
      {type = "item", name = "superconductor",        amount = 48},
      {type = "item", name = "fulgoran-ai-core",      amount = 4}
    }
  },
  {
    key          = "deflector-harmonics",
    order        = "e[deflector-harmonics]",
    dataset      = "field-topology-dataset",
    dataset_ord  = "f[field-topology-dataset]",
    mk1_prereq   = "field-projector",
    mk1_hardware = {
      {type = "item", name = "quantum-processor",     amount = 20},
      {type = "item", name = "magnetic-field-coil",   amount = 24},
      {type = "item", name = "supercapacitor",        amount = 16},
      {type = "item", name = "unbihexium-clad-plate", amount = 8}
    },
    mk2_hardware = {
      {type = "item", name = "magnetic-field-coil",   amount = 30},
      {type = "item", name = "supercapacitor",        amount = 24}
    },
    mk3_hardware = {
      {type = "item", name = "magnetic-field-coil",   amount = 48},
      {type = "item", name = "supercapacitor",        amount = 36}
    }
  },
  {
    key          = "mhd-plasma",
    order        = "f[mhd-plasma]",
    dataset      = "plasma-dynamics-dataset",
    dataset_ord  = "g[plasma-dynamics-dataset]",
    mk1_prereq   = "fusion-reactor",
    mk1_hardware = {
      {type = "item", name = "quantum-processor",     amount = 20},
      {type = "item", name = "superconductor",        amount = 30},
      {type = "item", name = "magnetic-field-coil",   amount = 20},
      {type = "item", name = "unbihexium-clad-plate", amount = 8}
    },
    mk2_hardware = {
      {type = "item", name = "superconductor",        amount = 36},
      {type = "item", name = "magnetic-field-coil",   amount = 24}
    },
    mk3_hardware = {
      {type = "item", name = "superconductor",        amount = 50},
      {type = "item", name = "magnetic-field-coil",   amount = 40}
    }
  },
  {
    key          = "neutron-flux",
    order        = "g[neutron-flux]",
    dataset      = "neutron-flux-dataset",
    dataset_ord  = "h[neutron-flux-dataset]",
    mk1_prereq   = "advanced-breeder-reactor-tech",
    mk1_hardware = {
      {type = "item", name = "quantum-processor",     amount = 20},
      {type = "item", name = "beryllium-carbide",     amount = 24},
      {type = "item", name = "tungsten-carbide",      amount = 24},
      {type = "item", name = "unbihexium-clad-plate", amount = 8}
    },
    mk2_hardware = {
      {type = "item", name = "beryllium-carbide",     amount = 30},
      {type = "item", name = "tungsten-carbide",      amount = 30}
    },
    mk3_hardware = {
      {type = "item", name = "beryllium-carbide",     amount = 48},
      {type = "item", name = "tungsten-carbide",      amount = 48}
    }
  }
}

-- ===========================================================================
-- 2. EXPAND CATEGORIES, DATASETS, ITEMS, RECIPES & TECHS (Mk1–Mk3)
-- ===========================================================================
for _, fam in ipairs(CONTROLLER_FAMILIES) do
  -- Module category
  table.insert(prototypes_list, { type = "module-category", name = fam.key })

  -- Gen-0 Domain Dataset item & Compute Array recipe
  table.insert(prototypes_list, make_dataset_item(fam.dataset, fam.dataset_ord))
  table.insert(prototypes_list, make_dataset_recipe(fam.dataset))

  -- Controller Module items (Mk1, Mk2, Mk3)
  for tier = 1, 3 do
    local eff = fam.effects and fam.effects[tier] or {}
    table.insert(prototypes_list, make_controller_item(fam.key, fam.order, tier, eff))
  end

  -- Mk1 Cybernetics Recipe (50x domain dataset + family hardware)
  local mk1_ing = {
    {type = "item", name = fam.dataset, amount = 50}
  }
  for _, hw in ipairs(fam.mk1_hardware) do
    table.insert(mk1_ing, hw)
  end
  table.insert(prototypes_list, make_controller_recipe(fam.key .. "-controller-1", 30, mk1_ing))

  -- Mk2 Cybernetics Recipe (Mk1 + 25x domain + 25x verified-simulation + 2x neural-routing-matrix)
  local mk2_ing = {
    {type = "item", name = fam.key .. "-controller-1",       amount = 1},
    {type = "item", name = fam.dataset,                      amount = 25},
    {type = "item", name = "verified-simulation-dataset",    amount = 25},
    {type = "item", name = "neural-routing-matrix",          amount = 2}
  }
  for _, hw in ipairs(fam.mk2_hardware) do
    table.insert(mk2_ing, hw)
  end
  table.insert(prototypes_list, make_controller_recipe(fam.key .. "-controller-2", 40, mk2_ing))

  -- Mk3 Cybernetics Recipe (Mk2 + 25x domain + 25x verified-architecture + 4x neural-routing-matrix + 1x chassis)
  local mk3_ing = {
    {type = "item", name = fam.key .. "-controller-2",       amount = 1},
    {type = "item", name = fam.dataset,                      amount = 25},
    {type = "item", name = "verified-architecture-dataset",  amount = 25},
    {type = "item", name = "neural-routing-matrix",          amount = 4},
    {type = "item", name = "controller-chassis",             amount = 1}
  }
  for _, hw in ipairs(fam.mk3_hardware) do
    table.insert(mk3_ing, hw)
  end
  table.insert(prototypes_list, make_controller_recipe(fam.key .. "-controller-3", 50, mk3_ing))

  -- Technologies (Mk1 -> Mk2 -> Mk3)
  table.insert(prototypes_list, make_controller_tech(
    fam.key, 1,
    { "compute-array", fam.mk1_prereq },
    500,
    {
      { fam.dataset, 1 },
      { "heuristic-dataset", 1 }
    }
  ))

  table.insert(prototypes_list, make_controller_tech(
    fam.key, 2,
    { fam.key .. "-1", "ai-agent-2" },
    1000,
    {
      { fam.dataset, 1 },
      { "verified-simulation-dataset", 1 },
      { "heuristic-dataset", 1 }
    }
  ))

  table.insert(prototypes_list, make_controller_tech(
    fam.key, 3,
    { fam.key .. "-2", "ai-agent-3" },
    2000,
    {
      { fam.dataset, 1 },
      { "verified-architecture-dataset", 1 },
      { "heuristic-dataset", 1 }
    }
  ))
end

data:extend(prototypes_list)

local AI_SHARD_SYNTH_SPECS = {
  { dataset = "metric-stability-dataset",  controller = "tensor-stabilization-controller-3" },
  { dataset = "thermal-emissivity-dataset", controller = "blackbody-harmonic-controller-3" },
  { dataset = "plasma-dynamics-dataset",    controller = "mhd-plasma-controller-3" },
  { dataset = "beam-coherence-dataset",     controller = "luminosity-optics-controller-3" },
  { dataset = "decoherence-model-dataset",  controller = "quantum-coherence-controller-3" },
  { dataset = "field-topology-dataset",     controller = "deflector-harmonics-controller-3" },
  { dataset = "neutron-flux-dataset",       controller = "neutron-flux-controller-3" },
}

local shard_synth_recipes = {}
for _, spec in ipairs(AI_SHARD_SYNTH_SPECS) do
  table.insert(shard_synth_recipes, {
    type = "recipe",
    name = "aom-ai-synth-" .. spec.controller,
    categories = { "cybernetics" },
    enabled = false,
    hidden = true,
    hidden_in_factoriopedia = true,
    energy_required = 45,
    ingredients = {
      { type = "item", name = spec.dataset, amount = 100 }
    },
    results = {
      { type = "item", name = spec.controller,               amount = 1 },
      { type = "item", name = "solid-state-storage-matrix",  amount_min = 60, amount_max = 70 },
      { type = "item", name = "depleted-storage-matrix",     amount_min = 20, amount_max = 30 }
    },
    main_product = spec.controller,
    allow_productivity = false,
    auto_recycle = false
  })
end

data:extend(shard_synth_recipes)