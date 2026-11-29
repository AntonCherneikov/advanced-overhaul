data:extend({
  -- ==============================================================================
  -- 1. FISSION & WASTE FLUIDS
  -- ==============================================================================
  {
    type = "fluid",
    name = "liquid-nuclear-waste",
    default_temperature = 100,
    base_color = {r=0.2, g=1, b=0.2},
    flow_color = {r=0.1, g=0.8, b=0.1},
    icon = "__advanced-nuclear__/graphics/icons/liquid-nuclear-waste.png",
    icon_size = 64,
    subgroup = "fluid",
    order = "a[fluid]-g"
  },
  {
    type = "fluid",
    name = "uranium-hexafluoride",
    default_temperature = 60, -- UF6 becomes a gas at 56C
    gas_temperature = 56,     
    base_color = {r=0.9, g=1.0, b=0.9},
    flow_color = {r=0.9, g=1.0, b=0.9},
    icon = "__advanced-nuclear__/graphics/icons/uranium-hexafluoride.png",
    icon_size = 256, 
    icon_mipmaps = 4,
    subgroup = "fluid",
    order = "a[fluid]-h[uranium-hexafluoride]"
  },

  -- ==============================================================================
  -- 3. THORIUM PROCESSING FLUIDS
  -- ==============================================================================
  {
    type = "fluid",
    name = "mineral-rich-slurry",
    default_temperature = 15,
    base_color = {r=0.4, g=0.3, b=0.2}, 
    flow_color = {r=0.4, g=0.3, b=0.2},
    icon = "__advanced-nuclear__/graphics/icons/mineral-rich-slurry.png",
    icon_size = 256,
    subgroup = "fluid", 
    order = "a[fluid]-a[water]-b[slurry]", -- Forces it immediately after Water
    
    auto_barrel = true
  }
})

-- ==============================================================================
-- RAW DATA MODIFICATIONS (Must happen AFTER the fluids are created)
-- ==============================================================================

-- Make the slurry mineable by the industrial dredge pump
data.raw.fluid["mineral-rich-slurry"].mineable = {
    mining_time = 1, 
    results = {{type="fluid", name="mineral-rich-slurry", amount=50}}
}

data:extend({
  {
    type = "fluid",
    name = "wood-tar",
    default_temperature = 100,
    max_temperature = 500,
    base_color = {r=0.1, g=0.1, b=0.1}, -- Thick, sticky black
    flow_color = {r=0.2, g=0.1, b=0.0}, -- Dark brown
    icon = "__advanced-nuclear__/graphics/icons/wood-tar.png",
    icon_size = 512,
    order = "a[fluid]-h[wood-tar]",
    auto_barrel = true
  },
  {
    type = "fluid",
    name = "syngas",
    default_temperature = 25,
    gas_temperature = 25,
    base_color = {r=0.6, g=0.4, b=0.2}, -- Smoggy brown/grey gas
    flow_color = {r=0.6, g=0.4, b=0.2},
    icon = "__advanced-nuclear__/graphics/icons/syngas.png",
    icon_size = 512,
    order = "a[fluid]-i[syngas]",
    auto_barrel = true
  },
  {
    type = "fluid",
    name = "tritium-gas",
    icon = "__advanced-nuclear__/graphics/icons/tritium-gas.png",
    icon_size = 256,
    default_temperature = 15,
    base_color = {r=0.1, g=1.0, b=0.3},
    flow_color = {r=0.1, g=1.0, b=0.3},
    order = "a[fluid]-t[tritium]",
	auto_barrel = false
  }
})

