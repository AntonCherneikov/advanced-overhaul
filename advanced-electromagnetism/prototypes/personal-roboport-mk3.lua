local util = require("util")

local personal_roboport_mk3 = util.table.deepcopy(data.raw["roboport-equipment"]["personal-roboport-mk2-equipment"])
personal_roboport_mk3.name = "personal-roboport-mk3-equipment"
personal_roboport_mk3.take_result = "personal-roboport-mk3-equipment"

personal_roboport_mk3.sprite = {
    filename = "__advanced-electromagnetism__/graphics/equipment/personal-roboport-mk3-equipment.png",
    width = 512,
    height = 512,
    priority = "medium"
}

personal_roboport_mk3.energy_source.buffer_capacity = "100MJ"
personal_roboport_mk3.energy_source.input_flow_limit = "10MW"
personal_roboport_mk3.charging_energy = "2MW"
personal_roboport_mk3.robot_limit = 50
personal_roboport_mk3.construction_radius = 30
personal_roboport_mk3.charging_station_count = 8

local personal_roboport_mk3_item = util.table.deepcopy(data.raw["item"]["personal-roboport-mk2-equipment"])
personal_roboport_mk3_item.name = "personal-roboport-mk3-equipment"
personal_roboport_mk3_item.place_as_equipment_result = "personal-roboport-mk3-equipment"
personal_roboport_mk3_item.order = "e[robotics]-d[personal-roboport-mk3-equipment]"
personal_roboport_mk3_item.icon = "__advanced-electromagnetism__/graphics/equipment/personal-roboport-mk3-equipment.png"
personal_roboport_mk3_item.icon_size = 512
personal_roboport_mk3_item.icons = nil
personal_roboport_mk3_item.pictures = nil

local personal_roboport_mk3_recipe = {
    type = "recipe",
    name = "cyber-personal-roboport-mk3",
    categories = {"cybernetics"},
    enabled = false,
    auto_recycle = false,
    energy_required = 2.0,
    ingredients = {
        {type = "item", name = "personal-roboport-mk2-equipment", amount = 2},
        {type = "item", name = "magnetic-field-coil", amount = 4},
        {type = "item", name = "fulgoran-ai-core", amount = 8}
    },
    results = {
        {type = "item", name = "personal-roboport-mk3-equipment", amount = 1}
    },
    main_product = "personal-roboport-mk3-equipment"
}

data:extend({personal_roboport_mk3, personal_roboport_mk3_item, personal_roboport_mk3_recipe})