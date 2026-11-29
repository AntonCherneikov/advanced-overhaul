-- ==========================================
-- ADVANCED INDUSTRIAL STORAGE TANK (AIST)
-- ==========================================
data:extend({
  {
    type = "recipe",
    name = "advanced-industrial-storage-tank",
    enabled = false,
    energy_required = 5,
    ingredients = {
      {type = "item", name = "steel-plate", amount = 50},
      {type = "item", name = "concrete", amount = 50},
      {type = "item", name = "storage-tank", amount = 4}
    },
    results = {{type = "item", name = "advanced-industrial-storage-tank", amount = 1}}
  }
})

-- ==========================================
-- ADVANCED INDUSTRIAL GAS STORAGE TANK (AIGST)
-- ==========================================
data:extend({
  {
    type = "recipe",
    name = "advanced-industrial-gas-storage-tank",
    enabled = false,
    energy_required = 5,
    ingredients = {
      {type = "item", name = "steel-plate", amount = 120},
      {type = "item", name = "concrete", amount = 150},
      {type = "item", name = "storage-tank", amount = 12}
    },
    results = {{type = "item", name = "advanced-industrial-gas-storage-tank", amount = 1}}
  }
})