local util = require("util")

local energy_shield_mk3 = util.table.deepcopy(data.raw["energy-shield-equipment"]["energy-shield-mk2-equipment"])
energy_shield_mk3.name = "energy-shield-mk3-equipment"
energy_shield_mk3.take_result = "energy-shield-mk3-equipment"

energy_shield_mk3.sprite = {
    filename = "__advanced-electromagnetism__/graphics/equipment/energy-shield-mk3-equipment.png",
    width = 512,
    height = 512,
    priority = "medium"
}

energy_shield_mk3.max_shield_value = 450 
energy_shield_mk3.energy_source.buffer_capacity = "360kJ"
energy_shield_mk3.energy_source.input_flow_limit = "720kW"

local energy_shield_mk3_item = util.table.deepcopy(data.raw["item"]["energy-shield-mk2-equipment"])
energy_shield_mk3_item.name = "energy-shield-mk3-equipment"
energy_shield_mk3_item.place_as_equipment_result = "energy-shield-mk3-equipment"
energy_shield_mk3_item.order = "e[robotics]-d[energy-shield-mk3-equipment]"

energy_shield_mk3_item.icon = "__advanced-electromagnetism__/graphics/equipment/energy-shield-mk3-equipment.png"
energy_shield_mk3_item.icon_size = 512
energy_shield_mk3_item.icons = nil
energy_shield_mk3_item.pictures = nil

local energy_shield_mk3_recipe = {
    type = "recipe",
    name = "cyber-energy-shield-mk3",
    categories = {"cybernetics"},
    enabled = false,
    auto_recycle = false,
    energy_required = 2.0,
    ingredients = {
        {type = "item", name = "energy-shield-mk2-equipment", amount = 3},
        {type = "item", name = "magnetic-field-coil", amount = 5},
        {type = "item", name = "fulgoran-ai-core", amount = 5}
    },
    results = {
        {type = "item", name = "energy-shield-mk3-equipment", amount = 1}
    },
    main_product = "energy-shield-mk3-equipment"
}

data:extend({energy_shield_mk3, energy_shield_mk3_item, energy_shield_mk3_recipe})