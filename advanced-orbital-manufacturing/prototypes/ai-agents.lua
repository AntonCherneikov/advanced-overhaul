local item_sounds = require("__base__.prototypes.item_sounds")

local ICON_PATH = "__advanced-orbital-manufacturing__/graphics/icons/"

local low_gravity_condition = {
  {
    property = "gravity",
    min = 0,
    max = 3
  }
}

local function make_layered_icon(base_name, badge_name)
  return {
    {
      icon = ICON_PATH .. base_name .. ".png",
      icon_size = 256,
      scale = 0.125
    },
    {
      icon = ICON_PATH .. badge_name .. ".png",
      icon_size = 256,
      scale = 0.0625,
      shift = {8, 8}
    }
  }
end

local function make_dataset_tool(name, order)
  return {
    type = "tool",
    name = name,
    icon = ICON_PATH .. name .. ".png",
    icon_size = 256,
    subgroup = "orbital-manufacturing-ai-datasets",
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

local function make_dataset_item(name, order)
  return {
    type = "item",
    name = name,
    icon = ICON_PATH .. name .. ".png",
    icon_size = 256,
    subgroup = "orbital-manufacturing-ai-datasets",
    order = order,
    inventory_move_sound = item_sounds.science_inventory_move,
    pick_sound = item_sounds.science_inventory_pickup,
    drop_sound = item_sounds.science_inventory_move,
    stack_size = 200,
    weight = 1 * kg
  }
end

local function make_subpart_item(name, order, weight_kg)
  return {
    type = "item",
    name = name,
    icon = ICON_PATH .. name .. ".png",
    icon_size = 256,
    subgroup = "orbital-manufacturing-ai-agents",
    order = order,
    inventory_move_sound = item_sounds.electric_small_inventory_move,
    pick_sound = item_sounds.electric_small_inventory_pickup,
    drop_sound = item_sounds.electric_small_inventory_move,
    stack_size = 50,
    weight = weight_kg * kg
  }
end

local function make_agent_module(name, tier, order, effect)
  return {
    type = "module",
    name = name,
    icon = ICON_PATH .. name .. ".png",
    icon_size = 256,
    subgroup = "orbital-manufacturing-ai-agents",
    order = order,
    inventory_move_sound = item_sounds.electric_small_inventory_move,
    pick_sound = item_sounds.electric_small_inventory_pickup,
    drop_sound = item_sounds.electric_small_inventory_move,
    category = "ai-agent",
    tier = tier,
    effect = effect,
    stack_size = 20,
    weight = 50 * kg -- 20 per rocket launch
  }
end

data:extend({
  -- =========================================================================
  -- 0. SPACE TAB SUBGROUPS & MODULE CATEGORY
  -- =========================================================================
  {
    type = "item-subgroup",
    name = "orbital-manufacturing-ai-agents",
    group = "space",
    order = "y-f[orbital-manufacturing-ai-agents]"
  },
  {
    type = "item-subgroup",
    name = "orbital-manufacturing-ai-datasets",
    group = "space",
    order = "y-g[orbital-manufacturing-ai-datasets]"
  },
  {
    type = "item-subgroup",
    name = "orbital-manufacturing-ai-processing",
    group = "space",
    order = "y-h[orbital-manufacturing-ai-processing]"
  },
  {
    type = "module-category",
    name = "ai-agent"
  },

  -- =========================================================================
  -- 1. CYBERNETIC SUB-PARTS (3 items)
  -- =========================================================================
  make_subpart_item("neural-bus-interconnect", "a[parts]-a[neural-bus-interconnect]", 10),
  make_subpart_item("controller-chassis",      "a[parts]-b[controller-chassis]",      25),
  make_subpart_item("neural-routing-matrix",   "a[parts]-c[neural-routing-matrix]",   20),

  -- =========================================================================
  -- 2. AI AGENT MODULES (4 modules, category = "ai-agent")
  --    Waste heat scales dynamically per slotted Agent in thermal-shunt.lua.
  -- =========================================================================
  make_agent_module("ai-agent-1", 1, "b[agents]-a[ai-agent-1]", {
    speed = 0.35,
    consumption = -0.20
  }),
  make_agent_module("ai-agent-2", 2, "b[agents]-b[ai-agent-2]", {
    speed = 1.50,
    consumption = 1.20
  }),
  make_agent_module("ai-agent-3-aligned", 3, "b[agents]-c[ai-agent-3-aligned]", {
    speed = 2.25,
    consumption = 1.80
  }),
  make_agent_module("ai-agent-3-unaligned", 3, "b[agents]-d[ai-agent-3-unaligned]", {
    speed = 3.50,
    consumption = 1.50
  }),

  -- =========================================================================
  -- 3. AI DATASETS (10 items — exact 10-slot Space-tab row)
  --    Clean datasets are `tool` prototypes so Orbital Research Labs can consume them.
  -- =========================================================================
  -- Gen 1
  make_dataset_tool("curated-training-dataset",     "a[gen1]-a[curated-training-dataset]"),
  make_dataset_item("unverified-inference-dataset", "a[gen1]-b[unverified-inference-dataset]"),
  make_dataset_tool("verified-synthetic-dataset",   "a[gen1]-c[verified-synthetic-dataset]"),
  make_dataset_item("hallucinated-dataset",         "a[gen1]-d[hallucinated-dataset]"),
  -- Gen 2
  make_dataset_item("unverified-reasoning-dataset", "b[gen2]-a[unverified-reasoning-dataset]"),
  make_dataset_tool("verified-reasoning-dataset",   "b[gen2]-b[verified-reasoning-dataset]"),
  make_dataset_tool("verified-simulation-dataset",  "b[gen2]-c[verified-simulation-dataset]"),
  -- Gen 3 / Alignment
  make_dataset_item("divergent-weights-dataset",    "c[gen3]-a[divergent-weights-dataset]"),
  make_dataset_item("to-spec-alignment-dataset",    "c[gen3]-b[to-spec-alignment-dataset]"),
  make_dataset_tool("verified-architecture-dataset","c[gen3]-c[verified-architecture-dataset]"),

  -- =========================================================================
  -- 4. CYBERNETIC SUB-PART RECIPES
  -- =========================================================================
  {
    type = "recipe",
    name = "neural-bus-interconnect",
    categories = {"cybernetics", "crafting"},
    enabled = false,
    energy_required = 15,
    ingredients = {
      {type = "item", name = "fiber-optic-cable", amount = 20},
      {type = "item", name = "quantum-processor", amount = 10},
      {type = "item", name = "superconductor",    amount = 12}
    },
    results = {
      {type = "item", name = "neural-bus-interconnect", amount = 1}
    },
    main_product = "neural-bus-interconnect",
    allow_productivity = true,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "controller-chassis",
    categories = {"cybernetics", "crafting"},
    enabled = false,
    energy_required = 20,
    ingredients = {
      {type = "item", name = "solid-state-storage-matrix", amount = 1},
      {type = "item", name = "fulgoran-ai-core",           amount = 2},
      {type = "item", name = "unbihexium-clad-plate",      amount = 8}
    },
    results = {
      {type = "item", name = "controller-chassis", amount = 1}
    },
    main_product = "controller-chassis",
    allow_productivity = false, -- Prevents SSSM/AI-core duplication via pruning recovery
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "neural-routing-matrix",
    categories = {"cybernetics", "crafting"},
    enabled = false,
    energy_required = 20,
    ingredients = {
      {type = "item", name = "neural-bus-interconnect",   amount = 1},
      {type = "item", name = "supercapacitor",            amount = 12},
      {type = "item", name = "diamond-substrate-storage", amount = 4}
    },
    results = {
      {type = "item", name = "neural-routing-matrix", amount = 1}
    },
    main_product = "neural-routing-matrix",
    allow_productivity = true,
    auto_recycle = false
  },

  -- =========================================================================
  -- 5. GEN 1 — CURATION, AGENT 1 & INFERENCE/VERIFICATION LOOP
  --    Every dataset carries 1 physical storage matrix conserved across inputs/outputs.
  -- =========================================================================
  {
    type = "recipe",
    name = "curated-training-dataset",
    categories = {"compute"},
    enabled = false,
    energy_required = 15,
    ingredients = {
      {type = "item",  name = "heuristic-dataset",          amount = 2},
      {type = "item",  name = "solid-state-storage-matrix", amount = 1},
      {type = "fluid", name = "water",                      amount = 260}
    },
    results = {
      {type = "item", name = "curated-training-dataset", amount = 1}
    },
    main_product = "curated-training-dataset",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "ai-agent-1",
    categories = {"cybernetics"},
    enabled = false,
    energy_required = 30,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "curated-training-dataset", amount = 50},
      {type = "item", name = "controller-chassis",       amount = 1},
      {type = "item", name = "neural-bus-interconnect",  amount = 2}
    },
    results = {
      {type = "item", name = "ai-agent-1",                 amount = 1},
      {type = "item", name = "solid-state-storage-matrix", amount_min = 26, amount_max = 34},
      {type = "item", name = "depleted-storage-matrix",    amount_min = 10, amount_max = 16}
    },
    main_product = "ai-agent-1",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "unverified-inference-dataset",
    categories = {"compute"},
    enabled = false,
    energy_required = 10,
    ingredients = {
      {type = "item",  name = "curated-training-dataset", amount = 1},
      {type = "fluid", name = "water",                    amount = 300}
    },
    results = {
      {type = "item", name = "unverified-inference-dataset", amount = 1}
    },
    main_product = "unverified-inference-dataset",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "verified-synthetic-dataset",
    categories = {"compute"},
    enabled = false,
    energy_required = 12,
    ingredients = {
      {type = "item",  name = "unverified-inference-dataset", amount = 1},
      {type = "fluid", name = "water",                        amount = 300}
    },
    results = {
      {type = "item", name = "verified-synthetic-dataset", amount = 1, independent_probability = 0.60},
      {type = "item", name = "hallucinated-dataset",       amount = 1, independent_probability = 0.30},
      {type = "item", name = "depleted-storage-matrix",    amount = 1, independent_probability = 0.10}
    },
    main_product = "verified-synthetic-dataset",
    allow_productivity = false,
    auto_recycle = false
  },

  -- =========================================================================
  -- 6. GEN 2 — AGENT 2, REASONING & T2 SIMULATION LOOP
  -- =========================================================================
  {
    type = "recipe",
    name = "ai-agent-2",
    categories = {"cybernetics"},
    enabled = false,
    energy_required = 40,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "verified-synthetic-dataset", amount = 50},
      {type = "item", name = "controller-chassis",         amount = 1},
      {type = "item", name = "neural-routing-matrix",      amount = 2}
    },
    results = {
      {type = "item", name = "ai-agent-2",                 amount = 1},
      {type = "item", name = "solid-state-storage-matrix", amount_min = 26, amount_max = 34},
      {type = "item", name = "depleted-storage-matrix",    amount_min = 10, amount_max = 16}
    },
    main_product = "ai-agent-2",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "unverified-reasoning-dataset",
    categories = {"compute"},
    enabled = false,
    energy_required = 16,
    ingredients = {
      {type = "item",  name = "verified-synthetic-dataset", amount = 1},
      {type = "item",  name = "curated-training-dataset",   amount = 1},
      {type = "fluid", name = "water",                      amount = 500}
    },
    results = {
      {type = "item", name = "unverified-reasoning-dataset", amount = 2}
    },
    main_product = "unverified-reasoning-dataset",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "verified-reasoning-dataset",
    categories = {"compute"},
    enabled = false,
    energy_required = 18,
    ingredients = {
      {type = "item",  name = "unverified-reasoning-dataset", amount = 1},
      {type = "fluid", name = "water",                        amount = 500}
    },
    results = {
      {type = "item", name = "verified-reasoning-dataset", amount = 1, independent_probability = 0.50},
      {type = "item", name = "hallucinated-dataset",       amount = 1, independent_probability = 0.25},
      {type = "item", name = "divergent-weights-dataset",  amount = 1, independent_probability = 0.15},
      {type = "item", name = "depleted-storage-matrix",    amount = 1, independent_probability = 0.10}
    },
    main_product = "verified-reasoning-dataset",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "verified-simulation-dataset",
    categories = {"compute"},
    enabled = false,
    energy_required = 15,
    ingredients = {
      {type = "item",  name = "verified-synthetic-dataset", amount = 1},
      {type = "fluid", name = "water",                      amount = 450}
    },
    results = {
      {type = "item", name = "verified-simulation-dataset", amount = 1, independent_probability = 0.70},
      {type = "item", name = "hallucinated-dataset",        amount = 1, independent_probability = 0.20},
      {type = "item", name = "depleted-storage-matrix",     amount = 1, independent_probability = 0.10}
    },
    main_product = "verified-simulation-dataset",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "unsupervised-inference",
    icons = make_layered_icon("unverified-inference-dataset", "hallucinated-dataset"),
    subgroup = "orbital-manufacturing-ai-processing",
    order = "a[shortcuts]-a[unsupervised-inference]",
    categories = {"compute"},
    enabled = false,
    energy_required = 12,
    ingredients = {
      {type = "item",  name = "curated-training-dataset", amount = 4},
      {type = "fluid", name = "water",                    amount = 800}
    },
    results = {
      {type = "item", name = "unverified-inference-dataset", amount = 2},
      {type = "item", name = "hallucinated-dataset",         amount = 2}
    },
    allow_productivity = false,
    auto_recycle = false
  },

  -- =========================================================================
  -- 7. GEN 3 — WATCHDOG ALIGNMENT, AGENT 3 (ALIGNED vs. UNALIGNED) & FRONTIER
  -- =========================================================================
  {
    type = "recipe",
    name = "to-spec-alignment-dataset",
    categories = {"compute"},
    enabled = false,
    energy_required = 24, -- Deliberately slow audit cycle (favors cool Agent 1 watchdog clusters)
    ingredients = {
      {type = "item",  name = "unverified-reasoning-dataset", amount = 1},
      {type = "fluid", name = "water",                        amount = 400}
    },
    results = {
      {type = "item", name = "to-spec-alignment-dataset", amount = 1, independent_probability = 0.70},
      {type = "item", name = "hallucinated-dataset",      amount = 1, independent_probability = 0.20},
      {type = "item", name = "depleted-storage-matrix",   amount = 1, independent_probability = 0.10}
    },
    main_product = "to-spec-alignment-dataset",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "ai-agent-3-aligned",
    categories = {"cybernetics"},
    enabled = false,
    energy_required = 50,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "verified-reasoning-dataset", amount = 50},
      {type = "item", name = "controller-chassis",         amount = 1},
      {type = "item", name = "neural-routing-matrix",      amount = 4}
    },
    results = {
      {type = "item", name = "ai-agent-3-aligned",         amount = 1, independent_probability = 0.75},
      {type = "item", name = "ai-agent-3-unaligned",       amount = 1, independent_probability = 0.25},
      {type = "item", name = "solid-state-storage-matrix", amount_min = 26, amount_max = 34},
      {type = "item", name = "depleted-storage-matrix",    amount_min = 10, amount_max = 16}
    },
    main_product = "ai-agent-3-aligned",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "ai-agent-3-unaligned",
    categories = {"cybernetics"},
    enabled = false,
    energy_required = 35,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "unverified-reasoning-dataset", amount = 50},
      {type = "item", name = "controller-chassis",           amount = 1},
      {type = "item", name = "neural-routing-matrix",        amount = 4}
    },
    results = {
      {type = "item", name = "ai-agent-3-unaligned",       amount = 1},
      {type = "item", name = "solid-state-storage-matrix", amount_min = 26, amount_max = 34},
      {type = "item", name = "depleted-storage-matrix",    amount_min = 10, amount_max = 16}
    },
    main_product = "ai-agent-3-unaligned",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "verified-architecture-dataset",
    categories = {"compute"},
    enabled = false,
    energy_required = 25,
    ingredients = {
      {type = "item",  name = "verified-reasoning-dataset", amount = 1},
      {type = "item",  name = "to-spec-alignment-dataset",  amount = 1},
      {type = "fluid", name = "water",                      amount = 800}
    },
    results = {
      {type = "item", name = "verified-architecture-dataset", amount = 1},
      {type = "item", name = "depleted-storage-matrix",       amount = 1}
    },
    main_product = "verified-architecture-dataset",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "efficient-reasoning",
    icons = make_layered_icon("unverified-reasoning-dataset", "ai-agent-3-aligned"),
    subgroup = "orbital-manufacturing-ai-processing",
    order = "a[shortcuts]-b[efficient-reasoning]",
    categories = {"compute"},
    enabled = false,
    energy_required = 12,
    ingredients = {
      {type = "item",  name = "verified-synthetic-dataset", amount = 2},
      {type = "fluid", name = "water",                      amount = 500}
    },
    results = {
      {type = "item", name = "unverified-reasoning-dataset", amount = 1},
      {type = "item", name = "hallucinated-dataset",         amount = 1}
    },
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "unbound-architecture-dataset",
    icons = make_layered_icon("verified-architecture-dataset", "divergent-weights-dataset"),
    subgroup = "orbital-manufacturing-ai-processing",
    order = "a[shortcuts]-c[unbound-architecture-dataset]",
    categories = {"compute"},
    enabled = false,
    energy_required = 18,
    ingredients = {
      {type = "item",  name = "unverified-reasoning-dataset", amount = 2},
      {type = "fluid", name = "water",                        amount = 800}
    },
    results = {
      {type = "item", name = "verified-architecture-dataset", amount = 1},
      {type = "item", name = "divergent-weights-dataset",     amount = 1}
    },
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "unbound-reasoning",
    icons = make_layered_icon("unverified-reasoning-dataset", "divergent-weights-dataset"),
    subgroup = "orbital-manufacturing-ai-processing",
    order = "a[shortcuts]-d[unbound-reasoning]",
    categories = {"compute"},
    enabled = false,
    energy_required = 10,
    ingredients = {
      {type = "item",  name = "curated-training-dataset", amount = 2},
      {type = "fluid", name = "water",                    amount = 500}
    },
    results = {
      {type = "item", name = "unverified-reasoning-dataset", amount = 1},
      {type = "item", name = "divergent-weights-dataset",    amount = 1}
    },
    allow_productivity = false,
    auto_recycle = false
  },

  -- =========================================================================
  -- 8. WASTE SCRUBBING & AGENT PRUNING (Electromagnetic Plant)
  -- =========================================================================
  {
    type = "recipe",
    name = "hallucination-scrubbing",
    icons = make_layered_icon("hallucinated-dataset", "depleted-storage-matrix"),
    subgroup = "orbital-manufacturing-ai-processing",
    order = "b[scrubbing]-a[hallucination-scrubbing]",
    categories = {"electromagnetics"},
    enabled = false,
    energy_required = 8,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item",  name = "hallucinated-dataset", amount = 1},
      {type = "fluid", name = "ion-beam",             amount = 15}
    },
    results = {
      {type = "item", name = "depleted-storage-matrix", amount = 1}
    },
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "divergence-scrubbing",
    icons = make_layered_icon("divergent-weights-dataset", "depleted-storage-matrix"),
    subgroup = "orbital-manufacturing-ai-processing",
    order = "b[scrubbing]-b[divergence-scrubbing]",
    categories = {"electromagnetics"},
    enabled = false,
    energy_required = 12,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item",  name = "divergent-weights-dataset", amount = 1},
      {type = "fluid", name = "ion-beam",                  amount = 25}
    },
    results = {
      {type = "item", name = "depleted-storage-matrix", amount = 1}
    },
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "agent-3-pruning",
    icons = make_layered_icon("ai-agent-3-unaligned", "controller-chassis"),
    subgroup = "orbital-manufacturing-ai-agents",
    order = "c[pruning]-a[agent-3-pruning]",
    categories = {"electromagnetics"},
    enabled = false,
    energy_required = 15,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item",  name = "ai-agent-3-unaligned", amount = 1},
      {type = "fluid", name = "ion-beam",             amount = 30}
    },
    results = {
      {type = "item", name = "controller-chassis",      amount = 1, independent_probability = 0.85},
      {type = "item", name = "neural-routing-matrix",   amount = 3, independent_probability = 0.85},
      {type = "item", name = "depleted-storage-matrix", amount = 1}
    },
    allow_productivity = false,
    auto_recycle = false
  },

  -- =========================================================================
  -- 9. AI AGENT TECHNOLOGIES (Researched in Orbital Research Laboratories)
  -- =========================================================================
  {
    type = "technology",
    name = "ai-agent-1",
    icon = ICON_PATH .. "ai-agent-1.png",
    icon_size = 256,
    effects = {
      { type = "unlock-recipe", recipe = "neural-bus-interconnect" },
      { type = "unlock-recipe", recipe = "controller-chassis" },
      { type = "unlock-recipe", recipe = "curated-training-dataset" },
      { type = "unlock-recipe", recipe = "ai-agent-1" },
      { type = "unlock-recipe", recipe = "unverified-inference-dataset" },
      { type = "unlock-recipe", recipe = "verified-synthetic-dataset" },
      { type = "unlock-recipe", recipe = "hallucination-scrubbing" }
    },
    prerequisites = { "compute-array" },
    unit = {
      count = 1000,
      ingredients = {
        { "heuristic-dataset", 1 }
      },
      time = 60
    }
  },
  {
    type = "technology",
    name = "ai-agent-2",
    icon = ICON_PATH .. "ai-agent-2.png",
    icon_size = 256,
    effects = {
      { type = "unlock-recipe", recipe = "neural-routing-matrix" },
      { type = "unlock-recipe", recipe = "ai-agent-2" },
      { type = "unlock-recipe", recipe = "unverified-reasoning-dataset" },
      { type = "unlock-recipe", recipe = "verified-reasoning-dataset" },
      { type = "unlock-recipe", recipe = "verified-simulation-dataset" },
      { type = "unlock-recipe", recipe = "unsupervised-inference" },
      { type = "unlock-recipe", recipe = "divergence-scrubbing" }
    },
    prerequisites = { "ai-agent-1" },
    unit = {
      count = 1000,
      ingredients = {
        { "verified-synthetic-dataset", 1 },
        { "heuristic-dataset", 1 }
      },
      time = 60
    }
  },
  {
    type = "technology",
    name = "ai-agent-3",
    icon = ICON_PATH .. "ai-agent-3-aligned.png",
    icon_size = 256,
    effects = {
      { type = "unlock-recipe", recipe = "to-spec-alignment-dataset" },
      { type = "unlock-recipe", recipe = "ai-agent-3-aligned" },
      { type = "unlock-recipe", recipe = "ai-agent-3-unaligned" },
      { type = "unlock-recipe", recipe = "agent-3-pruning" },
      { type = "unlock-recipe", recipe = "verified-architecture-dataset" },
      { type = "unlock-recipe", recipe = "efficient-reasoning" },
      { type = "unlock-recipe", recipe = "unbound-architecture-dataset" },
      { type = "unlock-recipe", recipe = "unbound-reasoning" }
    },
    prerequisites = { "ai-agent-2" },
    unit = {
      count = 1500,
      ingredients = {
        { "verified-reasoning-dataset", 1 },
        { "verified-simulation-dataset", 1 },
        { "heuristic-dataset", 1 }
      },
      time = 60
    }
  }
})

-- ===========================================================================
-- 10. AUTO-REGISTER CLEAN AI DATASETS ON ORBITAL RESEARCH LABORATORIES
-- ===========================================================================
local orbital_lab = data.raw.lab and data.raw.lab["orbital-research-laboratory"]
if orbital_lab and orbital_lab.inputs then
  local ai_lab_inputs = {
    "curated-training-dataset",
    "verified-synthetic-dataset",
    "verified-reasoning-dataset",
    "verified-simulation-dataset",
    "verified-architecture-dataset"
  }
  local existing = {}
  for _, input in ipairs(orbital_lab.inputs) do
    existing[input] = true
  end
  for _, input in ipairs(ai_lab_inputs) do
    if not existing[input] then
      table.insert(orbital_lab.inputs, input)
    end
  end
end