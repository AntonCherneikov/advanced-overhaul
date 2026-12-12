require("__base__.prototypes.entity.pipecovers")
local util = require("util")
local hit_effects = require("__base__.prototypes.entity.hit-effects")
local sounds = require("__base__.prototypes.entity.sounds")

-- Fallback for apply_heat_pipe_glow if base entities haven't loaded it globally
local apply_heat_pipe_glow = apply_heat_pipe_glow or function(layer)
  layer.draw_as_glow = true
  return layer
end

-- ==============================================================================
-- 0. CORE SPRITE & DUMMY FLUID PLUG
-- ==============================================================================
local empty_sprite = {
  filename = "__core__/graphics/empty.png",
  priority = "extra-high",
  width = 1,
  height = 1,
  frame_count = 1
}

-- ==============================================================================
-- 1. UTILITIES & GRAPHICS REMAPPERS
-- ==============================================================================
local cryo_tint = {r = 0.50, g = 0.85, b = 1.0, a = 1.0}

local function recursive_tint(tab, tint, as_glow)
  if type(tab) ~= "table" then return end
  if tab.filename then
    tab.tint = tint
    if as_glow then
      tab.draw_as_glow = true
      tab.blend_mode = "additive"
    end
  else
    for _, sub in pairs(tab) do
      recursive_tint(sub, tint, as_glow)
    end
  end
end

local function remap_entity_graphics(sprite_table, old_path_pattern, new_path)
  if type(sprite_table) ~= "table" then return end
  if sprite_table.filename then
    sprite_table.filename = string.gsub(sprite_table.filename, old_path_pattern, new_path)
  else
    for _, sub_table in pairs(sprite_table) do
      remap_entity_graphics(sub_table, old_path_pattern, new_path)
    end
  end
end

local function apply_space_age_frozen_graphics(tab)
  if type(tab) ~= "table" then return end
  if tab.filename then
    if not string.find(tab.filename, "steam%.png")
       and not string.find(tab.filename, "visualization%.png")
       and not string.find(tab.filename, "window%-background")
       and not string.find(tab.filename, "fluid%-background%.png")
       and not string.find(tab.filename, "fluid%-flow")
       and not string.find(tab.filename, "shadow") then

      tab.filename = string.gsub(tab.filename, "__base__/graphics/entity/pipe/", "__space-age__/graphics/entity/frozen/pipe/")
      tab.filename = string.gsub(tab.filename, "__base__/graphics/entity/pipe%-covers/", "__space-age__/graphics/entity/frozen/pipe-covers/")
    end
  else
    for _, sub in pairs(tab) do
      apply_space_age_frozen_graphics(sub)
    end
  end
end

-- ==============================================================================
-- 2. THERMAL CONDUITS: ADVANCED HEAT PIPE
-- ==============================================================================
local advanced_heat_pipe = table.deepcopy(data.raw["heat-pipe"]["heat-pipe"])
advanced_heat_pipe.name = "advanced-heat-pipe"
advanced_heat_pipe.minable.result = "advanced-heat-pipe"
advanced_heat_pipe.heating_radius = 2
advanced_heat_pipe.fast_replaceable_group = "heat-pipe"

if advanced_heat_pipe.heat_buffer then
  advanced_heat_pipe.heat_buffer.specific_heat = "3MJ"
  advanced_heat_pipe.heat_buffer.max_temperature = 1500
  advanced_heat_pipe.heat_buffer.max_transfer = "4.2GW"
  advanced_heat_pipe.heat_buffer.min_temperature_gradient = 0.5
end

-- ==============================================================================
-- 3. THE IMMUNE CRYO-NETWORK (Standard Fluid Pipes)
-- ==============================================================================
local cryo_pipe = table.deepcopy(data.raw["pipe"]["pipe"])
cryo_pipe.name = "cryo-pipe"
cryo_pipe.icon = "__advanced-cryogenics__/graphics/icons/cryo-pipe.png"
cryo_pipe.icon_size = 64
cryo_pipe.minable.result = "cryo-pipe"
cryo_pipe.max_health = 350
cryo_pipe.fast_replaceable_group = "pipe"
cryo_pipe.heating_energy = nil
cryo_pipe.frozen_patch = nil

if cryo_pipe.pictures then
  remap_entity_graphics(
    cryo_pipe.pictures,
    "__base__/graphics/entity/pipe/",
    "__advanced-cryogenics__/graphics/entity/cryo-pipes/"
  )
end

local cryo_ug_pipe = table.deepcopy(data.raw["pipe-to-ground"]["pipe-to-ground"])
cryo_ug_pipe.name = "cryo-underground-pipe"
cryo_ug_pipe.icon = "__advanced-cryogenics__/graphics/icons/cryo-pipe.png"
cryo_ug_pipe.icon_size = 64
cryo_ug_pipe.minable.result = "cryo-underground-pipe"
cryo_ug_pipe.max_health = 450
cryo_ug_pipe.fast_replaceable_group = "pipe"
cryo_ug_pipe.heating_energy = nil
cryo_ug_pipe.frozen_patch = nil
cryo_ug_pipe.fluid_box.pipe_connections[2].max_underground_distance = 22

if cryo_ug_pipe.pictures then
  remap_entity_graphics(
    cryo_ug_pipe.pictures,
    "__base__/graphics/entity/pipe%-to%-ground/",
    "__advanced-cryogenics__/graphics/entity/cryo-pipe-to-ground/"
  )
end

local cryo_pump = table.deepcopy(data.raw["pump"]["pump"])
cryo_pump.name = "cryo-pump"
cryo_pump.minable.result = "cryo-pump"
cryo_pump.requires_heating = false
cryo_pump.can_freeze = false
recursive_tint(cryo_pump.animations, cryo_tint, false)

-- ==============================================================================
-- 4. THE FROZEN VANILLA PROXIES (The Traps)
-- ==============================================================================
local function apply_freeze_trap_properties(entity)
  if entity.fluid_box then
    entity.fluid_box.filter = "cryo-freeze-blocker"
  end
end

local frozen_pipe = table.deepcopy(data.raw["pipe"]["pipe"])
frozen_pipe.name = "frozen-pipe"
frozen_pipe.minable.result = "pipe"
apply_freeze_trap_properties(frozen_pipe)
if frozen_pipe.pictures then apply_space_age_frozen_graphics(frozen_pipe.pictures) end
if frozen_pipe.fluid_box and frozen_pipe.fluid_box.pipe_covers then apply_space_age_frozen_graphics(frozen_pipe.fluid_box.pipe_covers) end

local frozen_ug_pipe = table.deepcopy(data.raw["pipe-to-ground"]["pipe-to-ground"])
frozen_ug_pipe.name = "frozen-pipe-to-ground"
frozen_ug_pipe.minable.result = "pipe-to-ground"
apply_freeze_trap_properties(frozen_ug_pipe)
if frozen_ug_pipe.pictures then apply_space_age_frozen_graphics(frozen_ug_pipe.pictures) end
if frozen_ug_pipe.fluid_box and frozen_ug_pipe.fluid_box.pipe_covers then apply_space_age_frozen_graphics(frozen_ug_pipe.fluid_box.pipe_covers) end

local frozen_pump = table.deepcopy(data.raw["pump"]["pump"])
frozen_pump.name = "frozen-pump"
frozen_pump.minable.result = "pump"
apply_freeze_trap_properties(frozen_pump)

local frozen_tank = table.deepcopy(data.raw["storage-tank"]["storage-tank"])
frozen_tank.name = "frozen-storage-tank"
frozen_tank.minable.result = "storage-tank"
apply_freeze_trap_properties(frozen_tank)

-- ==============================================================================
-- 5. PRESERVATION CHESTS & HIDDEN FLUID INTERFACE
-- ==============================================================================
local cryo_chest_warm = table.deepcopy(data.raw["container"]["steel-chest"])
cryo_chest_warm.name = "cryo-chest-warm"
cryo_chest_warm.minable = {mining_time = 0.2, result = "cryo-chest-warm"}
cryo_chest_warm.icons = nil
cryo_chest_warm.icon = "__advanced-cryogenics__/graphics/icons/cryo-preservation-chest-unpowered.png"
cryo_chest_warm.icon_size = 256
cryo_chest_warm.requires_heating = false
cryo_chest_warm.can_freeze = false
cryo_chest_warm.picture = {
  layers = {
    {
      filename = "__advanced-cryogenics__/graphics/icons/cryo-preservation-chest-unpowered.png",
      width = 256,
      height = 256,
      scale = 0.18,
      shift = {0, 0}
    }
  }
}
cryo_chest_warm.spoil_multiplier = 1.0

local cryo_chest_cold = table.deepcopy(data.raw["container"]["steel-chest"])
cryo_chest_cold.name = "cryo-chest-cold"
cryo_chest_cold.minable = {mining_time = 0.2, result = "cryo-chest-warm"}
cryo_chest_cold.placeable_by = {item = "cryo-chest-warm", count = 1}
cryo_chest_cold.icons = nil
cryo_chest_cold.icon = "__advanced-cryogenics__/graphics/icons/cryo-preservation-chest-powered.png"
cryo_chest_cold.icon_size = 256
cryo_chest_cold.requires_heating = false
cryo_chest_cold.can_freeze = false
cryo_chest_cold.picture = {
  layers = {
    {
      filename = "__advanced-cryogenics__/graphics/icons/cryo-preservation-chest-powered.png",
      width = 256,
      height = 256,
      scale = 0.18,
      shift = {0, 0}
    }
  }
}
cryo_chest_cold.spoil_multiplier = 0.0

local cryo_chest_interface = table.deepcopy(data.raw["pipe"]["pipe"])
cryo_chest_interface.name = "cryo-chest-fluid-interface"
cryo_chest_interface.icon = "__advanced-cryogenics__/graphics/icons/cryo-preservation-chest-powered.png"
cryo_chest_interface.icon_size = 256
cryo_chest_interface.flags = {
  "placeable-off-grid",
  "not-on-map",
  "not-blueprintable",
  "not-deconstructable",
  "placeable-neutral",
  "not-flammable"
}
cryo_chest_interface.hidden = true
cryo_chest_interface.selectable_in_game = false
cryo_chest_interface.collision_mask = {layers = {}}
cryo_chest_interface.requires_heating = false
cryo_chest_interface.can_freeze = false

if cryo_chest_interface.pictures then
  for k, _ in pairs(cryo_chest_interface.pictures) do
    cryo_chest_interface.pictures[k] = empty_sprite
  end
end

-- ==============================================================================
-- 6. CRYOGENIC STORAGE TANKS (FREEZE-IMMUNE)
-- ==============================================================================
local tank_graphics = "__advanced-cryogenics__/graphics/entity/advanced-cryogenic-storage-tank/"

local tank_window_background = {
  filename = tank_graphics .. "window-background-extratall.png",
  priority = "extra-high",
  width = 20,
  height = 72,
  scale = 1.0,
  shift = {0, 0}
}
local tank_fluid_background = {
  filename = tank_graphics .. "advanced-fluid-background.png",
  priority = "extra-high",
  width = 20,
  height = 64,
  scale = 1.125
}
local tank_flow_sprite = {
  filename = tank_graphics .. "fluid-flow-low-temperature-extended.png",
  priority = "extra-high",
  width = 160,
  height = 20,
  scale = 2.0
}
local tank_gas_flow = {
  filename = tank_graphics .. "steam-narrowed-cropped.png",
  priority = "extra-high",
  line_length = 10,
  width = 24,
  height = 28,
  frame_count = 60,
  axially_symmetrical = false,
  animation_speed = 0.25,
  direction_count = 1,
  scale = 2.0
}

-- A. 5x5 Industrial Storage Tank
local aicst = table.deepcopy(data.raw["storage-tank"]["storage-tank"])
local aicst_name = "advanced-cryogenic-industrial-storage-tank"

aicst.name = aicst_name
aicst.minable = {mining_time = 0.5, result = aicst_name}
aicst.icon = "__advanced-cryogenics__/graphics/icons/" .. aicst_name .. ".png"
aicst.icon_size = 64
aicst.requires_heating = false
aicst.can_freeze = false
aicst.collision_box = {{-2.2, -2.2}, {2.2, 2.2}}
aicst.selection_box = {{-2.5, -2.5}, {2.5, 2.5}}
aicst.fluid_box.volume = 250000
aicst.window_bounding_box = {{-0.125, -0.5}, {0.1875, 2.0}}

aicst.fluid_box.pipe_connections = {
  { flow_direction = "input-output", direction = defines.direction.north, position = {-2, -2} },
  { flow_direction = "input-output", direction = defines.direction.north, position = { 2, -2} },
  { flow_direction = "input-output", direction = defines.direction.east,  position = { 2, -2} },
  { flow_direction = "input-output", direction = defines.direction.east,  position = { 2,  2} },
  { flow_direction = "input-output", direction = defines.direction.south, position = { 2,  2} },
  { flow_direction = "input-output", direction = defines.direction.south, position = {-2,  2} },
  { flow_direction = "input-output", direction = defines.direction.west,  position = {-2,  2} },
  { flow_direction = "input-output", direction = defines.direction.west,  position = {-2, -2} }
}

aicst.pictures = {
  picture = {
    layers = {
      {
        filename = tank_graphics .. "advanced-industrial-cryogenic-storage-tank.png",
        priority = "extra-high",
        frames = 1,
        width = 320,
        height = 384,
        x = 0,
        y = 0,
        shift = {0.0, -0.5},
        scale = 0.50
      },
      {
        filename = tank_graphics .. "advanced-industrial-cryogenic-storage-tank.png",
        priority = "extra-high",
        frames = 1,
        width = 384,
        height = 352,
        x = 0,
        y = 384,
        draw_as_shadow = true,
        shift = {0.5, 0.25},
        scale = 0.50
      }
    }
  },
  window_background = tank_window_background,
  fluid_background = tank_fluid_background,
  flow_sprite = tank_flow_sprite,
  gas_flow = tank_gas_flow
}

-- B. 1x1 Small Cryogenic Storage Tank
local small_tank = table.deepcopy(data.raw["storage-tank"]["storage-tank"])
local small_name = "small-cryogenic-storage-tank"

small_tank.name = small_name
small_tank.minable = {mining_time = 0.2, result = small_name}
small_tank.icon = "__advanced-cryogenics__/graphics/icons/small-cryogenic-storage-tank.png"
small_tank.icon_size = 64
small_tank.max_health = 250
small_tank.requires_heating = false
small_tank.can_freeze = false
small_tank.collision_box = {{-0.35, -0.35}, {0.35, 0.35}}
small_tank.selection_box = {{-0.5, -0.5}, {0.5, 0.5}}
small_tank.fluid_box.volume = 10000

small_tank.fluid_box.pipe_connections = {
  { flow_direction = "input-output", direction = defines.direction.north, position = {0, 0} },
  { flow_direction = "input-output", direction = defines.direction.south, position = {0, 0} },
  { flow_direction = "input-output", direction = defines.direction.east,  position = {0, 0} },
  { flow_direction = "input-output", direction = defines.direction.west,  position = {0, 0} }
}

small_tank.window_bounding_box = {{-0.08, -0.78}, {0.08, -0.08}}

small_tank.pictures = {
  picture = {
    layers = {
      {
        filename = tank_graphics .. "small-cryogenic-storage-tank.png",
        priority = "extra-high",
        frames = 1,
        width = 96,
        height = 192,
        x = 0,
        y = 0,
        shift = util.by_pixel(8, -32),
        scale = 0.5
      },
      {
        filename = tank_graphics .. "small-cryogenic-storage-tank.png",
        priority = "extra-high",
        frames = 1,
        width = 160,
        height = 128,
        x = 0,
        y = 192,
        draw_as_shadow = true,
        shift = util.by_pixel(24, 0),
        scale = 0.5
      }
    }
  },
  window_background = {
    filename = tank_graphics .. "window-background-extratall.png",
    priority = "extra-high",
    width = 20,
    height = 72,
    scale = 0.45,
    shift = util.by_pixel(0, -13)
  },
  fluid_background = {
    filename = tank_graphics .. "advanced-fluid-background.png",
    priority = "extra-high",
    width = 20,
    height = 64,
    scale = 0.45
  },
  flow_sprite = {
    filename = tank_graphics .. "fluid-flow-low-temperature-extended.png",
    priority = "extra-high",
    width = 160,
    height = 20,
    scale = 1.0
  },
  gas_flow = {
    filename = tank_graphics .. "steam-narrowed-cropped.png",
    priority = "extra-high",
    line_length = 10,
    width = 24,
    height = 28,
    frame_count = 60,
    axially_symmetrical = false,
    animation_speed = 0.25,
    direction_count = 1,
    scale = 1.0
  }
}

-- ==============================================================================
-- 7. WALL & REPAIR BAY ASSETS
-- ==============================================================================
local WALL_PATH = "__advanced-cryogenics__/graphics/entity/iridium-clad-invar-hull/"
local WALL_ICON = "__advanced-cryogenics__/graphics/icons/iridium-clad-invar-hull.png"
local REPAIR_PATH = "__advanced-cryogenics__/graphics/entity/repair-station/"

local repair_bay_animation = {
  layers = {
    {
      filename = REPAIR_PATH .. "radio-station-hr-animation-1.png",
      priority = "high",
      width = 160,
      height = 290,
      frame_count = 20,
      line_length = 8,
      animation_speed = 0.25,
      scale = 0.4,
      shift = util.by_pixel(0, -16)
    },
    {
      filename = REPAIR_PATH .. "radio-station-hr-emission-1.png",
      priority = "high",
      width = 160,
      height = 290,
      frame_count = 20,
      line_length = 8,
      animation_speed = 0.25,
      draw_as_glow = true,
      blend_mode = "additive",
      scale = 0.4,
      shift = util.by_pixel(0, -16)
    },
    {
      filename = REPAIR_PATH .. "radio-station-hr-shadow.png",
      priority = "high",
      width = 400,
      height = 350,
      frame_count = 1,
      repeat_count = 20,
      draw_as_shadow = true,
      shift = util.by_pixel(26, -6),
      scale = 0.4
    }
  }
}

-- ==============================================================================
-- 8. REGISTER CORE ENTITIES
-- ==============================================================================
data:extend({
  -- Alert Sprite & Blocker Fluid
  {
    type = "sprite",
    name = "custom-frozen-alert-icon",
    filename = "__core__/graphics/icons/alerts/frozen-icon.png",
    priority = "extra-high",
    width = 64,
    height = 64,
    flags = {"icon"}
  },
  {
    type = "fluid",
    name = "cryo-freeze-blocker",
    icon = "__core__/graphics/empty.png",
    icon_size = 1,
    default_temperature = -200,
    base_color = {r = 0, g = 0, b = 0, a = 0},
    flow_color = {r = 0, g = 0, b = 0, a = 0},
    hidden = true
  },

  -- Heat & Cryo Network
  advanced_heat_pipe,
  cryo_pipe,
  cryo_ug_pipe,
  cryo_pump,

  -- Frozen Traps
  frozen_pipe,
  frozen_ug_pipe,
  frozen_pump,
  frozen_tank,

  -- Preservation Chests
  cryo_chest_warm,
  cryo_chest_cold,
  cryo_chest_interface,

  -- Storage Tanks
  aicst,
  small_tank,

  -- Iridium-Clad Invar Hull Remnants
  {
    type = "corpse",
    name = "iridium-clad-invar-hull-remnants",
    localised_name = {"remnant-name", {"entity-name.iridium-clad-invar-hull"}},
    icon = WALL_ICON,
    icon_size = 256,
    hidden_in_factoriopedia = true,
    flags = {"placeable-neutral", "not-on-map"},
    subgroup = "defensive-structure-remnants",
    order = "a-a-b",
    collision_box = {{-0.4, -0.4}, {0.4, 0.4}},
    selection_box = {{-0.5, -0.5}, {0.5, 0.5}},
    tile_width = 1,
    tile_height = 1,
    selectable_in_game = false,
    time_before_removed = 60 * 60 * 15,
    expires = false,
    final_render_layer = "remnants",
    remove_on_tile_placement = false,
    animation = make_rotated_animation_variations_from_sheet(4, {
      filename = WALL_PATH .. "remnants/wall-remnants.png",
      width = 118,
      height = 114,
      line_length = 1,
      direction_count = 2,
      shift = util.by_pixel(3, 7.5),
      scale = 0.5
    })
  },

  -- Iridium-Clad Invar Hull Wall
  {
    type = "wall",
    name = "iridium-clad-invar-hull",
    icon = WALL_ICON,
    icon_size = 256,
    flags = {"placeable-neutral", "player-creation"},
    collision_box = {{-0.29, -0.29}, {0.29, 0.29}},
    selection_box = {{-0.5, -0.5}, {0.5, 0.5}},
    damaged_trigger_effect = hit_effects.wall(),
    minable = {mining_time = 0.1, result = "iridium-clad-invar-hull"},
    fast_replaceable_group = "wall",
    max_health = 1000,
    repair_speed_modifier = 10,
    corpse = "iridium-clad-invar-hull-remnants",
    dying_explosion = "wall-explosion",
    repair_sound = sounds.manual_repair,
    mined_sound = sounds.deconstruct_bricks(0.8),
    open_sound = sounds.machine_open,
    close_sound = sounds.machine_close,
    impact_category = "metal",
    map_color = {152, 142, 131},
    surface_conditions = {
      { property = "gravity", min = 0, max = 0 }
    },
    connected_gate_visualization = {
      filename = "__core__/graphics/arrows/underground-lines.png",
      priority = "high",
      width = 64,
      height = 64,
      scale = 0.5
    },
    resistances = {
      { type = "physical", decrease = 3, percent = 15 },
      { type = "impact", decrease = 800, percent = 95 },
      { type = "explosion", decrease = 100, percent = 95 },
      { type = "fire", percent = 30 },
      { type = "acid", percent = 1 },
      { type = "laser", percent = 30 },
      { type = "railgun-piercing", percent = 100 }
    },
    visual_merge_group = 17,
    pictures = {
      single = {
        layers = {
          { filename = WALL_PATH .. "wall-single.png", priority = "extra-high", width = 64, height = 128, variation_count = 16, line_length = 16, shift = util.by_pixel(0, 7), scale = 0.5 },
          { filename = WALL_PATH .. "wall-single-shadow.png", priority = "extra-high", width = 98, height = 60, repeat_count = 16, shift = util.by_pixel(10, 17), draw_as_shadow = true, scale = 0.5 }
        }
      },
      straight_vertical = {
        layers = {
          { filename = WALL_PATH .. "wall-vertical.png", priority = "extra-high", width = 64, height = 128, variation_count = 16, line_length = 16, shift = util.by_pixel(0, 7), scale = 0.5 },
          { filename = WALL_PATH .. "wall-vertical-shadow.png", priority = "extra-high", width = 98, height = 110, repeat_count = 16, shift = util.by_pixel(10, 29), draw_as_shadow = true, scale = 0.5 }
        }
      },
      straight_horizontal = {
        layers = {
          { filenames = { WALL_PATH .. "wall-horizontal.png", WALL_PATH .. "wall-horizontal-2.png" }, lines_per_file = 1, priority = "extra-high", width = 64, height = 128, variation_count = 32, line_length = 16, shift = util.by_pixel(0, 7), scale = 0.5 },
          { filename = WALL_PATH .. "wall-horizontal-shadow.png", priority = "extra-high", width = 124, height = 68, repeat_count = 32, shift = util.by_pixel(14, 15), draw_as_shadow = true, scale = 0.5 }
        }
      },
      corner_right_down = {
        layers = {
          { filename = WALL_PATH .. "wall-corner-right.png", priority = "extra-high", width = 64, height = 128, variation_count = 16, line_length = 16, shift = util.by_pixel(0, 7), scale = 0.5 },
          { filename = WALL_PATH .. "wall-corner-right-shadow.png", priority = "extra-high", width = 124, height = 120, repeat_count = 16, shift = util.by_pixel(17, 28), draw_as_shadow = true, scale = 0.5 }
        }
      },
      corner_left_down = {
        layers = {
          { filename = WALL_PATH .. "wall-corner-left.png", priority = "extra-high", width = 64, height = 128, variation_count = 16, line_length = 16, shift = util.by_pixel(0, 7), scale = 0.5 },
          { filename = WALL_PATH .. "wall-corner-left-shadow.png", priority = "extra-high", width = 102, height = 120, repeat_count = 16, shift = util.by_pixel(9, 28), draw_as_shadow = true, scale = 0.5 }
        }
      },
      t_up = {
        layers = {
          { filename = WALL_PATH .. "wall-t.png", priority = "extra-high", width = 64, height = 128, variation_count = 16, line_length = 16, shift = util.by_pixel(0, 7), scale = 0.5 },
          { filename = WALL_PATH .. "wall-t-shadow.png", priority = "extra-high", width = 124, height = 120, repeat_count = 16, shift = util.by_pixel(14, 28), draw_as_shadow = true, scale = 0.5 }
        }
      },
      ending_right = {
        layers = {
          { filename = WALL_PATH .. "wall-ending-right.png", priority = "extra-high", width = 64, height = 128, variation_count = 16, line_length = 16, shift = util.by_pixel(0, 7), scale = 0.5 },
          { filename = WALL_PATH .. "wall-ending-right-shadow.png", priority = "extra-high", width = 124, height = 68, repeat_count = 16, shift = util.by_pixel(17, 15), draw_as_shadow = true, scale = 0.5 }
        }
      },
      ending_left = {
        layers = {
          { filename = WALL_PATH .. "wall-ending-left.png", priority = "extra-high", width = 64, height = 128, variation_count = 16, line_length = 16, shift = util.by_pixel(0, 7), scale = 0.5 },
          { filename = WALL_PATH .. "wall-ending-left-shadow.png", priority = "extra-high", width = 102, height = 68, repeat_count = 16, shift = util.by_pixel(9, 15), draw_as_shadow = true, scale = 0.5 }
        }
      },
      filling = {
        filenames = {
          WALL_PATH .. "wall-filling.png",
          WALL_PATH .. "wall-filling-2.png",
          WALL_PATH .. "wall-filling-3.png",
          WALL_PATH .. "wall-filling-4.png",
          WALL_PATH .. "wall-filling-5.png",
          WALL_PATH .. "wall-filling-6.png",
          WALL_PATH .. "wall-filling-7.png",
          WALL_PATH .. "wall-filling-8.png"
        },
        lines_per_file = 1, priority = "extra-high", width = 48, height = 56, variation_count = 64, line_length = 8, shift = util.by_pixel(0, -1), scale = 0.5
      },
      water_connection_patch = util.empty_sprite(),
      gate_connection_patch = {
        sheets = {
          { filename = WALL_PATH .. "wall-gate.png", priority = "extra-high", width = 82, height = 108, shift = util.by_pixel(0, -7), scale = 0.5 },
          { filename = WALL_PATH .. "wall-gate-shadow.png", priority = "extra-high", width = 130, height = 78, shift = util.by_pixel(14, 18), draw_as_shadow = true, scale = 0.5 }
        }
      }
    },
    wall_diode_green = {
      sheet = { filename = WALL_PATH .. "wall-diode-green.png", priority = "extra-high", width = 72, height = 44, draw_as_glow = true, shift = util.by_pixel(-1, -23), scale = 0.5 }
    },
    wall_diode_green_light_top = { minimum_darkness = 0.3, color = {g=1}, shift = util.by_pixel(0, -30), size = 1, intensity = 0.2 },
    wall_diode_green_light_right = { minimum_darkness = 0.3, color = {g=1}, shift = util.by_pixel(12, -23), size = 1, intensity = 0.2 },
    wall_diode_green_light_bottom = { minimum_darkness = 0.3, color = {g=1}, shift = util.by_pixel(0, -17), size = 1, intensity = 0.2 },
    wall_diode_green_light_left = { minimum_darkness = 0.3, color = {g=1}, shift = util.by_pixel(-12, -23), size = 1, intensity = 0.2 },
    wall_diode_red = {
      sheet = { filename = WALL_PATH .. "wall-diode-red.png", priority = "extra-high", width = 72, height = 44, draw_as_glow = true, shift = util.by_pixel(-1, -23), scale = 0.5 }
    },
    wall_diode_red_light_top = { minimum_darkness = 0.3, color = {r=1}, shift = util.by_pixel(0, -30), size = 1, intensity = 0.2 },
    wall_diode_red_light_right = { minimum_darkness = 0.3, color = {r=1}, shift = util.by_pixel(12, -23), size = 1, intensity = 0.2 },
    wall_diode_red_light_bottom = { minimum_darkness = 0.3, color = {r=1}, shift = util.by_pixel(0, -17), size = 1, intensity = 0.2 },
    wall_diode_red_light_left = { minimum_darkness = 0.3, color = {r=1}, shift = util.by_pixel(-12, -23), size = 1, intensity = 0.2 },
    circuit_connector = circuit_connector_definitions["wall"],
    circuit_wire_max_distance = default_circuit_wire_max_distance,
    default_output_signal = {type = "virtual", name = "signal-G"}
  },

  -- Spaceship Repair Bay (Roboport)
  {
    type = "roboport",
    name = "spaceship-repair-bay",
    icon = REPAIR_PATH .. "radio-station-icon-big.png",
    icon_size = 640,
    flags = {"placeable-neutral", "player-creation"},
    minable = {mining_time = 0.2, result = "spaceship-repair-bay"},
    collision_box = {{-0.9, -0.9}, {0.9, 0.9}},
    selection_box = {{-1.0, -1.0}, {1.0, 1.0}},
    drawing_box = {{-1.0, -2.5}, {1.0, 1.0}},
    max_health = 1000,
    logistics_radius = 0,
    construction_radius = 8.5,
    robot_slots_count = 0,
    material_slots_count = 1,
    request_to_open_door_timeout = 15,
    charging_energy = "0kW",
    charging_station_count = 0,
    charging_distance = 0,
    energy_source = { type = "void" },
    energy_usage = "0kW",
    recharge_minimum = "0kJ",
    base = util.empty_sprite(),
    base_patch = util.empty_sprite(),
    base_animation = repair_bay_animation,
    door_animation_up = util.empty_sprite(),
    door_animation_down = util.empty_sprite(),
    recharging_animation = util.empty_sprite(),
    spawn_and_station_height = 0,
    charge_approach_distance = 0
  },

  -- Repair Beam Sound & Pulse Explosion
  {
    type = "sound",
    name = "spaceship-repair-beam-sound",
    category = "game-effect",
    variations = {
      { filename = "__advanced-cryogenics__/sound/repair-beam.ogg", volume = 0.7 }
    }
  },
  {
    type = "explosion",
    name = "spaceship-repair-pulse-bay",
    flags = {"not-on-map"},
    hidden = true,
    animations = {
      {
        filename = "__core__/graphics/empty.png",
        width = 1,
        height = 1,
        frame_count = 1,
        animation_speed = 0.05
      }
    },
    light = {intensity = 1.0, size = 18, color = {r = 0.2, g = 1.0, b = 0.2}}
  }
})

-- ==============================================================================
-- 9. MOLTEN SALT REACTORS 
-- ==============================================================================
if not data.raw["reactor"]["liquid-fluoride-thorium-reactor"] then
  data:extend({
    -- 1. LIQUID FLUORIDE THORIUM REACTOR (6x6 Fluid Reactor)
    {
      type = "reactor",
      name = "liquid-fluoride-thorium-reactor",
      icon = "__advanced-cryogenics__/graphics/icons/liquid-fluoride-thorium-reactor.png",
      icon_size = 64,
      flags = { "placeable-neutral", "player-creation" },
      minable = { mining_time = 2, result = "liquid-fluoride-thorium-reactor" },
      max_health = 1500,
      heating_radius = 6,
      map_color = {0.243, 0.557, 0.639},
      corpse = "nuclear-reactor-remnants",
      dying_explosion = "nuclear-reactor-explosion",
      consumption = "50MW",
      neighbour_bonus = 0.2,
      default_fuel_glow_color = {0.659, 0.965, 1},
      energy_source = {
        type = "fluid",
        fluid_usage_per_tick = 5 / 60,
        scale_fluid_usage = true,
        burns_fluid = true,
        light_flicker = { color = {0, 0, 0} },
        fluid_box = {
          volume = 250,
          pipe_covers = pipecoverspictures(),
          pipe_connections = {
            {flow_direction = "input-output", direction = defines.direction.west, position = {-2.5, 1.5}},
            {flow_direction = "input-output", direction = defines.direction.east, position = {2.5, -1.5}}
          },
          production_type = "input",
          filter = nil
        },
        spent_fluid = {
          name = "depleted-molten-salt",
          amount = 0.25
        },
        output_fluid_box = {
          volume = 500,
          pipe_covers = pipecoverspictures(),
          pipe_connections = {
            {flow_direction = "input-output", direction = defines.direction.west, position = {-2.5, -1.5}},
            {flow_direction = "input-output", direction = defines.direction.east, position = {2.5, 1.5}}
          },
          production_type = "output",
          filter = "depleted-molten-salt"
        },
        emissions_per_minute = {pollution = 1}
      },
      working_sound = {
        sound = {
          { filename = "__base__/sound/nuclear-reactor-1.ogg", volume = 0.55 },
          { filename = "__base__/sound/nuclear-reactor-2.ogg", volume = 0.55 }
        },
        max_sounds_per_type = 3,
        fade_in_ticks = 4,
        fade_out_ticks = 20
      },
      meltdown_action = {
        type = "direct",
        action_delivery = {
          type = "instant",
          target_effects = {
            { type = "create-entity", entity_name = "atomic-rocket" }
          }
        }
      },
      collision_box = { { -2.8, -2.8 }, { 2.8, 2.8 } },
      selection_box = { { -3, -3 }, { 3, 3 } },
      working_light_picture = {
        layers = {
          {
            filename = "__advanced-cryogenics__/graphics/entity/liquid-fluoride-thorium-reactor/thorium-salt-reactor-working-glow.png",
            width = 384,
            height = 424,
            animation_speed = 0.5,
            scale = 0.5,
            draw_as_glow = true,
            shift = util.by_pixel(0, -6)
          },
          {
            filename = "__advanced-cryogenics__/graphics/entity/liquid-fluoride-thorium-reactor/thorium-salt-reactor-working-light.png",
            width = 384,
            height = 424,
            animation_speed = 0.5,
            scale = 0.5,
            draw_as_light = true,
            shift = util.by_pixel(0, -6)
          }
        }
      },
      picture = {
        layers = {
          {
            filename = "__advanced-cryogenics__/graphics/entity/liquid-fluoride-thorium-reactor/thorium-salt-reactor.png",
            width = 384,
            height = 424,
            frame_count = 1,
            shift = util.by_pixel(0, -6),
            scale = 0.5
          },
          {
            filename = "__advanced-cryogenics__/graphics/entity/liquid-fluoride-thorium-reactor/thorium-salt-reactor-shadow.png",
            width = 384,
            height = 424,
            frame_count = 1,
            scale = 0.5,
            shift = util.by_pixel(96, 0),
            draw_as_shadow = true
          }
        }
      },
      connection_patches_connected = {
        sheet = {
          filename = "__base__/graphics/entity/nuclear-reactor/reactor-connect-patches.png",
          width = 64,
          height = 64,
          variation_count = 12,
          scale = 0.5
        }
      },
      connection_patches_disconnected = {
        sheet = {
          filename = "__base__/graphics/entity/nuclear-reactor/reactor-connect-patches.png",
          width = 64,
          height = 64,
          variation_count = 12,
          y = 64,
          scale = 0.5
        }
      },
      heat_connection_patches_connected = {
        sheet = apply_heat_pipe_glow{
          filename = "__base__/graphics/entity/nuclear-reactor/reactor-connect-patches-heated.png",
          width = 64,
          height = 64,
          variation_count = 12,
          scale = 0.5
        }
      },
      heat_connection_patches_disconnected = {
        sheet = apply_heat_pipe_glow{
          filename = "__base__/graphics/entity/nuclear-reactor/reactor-connect-patches-heated.png",
          width = 64,
          height = 64,
          variation_count = 12,
          y = 64,
          scale = 0.5
        }
      },
      neighbour_connectable = {
        connections = {
          {location = {position = {-2.5, -3}, direction = defines.direction.north}, category = "liquid-fluoride-thorium-reactor", neighbour_category = {"liquid-fluoride-thorium-reactor", "liquid-fluoride-burner-reactor"}},
          {location = {position = { 2.5, -3}, direction = defines.direction.north}, category = "liquid-fluoride-thorium-reactor", neighbour_category = {"liquid-fluoride-thorium-reactor", "liquid-fluoride-burner-reactor"}},

          {location = {position = {3, -2.5}, direction = defines.direction.east}, category = "liquid-fluoride-thorium-reactor", neighbour_category = {"liquid-fluoride-thorium-reactor", "liquid-fluoride-burner-reactor"}},
          {location = {position = {3,  0.5}, direction = defines.direction.east}, category = "liquid-fluoride-thorium-reactor", neighbour_category = {"liquid-fluoride-burner-reactor"}},
          {location = {position = {3, -0.5}, direction = defines.direction.east}, category = "liquid-fluoride-thorium-reactor", neighbour_category = {"liquid-fluoride-burner-reactor"}},
          {location = {position = {3,  2.5}, direction = defines.direction.east}, category = "liquid-fluoride-thorium-reactor", neighbour_category = {"liquid-fluoride-thorium-reactor", "liquid-fluoride-burner-reactor"}},

          {location = {position = { 2.5, 3}, direction = defines.direction.south}, category = "liquid-fluoride-thorium-reactor", neighbour_category = {"liquid-fluoride-thorium-reactor", "liquid-fluoride-burner-reactor"}},
          {location = {position = {-2.5, 3}, direction = defines.direction.south}, category = "liquid-fluoride-thorium-reactor", neighbour_category = {"liquid-fluoride-thorium-reactor", "liquid-fluoride-burner-reactor"}},

          {location = {position = {-3,  2.5}, direction = defines.direction.west}, category = "liquid-fluoride-thorium-reactor", neighbour_category = {"liquid-fluoride-thorium-reactor", "liquid-fluoride-burner-reactor"}},
          {location = {position = {-3,  0.5}, direction = defines.direction.west}, category = "liquid-fluoride-thorium-reactor", neighbour_category = {"liquid-fluoride-burner-reactor"}},
          {location = {position = {-3, -0.5}, direction = defines.direction.west}, category = "liquid-fluoride-thorium-reactor", neighbour_category = {"liquid-fluoride-burner-reactor"}},
          {location = {position = {-3, -2.5}, direction = defines.direction.west}, category = "liquid-fluoride-thorium-reactor", neighbour_category = {"liquid-fluoride-thorium-reactor", "liquid-fluoride-burner-reactor"}}
        }
      },
      heat_buffer = {
        max_temperature = 1500,
        specific_heat = "10MJ",
        max_transfer = "10GW",
        minimum_glow_temperature = 750,
        connections = {
          { position = { -2.5, -2.5 }, direction = defines.direction.north },
          { position = {  2.5, -2.5 }, direction = defines.direction.north },
          { position = {  2.5, -2.5 }, direction = defines.direction.east },
          { position = {  2.5,  0.5 }, direction = defines.direction.east },
          { position = {  2.5, -0.5 }, direction = defines.direction.east },
          { position = {  2.5,  2.5 }, direction = defines.direction.east },
          { position = {  2.5,  2.5 }, direction = defines.direction.south },
          { position = { -2.5,  2.5 }, direction = defines.direction.south },
          { position = { -2.5,  2.5 }, direction = defines.direction.west },
          { position = { -2.5,  0.5 }, direction = defines.direction.west },
          { position = { -2.5, -0.5 }, direction = defines.direction.west },
          { position = { -2.5, -2.5 }, direction = defines.direction.west }
        }
      }
    },

    -- 2. LIQUID FLUORIDE BURNER REACTOR (3x3 Solid Fuel Reactor)
    {
      type = "reactor",
      name = "liquid-fluoride-burner-reactor",
      icon = "__advanced-cryogenics__/graphics/icons/liquid-fluoride-burner-reactor.png",
      icon_size = 64,
      flags = { "placeable-neutral", "player-creation" },
      minable = { mining_time = 1.5, result = "liquid-fluoride-burner-reactor" },
      map_color = {0.376, 0.639, 0.243},
      max_health = 1000,
      heating_radius = 4,
      corpse = "nuclear-reactor-remnants",
      dying_explosion = "nuclear-reactor-explosion",
      consumption = "15MW",
      neighbour_bonus = 0.1,
      default_fuel_glow_color = {0.431, 1, 0.494},
      energy_source = {
        type = "burner",
        fuel_inventory_size = 1,
        burnt_inventory_size = 1,
        fuel_categories = {"fast-neutron-fuel"},
        effectivity = 1,
        light_flicker = { color = {0, 0, 0} },
        emissions_per_minute = {pollution = 2.5}
      },
      working_sound = {
        sound = {
          { filename = "__base__/sound/nuclear-reactor-1.ogg", volume = 0.55 },
          { filename = "__base__/sound/nuclear-reactor-2.ogg", volume = 0.55 }
        },
        max_sounds_per_type = 3,
        fade_in_ticks = 4,
        fade_out_ticks = 20
      },
      meltdown_action = {
        type = "direct",
        action_delivery = {
          type = "instant",
          target_effects = {
            { type = "create-entity", entity_name = "atomic-rocket" }
          }
        }
      },
      collision_box = { { -1.4, -1.4 }, { 1.4, 1.4 } },
      selection_box = { { -1.5, -1.5 }, { 1.5, 1.5 } },
      working_light_picture = {
        layers = {
          {
            filename = "__advanced-cryogenics__/graphics/entity/liquid-fluoride-thorium-reactor/uranium-233-reactor-working-glow.png",
            width = 192,
            height = 210,
            animation_speed = 0.5,
            scale = 0.5,
            draw_as_glow = true,
            shift = util.by_pixel(0, -8)
          },
          {
            filename = "__advanced-cryogenics__/graphics/entity/liquid-fluoride-thorium-reactor/uranium-233-reactor-working-light.png",
            width = 192,
            height = 210,
            animation_speed = 0.5,
            scale = 0.5,
            draw_as_light = true,
            shift = util.by_pixel(0, -8)
          }
        }
      },
      picture = {
        layers = {
          {
            filename = "__advanced-cryogenics__/graphics/entity/liquid-fluoride-thorium-reactor/uranium-233-reactor.png",
            width = 192,
            height = 210,
            frame_count = 1,
            shift = util.by_pixel(0, -8),
            scale = 0.5
          }
        }
      },
      connection_patches_connected = {
        sheet = {
          filename = "__base__/graphics/entity/nuclear-reactor/reactor-connect-patches.png",
          width = 64,
          height = 64,
          variation_count = 12,
          scale = 0.5
        }
      },
      connection_patches_disconnected = {
        sheet = {
          filename = "__base__/graphics/entity/nuclear-reactor/reactor-connect-patches.png",
          width = 64,
          height = 64,
          variation_count = 12,
          y = 64,
          scale = 0.5
        }
      },
      heat_connection_patches_connected = {
        sheet = apply_heat_pipe_glow{
          filename = "__base__/graphics/entity/nuclear-reactor/reactor-connect-patches-heated.png",
          width = 64,
          height = 64,
          variation_count = 12,
          scale = 0.5
        }
      },
      heat_connection_patches_disconnected = {
        sheet = apply_heat_pipe_glow{
          filename = "__base__/graphics/entity/nuclear-reactor/reactor-connect-patches-heated.png",
          width = 64,
          height = 64,
          variation_count = 12,
          y = 64,
          scale = 0.5
        }
      },
      neighbour_connectable = {
        connections = {
          {location = {position = {-1, -1.5}, direction = defines.direction.north}, category = "liquid-fluoride-burner-reactor", neighbour_category = {"liquid-fluoride-thorium-reactor", "liquid-fluoride-burner-reactor"}},
          {location = {position = { 0, -1.5}, direction = defines.direction.north}, category = "liquid-fluoride-burner-reactor", neighbour_category = {"liquid-fluoride-thorium-reactor", "liquid-fluoride-burner-reactor"}},
          {location = {position = { 1, -1.5}, direction = defines.direction.north}, category = "liquid-fluoride-burner-reactor", neighbour_category = {"liquid-fluoride-thorium-reactor", "liquid-fluoride-burner-reactor"}},

          {location = {position = {1.5, -1}, direction = defines.direction.east}, category = "liquid-fluoride-burner-reactor", neighbour_category = {"liquid-fluoride-thorium-reactor", "liquid-fluoride-burner-reactor"}},
          {location = {position = {1.5,  0}, direction = defines.direction.east}, category = "liquid-fluoride-burner-reactor", neighbour_category = {"liquid-fluoride-thorium-reactor", "liquid-fluoride-burner-reactor"}},
          {location = {position = {1.5,  1}, direction = defines.direction.east}, category = "liquid-fluoride-burner-reactor", neighbour_category = {"liquid-fluoride-thorium-reactor", "liquid-fluoride-burner-reactor"}},

          {location = {position = { 1, 1.5}, direction = defines.direction.south}, category = "liquid-fluoride-burner-reactor", neighbour_category = {"liquid-fluoride-thorium-reactor", "liquid-fluoride-burner-reactor"}},
          {location = {position = { 0, 1.5}, direction = defines.direction.south}, category = "liquid-fluoride-burner-reactor", neighbour_category = {"liquid-fluoride-thorium-reactor", "liquid-fluoride-burner-reactor"}},
          {location = {position = {-1, 1.5}, direction = defines.direction.south}, category = "liquid-fluoride-burner-reactor", neighbour_category = {"liquid-fluoride-thorium-reactor", "liquid-fluoride-burner-reactor"}},

          {location = {position = {-1.5,  1}, direction = defines.direction.west}, category = "liquid-fluoride-burner-reactor", neighbour_category = {"liquid-fluoride-thorium-reactor", "liquid-fluoride-burner-reactor"}},
          {location = {position = {-1.5,  0}, direction = defines.direction.west}, category = "liquid-fluoride-burner-reactor", neighbour_category = {"liquid-fluoride-thorium-reactor", "liquid-fluoride-burner-reactor"}},
          {location = {position = {-1.5, -1}, direction = defines.direction.west}, category = "liquid-fluoride-burner-reactor", neighbour_category = {"liquid-fluoride-thorium-reactor", "liquid-fluoride-burner-reactor"}}
        }
      },
      heat_buffer = {
        max_temperature = 1500,
        specific_heat = "10MJ",
        max_transfer = "10GW",
        minimum_glow_temperature = 750,
        connections = {
          { position = { -1, -1 }, direction = defines.direction.north },
          { position = {  0, -1 }, direction = defines.direction.north },
          { position = {  1, -1 }, direction = defines.direction.north },
          { position = {  1, -1 }, direction = defines.direction.east },
          { position = {  1,  0 }, direction = defines.direction.east },
          { position = {  1,  1 }, direction = defines.direction.east },
          { position = {  1,  1 }, direction = defines.direction.south },
          { position = { -1,  1 }, direction = defines.direction.south },
          { position = {  0,  1 }, direction = defines.direction.south },
          { position = { -1,  1 }, direction = defines.direction.west },
          { position = { -1,  0 }, direction = defines.direction.west },
          { position = { -1, -1 }, direction = defines.direction.west }
        }
      }
    }
  })
end


data:extend({
  {
    type = "simple-entity-with-owner",
    name = "strip-mining-charge",
	surface_conditions = {
      {
        property = "gravity",
        min = 4
      }
    },
    icon = "__advanced-cryogenics__/graphics/icons/mining-charge.png",
    icon_size = 256,
    flags = {"placeable-neutral", "player-creation"},
    minable = {mining_time = 0.5, result = "strip-mining-charge"},
    max_health = 50,
    dying_explosion = "medium-explosion",
    collision_box = {{-0.4, -0.4}, {0.4, 0.4}},
    selection_box = {{-0.5, -0.5}, {0.5, 0.5}},
    render_layer = "object",
    picture = {
      filename = "__advanced-cryogenics__/graphics/icons/mining-charge.png",
      width = 256,
      height = 256,
      scale = 0.22
    }
  }
})