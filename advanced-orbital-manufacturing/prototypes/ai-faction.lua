-- prototypes/ai-faction.lua
-- Hidden support entities for the rogue AI faction's Stage-1 hub and fog relay.

local util = require("util")

local STEALTH_FLAGS = {
  "placeable-off-grid",
  "not-on-map",
  "not-blueprintable",
  "not-deconstructable",
  "not-flammable",
  "not-repairable",
  "not-rotatable",
  "no-automated-item-insertion",
  "no-automated-item-removal"
}

-- 1. Hidden 64 MW void generator tucked underneath the AI lab
local ai_power_bus = {
  type = "electric-energy-interface",
  name = "aom-ai-power-bus",
  icon = "__advanced-orbital-manufacturing__/graphics/icons/orbital-research-laboratory-icon.png",
  icon_size = 256,
  flags = STEALTH_FLAGS,
  hidden = true,
  hidden_in_factoriopedia = true,
  selectable_in_game = false,
  collision_mask = { layers = {} },
  collision_box = {{-0.1, -0.1}, {0.1, 0.1}},
  selection_box = {{-0.1, -0.1}, {0.1, 0.1}},
  gui_mode = "none",
  energy_source = {
    type = "electric",
    buffer_capacity = "64MJ",
    usage_priority = "tertiary",
    input_flow_limit = "0W",
    output_flow_limit = "64MW",
    drain = "0W"
  },
  energy_production = "64MW",
  energy_usage = "0W",
  picture = util.empty_sprite()
}

-- 2. Invisible pole that distributes the 64 MW across the mini-base with zero wires
local ai_power_pole = {
  type = "electric-pole",
  name = "aom-ai-power-pole",
  icon = "__advanced-orbital-manufacturing__/graphics/icons/orbital-research-laboratory-icon.png",
  icon_size = 256,
  flags = STEALTH_FLAGS,
  hidden = true,
  hidden_in_factoriopedia = true,
  selectable_in_game = false,
  collision_mask = { layers = {} },
  collision_box = {{-0.1, -0.1}, {0.1, 0.1}},
  selection_box = {{-0.1, -0.1}, {0.1, 0.1}},
  maximum_wire_distance = 24,
  supply_area_distance = 32,
  pictures = {
    layers = {
      {
        filename = "__core__/graphics/empty.png",
        width = 1,
        height = 1,
        direction_count = 1
      }
    }
  },
  connection_points = {
    {
      shadow = { copper = {0, 0}, red = {0, 0}, green = {0, 0} },
      wire   = { copper = {0, 0}, red = {0, 0}, green = {0, 0} }
    }
  },
  radius_visualisation_picture = util.empty_sprite()
}

-- 3. Invisible fringe relay cloned from `advanced-roboport` (32 pads, no storage, no radar)
local base_port = data.raw["roboport"]["advanced-roboport"]
if not base_port then
  error("advanced-orbital-manufacturing: `advanced-roboport` must be loaded before prototypes/ai-faction.lua")
end

local relay_port = table.deepcopy(base_port)
relay_port.name = "aom-hidden-relay-roboport"
relay_port.hidden = true
relay_port.hidden_in_factoriopedia = true
relay_port.selectable_in_game = false
relay_port.minable = nil
relay_port.flags = STEALTH_FLAGS
relay_port.collision_mask = { layers = {} }
relay_port.collision_box = {{-0.1, -0.1}, {0.1, 0.1}}
relay_port.selection_box = {{-0.1, -0.1}, {0.1, 0.1}}
relay_port.logistics_radius = 10
relay_port.logistics_connection_distance = 100
relay_port.construction_radius = 0
relay_port.radar_range = 0
relay_port.robot_slots_count = 0
relay_port.material_slots_count = 0
relay_port.draw_logistic_radius_visualization = false
relay_port.draw_construction_radius_visualization = false
relay_port.energy_source = { type = "void" }
relay_port.base = util.empty_sprite()
relay_port.base_patch = util.empty_sprite()
relay_port.base_animation = util.empty_sprite()
relay_port.door_animation_up = util.empty_sprite()
relay_port.door_animation_down = util.empty_sprite()
relay_port.recharging_animation = util.empty_sprite()
relay_port.water_reflection = nil

local base_destroyer = data.raw["combat-robot"]["destroyer"]
if base_destroyer then
  local ai_destroyer = table.deepcopy(base_destroyer)
  ai_destroyer.name = "aom-ai-destroyer"
  ai_destroyer.hidden = true
  ai_destroyer.hidden_in_factoriopedia = true
  ai_destroyer.follows_player = false
  ai_destroyer.follows_player = true
  ai_destroyer.range_from_player = 16
  ai_destroyer.time_to_live = 60 * 90
  ai_destroyer.destroy_action = nil
  data:extend({ ai_destroyer })
end

data:extend({ ai_power_bus, ai_power_pole, relay_port, ai_destroyer })