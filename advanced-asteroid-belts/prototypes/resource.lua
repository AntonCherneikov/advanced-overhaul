local util = require("util")
local resource_autoplace = require("resource-autoplace")

local regolith_autoplace = {
    type = "autoplace-control",
    name = "regolith",
    localised_name = {"", "[item=regolith] ", "Regolith"},
    richness = true,
    order = "r-r",
    category = "resource"
}

local regolith_patch = util.table.deepcopy(data.raw.resource["stone"])

regolith_patch.name = "regolith"
regolith_patch.localised_name = {"", "Regolith"} 
regolith_patch.minable.result = "regolith" 

regolith_patch.map_color = {r = 100, g = 100, b = 100}

local grey_icon_tint = {
    {
        icon = data.raw.resource["stone"].icon,
        icon_size = data.raw.resource["stone"].icon_size,
        tint = {r = 0.5, g = 0.5, b = 0.5, a = 1} 
    }
}

regolith_autoplace.icons = grey_icon_tint
regolith_patch.icons = grey_icon_tint

regolith_patch.icon = nil
regolith_patch.icon_size = nil

if regolith_patch.stages and regolith_patch.stages.sheet then
    regolith_patch.stages.sheet.filename = "__advanced-asteroid-belts__/graphics/entities/scoria/regolith.png"
    regolith_patch.stages.sheet.hr_version = nil 
end

regolith_patch.autoplace = resource_autoplace.resource_autoplace_settings{
    name = "regolith",
    order = "c",
    base_density = 80,
    has_starting_area_placement = true,
    regular_rq_factor_multiplier = 1
}

data:extend({regolith_autoplace, regolith_patch})

local util = require("util")

local scoria_ice_autoplace = {
    type = "autoplace-control",
    name = "scoria-ice",
    localised_name = {"", "[item=ice] ", "Regolith Ice"},
    richness = true,
    order = "r-i",
    category = "resource"
}

local scoria_ice_patch = util.table.deepcopy(data.raw.resource["stone"])
scoria_ice_patch.name = "scoria-ice"
scoria_ice_patch.localised_name = {"", "Regolith Ice"}

scoria_ice_patch.minable.result = nil 
scoria_ice_patch.minable.results = {
    {type = "item", name = "regolith", amount = 2}, 
    {type = "item", name = "ice", amount = 3}       
}
scoria_ice_patch.map_color = {r = 140, g = 170, b = 200}

local frost_tint = {r = 0.6, g = 0.7, b = 0.8, a = 1}

local grey_ice_icon = {
    {
        icon = data.raw.resource["stone"].icon,
        icon_size = data.raw.resource["stone"].icon_size,
        tint = frost_tint 
    }
}

scoria_ice_autoplace.icons = grey_ice_icon
scoria_ice_patch.icons = grey_ice_icon
scoria_ice_patch.icon = nil
scoria_ice_patch.icon_size = nil

if scoria_ice_patch.stages and scoria_ice_patch.stages.sheet then
    scoria_ice_patch.stages.sheet.tint = frost_tint
    if scoria_ice_patch.stages.sheet.hr_version then
        scoria_ice_patch.stages.sheet.hr_version.tint = frost_tint
    end
end

scoria_ice_patch.autoplace = {
    control = "scoria-ice",
    order = "i",
    probability_expression = "max(0, (9.5 - scoria_elevation) * 0.5) * max(0, multioctave_noise{x = x, y = y, seed0 = map_seed, seed1 = 4500, octaves = 3, persistence = 0.5, input_scale = 1/6, output_scale = 1} - 0.2)",
    richness_expression = "1500" 
}

data:extend({scoria_ice_autoplace, scoria_ice_patch})

local resource_autoplace = require("resource-autoplace")

-- ==========================================================
-- TERMINUS ICE (Autoplace Control + Resource Entity)
-- ==========================================================

local terminus_ice_control = {
    type = "autoplace-control",
    name = "terminus-ice",
    localised_name = {"", "[item=ice] ", "Terminus Ice"},
    richness = true,
    order = "r-t",
    category = "resource"
}

local terminus_ice = table.deepcopy(data.raw.resource["scoria-ice"])
terminus_ice.name = "terminus-ice"
terminus_ice.localised_name = {"", "Terminus Ice"}

terminus_ice.minable.result = nil
terminus_ice.minable.results = {
    {type = "item", name = "regolith", amount = 2},
    {type = "item", name = "clathrate-hydrate", amount = 3},
    {type = "item", name = "helium-3-crystal", amount = 1, independent_probability = 0.02}
}

local muted_ice_tint = {r = 0.28, g = 0.36, b = 0.48, a = 1.0}

local function apply_resource_tint(node, tint_color)
    for _, v in pairs(node) do
        if type(v) == "table" then
            if v.filename and type(v.filename) == "string" then
                v.tint = tint_color
            end
            apply_resource_tint(v, tint_color)
        end
    end
end

if terminus_ice.stages then
    apply_resource_tint(terminus_ice.stages, muted_ice_tint)
end

terminus_ice.stages_effect = nil
terminus_ice.map_color = {r = 80, g = 110, b = 145}

terminus_ice.autoplace = {
    control = "terminus-ice",
    order = "i",
    probability_expression = "(terminus_elevation >= 8.0) * max(0, (10.5 - terminus_elevation) * 0.5) * max(0, multioctave_noise{x = x, y = y, seed0 = map_seed, seed1 = 4600, octaves = 3, persistence = 0.5, input_scale = 1/6, output_scale = 1} - 0.2)",
    richness_expression = "1500 * var('control:terminus-ice:richness')"
}
data:extend({terminus_ice_control, terminus_ice})

-- ==========================================================
-- UNBIHEXITE ORE (Autoplace Control + Resource Entity)
-- ==========================================================

local unbihexite_control = {
  type = "autoplace-control",
  name = "unbihexite-ore",
  localised_name = {"", "[item=unbihexite-ore] ", {"entity-name.unbihexite-ore"}},
  richness = true,
  order = "r-u",
  category = "resource"
}

local unbihexite_ore = table.deepcopy(data.raw.resource["uranium-ore"])
unbihexite_ore.name = "unbihexite-ore"
unbihexite_ore.icons = nil
unbihexite_ore.icon = "__advanced-asteroid-belts__/graphics/unbihexite-ore/unbihexite-ore-1.png"
unbihexite_ore.icon_size = 256

unbihexite_ore.minable = {
  mining_particle = "stone-particle",
  mining_time = 6,
  result = "unbihexite-ore",
  fluid_amount = 10,
  required_fluid = "liquid-helium"
}
unbihexite_ore.factoriopedia_simulation = {
  init = [[
    game.simulation.camera_zoom = 1.5
    game.simulation.camera_position = {0, 0}

    for x = -10, 10 do
      for y = -10, 10 do
        game.surfaces[1].set_tiles({{name = "terminus-dust-flat", position = {x, y}}})
      end
    end

    for x = -2, 2 do
      for y = -2, 2 do
        if math.abs(x) + math.abs(y) <= 3 then
          game.surfaces[1].create_entity({
            name = "unbihexite-ore",
            position = {x, y},
            amount = 5000
          })
        end
      end
    end
  ]]
}
unbihexite_ore.stages = {
  sheet = {
    filename = "__advanced-asteroid-belts__/graphics/unbihexite-ore/unbihexite-ore.png",
    priority = "extra-high",
    size = 128,
    frame_count = 8,
    variation_count = 8,
    scale = 0.5
  }
}

unbihexite_ore.stages_effect = nil

unbihexite_ore.map_color = {r = 165, g = 140, b = 85}

unbihexite_ore.autoplace = {
  control = "unbihexite-ore",
  order = "u",
  probability_expression = "(terminus_dist >= 280) * (terminus_elevation >= 8.5) * (spot_noise{x = x, y = y, seed0 = map_seed, seed1 = 7777, region_size = 256, candidate_spot_count = 3, suggested_minimum_candidate_point_spacing = 90, density_expression = 10, spot_quantity_expression = 4000, spot_radius_expression = 3, spot_favorability_expression = 1, basement_value = -1, maximum_spot_basement_radius = 12} > 0)",
  richness_expression = "max(80000, (110000 + terminus_dist * 80) + 60000 * multioctave_noise{x = x, y = y, seed0 = map_seed, seed1 = 8888, octaves = 2, persistence = 0.5, input_scale = 1/64, output_scale = 1}) * var('control:unbihexite-ore:richness')"}
unbihexite_ore.stage_counts = {150000, 110000, 80000, 50000, 25000, 10000, 3000, 500}

data:extend({unbihexite_control, unbihexite_ore})
