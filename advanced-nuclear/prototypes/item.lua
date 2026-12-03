-- ==============================================================================
-- CUSTOM SUBGROUPS
-- ==============================================================================
data:extend({
  {
    type = "item-group",
    name = "advanced-nuclear",
    order = "z-a[advanced-nuclear]",
    icon = "__advanced-nuclear__/graphics/icons/advanced-nuclear-tab.png",
    icon_size = 64,
  },
  { type = "item-subgroup", name = "an-raw-materials", group = "advanced-nuclear", order = "a" },
  { type = "item-subgroup", name = "an-nuclear-fuel",  group = "advanced-nuclear", order = "b" },
  { type = "item-subgroup", name = "an-tritium-breed", group = "advanced-nuclear", order = "c" },
  { type = "item-subgroup", name = "an-thorium", group = "advanced-nuclear", order = "d" },
  { type = "item-subgroup", name = "an-pu238-breed",   group = "advanced-nuclear", order = "e" },
  { type = "item-subgroup", name = "an-fusion-cells",  group = "advanced-nuclear", order = "f" },
  { type = "item-subgroup", name = "an-bottled-gases", group = "advanced-nuclear", order = "g" },
  { type = "item-subgroup", name = "an-silicon-purification", group = "advanced-nuclear", order = "h" }
})

-- ==============================================================================
-- RAW MATERIALS, INTERMEDIATES & FUELS
-- ==============================================================================
data:extend({
  {
    type = "item",
    name = "crushed-uranium",
    icon = "__advanced-nuclear__/graphics/icons/crushed-uranium.png",
    icon_size = 64,
    subgroup = "an-raw-materials",
    order = "a[uranium]-a[crushed]",
    stack_size = 50,
    weight = 2 * kg,
  },
  {
    type = "item",
    name = "yellowcake",
    icon = "__advanced-nuclear__/graphics/icons/yellowcake.png",
    icon_size = 256,
    subgroup = "an-raw-materials",
    order = "a[uranium]-b[yellowcake]",
    stack_size = 50,
    weight = 2 * kg,
  },
  {
    type = "item",
    name = "plutonium-238",
    icon = "__advanced-nuclear__/graphics/icons/plutonium-238.png",
    icon_size = 64,
    subgroup = "an-raw-materials",
    order = "b[plutonium]-a[238]",
    stack_size = 100,
    weight = 1 * kg,
  },
  {
    type = "item",
    name = "plutonium-239",
    icon = "__advanced-nuclear__/graphics/icons/plutonium-239.png",
    icon_size = 64,
    subgroup = "an-raw-materials",
    order = "b[plutonium]-b[239]",
    stack_size = 100,
    weight = 1 * kg,
  },
  {
    type = "item",
    name = "neptunium-237",
    icon = "__advanced-nuclear__/graphics/icons/neptunium-237.png",
    icon_size = 64,
    subgroup = "an-raw-materials",
    order = "c[neptunium]-a[237]",
    stack_size = 100,
    weight = 1 * kg,
  },
  {
    type = "item",
    name = "neptunium-fuel-pellet",
    icon = "__advanced-nuclear__/graphics/icons/neptunium-fuel-pellet.png",
    icon_size = 256, icon_mipmaps = 4,
    tint = {r=0.6, g=0.2, b=0.8, a=1},
    subgroup = "an-pu238-breed",
    order = "a[neptunium-target]-a[pellet]",
    stack_size = 100,
    weight = 500,
  },
  {
    type = "item",
    name = "neptunium-fuel-rod",
    icon = "__advanced-nuclear__/graphics/icons/neptunium-fuel-rod.png",
    icon_size = 256, icon_mipmaps = 4,
    tint = {r=0.7, g=0.4, b=0.9, a=1},
    subgroup = "an-pu238-breed",
    order = "a[neptunium-target]-b[rod]",
    stack_size = 50,
    weight = 1 * kg,
  },
  {
    type = "item",
    name = "neptunium-fuel-cell",
    icon = "__advanced-nuclear__/graphics/icons/neptunium-fuel-cell.png",
    icon_size = 256,
    subgroup = "an-pu238-breed",
    order = "a[neptunium-target]-c[cell]",
    stack_size = 50,
    weight = 2 * kg,
    fuel_categories = {"fast-neutron-fuel"},
    fuel_glow_color = {r = 0.6, g = 0.0, b = 0.8, a = 1.0},
    fuel_value = "60GJ",
    burnt_result = "depleted-neptunium-fuel-cell"
  },
  {
    type = "item",
    name = "depleted-neptunium-fuel-cell",
    icon = "__advanced-nuclear__/graphics/icons/depleted-neptunium-fuel-cell.png",
    icon_size = 256,
    subgroup = "an-pu238-breed",
    order = "a[neptunium-target]-d[depleted]",
    stack_size = 50,
    weight = 2 * kg,
  },
  {
    type = "item",
    name = "uranium-fuel-pellet",
    icon = "__advanced-nuclear__/graphics/icons/uranium-fuel-pellet.png",
    icon_size = 64, icon_mipmaps = 4,
    tint = {r=0.4, g=0.8, b=0.4, a=1},
    subgroup = "an-nuclear-fuel",
    order = "a[uranium]-a[pellet]",
    stack_size = 100,
    weight = 500,
  },
  {
    type = "item",
    name = "uranium-fuel-rod",
    icon = "__advanced-nuclear__/graphics/icons/uranium-fuel-rod.png",
    icon_size = 64, icon_mipmaps = 4,
    tint = {r=0.8, g=0.8, b=0.8, a=1},
    subgroup = "an-nuclear-fuel",
    order = "a[uranium]-b[rod]",
    stack_size = 50,
    weight = 1 * kg,
  },
  {
    type = "item",
    name = "uranium-fuel-cell",
    icon = "__advanced-nuclear__/graphics/icons/uranium-fuel-cell.png",
    icon_size = 64,
    subgroup = "an-nuclear-fuel",
    order = "a[uranium]-c[cell]",
    stack_size = 50,
    weight = 2000,
    fuel_categories = {"nuclear"},
    fuel_value = "8GJ",
    burnt_result = "depleted-uranium-fuel-cell",
    fuel_glow_color = {r = 0.7, g = 1.0, b = 0.1, a = 1.0}
  },
  {
    type = "item",
    name = "depleted-uranium-fuel-cell",
    icon = "__advanced-nuclear__/graphics/icons/depleted-uranium-fuel-cell.png",
    icon_size = 64,
    subgroup = "an-nuclear-fuel",
    order = "a[uranium]-d[depleted]",
    stack_size = 50,
    weight = 2000
  },
  {
    type = "item",
    name = "plutonium-fuel-pellet",
    icon = "__advanced-nuclear__/graphics/icons/plutonium-fuel-pellet.png",
    icon_size = 64, icon_mipmaps = 4,
    tint = {r=0, g=1, b=1, a=1},
    subgroup = "an-nuclear-fuel",
    order = "b[plutonium]-a[pellet]",
    stack_size = 100,
    weight = 500,
  },
  {
    type = "item",
    name = "mox-fuel-pellet",
    icon = "__advanced-nuclear__/graphics/icons/mox-fuel-pellet.png",
    icon_size = 64, icon_mipmaps = 4,
    tint = {r=0.5, g=0.8, b=1, a=1},
    subgroup = "an-nuclear-fuel",
    order = "c[mox]-a[pellet]",
    stack_size = 100,
    weight = 500,
  },
  {
    type = "item",
    name = "mox-fuel-rod",
    icon = "__advanced-nuclear__/graphics/icons/mox-fuel-rod.png",
    icon_size = 64, icon_mipmaps = 4,
    tint = {r=0.5, g=0.8, b=1, a=1},
    subgroup = "an-nuclear-fuel",
    order = "c[mox]-b[rod]",
    stack_size = 50,
    weight = 1 * kg,
  },
  {
    type = "item",
    name = "mox-fuel-cell",
    icon = "__advanced-nuclear__/graphics/icons/mox-fuel-cell.png",
    icon_size = 64,
    subgroup = "an-nuclear-fuel",
    order = "c[mox]-c[cell]",
    fuel_categories = {"nuclear"},
    burnt_result = "depleted-mox-fuel-cell",
    fuel_value = "24GJ",
    stack_size = 50,
    weight = 2000,
    fuel_glow_color = {r = 0.0, g = 1.0, b = 1.0, a = 1.0}
  },
  {
    type = "item",
    name = "depleted-mox-fuel-cell",
    icon = "__advanced-nuclear__/graphics/icons/depleted-mox-fuel-cell.png",
    icon_size = 64,
    subgroup = "an-nuclear-fuel",
    order = "c[mox]-d[depleted]",
    stack_size = 50,
    weight = 2000
  },
  {
    type = "item",
    name = "lithium-doped-uranium-fuel-cell",
    icon = "__advanced-nuclear__/graphics/icons/lithium-doped-uranium-fuel-cell.png",
    icon_size = 256,
    subgroup = "an-tritium-breed",
    order = "a[lithium-doped]-c[cell]",
    fuel_categories = {"fast-neutron-fuel"},
    burnt_result = "depleted-lithium-doped-uranium-fuel-cell",
    fuel_value = "48GJ",
    stack_size = 50,
    weight = 2000,
    fuel_glow_color = {r = 0.7, g = 1.0, b = 0.7, a = 1.0}
  },
  {
    type = "item",
    name = "depleted-lithium-doped-uranium-fuel-cell",
    icon = "__advanced-nuclear__/graphics/icons/depleted-lithium-doped-uranium-fuel-cell.png",
    icon_size = 256,
    subgroup = "an-tritium-breed",
    order = "a[lithium-doped]-d[depleted]",
    stack_size = 50,
    weight = 2 * kg,
  },
  {
    type = "item",
    name = "lithium-doped-mox-fuel-cell",
    icon = "__advanced-nuclear__/graphics/icons/lithium-doped-mox-fuel-cell.png",
    icon_size = 256,
    subgroup = "an-tritium-breed",
    order = "b[lithium-mox]-c[cell]",
    fuel_categories = {"fast-neutron-fuel"},
    burnt_result = "depleted-lithium-doped-mox-fuel-cell",
    fuel_value = "98GJ",
    stack_size = 50,
    weight = 2000,
    fuel_glow_color = {r = 0.7, g = 1.0, b = 1.0, a = 1.0}
  },
  {
    type = "item",
    name = "depleted-lithium-doped-mox-fuel-cell",
    icon = "__advanced-nuclear__/graphics/icons/depleted-lithium-doped-mox-fuel-cell.png",
    icon_size = 256,
    subgroup = "an-tritium-breed",
    order = "b[lithium-mox]-d[depleted]",
    stack_size = 50,
    weight = 2 * kg,
  },
  {
    type = "item",
    name = "silicon-target-rod",
    icon = "__advanced-nuclear__/graphics/icons/silicon-target-rod.png",
    icon_size = 256,
    subgroup = "an-silicon-purification",
    order = "a[target]-a[rod]",
    stack_size = 100,
    weight = 400
  },
  -- 2. Silicon Target Cell
  {
    type = "item",
    name = "silicon-target-cell",
    icon = "__advanced-nuclear__/graphics/icons/silicon-target-cell.png",
    icon_size = 256,
    subgroup = "an-silicon-purification",
    order = "a[target]-b[cell]",
    fuel_categories = {"fast-neutron-fuel"},
    burnt_result = "depleted-silicon-target-cell",
    fuel_value = "9.8GJ",
    stack_size = 50,
    weight = 2000,
    fuel_glow_color = {r = 1, g = 1, b = 1, a = 1}
  },

  -- 3. Depleted Silicon Target Cell
  {
    type = "item",
    name = "depleted-silicon-target-cell",
    icon = "__advanced-nuclear__/graphics/icons/depleted-silicon-target-cell.png",
    icon_size = 256,
    subgroup = "an-silicon-purification",
    order = "a[target]-c[depleted-cell]",
    stack_size = 50,
    weight = 2000
  },

  -- 4. Neutron Doped Silicon Wafer
  {
    type = "item",
    name = "neutron-doped-silicon-wafer",
    icon = "__advanced-nuclear__/graphics/icons/neutron-doped-silicon-wafer.png",
    icon_size = 256,
    subgroup = "an-silicon-purification",
    order = "a[target]-d[doped-wafer]",
    stack_size = 100,
    weight = 400
  },

  -- 5. Purified Silicon Wafer
  {
    type = "item",
    name = "purified-silicon-wafer",
    icon = "__advanced-nuclear__/graphics/icons/purified-silicon-wafer.png",
    icon_size = 256,
    subgroup = "an-silicon-purification",
    order = "a[target]-e[purified-wafer]",
    stack_size = 100,
    weight = 400
  },
  {
    type = "item",
    name = "heavy-mineral-sand",
    icon = "__advanced-nuclear__/graphics/icons/heavy-mineral-sand.png",
    icon_size = 256, icon_mipmaps = 4,
    subgroup = "raw-material",
    order = "a[heavy-mineral-sand]",
    stack_size = 50,
    weight = 2 * kg,
  },
  {
    type = "item",
    name = "glass",
    icon = "__advanced-nuclear__/graphics/icons/glass.png",
    icon_size = 256,
    subgroup = "raw-material", 
    order = "a[glass]",
    stack_size = 100,
    weight = 1000
  },
  {
    type = "item",
    name = "purified-silicon",
    icon = "__advanced-nuclear__/graphics/icons/purified-silicon.png",
    icon_size = 256,
    subgroup = "intermediate-product",
    order = "a[purified-silicon]",
    stack_size = 100,
    weight = 1 * kg,
  },
  {
    type = "item",
    name = "silicon-wafer",
    icon = "__advanced-nuclear__/graphics/icons/silicon-wafer.png",
    icon_size = 256,
    subgroup = "intermediate-product",
    order = "a[silicon-wafer]",
    stack_size = 200,
	weight = 400
  },
  {
    type = "item",
    name = "fiber-optic-cable",
    icon = "__advanced-nuclear__/graphics/icons/fiber-optic-cable.png",
    icon_size = 256,
    subgroup = "intermediate-product",
    order = "a[fiber-optic-cable]",
    stack_size = 200,
	weight = 400
  },
  {
    type = "item",
    name = "monazite-sand",
    icon = "__advanced-nuclear__/graphics/icons/monazite-sand.png",
    icon_size = 256, icon_mipmaps = 4,
    subgroup = "raw-material",
    order = "a[heavy-mineral-sand]-b[monazite]",
    stack_size = 50,
    weight = 2 * kg,
  },
  {
    type = "item",
    name = "silica",
    icon = "__advanced-nuclear__/graphics/icons/silica.png",
    icon_size = 256, icon_mipmaps = 4,
    subgroup = "raw-material",
    order = "a[heavy-mineral-sand]-c[silica]",
    stack_size = 200,
    weight = 1 * kg,
  },
  {
    type = "item",
    name = "sand",
    icon = "__advanced-nuclear__/graphics/icons/sand.png",
    icon_size = 256, icon_mipmaps = 4,
    subgroup = "raw-material",
    order = "a[heavy-mineral-sand]-d[sand]",
    stack_size = 200,
    weight = 1 * kg,
  },
  {
    type = "item",
    name = "ironwood-seed",
    icon = "__advanced-nuclear__/graphics/icons/seed.png",
    icon_size = 256,
    subgroup = "raw-material",
    order = "a[wood]-a[seed]",
    stack_size = 50,
    weight = 10 * kg,
    fuel_categories = {"chemical"},
    fuel_value = "1MJ" 
  },
  {
    type = "item",
    name = "ironwood-log",
    icon = "__advanced-nuclear__/graphics/icons/ironwood-log.png",
    icon_size = 512,
    subgroup = "raw-material",
    order = "a[wood]-b[ironwood-log]",
    stack_size = 50,
    weight = 2 * kg,
    fuel_categories = {"chemical"},
    fuel_value = "4MJ" 
  },
  {
    type = "item",
    name = "wood-chips",
    icon = "__advanced-nuclear__/graphics/icons/wood-chips.png",
    icon_size = 512,
    subgroup = "raw-material",
    order = "a[wood]-c[wood-chips]",
    stack_size = 200,
    weight = 500,
    fuel_categories = {"chemical"},
    fuel_value = "1MJ" 
  },
  {
    type = "item",
    name = "lignin-briquette",
    icon = "__advanced-nuclear__/graphics/icons/lignin-briquette.png",
    icon_size = 512,
    subgroup = "intermediate-product",
    order = "a[wood]-d[lignin-briquette]",
    stack_size = 100,
    weight = 1 * kg,
    fuel_categories = {"chemical"},
    fuel_value = "25MJ"
  },
  {
    type = "item",
    name = "steel-gas-bottle",
    icon = "__advanced-nuclear__/graphics/icons/steel-gas-bottle.png",
    icon_size = 64,
    subgroup = "an-bottled-gases",
    order = "a[empty-bottle]",
    stack_size = 50,
    weight = 1 * kg,
  },
  {
    type = "item",
    name = "bottled-uranium-hexafluoride",
    icon = "__advanced-nuclear__/graphics/icons/uranium-hexafluoride-steel-gas-bottle.png",
    icon_size = 256, 
    subgroup = "an-bottled-gases",
    order = "f[hexafluoride]",
    stack_size = 50,
    weight = 2000
  },
  {
    type = "item",
    name = "bottled-tritium",
    icon = "__advanced-nuclear__/graphics/icons/tritium-steel-gas-bottle.png",
    subgroup = "an-bottled-gases",
    order = "t[tritium-bottle]",
    weight = 1000,
    icon_size = 256,
    stack_size = 50
  },
  {
    type = "item",
    name = "secure-nuclear-waste-barrel",
    icon = "__advanced-nuclear__/graphics/icons/secure-nuclear-waste-barrel.png",
    icon_size = 64,
    subgroup = "an-raw-materials",
    order = "z[waste]",
    weight = 4000,
    stack_size = 10
  }
})

-- ==============================================================================
-- MACHINES & EQUIPMENT
-- ==============================================================================
data:extend({
  {
    type = "item",
    name = "rtg-equipment",
    icon = "__advanced-nuclear__/graphics/icons/rtg-equipment.png", 
    icon_size = 256,
    placed_as_equipment_result = "rtg-equipment",
    subgroup = "equipment",
    order = "a[energy-source]-b[rtg-equipment]",
    stack_size = 20,
    weight = 20 * kg,
  },
  {
    type = "item",
    name = "advanced-breeder-reactor",
    icon = "__advanced-nuclear__/graphics/icons/breeder-reactor-icon.png",
    icon_size = 256,
    subgroup = "energy",
    order = "f[nuclear-energy]-d[advanced-breeder-reactor]",
    place_result = "advanced-breeder-reactor",
    stack_size = 10,
    weight = 100000
  },
  {
    type = "item",
    name = "radioisotope-thermoelectric-generator-outpost",
    icon = "__advanced-nuclear__/graphics/icons/rtg-icon.png",
    icon_size = 64,
    subgroup = "energy",
    order = "f[heating-tower]-a[rtg]",
    place_result = "radioisotope-thermoelectric-generator-outpost",
    stack_size = 10,
    weight = 50000
  },
  {
    type = "item",
    name = "liquid-centrifuge",
    icon = "__advanced-nuclear__/graphics/icons/liquid-centrifuge.png",
    icon_size = 64,
    subgroup = "production-machine",
    order = "g[nuclear]-a[liquid-centrifuge]",
    place_result = "liquid-centrifuge",
    weight = 25000,
    stack_size = 20
  },
  {
    type = "item",
    name = "industrial-dredge-pump",
    icon = "__advanced-nuclear__/graphics/entity/industrial-offshore-dredge/industrial-offshore-dredge-icon.png",
    icon_size = 64, icon_mipmaps = 4,
    subgroup = "extraction-machine",
    order = "b[fluids]-a[offshore-pump]-b[industrial-dredge-pump]",
    place_result = "industrial-dredge-pump",
    stack_size = 20,
    weight = 50 * kg,
  },
  {
    type = "item",
    name = "nuclear-cooling-tower",
    icon = "__advanced-nuclear__/graphics/entity/nuclear-cooling-tower/cooling-tower-tech.png",
    icon_size = 256,
    subgroup = "energy", 
    order = "f[nuclear-energy]-h[nuclear-cooling-tower]",    
    place_result = "nuclear-cooling-tower",
    stack_size = 10,
    weight = 100 * kg,
  }
})

-- ============================================================================
-- THE GREENHOUSE
-- ============================================================================
local base_am2_item = data.raw["item"]["assembling-machine-2"]
if base_am2_item then
  local greenhouse_item = table.deepcopy(base_am2_item)
  greenhouse_item.name = "greenhouse"
  greenhouse_item.icon = "__advanced-nuclear__/graphics/icons/greenhouse-icon-big.png"
  greenhouse_item.icon_size = 640
  greenhouse_item.subgroup = "production-machine"
  greenhouse_item.order = "e[bio]-a[greenhouse]"
  greenhouse_item.place_result = "greenhouse"

  data:extend({greenhouse_item})
end

-- ============================================================================
-- CONDENSER TURBINE
-- ============================================================================

local base_turbine_item = data.raw["item"]["steam-turbine"]
if base_turbine_item then
  local condenser_item = table.deepcopy(base_turbine_item)
  condenser_item.name = "condenser-turbine"
  condenser_item.place_result = "condenser-turbine"
  condenser_item.order = "b[steam-power]-d[condenser-turbine]"
  condenser_item.icon = nil
  condenser_item.icons = {
    {
      icon = base_turbine_item.icon,
      icon_size = base_turbine_item.icon_size or 64,
      tint = {r = 0.80, g = 0.88, b = 0.98, a = 1.0}
    }
  }

  data:extend({condenser_item})
end