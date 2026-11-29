local util = require("util")

local bio_exo_equipment = table.deepcopy(data.raw["movement-bonus-equipment"]["exoskeleton-equipment"])
bio_exo_equipment.name = "biomechanical-exoskeleton-equipment"
bio_exo_equipment.movement_bonus = 0.4
bio_exo_equipment.energy_consumption = "100kW"

 bio_exo_equipment.sprite.filename = "__advanced-agriculture__/graphics/icons/biomechanical-exoskeleton-equipment.png"
bio_exo_equipment.sprite = {
    filename = "__advanced-agriculture__/graphics/icons/biomechanical-exoskeleton-equipment.png", width = 128, height = 256, priority = "medium"}
data:extend({bio_exo_equipment})