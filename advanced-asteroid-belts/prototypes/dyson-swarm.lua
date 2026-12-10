local util = require("util")

local function to_ingredients(packs)
  local ingredients = {}
  for _, pack in ipairs(packs) do
    table.insert(ingredients, {pack, 1})
  end
  return ingredients
end

local dyson_science_packs = to_ingredients({
  "automation-science-pack",
  "logistic-science-pack",
  "chemical-science-pack",
  "production-science-pack",
  "utility-science-pack",
  "space-science-pack",
  "metallurgic-science-pack",
  "electromagnetic-science-pack",
  "cryogenic-science-pack"
})

local low_gravity_condition = {
  {
    property = "gravity",
    max = 2
  }
}

data:extend({
  -- ============================================================================
  -- 1. PAYLOAD & RECEIVER ITEMS
  -- ============================================================================
  {
    type = "item",
    name = "heliostat-refractor",
    icon = "__advanced-asteroid-belts__/graphics/entities/dyson-swarm/heliostat-refractor.png",
    icon_size = 256,
    subgroup = "space-related",
    order = "z[dyson-swarm]-a[heliostat-refractor]",
    stack_size = 1,
    weight = 1000000,
    send_to_orbit_mode = "automated"
  },
  {
    type = "item",
    name = "dyson-siphon-node",
    icon = "__advanced-asteroid-belts__/graphics/entities/dyson-swarm/dyson-siphon-node.png",
    icon_size = 256,
    subgroup = "space-related",
    order = "z[dyson-swarm]-b[dyson-siphon-node]",
    stack_size = 1,
    weight = 1000000,
    send_to_orbit_mode = "automated"
  },
  {
    type = "item",
    name = "singularity-analysis-matrix",
    icon = "__advanced-asteroid-belts__/graphics/entities/dyson-swarm/singularity-analysis-matrix.png",
    icon_size = 256,
    subgroup = "space-related",
    order = "z[dyson-swarm]-c[singularity-analysis-matrix]",
    stack_size = 1,
    weight = 1000000,
    send_to_orbit_mode = "automated"
  },
  {
    type = "item",
    name = "dyson-swarm-receiver",
    icon = "__advanced-asteroid-belts__/graphics/entities/dyson-swarm/dyson-swarm-receiver.png",
    icon_size = 1280,
    subgroup = "energy",
    order = "g[dyson-swarm-receiver]",
    place_result = "dyson-swarm-receiver",
    stack_size = 10,
    weight = 200000
  },
  {
    type = "item",
    name = "solar-bussard-siphon-payload",
    icon = "__advanced-asteroid-belts__/graphics/entities/dyson-swarm/solar-bussard-siphon-payload.png",
    icon_size = 256,
    subgroup = "space-related",
    order = "z[dyson-swarm]-d[solar-bussard-siphon-payload]",
    stack_size = 1,
    weight = 1000000,
    send_to_orbit_mode = "automated"
  },

  -- ============================================================================
  -- 2. PAYLOAD & RECEIVER RECIPES
  -- ============================================================================
  {
    type = "recipe",
    name = "heliostat-refractor",
    categories = {"cybernetics", "crafting"},
    enabled = false,
    energy_required = 30,
    allow_productivity = true,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "glass",               amount = 50},
      {type = "item", name = "fiber-optic-cable",   amount = 25},
      {type = "item", name = "braided-carbon-tube", amount = 12},
      {type = "item", name = "quantum-processor",   amount = 5},
      {type = "item", name = "beryllium-carbide",   amount = 12},
      {type = "item", name = "solar-panel",         amount = 9}
    },
    results = {
      {type = "item", name = "heliostat-refractor", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "dyson-siphon-node",
    categories = {"cybernetics", "crafting"},
    enabled = false,
    energy_required = 45,
    allow_productivity = true,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "quantum-processor",       amount = 10},
      {type = "item", name = "superconductor",          amount = 20},
      {type = "item", name = "supercapacitor",          amount = 10},
      {type = "item", name = "beryllium-carbide",       amount = 8},
      {type = "item", name = "iridium-clad-plating",    amount = 5},
      {type = "item", name = "radiation-baffling-tile", amount = 8},
      {type = "item", name = "carbon-fiber",            amount = 10}
    },
    results = {
      {type = "item", name = "dyson-siphon-node", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "solar-bussard-siphon-payload",
    categories = {"cybernetics", "crafting"},
    enabled = false,
    energy_required = 50,
    allow_productivity = true,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "fiber-optic-cable",       amount = 120},
      {type = "item", name = "quantum-processor",       amount = 20},
      {type = "item", name = "magnetic-containment-storage-empty",          amount = 30},
      {type = "item", name = "supercapacitor",          amount = 20},
      {type = "item", name = "magnetic-field-coil",     amount = 25},
      {type = "item", name = "iridium-clad-plating",    amount = 10},
      {type = "item", name = "radiation-baffling-tile", amount = 15}
    },
    results = {
      {type = "item", name = "solar-bussard-siphon-payload", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "singularity-analysis-matrix",
    categories = {"cybernetics", "crafting"},
    enabled = false,
    energy_required = 60,
    allow_productivity = true,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "quantum-processor",       amount = 30},
      {type = "item", name = "fulgoran-ai-core",        amount = 40},
      {type = "item", name = "superconductor",          amount = 20},
      {type = "item", name = "supercapacitor",          amount = 20},
      {type = "item", name = "fiber-optic-cable",       amount = 33},
      {type = "item", name = "iridium-clad-plating",    amount = 8},
      {type = "item", name = "large-analysis-building", amount = 1}
    },
    results = {
      {type = "item", name = "singularity-analysis-matrix", amount = 1}
    }
  },
  {
    type = "recipe",
    name = "dyson-swarm-receiver",
    categories = {"cybernetics", "crafting"},
    enabled = false,
    energy_required = 30,
    ingredients = {
      {type = "item", name = "magnetic-field-coil", amount = 100},
      {type = "item", name = "iridium-ingot",       amount = 50},
      {type = "item", name = "fulgoran-ai-core",    amount = 100},
      {type = "item", name = "superconductor",      amount = 100},
      {type = "item", name = "accumulator",         amount = 42}
    },
    results = {
      {type = "item", name = "dyson-swarm-receiver", amount = 1}
    }
  },

  -- ============================================================================
  -- 3. INDIVIDUAL TECHNOLOGIES
  -- ============================================================================
  {
    type = "technology",
    name = "heliostat-refractor",
    icon = "__advanced-asteroid-belts__/graphics/entities/dyson-swarm/heliostat-refractor.png",
    icon_size = 256,
    effects = {
      {type = "unlock-recipe", recipe = "heliostat-refractor"}
    },
    prerequisites = {"discovery-icarus-expanse", "quantum-processor"},
    unit = {
      count = 2000,
      ingredients = dyson_science_packs,
      time = 60
    }
  },
  {
    type = "technology",
    name = "dyson-siphon-node",
    icon = "__advanced-asteroid-belts__/graphics/entities/dyson-swarm/dyson-siphon-node.png",
    icon_size = 256,
    effects = {
      {type = "unlock-recipe", recipe = "dyson-siphon-node"}
    },
    prerequisites = {"heliostat-refractor"},
    unit = {
      count = 3500,
      ingredients = dyson_science_packs,
      time = 60
    }
  },
{
    type = "technology",
    name = "solar-bussard-siphon-payload",
    icon = "__advanced-asteroid-belts__/graphics/entities/dyson-swarm/solar-bussard-siphon-payload.png",
    icon_size = 256,
    effects = {
      {type = "unlock-recipe", recipe = "solar-bussard-siphon-payload"},
      {type = "unlock-recipe", recipe = "fill-coronal-plasma-magnetic-containment-empty"},
      {type = "unlock-recipe", recipe = "empty-coronal-plasma-magnetic-containment-full"}
    },
    prerequisites = {"dyson-siphon-node"},
    unit = {
      count = 4500,
      ingredients = dyson_science_packs,
      time = 60
    }
  },
  {
    type = "technology",
    name = "singularity-analysis-matrix",
    icon = "__advanced-asteroid-belts__/graphics/entities/dyson-swarm/singularity-analysis-matrix.png",
    icon_size = 256,
    effects = {
      {type = "unlock-recipe", recipe = "singularity-analysis-matrix"}
    },
    prerequisites = {"dyson-siphon-node", "large-analysis-building"},
    unit = {
      count = 5000,
      ingredients = dyson_science_packs,
      time = 60
    }
  },

  -- ============================================================================
  -- 3B. INFINITE DYSON SWARM PRODUCTIVITY TECHNOLOGY
  -- ============================================================================
  {
    type = "technology",
    name = "dyson-swarm-productivity",
    icons = util.technology_icon_constant_recipe_productivity("__advanced-asteroid-belts__/graphics/entities/dyson-swarm/dyson-swarm-tech.png"),
    icon_size = 256,
    effects = {
      {
        type = "change-recipe-productivity",
        recipe = "heliostat-refractor",
        change = 0.1
      },
      {
        type = "change-recipe-productivity",
        recipe = "dyson-siphon-node",
        change = 0.1
      },
	  {
        type = "change-recipe-productivity",
        recipe = "solar-bussard-siphon-payload",
        change = 0.1
      },
      {
        type = "change-recipe-productivity",
        recipe = "singularity-analysis-matrix",
        change = 0.1
      }
    },
    prerequisites = {
      "heliostat-refractor",
      "dyson-siphon-node",
      "singularity-analysis-matrix"
    },
    unit = {
      count_formula = "1.5^(L-1)*2500",
      ingredients = dyson_science_packs,
      time = 60
    },
    max_level = "infinite",
    upgrade = true
  },
  -- ============================================================================
  -- 3C. DYSON SWARM RECEIVER TECHNOLOGY
  -- ============================================================================
  {
    type = "technology",
    name = "dyson-swarm-receiver",
    icon = "__advanced-asteroid-belts__/graphics/entities/dyson-swarm/dyson-swarm-receiver.png",
    icon_size = 1280,
    effects = {
      {
        type = "unlock-recipe",
        recipe = "dyson-swarm-receiver"
      }
    },
    prerequisites = {"dyson-siphon-node"},
    unit = {
      count = 3500,
      ingredients = dyson_science_packs,
      time = 60
    }
  },
  
  -- ============================================================================
  -- 3C.1. ANTIPROTON CONFINEMENT
  -- ============================================================================
  {
    type = "technology",
    name = "antiproton-confinement",
    icon = "__advanced-asteroid-belts__/graphics/icons/antiproton.png",
    icon_size = 256,
    effects = {
      {
        type = "unlock-recipe",
        recipe = "coronal-plasma-gas-separation"
      },
	  {
        type = "unlock-recipe",
        recipe = "mhd-coronal-quantum-skimming"
      },
	  {
        type = "unlock-recipe",
        recipe = "antiproton-bottling"
      },
	  {
        type = "unlock-recipe",
        recipe = "penning-trap"
      }
    },
    prerequisites = {"dyson-siphon-node"},
    unit = {
      count = 3500,
      ingredients = dyson_science_packs,
      time = 60
    }
  },
  {
    type = "technology",
    name = "antimatter-catalyzed-fusion",
    icon = "__advanced-asteroid-belts__/graphics/icons/catalyzed-fusion-power-cell.png",
    icon_size = 256,
    effects = {
      { type = "unlock-recipe", recipe = "fill-catalyzed-he3-d-cell" }
    },
    prerequisites = {"fusion-reactor", "antiproton-confinement"},
    unit = {
      count = 3000,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"electromagnetic-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 60
    }
  },
-- ============================================================================
  -- 3D (apropos considering). DYSON SWARM RECEIVER ENTITY (9x9)
  -- ============================================================================  
  {
    type = "electric-energy-interface",
    name = "dyson-swarm-receiver",
    icon = "__advanced-asteroid-belts__/graphics/entities/dyson-swarm/dyson-swarm-receiver.png",
    icon_size = 1280,
    flags = {"placeable-neutral", "player-creation"},
    minable = {mining_time = 1.0, result = "dyson-swarm-receiver"},
    max_health = 4000,
    corpse = "rocket-silo-remnants",

    -- 9x9 Footprint (Matches Vanilla Rocket Silo)
    collision_box = {{-4.4, -4.4}, {4.4, 4.4}},
    selection_box = {{-4.5, -4.5}, {4.5, 4.5}},
    drawing_box = {{-4.5, -4.5}, {4.5, 4.5}},

    gui_mode = "none",
    energy_source = {
      type = "electric",
      buffer_capacity = "100MJ",
      usage_priority = "primary-output",
      input_flow_limit = "0W",
      output_flow_limit = "500MW",
      render_no_power_icon = false
    },
    energy_production = "0W",
    energy_usage = "0kW",

    picture = {
      filename = "__advanced-asteroid-belts__/graphics/entities/dyson-swarm/dyson-swarm-receiver.png",
      width = 1280,
      height = 1280,
      scale = 0.225, -- 288px (9 tiles * 32px) / 1280px = 0.225
      shift = {0, 0}
    }
  }
})
-- ============================================================================
-- 4. DYSON MASS DRIVER PODS & HIDDEN SILO VARIANTS
-- ============================================================================
local function redirect_silo_graphics(node)
  for k, v in pairs(node) do
    if type(v) == "string" then
      if string.find(v, "__base__/graphics/entity/rocket%-silo") or 
         string.find(v, "__space%-age__/graphics/entity/rocket%-silo") or
         string.find(v, "__space%-age__/graphics/entity/cargo%-hub") then 
        local file = string.match(v, "([^/]+)$") or ""
        node[k] = "__advanced-electromagnetism__/graphics/entity/massdriver-rocket-silo/" .. file
      end
    elseif type(v) == "table" then
      redirect_silo_graphics(v)
    end
  end
end

local dyson_variants = {
  { suffix = "solar",    png = "solar-swarm-satellite-rocket" },
  { suffix = "dyson",    png = "dyson-swarm-satellite-rocket" },
  { suffix = "computer", png = "computer-swarm-satellite-rocket" },
  { suffix = "bussard",  png = "solar-bussard-siphon-satellite-rocket" }
}

if data.raw["cargo-pod"] and data.raw["cargo-pod"]["cargo-pod"] then
  local invisible_pod = util.table.deepcopy(data.raw["cargo-pod"]["cargo-pod"])
  invisible_pod.name = "dyson-invisible-cargo-pod"
  invisible_pod.hidden = true
  invisible_pod.hidden_in_factoriopedia = true
  invisible_pod.selectable_in_game = false
  invisible_pod.flags = {"not-on-map", "placeable-off-grid"}

  invisible_pod.default_graphic = nil
  invisible_pod.default_shadow_graphic = nil
  invisible_pod.procession_graphic_catalogue = nil
  invisible_pod.procession_audio_catalogue = nil
  invisible_pod.shadow_slave_entity = nil

  data:extend({ invisible_pod })
end

for _, v in ipairs(dyson_variants) do
  local pod = util.table.deepcopy(data.raw["rocket-silo-rocket"]["rocket-silo-rocket"])
  pod.name = "mass-driver-pod-" .. v.suffix
  if data.raw["cargo-pod"] and data.raw["cargo-pod"]["dyson-invisible-cargo-pod"] then
    pod.cargo_pod_entity = "dyson-invisible-cargo-pod"
  end
  pod.rocket_sprite = {
    filename = "__advanced-asteroid-belts__/graphics/entities/dyson-swarm/" .. v.png .. ".png",
    width = 308,
    height = 752,
    shift = util.by_pixel(-4.0, 20.0),
    scale = 0.45
  }
  pod.rocket_shadow_overlay_sprite = util.sprite_load("__advanced-electromagnetism__/graphics/entity/massdriver-rocket-silo/rocket-static-pod-shadow", { scale = 0.5 })
  pod.rocket_glow_overlay_sprite = util.sprite_load("__advanced-electromagnetism__/graphics/entity/massdriver-rocket-silo/rocket-static-emission", { scale = 0.5, blend_mode = "additive" })
  pod.rocket_flame_animation = util.sprite_load("__advanced-electromagnetism__/graphics/entity/massdriver-rocket-silo/rocket-jet", { draw_as_glow = true, blend_mode = "additive", scale = 0.5, animation_speed = 0.5, frame_count = 8, shift = util.by_pixel(2.5, 41.5) })

  pod.rocket_flame_left_rotation = 0.0611
  pod.rocket_flame_right_rotation = 0.952
  pod.rocket_initial_offset = {0, 3.5}
  pod.rocket_rise_offset = {0, -2.8}
  pod.rocket_launch_offset = {0, -256}
  pod.cargo_attachment_offset = util.by_pixel(0, -63.4)

  pod.rocket_render_layer_switch_distance = 9.5
  pod.full_render_layer_switch_distance = 11
  pod.effects_fade_in_start_distance = 4.5
  pod.effects_fade_in_end_distance = 7.5
  pod.shadow_fade_out_start_ratio = 0.25
  pod.shadow_fade_out_end_ratio = 0.75
  pod.rocket_visible_distance_from_center = 2.75
  pod.rocket_above_wires_slice_offset_from_center = -3
  pod.rocket_air_object_slice_offset_from_center = -6
  pod.engine_starting_speed = 0.05
  pod.flying_acceleration = 0.02

  local silo = util.table.deepcopy(data.raw["rocket-silo"]["rocket-silo"])
  silo.name = "mass-driver-silo-" .. v.suffix
  silo.localised_name = {"entity-name.mass-driver-silo"}
  silo.localised_description = {"entity-description.mass-driver-silo"}
  silo.hidden = true
  silo.hidden_in_factoriopedia = true
  silo.minable.result = "mass-driver-silo"
  silo.placeable_by = { item = "mass-driver-silo", count = 1 }

  silo.door_opening_speed = 0.0104
  silo.light_blinking_speed = 0.03125
  silo.launch_wait_time = 1
  silo.rocket_entity = pod.name
  silo.fixed_recipe = "mass-driver-energy-charge"
  silo.rocket_parts_required = 5
  silo.energy_usage = "5MW"
  silo.surface_conditions = low_gravity_condition

  redirect_silo_graphics(silo)

  data:extend({ pod, silo })
end