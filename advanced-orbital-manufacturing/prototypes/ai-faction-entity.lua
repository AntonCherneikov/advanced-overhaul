-- prototypes/ai-faction-entity.lua
-- Faction-exclusive entities and dedicated crafting categories for aom_ai_faction.

local util        = require("util")
local hit_effects = require("__base__.prototypes.entity.hit-effects")
local sounds      = require("__base__.prototypes.entity.sounds")

local gfx_path = "__advanced-orbital-manufacturing__/graphics/entity/ai-fusion-reactor/"

local vanilla_reactor = data.raw["fusion-reactor"] and data.raw["fusion-reactor"]["fusion-reactor"]
local plasma_conn_categories = { "fusion-plasma", "default" }
if vanilla_reactor
   and vanilla_reactor.output_fluid_box
   and vanilla_reactor.output_fluid_box.pipe_connections
   and vanilla_reactor.output_fluid_box.pipe_connections[1]
   and vanilla_reactor.output_fluid_box.pipe_connections[1].connection_category then
  local cat = vanilla_reactor.output_fluid_box.pipe_connections[1].connection_category
  if type(cat) == "string" then
    plasma_conn_categories = { cat, "default" }
  elseif type(cat) == "table" then
    plasma_conn_categories = table.deepcopy(cat)
    table.insert(plasma_conn_categories, "default")
  end
end

local function make_reactor_sprite(filename)
  return {
    layers = {
      {
        filename = gfx_path .. filename,
        priority = "high",
        width = 1024,
        height = 1024,
        frame_count = 1,
        line_length = 1,
        scale = 0.235,
        shift = util.by_pixel(0, 0)
      }
      -- Shadow layer can be appended here once generated
    }
  }
end

local ns_sprite = make_reactor_sprite("ai-fusion-reactor-ns.png")
local ew_sprite = make_reactor_sprite("ai-fusion-reactor-ew.png")

data:extend({
  {
    type = "recipe-category",
    name = "aom-ai-fusion"
  },

  {
    type = "recipe",
    name = "aom-ai-he3-fusion",
    categories = { "aom-ai-fusion" },
    enabled = false,
    hidden_in_factoriopedia = true,
    allow_as_intermediate = false,
    allow_productivity = false,
    auto_recycle = false,
    energy_required = 1,
    ingredients = {
      { type = "fluid", name = "helium-3-gas", amount = 1 }
    },
    results = {
      { type = "fluid", name = "fusion-plasma", amount = 10, temperature = 4000000 }
    },
    main_product = "fusion-plasma"
  },

  {
    type = "assembling-machine",
    name = "aom-ai-fusion-reactor",
    icon = "__advanced-orbital-manufacturing__/graphics/icons/ai-fusion-reactor.png",
    icon_size = 256,
    flags = { "placeable-neutral", "placeable-player", "player-creation" },
    hidden_in_factoriopedia = true,
    minable = { mining_time = 1.0, result = "aom-ai-fusion-reactor" },
    max_health = 1000,
    corpse = (vanilla_reactor and vanilla_reactor.corpse) or "big-remnants",
    dying_explosion = (vanilla_reactor and vanilla_reactor.dying_explosion) or "big-explosion",
    damaged_trigger_effect = hit_effects.entity(),

    collision_box = { { -2.9, -2.9 }, { 2.9, 2.9 } },
    selection_box = { { -3.0, -3.0 }, { 3.0, 3.0 } },

    crafting_categories = { "aom-ai-fusion" },
    fixed_recipe = "aom-ai-he3-fusion",
    crafting_speed = 1,
    module_slots = 0,
    allowed_effects = {},

    energy_source = {
      type = "electric",
      usage_priority = "secondary-input",
      buffer_capacity = "20MJ",
      drain = "500kW"
    },
    energy_usage = "10MW",

    fluid_boxes = {
      {
        production_type = "input",
        filter = "helium-3-gas",
        volume = 100,
        pipe_connections = {
          { flow_direction = "input-output", direction = defines.direction.north, position = { -1.5, -2.5 } },
          { flow_direction = "input-output", direction = defines.direction.north, position = {  1.5, -2.5 } },
          { flow_direction = "input-output", direction = defines.direction.south, position = { -1.5,  2.5 } },
          { flow_direction = "input-output", direction = defines.direction.south, position = {  1.5,  2.5 } }
        }
      },
      {
        production_type = "output",
        filter = "fusion-plasma",
        volume = 100,
        pipe_connections = {
          { flow_direction = "input-output", direction = defines.direction.west, position = { -2.5, -1.5 }, connection_category = plasma_conn_categories },
          { flow_direction = "input-output", direction = defines.direction.west, position = { -2.5,  1.5 }, connection_category = plasma_conn_categories },
          { flow_direction = "input-output", direction = defines.direction.east, position = {  2.5, -1.5 }, connection_category = plasma_conn_categories },
          { flow_direction = "input-output", direction = defines.direction.east, position = {  2.5,  1.5 }, connection_category = plasma_conn_categories }
        }
      }
    },

    graphics_set = {
      animation = {
        north = ns_sprite,
        south = ns_sprite,
        east  = ew_sprite,
        west  = ew_sprite
      }
    },

    open_sound = (vanilla_reactor and vanilla_reactor.open_sound)
      and table.deepcopy(vanilla_reactor.open_sound)
      or sounds.machine_open,
    close_sound = (vanilla_reactor and vanilla_reactor.close_sound)
      and table.deepcopy(vanilla_reactor.close_sound)
      or sounds.machine_close,
    working_sound = (vanilla_reactor and vanilla_reactor.working_sound)
      and table.deepcopy(vanilla_reactor.working_sound)
      or nil
  }
})

-- ===========================================================================
-- FACTION FUSION GENERATOR (True 3x5 fusion-generator Clone, Water Exhaust)
-- ===========================================================================
local vanilla_gen = data.raw["fusion-generator"] and data.raw["fusion-generator"]["fusion-generator"]
if not vanilla_gen then
  error("advanced-orbital-manufacturing: `fusion-generator` must be loaded before prototypes/ai-faction-entity.lua")
end

local ai_gen = table.deepcopy(vanilla_gen)
ai_gen.name = "aom-ai-fusion-generator"
ai_gen.hidden_in_factoriopedia = true
ai_gen.minable = { mining_time = 1.0, result = "aom-ai-fusion-generator" }

if ai_gen.input_fluid_box and ai_gen.input_fluid_box.pipe_connections then
  for _, conn in ipairs(ai_gen.input_fluid_box.pipe_connections) do
    conn.connection_category = plasma_conn_categories
  end
end

if ai_gen.output_fluid_box then
  ai_gen.output_fluid_box.filter = "water"
end

data:extend({ ai_gen })

-- ===========================================================================
-- AI-FACTION SiC-Catalyzed Dry Co-Polymerization
-- ===========================================================================
if data.raw.fluid["methane"] and data.raw.fluid["carbon-dioxide"] and data.raw.item["silicon-carbide"] then
  local plastic_item = data.raw.item["plastic-bar"]
  local sic_item     = data.raw.item["silicon-carbide"]

  local poly_icons = {
    {
      icon      = (plastic_item and plastic_item.icon) or "__base__/graphics/icons/plastic-bar.png",
      icon_size = (plastic_item and plastic_item.icon_size) or 64
    }
  }
  if sic_item and sic_item.icon then
    local sic_size = sic_item.icon_size or 64
    table.insert(poly_icons, {
      icon      = sic_item.icon,
      icon_size = sic_size,
      scale     = (32 / sic_size) * 0.5,
      shift     = { 8, 8 },
      tint      = { r = 0.45, g = 0.92, b = 1.0, a = 1.0 }
    })
  end

  data:extend({
    {
      type = "recipe",
      name = "aom-ai-sic-polymerization",
      icons = poly_icons,
      categories = {"chemistry"}, 
      enabled = false,
      hidden_in_factoriopedia = true,
      allow_as_intermediate = false,
      allow_productivity = false,
      auto_recycle = false,
      energy_required = 5,
      ingredients = {
        { type = "fluid", name = "methane",         amount = 60 },
        { type = "fluid", name = "carbon-dioxide",  amount = 20 },
        { type = "item",  name = "silicon-carbide", amount = 1  }
      },
      results = {
        { type = "item",  name = "plastic-bar", amount = 6  },
        { type = "fluid", name = "water",       amount = 20 }
      },
      main_product = "plastic-bar",
      crafting_machine_tint = {
        primary    = { r = 0.35, g = 0.88, b = 0.96, a = 1.0 },
        secondary  = { r = 0.85, g = 0.95, b = 0.98, a = 1.0 },
        tertiary   = { r = 0.18, g = 0.48, b = 0.56, a = 1.0 },
        quaternary = { r = 0.55, g = 0.92, b = 1.00, a = 1.0 }
      }
    }
  })
end

