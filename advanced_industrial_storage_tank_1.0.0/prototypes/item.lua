-- ==========================================
-- ADVANCED INDUSTRIAL STORAGE TANK (AIST)
-- ==========================================
local item = table.deepcopy(data.raw.item["storage-tank"])
item.name = "advanced-industrial-storage-tank"
item.place_result = "advanced-industrial-storage-tank"
item.order = "b[fluid]-a[advanced-industrial-storage-tank]"
item.icon = "__advanced_industrial_storage_tank__/graphics/icons/advanced-storage-tank.png"
item.icon_size = 64
item.weight = 100000

data:extend({item})

-- ===================================================
-- ADVANCED INDUSTRIAL GAS STORAGE TANK (AIGST)
-- ===================================================
local gas_item = table.deepcopy(data.raw.item["storage-tank"])
gas_item.name = "advanced-industrial-gas-storage-tank"
gas_item.place_result = "advanced-industrial-gas-storage-tank"
gas_item.order = "b[fluid]-b[advanced-industrial-gas-storage-tank]"
gas_item.icon = "__advanced_industrial_storage_tank__/graphics/icons/advanced-industrial-gas-storage-tank.png"
gas_item.icon_size = 64
gas_item.weight = 100000

data:extend({gas_item})