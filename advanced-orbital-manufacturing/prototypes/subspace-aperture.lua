local util = require("util")
local hit_effects = require("__base__.prototypes.entity.hit-effects")
local sounds = require("__base__.prototypes.entity.sounds")
local item_sounds = require("__base__.prototypes.item_sounds")
require("circuit-connector-sprites")
local manifest = require("prototypes.subspace-aperture-manifest")

local low_gravity_condition = {
  {
    property = "gravity",
    min = 0,
    max = 3
  }
}

-- Dedicated layer: collides only with other aperture pieces, never with void or out-of-map tiles
local void_collision_mask = {
  layers = {
    ["subspace-aperture-layer"] = true
  }
}

local prototypes = {
  -- =========================================================================
  -- 0. COLLISION LAYER, SOUNDS & HIDDEN AMBIENT LOOP PROXY
  -- =========================================================================
  {
    type = "collision-layer",
    name = "subspace-aperture-layer",
    order = "z[subspace-aperture]"
  },
  {
    type = "sound",
    name = "subspace-aperture-chevron-lock",
    filename = "__space-age__/sound/entity/electromagnetic-plant/electromagnetic-plant-cooldown.ogg",
    volume = 1.8,
    speed = 0.65,
    audible_distance_modifier = 4.5,
    priority = 20
  },
  {
    type = "sound",
    name = "subspace-aperture-open",
    filename = "__advanced-orbital-manufacturing__/sound/subspace-aperture/wormhole-open.ogg",
    volume = 1.2,
    audible_distance_modifier = 5.0,
    priority = 10
  },
  {
    type = "sound",
    name = "subspace-aperture-close",
    filename = "__advanced-orbital-manufacturing__/sound/subspace-aperture/wormhole-close.ogg",
    volume = 1.2,
    audible_distance_modifier = 5.0,
    priority = 10
  },
  {
    type = "sound",
    name = "subspace-aperture-drop",
    filename = "__advanced-orbital-manufacturing__/sound/subspace-aperture/subspace-drop.ogg",
    volume = 1.4,
    audible_distance_modifier = 5.0,
    priority = 10
  },
  {
    type = "simple-entity",
    name = "subspace-aperture-ambient-hum",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/icon-subspace-aperture-anchor.png",
    icon_size = 256,
    flags = {
      "placeable-off-grid",
      "not-on-map",
      "not-blueprintable",
      "not-deconstructable",
      "not-flammable",
      "not-repairable",
      "not-rotatable"
    },
    hidden = true,
    hidden_in_factoriopedia = true,
    selectable_in_game = false,
    collision_mask = { layers = {} },
    collision_box = {{-0.1, -0.1}, {0.1, 0.1}},
    picture = util.empty_sprite(),
    working_sound = {
      sound = {
        filename = "__advanced-orbital-manufacturing__/sound/subspace-aperture/wormhole-stable.ogg",
        volume = 1.0,
        audible_distance_modifier = 4.5
      },
      fade_in_ticks = 30,
      fade_out_ticks = 45,
      max_sounds_per_prototype = 2
    }
  },

  -- =========================================================================
  -- 1. ITEMS (Anchor + 2 single-stack orbital megastructure module types)
  -- =========================================================================
  {
    type = "item",
    name = "subspace-aperture-anchor",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/icon-subspace-aperture-anchor.png",
    icon_size = 256,
    subgroup = "space-platform",
    order = "z[subspace-aperture]-a[anchor]",
    inventory_move_sound = item_sounds.mechanical_inventory_move,
    pick_sound = item_sounds.mechanical_inventory_pickup,
    drop_sound = item_sounds.mechanical_inventory_move,
    place_result = "subspace-aperture-anchor",
    stack_size = 1,
    weight = 1000 * kg
  },
  {
    type = "item",
    name = "subspace-aperture-chevron-pylon",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/icon-subspace-aperture-chevron-pylon.png",
    icon_size = 256,
    subgroup = "space-platform",
    order = "z[subspace-aperture]-b[chevron-pylon]",
    inventory_move_sound = item_sounds.mechanical_inventory_move,
    pick_sound = item_sounds.mechanical_inventory_pickup,
    drop_sound = item_sounds.mechanical_inventory_move,
    stack_size = 1,
    weight = 1000 * kg
  },
  {
    type = "item",
    name = "subspace-aperture-coil-segment",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/icon-subspace-aperture-coil-segment.png",
    icon_size = 256,
    subgroup = "space-platform",
    order = "z[subspace-aperture]-c[coil-segment]",
    inventory_move_sound = item_sounds.mechanical_inventory_move,
    pick_sound = item_sounds.mechanical_inventory_pickup,
    drop_sound = item_sounds.mechanical_inventory_move,
    stack_size = 1,
    weight = 1000 * kg
  },

  -- =========================================================================
  -- 2. RECIPES (Low-gravity orbital shipyard fabrication)
  -- =========================================================================
  {
    type = "recipe",
    name = "subspace-aperture-anchor",
    categories = {"crafting"},
    enabled = false,
    energy_required = 60,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "collider-detector-core",     amount = 2},
      {type = "item", name = "unbihexium-clad-plate",      amount = 50},
      {type = "item", name = "fulgoran-ai-core",           amount = 20},
      {type = "item", name = "quantum-processor",          amount = 100}
    },
    results = {
      {type = "item", name = "subspace-aperture-anchor", amount = 1}
    },
    main_product = "subspace-aperture-anchor",
    order = "z[subspace-aperture]-a[anchor]",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "subspace-aperture-chevron-pylon",
    categories = {"crafting"},
    enabled = false,
    energy_required = 90,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "collider-detector-core",      amount = 1},
      {type = "item", name = "rf-accelerator-cryomodule",   amount = 1},
      {type = "item", name = "pulse-discharge-accumulator", amount = 2},
      {type = "item", name = "unbihexium-clad-plate",       amount = 40},
      {type = "item", name = "promethium-science-pack",     amount = 200}
    },
    results = {
      {type = "item", name = "subspace-aperture-chevron-pylon", amount = 1}
    },
    main_product = "subspace-aperture-chevron-pylon",
    order = "z[subspace-aperture]-b[chevron-pylon]",
    allow_productivity = false,
    auto_recycle = false
  },
  {
    type = "recipe",
    name = "subspace-aperture-coil-segment",
    categories = {"crafting"},
    enabled = false,
    energy_required = 75,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "toroidal-coil-section",      amount = 2},
      {type = "item", name = "collider-shielding-segment", amount = 1},
      {type = "item", name = "unbihexium-clad-plate",      amount = 25},
      {type = "item", name = "promethium-science-pack",    amount = 100}
    },
    results = {
      {type = "item", name = "subspace-aperture-coil-segment", amount = 1}
    },
    main_product = "subspace-aperture-coil-segment",
    order = "z[subspace-aperture]-c[coil-segment]",
    allow_productivity = false,
    auto_recycle = false
  },

  -- =========================================================================
  -- 3. TECHNOLOGY
  -- =========================================================================
  {
    type = "technology",
    name = "subspace-aperture",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/icon-subspace-aperture-anchor.png",
    icon_size = 256,
    effects = {
      {type = "unlock-recipe", recipe = "subspace-aperture-anchor"},
      {type = "unlock-recipe", recipe = "subspace-aperture-chevron-pylon"},
	  {type = "unlock-recipe", recipe = "metric-stability-dataset"},
      {type = "unlock-recipe", recipe = "subspace-aperture-coil-segment"}
    },
    prerequisites = {
      "particle-accelerator",
      "pulse-discharge-accumulator"
    },
    unit = {
      count = 10000,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"metallurgic-science-pack", 1},
        {"electromagnetic-science-pack", 1},
        {"cryogenic-science-pack", 1},
        {"promethium-science-pack", 1}
      },
      time = 60
    }
  },
  {
    type = "technology",
    name = "radiative-thermal-manifold",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/radiative-thermal-manifold.png",
    icon_size = 256,
    effects = {
      {
        type = "unlock-recipe",
        recipe = "radiative-thermal-manifold"
      },
	  {
		type = "unlock-recipe",
		recipe = "thermal-emissivity-dataset"
	  },
    },
    prerequisites = {
      "subspace-vacuum-squeezing"
    },
    unit = {
      count = 3500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"metallurgic-science-pack", 1},
        {"electromagnetic-science-pack", 1},
        {"cryogenic-science-pack", 1},
        {"promethium-science-pack", 1}
      },
      time = 60
    }
  },
  {
    type = "technology",
    name = "compute-array",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/compute-array.png",
    icon_size = 256,
    effects = {
      {
        type = "unlock-recipe",
        recipe = "diamond-substrate-storage"
      },
	  {
        type = "unlock-recipe",
        recipe = "compute-array"
      },
	  { 
	    type = "unlock-recipe", 
		recipe = "storage-matrix-reformatting" 
	  },
	  {
        type = "unlock-recipe",
        recipe = "solid-state-storage-matrix"
      },
	  {
        type = "unlock-recipe",
        recipe = "orbital-research-laboratory"
      },
	  {
        type = "unlock-recipe",
        recipe = "heuristic-dataset"
      }
    },
    prerequisites = {
      "spin-zero-diamond-processing",
      "orbital-manufacturing"
    },
    unit = {
      count = 2500,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"metallurgic-science-pack", 1},
        {"electromagnetic-science-pack", 1},
        {"agricultural-science-pack", 1},
        {"cryogenic-science-pack", 1}
      },
      time = 60
    }
  },
  {
    type = "technology",
    name = "heuristic-research-speed",
    icons = {
      {
        icon = "__base__/graphics/technology/research-speed.png",
        icon_size = 256,
        tint = {r = 0.55, g = 0.90, b = 1.0, a = 1.0}
      }
    },
    effects = {
      {
        type = "laboratory-speed",
        modifier = 0.2
      }
    },
    prerequisites = {
      "research-speed-6",
      "compute-array"
    },
    unit = {
      count_formula = "1.5^(L-1)*2000",
      ingredients = {
        {"heuristic-dataset", 1}
      },
      time = 60
    },
    max_level = "infinite",
    upgrade = true
  },

  -- =========================================================================
  -- 4. CENTER ANCHOR ENTITY (Recessed sub-plane spire; hidden under open throat)
  -- =========================================================================
  -- Note: If you saved the generated PNGs at 1024x1024 instead of 2048x2048,
  -- change these two constants to 1024 — the tile scale updates automatically.
  {
    type = "simple-entity-with-owner",
    name = "subspace-aperture-anchor",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/icon-subspace-aperture-anchor.png",
    icon_size = 256,
    flags = {"placeable-neutral", "placeable-player", "player-creation", "not-rotatable"},
    minable = {mining_time = 2.0, result = "subspace-aperture-anchor"},
    max_health = 10000,
    corpse = "big-remnants",
    dying_explosion = "massive-explosion",
    collision_box = {{-2.8, -2.8}, {2.8, 2.8}},
    selection_box = {{-3.0, -3.0}, {3.0, 3.0}},
    collision_mask = void_collision_mask,
    damaged_trigger_effect = hit_effects.entity(),
    render_layer = "lower-object",
    picture = {
      filename = "__advanced-orbital-manufacturing__/graphics/entity/subspace-aperture/subspace-aperture-anchor.png",
      priority = "extra-high",
      width = 1024,
      height = 1024,
      scale = (11.0 * 32) / 1024,
      shift = {0, 1.15},
      tint = {r = 0.72, g = 0.78, b = 0.86, a = 1}
    }
  },

  -- =========================================================================
  -- 5. CENTRAL WORMHOLE GATEWAY & ADDITIVE VOID WHIRLPOOL SPRITES
  -- =========================================================================
  {
    type = "sprite",
    name = "subspace-aperture-gateway",
    filename = "__advanced-orbital-manufacturing__/graphics/entity/subspace-aperture/subspace-aperture-gateway.png",
    priority = "extra-high-no-scale",
    width = manifest.gateway_size.width,
    height = manifest.gateway_size.height,
    scale = manifest.sprite_scale,
    shift = manifest.gateway_shift,
    flags = {"linear-magnification", "linear-minification"}
  },
  {
    type = "sprite",
    name = "subspace-aperture-whirlpool",
    filename = "__advanced-orbital-manufacturing__/graphics/entity/subspace-aperture/subspace-aperture-whirlpool.png",
    priority = "extra-high-no-scale",
    width = 1024,
    height = 1024,
    scale = (74.0 * 32) / 1024,
    blend_mode = "additive",
    flags = {"linear-magnification", "linear-minification"}
  }
}

-- ===========================================================================
-- 6. GENERATE ALL 24 RING SLICE ENTITIES + 24 ADDITIVE GLOW SPRITES
-- (All 24 slices are non-electric; power is drawn natively by shoreline Gantry Docks)
-- ===========================================================================
for index, s in ipairs(manifest.slices) do
  local is_chevron = (s.kind == "chevron")
  local item_name  = is_chevron and "subspace-aperture-chevron-pylon" or "subspace-aperture-coil-segment"
  local icon_file  = is_chevron
    and "__advanced-orbital-manufacturing__/graphics/icons/icon-subspace-aperture-chevron-pylon.png"
    or  "__advanced-orbital-manufacturing__/graphics/icons/icon-subspace-aperture-coil-segment.png"
  local slice_name = "subspace-aperture-slice-" .. s.id

  local entity = {
    type = "simple-entity-with-owner",
    name = slice_name,
    localised_name = {is_chevron and "entity-name.subspace-aperture-chevron-pylon" or "entity-name.subspace-aperture-coil-segment"},
    localised_description = {is_chevron and "entity-description.subspace-aperture-chevron-pylon" or "entity-description.subspace-aperture-coil-segment"},
    icon = icon_file,
    icon_size = 256,
    flags = {"placeable-neutral", "placeable-player", "player-creation", "not-rotatable"},
    hidden_in_factoriopedia = (index > 2),
    minable = {mining_time = 2.0, result = item_name},
    placeable_by = {item = item_name, count = 1},
    max_health = 15000,
    corpse = "big-remnants",
    dying_explosion = "massive-explosion",
    collision_box = {{-2.8, -2.8}, {2.8, 2.8}},
    selection_box = {{-3.5, -3.5}, {3.5, 3.5}},
    collision_mask = void_collision_mask,
    damaged_trigger_effect = hit_effects.entity(),
    render_layer = "object",
    picture = {
      filename = "__advanced-orbital-manufacturing__/graphics/entity/subspace-aperture/" .. slice_name .. ".png",
      priority = "extra-high",
      width = s.width,
      height = s.height,
      scale = manifest.sprite_scale,
      shift = s.shift
    },
    open_sound = sounds.machine_open,
    close_sound = sounds.machine_close
  }

  table.insert(prototypes, entity)

  table.insert(prototypes, {
    type = "sprite",
    name = slice_name .. "-glow",
    filename = "__advanced-orbital-manufacturing__/graphics/entity/subspace-aperture/" .. slice_name .. "-glow.png",
    priority = "extra-high-no-scale",
    width = s.width,
    height = s.height,
    scale = manifest.sprite_scale,
    shift = s.shift,
    blend_mode = "additive",
    flags = {"linear-magnification", "linear-minification"}
  })
end

data:extend(prototypes)

-- ===========================================================================
-- 7. LAND-SIDE GANTRY DOCK (8x8 Solid-Ground Umbilical Manifold)
-- ===========================================================================
local am3 = data.raw["assembling-machine"] and data.raw["assembling-machine"]["assembling-machine-3"]
local dock_pipe_picture = am3 and am3.fluid_boxes and am3.fluid_boxes[1] and am3.fluid_boxes[1].pipe_picture or nil
local dock_pipe_covers = pipecoverspictures()

local emd = data.raw["mining-drill"] and data.raw["mining-drill"]["electric-mining-drill"]
local dock_radius_sprite = emd and emd.radius_visualisation_picture
  and util.table.deepcopy(emd.radius_visualisation_picture) or nil
if dock_radius_sprite then
  dock_radius_sprite.tint = {r = 0.25, g = 0.85, b = 1.0, a = 0.75}
end

-- Lower-right corner circuit terminal (clear of West/East fluid ports, North heat port & center yoke)
local gantry_connector_def = {
  variation = 26,
  main_offset = util.by_pixel(88, 88),
  shadow_offset = util.by_pixel(92, 92),
  show_shadow = true
}

local gantry_circuit_connector = circuit_connector_definitions.create_vector(
  universal_connector_template,
  {
    gantry_connector_def,
    gantry_connector_def,
    gantry_connector_def,
    gantry_connector_def
  }
)

-- Temporary icon reuses the base sprite until dedicated 256x256 icons are exported
local dock_icon = "__advanced-orbital-manufacturing__/graphics/entity/subspace-aperture/gantry-dock-base.png"
local dock_icon_size = 2048

local gantry_prototypes = {
  -- Custom recipe category exclusive to the Gantry Dock
  {
    type = "recipe-category",
    name = "subspace-aperture-feed"
  },

  -- Placeable item
  {
    type = "item",
    name = "subspace-aperture-gantry-dock",
    icon = dock_icon,
    icon_size = dock_icon_size,
    subgroup = "space-platform",
    order = "z[subspace-aperture]-d[gantry-dock]",
    inventory_move_sound = item_sounds.mechanical_inventory_move,
    pick_sound = item_sounds.mechanical_inventory_pickup,
    drop_sound = item_sounds.mechanical_inventory_move,
    place_result = "subspace-aperture-gantry-dock",
    stack_size = 5,
    weight = 200 * kg
  },

  -- Crafting recipe for the dock building itself
  {
    type = "recipe",
    name = "subspace-aperture-gantry-dock",
    categories = {"crafting"},
    enabled = false,
    energy_required = 45,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "unbihexium-clad-plate",       amount = 40},
      {type = "item", name = "toroidal-coil-section",       amount = 1},
      {type = "item", name = "rf-accelerator-cryomodule",   amount = 1},
      {type = "item", name = "pulse-discharge-accumulator", amount = 2},
      {type = "item", name = "quantum-processor",           amount = 50}
    },
    results = {
      {type = "item", name = "subspace-aperture-gantry-dock", amount = 1}
    },
    main_product = "subspace-aperture-gantry-dock",
    order = "z[subspace-aperture]-d[gantry-dock]",
    allow_productivity = false,
    auto_recycle = false
  },

  -- Fixed umbilical feed recipe (250 MW + ion-beam + closed-loop fluoroketone + squeezed-vacuum cell)
  {
    type = "recipe",
    name = "subspace-aperture-umbilical-feed",
    localised_name = {"recipe-name.subspace-aperture-umbilical-feed"},
    icon = dock_icon,
    icon_size = dock_icon_size,
    subgroup = "space-platform",
    categories = {"subspace-aperture-feed"},
    enabled = true,
    hidden = true,
    hide_from_player_crafting = true,
    energy_required = 60,
    ingredients = {
      {type = "fluid", name = "ion-beam",             amount = 20},
      {type = "fluid", name = "fluoroketone-cold",    amount = 100},
      {type = "item",  name = "squeezed-vacuum-cell", amount = 1}
    },
    results = {
      {type = "fluid", name = "fluoroketone-hot",           amount = 100},
      {type = "item",  name = "quenched-metamaterial-cell", amount = 1}
    },
    allow_productivity = false,
    allow_decomposition = false,
    auto_recycle = false
  },

  {
    type = "assembling-machine",
    name = "subspace-aperture-gantry-dock",
    icon = dock_icon,
    icon_size = dock_icon_size,
    flags = {"placeable-neutral", "placeable-player", "player-creation"},
    minable = {mining_time = 1.5, result = "subspace-aperture-gantry-dock"},
    max_health = 4000,
    corpse = "big-remnants",
    dying_explosion = "big-explosion",
    damaged_trigger_effect = hit_effects.entity(),
    circuit_wire_max_distance = assembling_machine_circuit_wire_max_distance,
    circuit_connector = gantry_circuit_connector,
    -- Square 8x8 footprint
    collision_box = {{-3.8, -3.8}, {3.8, 3.8}},
    selection_box = {{-4.0, -4.0}, {4.0, 4.0}},
    crafting_categories = {"subspace-aperture-feed"},
    fixed_recipe = "subspace-aperture-umbilical-feed",
    crafting_speed = 1.0,
    show_recipe_icon = false,
    energy_usage = "250MW",
    energy_source = {
      type = "electric",
      usage_priority = "secondary-input",
      drain = "500kW"
    },
	module_slots = 1,
    allowed_effects = {"consumption"},
    allowed_module_categories = {"tensor-stabilization"},
    effect_receiver = {
      uses_module_effects = true,
      uses_beacon_effects = false,
      uses_surface_effects = false
    },
    radius_visualisation_specification = dock_radius_sprite and {
      sprite = dock_radius_sprite,
      distance = 44,
      draw_in_cursor = true,
      draw_on_selection = true
    } or nil,
    fluid_boxes_off_when_no_fluid_recipe = false,
    fluid_boxes = {
      {
        production_type = "input",
        pipe_picture = dock_pipe_picture,
        pipe_covers = dock_pipe_covers,
        volume = 1000,
        secondary_draw_orders = {north = -1},
        pipe_connections = {
          {
            flow_direction = "input",
            direction = defines.direction.west,
            position = {-3.5, -1.5},
            connection_category = {"default", "fusion-reactor", "fusion-generator"}
          }
        }
      },
      {
        production_type = "input",
        pipe_picture = dock_pipe_picture,
        pipe_covers = dock_pipe_covers,
        volume = 1000,
        secondary_draw_orders = {north = -1},
        pipe_connections = {
          {
            flow_direction = "input",
            direction = defines.direction.west,
            position = {-3.5, 1.5},
            connection_category = {"default", "fusion-reactor", "fusion-generator"}
          }
        }
      },
      {
        production_type = "output",
        pipe_picture = dock_pipe_picture,
        pipe_covers = dock_pipe_covers,
        volume = 1000,
        secondary_draw_orders = {north = -1},
        pipe_connections = {
          {
            flow_direction = "output",
            direction = defines.direction.east,
            position = {3.5, -1.5},
            connection_category = {"default", "fusion-reactor", "fusion-generator"}
          }
        }
      },
      {
        production_type = "output",
        pipe_picture = dock_pipe_picture,
        pipe_covers = dock_pipe_covers,
        volume = 1000,
        secondary_draw_orders = {north = -1},
        pipe_connections = {
          {
            flow_direction = "output",
            direction = defines.direction.east,
            position = {3.5, 1.5},
            connection_category = {"default", "fusion-reactor", "fusion-generator"}
          }
        }
      }
    },
    graphics_set = {
      animation = {
        layers = {
          {
            filename = "__advanced-orbital-manufacturing__/graphics/entity/subspace-aperture/gantry-dock-base.png",
            priority = "extra-high",
            width = 2048,
            height = 2048,
            scale = 0.15,
            shift = {0, 0}
          },
          {
            filename = "__advanced-orbital-manufacturing__/graphics/entity/subspace-aperture/gantry-dock-base-shadow.png",
            priority = "extra-high",
            width = 2048,
            height = 2048,
            scale = 0.15,
            shift = {0, 0},
            draw_as_shadow = true
          }
        }
      }
    },
    open_sound = sounds.machine_open,
    close_sound = sounds.machine_close,
    working_sound = {
      sound = {filename = "__base__/sound/electric-furnace.ogg", volume = 0.55},
      fade_in_ticks = 8,
      fade_out_ticks = 20
    }
  },

  -- Modular Gantry Boom Sprites (rendered dynamically via Lua)
  {
    type = "sprite",
    name = "subspace-aperture-gantry-truss",
    filename = "__advanced-orbital-manufacturing__/graphics/entity/subspace-aperture/gantry-truss-segment.png",
    priority = "extra-high-no-scale",
    width = 1664,
    height = 2496,
    flags = {"linear-magnification", "linear-minification"}
  },
  {
    type = "sprite",
    name = "subspace-aperture-gantry-truss-glow",
    filename = "__advanced-orbital-manufacturing__/graphics/entity/subspace-aperture/gantry-truss-segment-glow.png",
    priority = "extra-high-no-scale",
    width = 1664,
    height = 2496,
    blend_mode = "additive",
    flags = {"linear-magnification", "linear-minification"}
  },
  {
    type = "sprite",
    name = "subspace-aperture-gantry-clamp",
    filename = "__advanced-orbital-manufacturing__/graphics/entity/subspace-aperture/gantry-docking-clamp.png",
    priority = "extra-high-no-scale",
    width = 2048,
    height = 2048,
    flags = {"linear-magnification", "linear-minification"}
  },
  {
    type = "sprite",
    name = "subspace-aperture-gantry-heat-glow",
    filename = "__advanced-orbital-manufacturing__/graphics/entity/subspace-aperture/gantry-dock-heat-glow.png",
    priority = "extra-high-no-scale",
    width = 2048,
    height = 2048,
    scale = 0.15,
    shift = {0, 0},
    blend_mode = "additive",
    flags = {"linear-magnification", "linear-minification"}
  }
}

data:extend(gantry_prototypes)

-- ===========================================================================
-- 16-WAY GANTRY TURRET YOKE SPRITES (4x4 Sheet @ 512x512 per frame)
-- ===========================================================================
local YOKE_DIRS = {
  "north", "north-northeast", "northeast", "east-northeast",
  "east",  "east-southeast",  "southeast", "south-southeast",
  "south", "south-southwest", "southwest", "west-southwest",
  "west",  "west-northwest",  "northwest", "north-northwest"
}

for i, dir in ipairs(YOKE_DIRS) do
  local idx = i - 1
  data:extend({
    {
      type = "sprite",
      name = "subspace-aperture-gantry-yoke-" .. dir,
      filename = "__advanced-orbital-manufacturing__/graphics/entity/subspace-aperture/gantry-turret-yoke-sheet.png",
      priority = "extra-high",
      x = (idx % 4) * 512,
      y = math.floor(idx / 4) * 512,
      width = 512,
      height = 512
    }
  })
end

-- ===========================================================================
-- 8. SQUEEZED-VACUUM METAMATERIAL CELLS (Items, Recipes & Tech)
-- ===========================================================================
data:extend({
  -- Items
  {
    type = "item",
    name = "inert-metamaterial-cell",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/inert-metamaterial-cell.png",
    icon_size = 256,
    subgroup = "space-platform",
    order = "z[subspace-aperture]-e[inert-metamaterial-cell]",
    inventory_move_sound = item_sounds.metal_small_inventory_move,
    pick_sound = item_sounds.metal_small_inventory_pickup,
    drop_sound = item_sounds.metal_small_inventory_move,
    stack_size = 20,
    weight = 20 * kg
  },
  {
    type = "item",
    name = "squeezed-vacuum-cell",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/squeezed-vacuum-cell.png",
    icon_size = 256,
    subgroup = "space-platform",
    order = "z[subspace-aperture]-f[squeezed-vacuum-cell]",
    inventory_move_sound = item_sounds.electric_small_inventory_move,
    pick_sound = item_sounds.electric_small_inventory_pickup,
    drop_sound = item_sounds.electric_small_inventory_move,
    stack_size = 10,
    weight = 20 * kg,
    spoil_ticks = 12 * 60 * 60, -- 12 min quantum decoherence
    spoil_result = "inert-metamaterial-cell"
  },
  {
    type = "item",
    name = "quenched-metamaterial-cell",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/quenched-metamaterial-cell.png",
    icon_size = 256,
    subgroup = "space-platform",
    order = "z[subspace-aperture]-g[quenched-metamaterial-cell]",
    inventory_move_sound = item_sounds.metal_small_inventory_move,
    pick_sound = item_sounds.metal_small_inventory_pickup,
    drop_sound = item_sounds.metal_small_inventory_move,
    stack_size = 20,
    weight = 20 * kg
  },

  -- Recipe 1: Zero-G Cavity Assembly (Promethium Plate focused)
  {
    type = "recipe",
    name = "inert-metamaterial-cell",
    categories = {"crafting"},
    enabled = false,
    energy_required = 20,
    surface_conditions = low_gravity_condition,
    ingredients = {
      {type = "item", name = "promethium-plate",       amount = 8},
      {type = "item", name = "invar-accelerator-rail", amount = 2},
      {type = "item", name = "silicon-carbide",        amount = 4},
      {type = "item", name = "fiber-optic-cable",      amount = 16},
      {type = "item", name = "braided-carbon-tube",    amount = 8}
    },
    results = {
      {type = "item", name = "inert-metamaterial-cell", amount = 1}
    },
    main_product = "inert-metamaterial-cell",
    order = "z[subspace-aperture]-e[inert-metamaterial-cell]",
    allow_productivity = true,
    auto_recycle = false
  },

  -- Recipe 2: Relativistic Vacuum Squeezing (Unbihexium Nuclei fluid)
  {
    type = "recipe",
    name = "squeezed-vacuum-cell",
    categories = {"quantum-stabilization"},
    enabled = false,
    energy_required = 15,
    ingredients = {
      {type = "item",  name = "inert-metamaterial-cell", amount = 1},
      {type = "fluid", name = "unbihexium-nuclei",       amount = 5},
      {type = "fluid", name = "positron",                amount = 2}
    },
    results = {
      {type = "item",  name = "squeezed-vacuum-cell", amount = 1}
    },
    main_product = "squeezed-vacuum-cell",
    order = "z[subspace-aperture]-f[squeezed-vacuum-cell]",
    allow_productivity = false,
    auto_recycle = false
  },

  -- Recipe 3: EM Re-Annealing (90% recovery, 10% attrition)
  {
    type = "recipe",
    name = "quenched-metamaterial-cell-reannealing",
    categories = {"electromagnetics"},
    enabled = false,
    energy_required = 12,
    ingredients = {
      {type = "item",  name = "quenched-metamaterial-cell", amount = 1},
      {type = "fluid", name = "ion-beam",                   amount = 10}
    },
    results = {
      {type = "item", name = "inert-metamaterial-cell", amount = 1, independent_probability = 0.90},
      {type = "item", name = "promethium-plate",        amount = 2, independent_probability = 0.10}
    },
    main_product = "inert-metamaterial-cell",
    order = "z[subspace-aperture]-g[quenched-reannealing]",
    allow_productivity = false,
    auto_recycle = false
  },

  -- Technology (also unlocks the Gantry Dock)
  {
    type = "technology",
    name = "subspace-vacuum-squeezing",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/squeezed-vacuum-cell.png",
    icon_size = 256,
    effects = {
      {type = "unlock-recipe", recipe = "subspace-aperture-gantry-dock"},
      {type = "unlock-recipe", recipe = "inert-metamaterial-cell"},
      {type = "unlock-recipe", recipe = "squeezed-vacuum-cell"},
	  {type = "unlock-recipe", recipe = "metric-stability-dataset"},
      {type = "unlock-recipe", recipe = "quenched-metamaterial-cell-reannealing"}
    },
    prerequisites = {
      "subspace-aperture"
    },
    unit = {
      count = 5000,
      ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
        {"production-science-pack", 1},
        {"utility-science-pack", 1},
        {"space-science-pack", 1},
        {"metallurgic-science-pack", 1},
        {"electromagnetic-science-pack", 1},
        {"cryogenic-science-pack", 1},
        {"promethium-science-pack", 1}
      },
      time = 60
    }
  }
})

-- ===========================================================================
-- 9. HIDDEN GANTRY POWER SINK (Dynamic Multi-GW Chevron & Ignition Surge Bus)
-- ===========================================================================
data:extend({
  {
    type = "electric-energy-interface",
    name = "subspace-aperture-power-sink",
    icon = dock_icon,
    icon_size = dock_icon_size,
    flags = {
      "placeable-off-grid",
      "not-on-map",
      "not-blueprintable",
      "not-deconstructable",
      "not-flammable",
      "not-repairable",
      "not-rotatable"
    },
    hidden = true,
    hidden_in_factoriopedia = true,
    selectable_in_game = false,
    collision_mask = { layers = {} },
    collision_box = {{-3.8, -3.8}, {3.8, 3.8}},
    gui_mode = "none",
    energy_source = {
      type = "electric",
      buffer_capacity = "2GJ",
      usage_priority = "secondary-input",
      input_flow_limit = "32GW",   -- Up to 32 GW per dock (128 GW across 4 docks)
      output_flow_limit = "0W",
      drain = "0W"
    },
    energy_production = "0W",
    energy_usage = "0W",
    picture = util.empty_sprite()
  }
})

-- ===========================================================================
-- 10. HIDDEN GANTRY THERMAL SHUNT (1x1 Edge Heat-Pipe Port for Waste Heat)
-- ===========================================================================
data:extend({
  {
    type = "heat-pipe",
    name = "subspace-aperture-heat-sink",
    icon = dock_icon,
    icon_size = dock_icon_size,
    flags = {
      "not-on-map",
      "not-blueprintable",
      "not-deconstructable",
      "not-flammable",
      "not-repairable",
      "not-rotatable"
    },
    hidden = true,
    hidden_in_factoriopedia = true,
    selectable_in_game = false,
    max_health = 100,
    collision_mask = { layers = {} },
    collision_box = {{-0.3, -0.3}, {0.3, 0.3}},
    heat_buffer = {
      max_temperature = 1000,
      specific_heat = "40MJ",
      max_transfer = "15GW",
      default_temperature = 15,
      min_working_temperature = 15,
      minimum_glow_temperature = 350,
      connections = {
        {position = {0, 0}, direction = defines.direction.north},
        {position = {0, 0}, direction = defines.direction.east},
        {position = {0, 0}, direction = defines.direction.south},
        {position = {0, 0}, direction = defines.direction.west}
      }
    }
  }
})