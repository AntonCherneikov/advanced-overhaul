local util = require("util")

local thruster_item = table.deepcopy(data.raw["item"]["thruster"])
thruster_item.name = "beryllium-thruster"
thruster_item.place_result = "beryllium-thruster"
thruster_item.subgroup = "space-platform"
thruster_item.order = "f[thruster]-b"
thruster_item.icons = nil
thruster_item.pictures = nil
thruster_item.icon = "__advanced-asteroid-belts__/graphics/icons/beryllium-thruster.png"
thruster_item.icon_size = 64
thruster_item.icon_mipmaps = 4
thruster_item.hidden_in_factoriopedia = true

local analysis_building_item = util.table.deepcopy(data.raw["item"]["lab"])
analysis_building_item.name = "large-analysis-building"
analysis_building_item.place_result = "large-analysis-building"
analysis_building_item.order = "z[lab]-z[large-analysis-building]"
analysis_building_item.icons = nil
analysis_building_item.icon_mipmaps = nil
analysis_building_item.icon = "__advanced-asteroid-belts__/graphics/entities/large-analysis-building/icon.png"
analysis_building_item.icon_size = 64

local advanced_bay_item = util.table.deepcopy(data.raw["item"]["cargo-bay"])
advanced_bay_item.name = "advanced-cargo-bay"
advanced_bay_item.place_result = "advanced-cargo-bay"
advanced_bay_item.order = (advanced_bay_item.order or "c[cargo-bay]") .. "-b"
advanced_bay_item.icons = nil
advanced_bay_item.icon = "__advanced-asteroid-belts__/graphics/entities/advanced-cargo-bay/advanced-cargo-bay.png"
advanced_bay_item.icon_size = 64
advanced_bay_item.pictures = {
  {
    filename = "__advanced-asteroid-belts__/graphics/entities/advanced-cargo-bay/advanced-cargo-bay.png",
    size = 64,
    mipmaps = 4,
    scale = 0.5
  }
}

data:extend({
  {
    type = "item-subgroup",
    name = "iridium-processing",
    group = "intermediate-products",
    order = "g-a"
  },
  {
    type = "item-subgroup",
    name = "beryllium-processing",
    group = "intermediate-products",
    order = "g-b"
  },
  {
    type = "item-subgroup",
    name = "aab-exotic-materials",
    group = "intermediate-products",
    order = "g-c"
  },
  {
    type = "item",
    name = "iridium-ore",
    icon = "__advanced-asteroid-belts__/graphics/icons/iridium-ore.png",
    icon_size = 64,
    icon_mipmaps = 4,
    pictures = {
      {
        filename = "__advanced-asteroid-belts__/graphics/icons/iridium-ore.png",
        size = 64,
        mipmaps = 4,
        scale = 0.2
      }
    },
    subgroup = "iridium-processing",
    order = "a[iridium-ore]",
    stack_size = 40,
    weight = 2 * kg,
  },
  {
    type = "item",
    name = "platinum-group-metals",
    icon = "__advanced-asteroid-belts__/graphics/icons/platinum-group-metals.png",
    icon_size = 256,
    subgroup = "iridium-processing",
    order = "b[pgm]",
    stack_size = 100,
    weight = 1 * kg,
  },
  {
    type = "item",
    name = "platinum-plate",
    icon = "__advanced-asteroid-belts__/graphics/icons/platinum-plate.png",
    icon_size = 256,
    subgroup = "iridium-processing",
    order = "d[platinum-plate]",
    stack_size = 100,
    weight = 2 * kg,
  },
  {
    type = "item",
    name = "palladium-plate",
    icon = "__advanced-asteroid-belts__/graphics/icons/palladium-plate.png",
    icon_size = 256,
    subgroup = "iridium-processing",
    order = "d[palladium-plate]",
    stack_size = 100,
    weight = 2 * kg,
  },
  {
    type = "item",
    name = "iridium-sponge",
    icon = "__advanced-asteroid-belts__/graphics/icons/iridium-sponge.png",
    icon_size = 256,
    subgroup = "iridium-processing",
    order = "c[iridium-sponge]",
    stack_size = 200,
    weight = 1 * kg,
  },
  {
    type = "item",
    name = "iridium-ingot",
    icon = "__advanced-asteroid-belts__/graphics/icons/iridium-ingot.png",
    icon_size = 256,
    icon_mipmaps = 4,
    subgroup = "iridium-processing",
    order = "d[ingot]",
    stack_size = 100,
    weight = 2 * kg,
  },
  {
    type = "item",
    name = "beryllium-ore",
    icon = "__advanced-asteroid-belts__/graphics/icons/beryllium-ore.png",
    icon_size = 64,
    icon_mipmaps = 4,
    pictures = {
      {
        filename = "__advanced-asteroid-belts__/graphics/icons/beryllium-ore.png",
        size = 64,
        mipmaps = 4,
        scale = 0.2
      }
    },
    subgroup = "beryllium-processing",
    order = "a[beryllium-ore]",
    stack_size = 200,
    weight = 1 * kg,
  },
  {
    type = "item",
    name = "beryllium-dust",
    icon = "__advanced-asteroid-belts__/graphics/icons/beryllium-dust.png",
    icon_size = 256,
    subgroup = "beryllium-processing",
    order = "b[dust]",
    stack_size = 200,
    weight = 0.5 * kg,
  },
  {
    type = "item",
    name = "beryllium-frit",
    icon = "__advanced-asteroid-belts__/graphics/icons/beryllium-frit.png",
    icon_size = 256,
    subgroup = "beryllium-processing",
    order = "c[frit]",
    stack_size = 100,
    weight = 1 * kg,
  },
  {
    type = "item",
    name = "beryllium-ingot",
    icon = "__advanced-asteroid-belts__/graphics/icons/beryllium-ingot.png",
    icon_size = 256,
    icon_mipmaps = 4,
    subgroup = "beryllium-processing",
    order = "d[ingot]",
    stack_size = 100,
    weight = 2 * kg,
  },
  {
    type = "item",
    name = "beryllium-carbide",
    icon = "__advanced-asteroid-belts__/graphics/icons/beryllium-carbide.png",
    icon_size = 64,
    icon_mipmaps = 4,
    subgroup = "beryllium-processing",
    order = "e[carbide]",
    stack_size = 100,
    weight = 2 * kg,
  },
  {
	type = "item",
	name = "coronal-plasma-magnetic-containment-storage-full",
	icon = "__advanced-asteroid-belts__/graphics/icons/coronal-plasma-magnetic-storage-full.png",
	icon_size = 256,
	subgroup = "fulgora-plasma",
	order = "a[containment]-06[coronal-plasma]",
	stack_size = 20,
	weight = 5 * kg,
	spoil_ticks = 216000,
	spoil_result = "magnetic-containment-storage-empty",
	fuel_categories = {"plasma-cell"},
	fuel_value = "560MJ",
	burnt_result = "magnetic-containment-storage-empty"
  },
  {
    type = "item",
    name = "penning-trap",
    icon = "__advanced-asteroid-belts__/graphics/icons/penning-trap.png",
    icon_size = 256,
    subgroup = "fulgora-plasma",
    order = "b[traps]-01[penning-trap]",
    stack_size = 20,
    weight = 5 * kg
  },
  {
    type = "item",
    name = "antiproton-penning-trap",
    icon = "__advanced-asteroid-belts__/graphics/icons/antiproton-penning-trap.png",
    icon_size = 256,
    subgroup = "fulgora-plasma",
    order = "b[traps]-03[antiproton-penning-trap]",
    stack_size = 20,
    weight = 5 * kg,
    -- spoil_ticks = 216000, -- 60 minutes magnetic confinement decay
    -- spoil_result = "penning-trap"
  },
  {
    type = "item",
    name = "spallation-target",
    icon = "__advanced-asteroid-belts__/graphics/icons/spallation-target.png",
    icon_size = 256,
    subgroup = "fulgora-plasma",
    order = "b[traps]-00[spallation-target]",
    stack_size = 20,
    weight = 10 * kg
  },
  {
    type = "item",
    name = "positron-penning-trap",
    icon = "__advanced-asteroid-belts__/graphics/icons/positron-penning-trap.png",
    icon_size = 256,
    subgroup = "fulgora-plasma",
    order = "b[traps]-04[positron-penning-trap]",
    stack_size = 20,
    weight = 5 * kg
    -- spoil_ticks = 216000, -- 60 minutes magnetic confinement decay
    -- spoil_result = "penning-trap"
  },
  {
    type = "item",
    name = "catalyzed-he3-d-fuel-cell",
    icon = "__advanced-asteroid-belts__/graphics/icons/catalyzed-fusion-power-cell.png",
    icon_size = 256,
    subgroup = "an-fusion-cells",
	order = "e[catalyzed-he3-d-cell]",
	stack_size = 50,
    weight = 5 * kg,
    fuel_categories = {"fusion"},
    fuel_value = "400GJ",
	-- burnt_result = "magnetic-containment-capsule",
	fuel_glow_color = {r = 0.85, g = 0.1, b = 1.0, a = 1.0}
  },
  {
    type = "item",
    name = "unbihexium-clad-plate",
    icon = "__advanced-asteroid-belts__/graphics/icons/unbihexium-clad-plate.png",
    icon_size = 256,
    subgroup = "aab-exotic-materials",
    order = "c[unbihexium]-01[unbihexium-clad-plate]",
    stack_size = 50,
    weight = 20 * kg -- 50 per rocket
  },
  {
    type = "item",
    name = "unbihexium-penning-trap",
    icon = "__advanced-asteroid-belts__/graphics/icons/unbihexium-penning-trap.png",
    icon_size = 256,
    subgroup = "fulgora-plasma",
    order = "b[traps]-05[unbihexium-penning-trap]",
    stack_size = 20,
    weight = 5 * kg,
    -- spoil_ticks = 216000, -- 60 minutes magnetic confinement decay
    -- spoil_result = "penning-trap"
  },
  {
    type = "item",
    name = "antimatter-fuel-cell",
    icon = "__advanced-asteroid-belts__/graphics/icons/antimatter-fuel-cell.png",
    icon_size = 256,
    subgroup = "an-fusion-cells",
    order = "f[antimatter-fuel-cell]",
    stack_size = 50,
    weight = 5 * kg,
    fuel_categories = {"fusion"},
    fuel_value = "2TJ",
    -- burnt_result = "magnetic-containment-capsule",
    fuel_glow_color = {r = 0.65, g = 0.25, b = 1.0, a = 1.0}
  },
  {
    type = "item",
    name = "clathrate-hydrate",
    icon = "__advanced-asteroid-belts__/graphics/icons/clathrate-hydrate.png",
    icon_size = 256,
    subgroup = "raw-resource",
    order = "c[clathrate]-a[dust]",
    stack_size = 100,
    weight = 1 * kg,
  },
  {
    type = "item",
    name = "clathrate-volatile-ice",
    icon = "__advanced-asteroid-belts__/graphics/icons/clathrate-volatile.png",
    icon_size = 256,
    subgroup = "raw-material",
    order = "c[clathrate]-b[volatiles]",
    stack_size = 200,
    weight = 0.5 * kg,
  },
  {
    type = "item",
    name = "regolith",
    icon = "__advanced-asteroid-belts__/graphics/icons/regolith.png",
    icon_size = 256,
    subgroup = "raw-resource",
    order = "b[regolith]-a[dust]",
    stack_size = 100,
    weight = 1 * kg,
  },
  {
    type = "item",
    name = "regolith-sand",
    icon = "__advanced-asteroid-belts__/graphics/icons/regolith-sand.png",
    icon_size = 256,
    subgroup = "raw-material",
    order = "r[regolith]-a[sand]",
    stack_size = 200,
    weight = 0.5 * kg,
  },
  {
    type = "item",
    name = "regolith-brick",
    icon = "__advanced-asteroid-belts__/graphics/icons/regolith-brick.png",
    icon_size = 64,
    icon_mipmaps = 4,
    subgroup = "raw-material",
    order = "r[regolith]-b[brick]",
    stack_size = 100,
    weight = 1 * kg,
  },
  {
    type = "item",
    name = "regolith-concrete",
    icon = "__advanced-asteroid-belts__/graphics/icons/regolith-concrete.png",
    icon_size = 64,
    icon_mipmaps = 4,
    subgroup = "terrain",
    order = "r[regolith]-c[concrete]",
    stack_size = 100,
    weight = 1 * kg,
    place_as_tile = {
      result = "regolith-concrete",
      condition_size = 1,
      condition = { layers = { water_tile = true } }
    }
  },
  {
    type = "item",
    name = "regolith-refined-concrete",
    icon = "__advanced-asteroid-belts__/graphics/icons/regolith-refined-concrete.png",
    icon_size = 64,
    icon_mipmaps = 4,
    subgroup = "terrain",
    order = "r[regolith]-d[refined-concrete]",
    stack_size = 100,
    weight = 1 * kg,
    place_as_tile = {
      result = "regolith-refined-concrete",
      condition_size = 1,
      condition = { layers = { water_tile = true } }
    }
  },
  thruster_item,
  analysis_building_item,
  advanced_bay_item
})

data:extend({
  {
    type = "item",
    name = "unbihexite-ore",
    icon = "__advanced-asteroid-belts__/graphics/unbihexite-ore/unbihexite-ore-1.png",
    icon_size = 256,
    pictures = {
      { filename = "__advanced-asteroid-belts__/graphics/unbihexite-ore/unbihexite-ore-1.png", size = 256, scale = 0.125 },
      { filename = "__advanced-asteroid-belts__/graphics/unbihexite-ore/unbihexite-ore-2.png", size = 256, scale = 0.125 },
      { filename = "__advanced-asteroid-belts__/graphics/unbihexite-ore/unbihexite-ore-3.png", size = 256, scale = 0.125 },
      { filename = "__advanced-asteroid-belts__/graphics/unbihexite-ore/unbihexite-ore-4.png", size = 256, scale = 0.125 }
    },
    subgroup = "raw-resource",
    order = "z[unbihexite-ore]",
    stack_size = 20,
    weight = 50000
  }
})

  -- ==========================================
  -- PROMETHIUM & DIAMOND ITEMS
  -- ==========================================

data:extend({
  {
    type = "item",
    name = "promethium-shard",
    icon = "__advanced-asteroid-belts__/graphics/icons/promethium-shard.png",
    icon_size = 256,
    pictures = {
      { filename = "__advanced-asteroid-belts__/graphics/icons/promethium-shard.png", size = 256, scale = 0.125 },
      { filename = "__advanced-asteroid-belts__/graphics/icons/promethium-shard-2.png", size = 256, scale = 0.125 },
      { filename = "__advanced-asteroid-belts__/graphics/icons/promethium-shard-3.png", size = 256, scale = 0.125 },
      { filename = "__advanced-asteroid-belts__/graphics/icons/promethium-shard-4.png", size = 256, scale = 0.125 }
    },
    subgroup = "aab-exotic-materials",
    order = "a[promethium]-01[promethium-shard]",
    stack_size = 50,
    weight = 2 * kg
  },
  {
    type = "item",
    name = "promethium-plate",
    icon = "__advanced-asteroid-belts__/graphics/icons/promethium-plate.png",
    icon_size = 256,
    subgroup = "aab-exotic-materials",
    order = "a[promethium]-02[promethium-plate]",
    stack_size = 100,
    weight = 5 * kg -- 200 per rocket
  },
  {
    type = "item",
    name = "diamond-shard",
    icon = "__advanced-asteroid-belts__/graphics/icons/diamond-shard.png",
    icon_size = 256,
    pictures = {
      { filename = "__advanced-asteroid-belts__/graphics/icons/diamond-shard.png",   size = 256, scale = 0.125 },
      { filename = "__advanced-asteroid-belts__/graphics/icons/diamond-shard-2.png", size = 256, scale = 0.125 },
      { filename = "__advanced-asteroid-belts__/graphics/icons/diamond-shard-3.png", size = 256, scale = 0.125 },
      { filename = "__advanced-asteroid-belts__/graphics/icons/diamond-shard-4.png", size = 256, scale = 0.125 }
    },
    subgroup = "aab-exotic-materials",
    order = "b[diamond]-01[diamond-shard]",
    stack_size = 50,
    weight = 2 * kg -- 500 per rocket
  },
  {
    type = "item",
    name = "diamond-grit",
    icon = "__advanced-asteroid-belts__/graphics/icons/diamond-grit.png",
    icon_size = 256,
    subgroup = "aab-exotic-materials",
    order = "b[diamond]-02[diamond-grit]",
    stack_size = 100,
    weight = 1 * kg -- 1000 per rocket
  },
  {
    type = "item",
    name = "platinum-clad-wafer",
    icon = "__advanced-asteroid-belts__/graphics/icons/platinum-clad-wafer.png",
    icon_size = 256,
    subgroup = "aab-exotic-materials",
    order = "b[diamond]-03[platinum-clad-wafer]",
    stack_size = 50,
    weight = 5 * kg -- 200 per rocket
  },
})
