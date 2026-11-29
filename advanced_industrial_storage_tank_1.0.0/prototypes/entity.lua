-- ==========================================
-- ADVANCED INDUSTRIAL STORAGE TANK (AIST)
-- ==========================================
local advanced_tank = table.deepcopy(data.raw["storage-tank"]["storage-tank"])
advanced_tank.name = "advanced-industrial-storage-tank"
advanced_tank.minable.result = "advanced-industrial-storage-tank"
advanced_tank.icon = "__advanced_industrial_storage_tank__/graphics/icons/advanced-storage-tank.png"
advanced_tank.icon_size = 64

advanced_tank.collision_box = {{-2.2, -2.2}, {2.2, 2.2}}
advanced_tank.selection_box = {{-2.5, -2.5}, {2.5, 2.5}}
advanced_tank.fluid_box.volume = 100000
advanced_tank.window_bounding_box = {{-0.125, 0.9}, {0.1875, 2.0}}

advanced_tank.fluid_box.pipe_connections = {
        { direction = defines.direction.north, position = {-2,-2} },
        { direction = defines.direction.north, position = { 2,-2} },
        { direction = defines.direction.east,  position = { 2,-2} },
        { direction = defines.direction.east,  position = { 2, 2} },
        { direction = defines.direction.south, position = { 2, 2} },
        { direction = defines.direction.south, position = {-2, 2} },
        { direction = defines.direction.west,  position = {-2, 2} },
        { direction = defines.direction.west,  position = {-2,-2} }
}

advanced_tank.pictures = {
  picture = {
    layers = {
      {
        filename = "__advanced_industrial_storage_tank__/graphics/entity/advanced-storage-tank.png",
        priority = "extra-high",
        frames = 1,
        width = 320,          
        height = 384,         
        x = 0,
        y = 0,                
        shift = {0.0, -0.5}, 
        scale = 0.5           
      },
      {
        filename = "__advanced_industrial_storage_tank__/graphics/entity/advanced-storage-tank.png",
        priority = "extra-high",
        frames = 1,
        width = 384,
        height = 352,         
        x = 0,
        y = 384,              
        draw_as_shadow = true,
        shift = {0.5, 0.25},
        scale = 0.5
      }
    }
  },
  window_background = {
    filename = "__advanced_industrial_storage_tank__/graphics/entity/window-background.png",
    priority = "extra-high",
    width = 20,
    height = 42,
    scale = 2,            
    shift = {0, -0.5} 
  },
  fluid_background = {
    filename = "__base__/graphics/entity/storage-tank/fluid-background.png",
    priority = "extra-high",
    width = 32,
    height = 15,
    scale = 1.0           
  },
  flow_sprite = {
    filename = "__advanced_industrial_storage_tank__/graphics/entity/fluid-flow-low-temperature-extended.png",
    priority = "extra-high",
    width = 160,
    height = 20,
    scale = 1.0
  },
  gas_flow = {
    filename = "__advanced_industrial_storage_tank__/graphics/entity/steam-narrowed-cropped.png",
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

data:extend({advanced_tank})

-- ===================================================
-- ADVANCED INDUSTRIAL GAS STORAGE TANK (AIGST)
-- ===================================================
local advanced_gas_tank = table.deepcopy(data.raw["storage-tank"]["storage-tank"])
advanced_gas_tank.name = "advanced-industrial-gas-storage-tank"
advanced_gas_tank.minable.result = "advanced-industrial-gas-storage-tank"
advanced_gas_tank.icon = "__advanced_industrial_storage_tank__/graphics/icons/advanced-industrial-gas-storage-tank.png"
advanced_gas_tank.icon_size = 64

advanced_gas_tank.collision_box = {{-2.2, -2.2}, {2.2, 2.2}}
advanced_gas_tank.selection_box = {{-2.5, -2.5}, {2.5, 2.5}}
advanced_gas_tank.fluid_box.volume = 250000
advanced_gas_tank.window_bounding_box = {{-0.125, -0.5}, {0.1875, 2.0}}

advanced_gas_tank.fluid_box.pipe_connections = {
  { direction = defines.direction.north, position = {-2, -2} },
  { direction = defines.direction.north, position = { 2, -2} },
  { direction = defines.direction.east,  position = { 2, -2} },
  { direction = defines.direction.east,  position = { 2,  2} },
  { direction = defines.direction.south, position = { 2,  2} },
  { direction = defines.direction.south, position = {-2,  2} },
  { direction = defines.direction.west,  position = {-2,  2} },
  { direction = defines.direction.west,  position = {-2, -2} }
}

advanced_gas_tank.pictures = {
  picture = {
    layers = {
      {
        filename = "__advanced_industrial_storage_tank__/graphics/entity/gas-storage-tank.png",
        priority = "extra-high",
        frames = 1,
        width = 320,          
        height = 384,         
        x = 0,
        y = 0,                
        shift = {0.0, -0.5}, 
        scale = 0.5   
      },
      {
        filename = "__advanced_industrial_storage_tank__/graphics/entity/gas-storage-tank.png",
        priority = "extra-high",
        frames = 1,
        width = 384,
        height = 352,         
        x = 0,
        y = 384,              
        draw_as_shadow = true,
        shift = {0.5, 0.25},
        scale = 0.5
      }
    }
  },
  window_background = {
    filename = "__advanced_industrial_storage_tank__/graphics/entity/window-background-extratall.png",
    priority = "extra-high",
    width = 20,
    height = 72,
    scale = 1,            
    shift = {0, 0} 
  },
  fluid_background = {
    filename = "__advanced_industrial_storage_tank__/graphics/entity/advanced-fluid-background.png",
    priority = "extra-high",
    width = 20,
    height = 64,
    scale = 1.125         
  },
  flow_sprite = {
    filename = "__advanced_industrial_storage_tank__/graphics/entity/fluid-flow-low-temperature-extended.png",
    priority = "extra-high",
    width = 160,
    height = 20,
    scale = 2.0
  },
  gas_flow = {
    filename = "__advanced_industrial_storage_tank__/graphics/entity/steam-narrowed-cropped.png",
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
}

data:extend({advanced_gas_tank})