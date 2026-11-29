local util = require("util")

-- ==========================================
-- 1. THE CORPSE
-- ==========================================
local beryllium_thruster_corpse = table.deepcopy(data.raw["corpse"]["thruster-remnants"])
beryllium_thruster_corpse.name = "beryllium-thruster-remnants"
beryllium_thruster_corpse.icon = "__advanced-asteroid-belts__/graphics/icons/beryllium-thruster.png"

-- Engine automatically reads beryllium-thruster-remnants.lua to get dimensions and shifts
beryllium_thruster_corpse.animation = util.sprite_load(
  "__advanced-asteroid-belts__/graphics/entities/beryllium-thruster/beryllium-thruster-remnants",
  {
    scale = 0.5,
    direction_count = 1,
    line_length = 1,
    shift = {0, 3}
  }
)

-- ==========================================
-- 2. THE MAIN ENGINE
-- ==========================================
local beryllium_thruster = table.deepcopy(data.raw["thruster"]["thruster"])
beryllium_thruster.name = "beryllium-thruster"
beryllium_thruster.icon = "__advanced-asteroid-belts__/graphics/icons/beryllium-thruster.png"
beryllium_thruster.corpse = "beryllium-thruster-remnants"
beryllium_thruster.minable.result = "beryllium-thruster"
beryllium_thruster.fuel_fluid_box.filter = nil
beryllium_thruster.oxidizer_fluid_box.filter = nil

beryllium_thruster.hidden_in_factoriopedia = true

beryllium_thruster.max_performance.fluid_usage = data.raw["thruster"]["thruster"].max_performance.fluid_usage * 0.50
beryllium_thruster.max_performance.effectivity = data.raw["thruster"]["thruster"].max_performance.effectivity * 1.25
beryllium_thruster.min_performance.fluid_usage = data.raw["thruster"]["thruster"].min_performance.fluid_usage * 0.50
beryllium_thruster.min_performance.effectivity = data.raw["thruster"]["thruster"].min_performance.effectivity * 1.25

beryllium_thruster.fuel_fluid_box.volume = data.raw["thruster"]["thruster"].fuel_fluid_box.volume * 0.50
beryllium_thruster.oxidizer_fluid_box.volume = data.raw["thruster"]["thruster"].oxidizer_fluid_box.volume * 0.50

beryllium_thruster.graphics_set.animation = util.sprite_load(
  "__advanced-asteroid-belts__/graphics/entities/beryllium-thruster/beryllium-thruster",
  {
    animation_speed = 0.5,
    frame_count = 64,
    scale = 0.5,
    shift = {0, 3}
  }
)

beryllium_thruster.integration_patch_render_layer = "floor"
beryllium_thruster.integration_patch = util.sprite_load(
  "__advanced-asteroid-belts__/graphics/entities/beryllium-thruster/thruster-bckg",
  {
    scale = 0.5,
    shift = {0, 3}
  }
)
 
if beryllium_thruster.plume then
  beryllium_thruster.plume.tint = {r = 0.4, g = 0.9, b = 0.7, a = 0.8}
end
beryllium_thruster.fast_replaceable_group = "thruster"

local vanilla_thruster = data.raw["thruster"]["thruster"]
if vanilla_thruster then
  vanilla_thruster.fast_replaceable_group = "thruster"
  vanilla_thruster.next_upgrade = "beryllium-thruster"
end

data:extend({
  beryllium_thruster_corpse,
  beryllium_thruster
})

local util = require("util")
local graphics_path = "__advanced-asteroid-belts__/graphics/entities/large-analysis-building/"

local analysis_building = util.table.deepcopy(data.raw["lab"]["lab"])
analysis_building.name = "large-analysis-building"
analysis_building.minable.result = "large-analysis-building"
analysis_building.icon = graphics_path .. "icon.png"
analysis_building.icon_size = 64
analysis_building.collision_box = {{-2.4, -2.4}, {2.4, 2.4}}
analysis_building.selection_box = {{-2.5, -2.5}, {2.5, 2.5}}
analysis_building.drawing_box = {{-2.5, -2.5}, {2.5, 2.5}}
analysis_building.surface_conditions = {
  {
    property = "gravity",
    max = 2
  }
}
analysis_building.researching_speed = 1.5
analysis_building.energy_usage = "84kW"
analysis_building.module_slots = 6
analysis_building.allowed_effects = {"consumption", "speed", "productivity", "pollution", "quality"}

analysis_building.integration_patch = nil
analysis_building.working_visualisations = nil
analysis_building.water_reflection = nil

local custom_graphics = require("__advanced-asteroid-belts__/graphics/entities/large-analysis-building/graphics")

analysis_building.on_animation = custom_graphics.on_animation
analysis_building.off_animation = custom_graphics.off_animation
analysis_building.stateless_visualisation = custom_graphics.stateless_visualisation

data:extend({analysis_building})

local util = require("util")

local util = require("util")

-- ============================================================================
-- LEVEL 2 CARGO BAY ENTITY
-- ============================================================================
local advanced_bay = util.table.deepcopy(data.raw["cargo-bay"]["cargo-bay"])
local unloading_bay = data.raw["cargo-bay"]["landing-pad-unloading-bay"]

advanced_bay.name = "advanced-cargo-bay"
advanced_bay.minable.result = "advanced-cargo-bay"
advanced_bay.inventory_size_bonus = 40

advanced_bay.icons = nil
advanced_bay.icon = "__advanced-asteroid-belts__/graphics/entities/advanced-cargo-bay/advanced-cargo-bay.png"
advanced_bay.icon_size = 64
advanced_bay.graphics_set = nil
advanced_bay.platform_graphics_set = nil

if unloading_bay then
  advanced_bay.has_direction = true

  if unloading_bay.graphics_set then
    advanced_bay.graphics_set = util.table.deepcopy(unloading_bay.graphics_set)
  end

  if unloading_bay.platform_graphics_set then
    advanced_bay.platform_graphics_set = util.table.deepcopy(unloading_bay.platform_graphics_set)
  elseif advanced_bay.graphics_set then
    advanced_bay.platform_graphics_set = util.table.deepcopy(advanced_bay.graphics_set)
  end
end

local function swap_extractor_top_graphics(node)
  for k, v in pairs(node) do
    if type(v) == "string" then
      local dir = string.match(v, "extractor%-([nesw])%-4%.png$")
      if dir then
        node[k] = "__advanced-asteroid-belts__/graphics/entities/advanced-cargo-bay/advanced-extractor-" .. dir .. "-4.png"
      end
    elseif type(v) == "table" then
      swap_extractor_top_graphics(v)
    end
  end
end

if advanced_bay.graphics_set then
  swap_extractor_top_graphics(advanced_bay.graphics_set)
end

if advanced_bay.platform_graphics_set then
  swap_extractor_top_graphics(advanced_bay.platform_graphics_set)
end

-- ============================================================================
-- PROXY CONTAINER (Handles Inserters & Circuit Network Connections)
-- ============================================================================

local base_proxy = data.raw["proxy-container"]["proxy-container"] or data.raw["container"]["steel-chest"]

local bay_proxy = {
  type = "proxy-container",
  name = "advanced-cargo-bay-proxy",
  localised_name = {"entity-name.advanced-cargo-bay"},
  localised_description = {"entity-description.advanced-cargo-bay"},
  icon = advanced_bay.icon,
  icon_size = 64,
  flags = {
    "player-creation",
    "not-deconstructable",
    "not-blueprintable",
    "not-upgradable",
    "hide-alt-info"
  },
  hidden = true,
  hidden_in_factoriopedia = true,
  selectable_in_game = true, -- Must be true to attach red/green circuit wires!
  selection_priority = 51,   -- Prioritizes the proxy over the bay when clicking with wires
  max_health = advanced_bay.max_health or 1000,
  collision_box = {{-1.9, -1.9}, {1.9, 1.9}},
  selection_box = {{-2.0, -2.0}, {2.0, 2.0}},
  collision_mask = {layers = {}},
  minable = util.table.deepcopy(advanced_bay.minable),
  placeable_by = {item = "advanced-cargo-bay", count = 1},
  draw_inventory_content = false,
  picture = util.empty_sprite(),

  circuit_wire_max_distance = (base_proxy and base_proxy.circuit_wire_max_distance) or default_circuit_wire_max_distance or 9,
  circuit_connector = base_proxy and util.table.deepcopy(base_proxy.circuit_connector) or nil,
  draw_copper_wires = true,
  draw_circuit_wires = true
}

data:extend({
  advanced_bay,
  bay_proxy
})