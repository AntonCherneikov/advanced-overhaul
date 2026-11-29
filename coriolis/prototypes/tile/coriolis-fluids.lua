local tile_graphics = require("__base__/prototypes/tile/tile-graphics")
local tile_trigger_effects = require("__space-age__/prototypes/tile/tile-trigger-effects")
local tile_pollution = require("__space-age__/prototypes/tile/tile-pollution-values")
local util = require("util")

data:extend({
  {
    type = "item-subgroup",
    name = "coriolis-tiles",
    group = "tiles",
    order = "z"
  }
})

data:extend({
  {
    type = "tile-effect",
    name = "cloudy-coriolis",
    shader = "water",
    water = {
		noise_textures = {        
		{
          filename = "__coriolis__/graphics/terrain/coriolis/gas-noise.png",
          width = 512,
          height = 512
        }
      },
      specular_lightness = { 0.15, 0.15, 0.15 },
      foam_color = {100, 100, 100},
      foam_color_multiplier = 1.0,
      animation_speed = 0.15,
      animation_scale = { 0.006, 0.006 },
      dark_threshold = { 0.707, 0.789 },
      reflection_threshold = { 0.05, 0.05 },
      specular_threshold = { 0.15, 0.12 },
      tick_scale = 0.15,
      near_zoom = 2
    }
  }
})

data:extend({
  {
    type = "tile",
    name = "coriolis-atmosphere",
    subgroup = "coriolis-tiles",
	collision_mask = {layers={ground_tile=true, water_tile=true}}, 
    walking_speed_modifier = 0.05, 
    vehicle_friction_modifier = 10,
	default_cover_tile = "coriolis-regolith-foundation",
	fluid = "coriolis-atmosphere", 
    autoplace = {probability_expression = "coriolis_atmosphere_prob"}, 
    effect = "cloudy-coriolis", 
    effect_color = {178, 209, 223}, 
    effect_color_secondary = {188, 219, 233}, 
    map_color = {178, 209, 223}, 
    lowland_fog = true,
    particle_tints = tile_graphics.water_particle_tints,
    absorptions_per_second = tile_pollution.ice,
    trigger_effect = tile_trigger_effects.water_trigger_effect(),
    layer_group = "water",
    layer = 3,
    variants = {
      main = {
        {
          picture = "__coriolis__/graphics/terrain/coriolis-atmosphere.png",
          count = 1,
          size = 1, 
          scale = 0.5
        }
      },
      transition = tile_graphics.generic_masked_tile_transitions1
    }
  },
  {
    type = "tile",
    name = "coriolis-hydrogen",
    subgroup = "coriolis-tiles",
	collision_mask = {layers={ground_tile=true, water_tile=true}}, 
    walking_speed_modifier = 0.05, 
    vehicle_friction_modifier = 10,
	default_cover_tile = "coriolis-regolith-foundation",
    fluid = "hydrogen", 
    autoplace = {probability_expression = "coriolis_hydrogen_prob"}, 
    effect = "cloudy-coriolis", 
    effect_color = {110, 159, 177}, 
    effect_color_secondary = {120, 169, 187},
    map_color = {150, 185, 200}, 
    lowland_fog = true,
    particle_tints = tile_graphics.water_particle_tints,
    absorptions_per_second = tile_pollution.ice,
    trigger_effect = tile_trigger_effects.water_trigger_effect(),
    layer_group = "water",
    layer = 3,
    variants = {
      main = {
        {
          picture = "__coriolis__/graphics/terrain/hydrogen.png",
          count = 1,
          size = 1, 
          scale = 0.5
        }
      },
      transition = tile_graphics.generic_masked_tile_transitions1
    }
  },
  {
    type = "tile",
    name = "coriolis-helium",
    subgroup = "coriolis-tiles",
	collision_mask = {layers={ground_tile=true, water_tile=true}}, 
    walking_speed_modifier = 0.05, 
    vehicle_friction_modifier = 10,
	default_cover_tile = "coriolis-regolith-foundation",
    fluid = "helium", 
    autoplace = {probability_expression = "coriolis_helium_prob"}, 
    effect = "cloudy-coriolis", 
    effect_color = {12, 73, 91}, 
    effect_color_secondary = {22, 83, 101},
    map_color = {12, 73, 91},
    lowland_fog = true,
    particle_tints = tile_graphics.water_particle_tints,
    absorptions_per_second = tile_pollution.ice,
    trigger_effect = tile_trigger_effects.water_trigger_effect(),
    layer_group = "water",
    layer = 3,
    variants = {
      main = {
        {
          picture = "__coriolis__/graphics/terrain/helium.png",
          count = 1,
          size = 1, 
          scale = 0.5
        }
      },
      transition = tile_graphics.generic_masked_tile_transitions1
    }
  },
  {
    type = "tile",
    name = "coriolis-carbon-dioxide",
    subgroup = "coriolis-tiles",
	collision_mask = {layers={ground_tile=true, water_tile=true}}, 
    walking_speed_modifier = 0.05, 
    vehicle_friction_modifier = 10,
	default_cover_tile = "coriolis-regolith-foundation",
    fluid = "carbon-dioxide", 
    autoplace = {probability_expression = "coriolis_co2_prob"}, 
    effect = "cloudy-coriolis", 
    effect_color = {40, 98, 99}, 
    effect_color_secondary = {50, 108, 109},
    map_color = {40, 98, 99},
    lowland_fog = true,
    particle_tints = tile_graphics.water_particle_tints,
    absorptions_per_second = tile_pollution.ice,
    trigger_effect = tile_trigger_effects.water_trigger_effect(),
    layer_group = "water",
    layer = 3,
    variants = {
      main = {
        {
          picture = "__coriolis__/graphics/terrain/carbon-dioxide.png",
          count = 1,
          size = 1, 
          scale = 0.5
        }
      },
      transition = tile_graphics.generic_masked_tile_transitions1
    }
  }
})

local item_sounds = require("__base__.prototypes.item_sounds")

local tile_sounds = require("__space-age__.prototypes.tile.tile-sounds")

local function get_bleached_variants()
  local new_variants = util.table.deepcopy(data.raw.tile["space-platform-foundation"].variants)
  
  local function repath(t)
    t.hr_version = nil 
    
    for k, v in pairs(t) do
      if type(v) == "table" then
        repath(v)
      elseif type(v) == "string" and string.find(v, "%.png") then
        local file_name = string.match(v, "([^/]+%.png)$")
        if file_name then
          t[k] = "__coriolis__/graphics/terrain/coriolis-foundation/" .. file_name
        end
      end
    end
  end
  
  repath(new_variants)
  new_variants.transition = tile_graphics.generic_texture_on_concrete_transition
  
  return new_variants
end

-- ==========================================
-- SHORELINES
-- ==========================================
local concrete_transitions = util.table.deepcopy(data.raw.tile["refined-concrete"].transitions)
local concrete_transitions_between = util.table.deepcopy(data.raw.tile["refined-concrete"].transitions_between_transitions)

local custom_gases = {
  "coriolis-atmosphere",
  "coriolis-hydrogen",
  "coriolis-helium",
  "coriolis-carbon-dioxide",
  --"ammoniacal-ocean",
  --"ammoniacal-ocean-2"
}

local target_tiles = {
  --"ammoniacal-ocean",
  --"ammoniacal-ocean-2"
}

for _, tile_name in pairs(target_tiles) do
  if data.raw.tile[tile_name] then
    data.raw.tile[tile_name].default_cover_tile = "coriolis-regolith-foundation"
  end
end

if concrete_transitions then
  for _, transition in pairs(concrete_transitions) do
    if transition.to_tiles then
      for _, gas in pairs(custom_gases) do
        table.insert(transition.to_tiles, gas)
      end
    end
  end
end

-- ==========================================
-- 3. Construct the Tile completely from scratch!
-- ==========================================
local coriolis_foundation = {
  type = "tile",
  name = "coriolis-regolith-foundation",
  subgroup = "coriolis-tiles",
  order = "a[foundation]",
  
  collision_mask = {layers={ground_tile=true}},
  layer = 15, -- Puts it physically above the layer=3 gas ocean
  map_color = {210, 210, 210}, -- Bright grey minimap to match your new art
  lowland_fog = true,
  
  walking_sound = tile_sounds.walking.space_platform,
  build_sound = item_sounds.metal_large_inventory_move,
  minable = {mining_time = 0.2, result = "coriolis-regolith-foundation"},
  
  -- Inject the repathed bleached graphics
  variants = get_bleached_variants(),
  
  -- Inject the concrete shorelines
  transitions = concrete_transitions,
  transitions_between_transitions = concrete_transitions_between,
  transition_merges_with_tile = "space-platform-foundation"
}

-- ==========================================
-- 4. The Item Definition
-- ==========================================
local coriolis_foundation_item = {
  type = "item",
  name = "coriolis-regolith-foundation",
  icon = "__coriolis__/graphics/terrain/coriolis-foundation/space-platform-surface.png",
  icon_size = 64,
  subgroup = "terrain",
  order = "c[landfill]-b[coriolis-regolith-foundation]",
  stack_size = 100,
  weight = 20 * 1000, 
  inventory_move_sound = item_sounds.metal_large_inventory_move,
  place_as_tile = {
    result = "coriolis-regolith-foundation",
    condition_size = 1,
    condition = {layers={}},
    tile_condition = custom_gases
  }
}

data:extend({coriolis_foundation, coriolis_foundation_item})