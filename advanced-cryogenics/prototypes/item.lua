-- ==============================================================================
-- 1. BASE MODIFICATIONS (MUTATIONS)
-- ==============================================================================
local quantum_processor = data.raw.item["quantum-processor"]
if quantum_processor then
  quantum_processor.subgroup = "intermediate-product"
  quantum_processor.order = "b[processing-unit]-q[quantum-processor]"
end

-- ==============================================================================
-- 1B. CUSTOM SUBGROUPS
-- ==============================================================================
data:extend({
  {
    type = "item-subgroup",
    name = "ac-cryo-materials",
    group = "intermediate-products",
    order = "n-b[ac-cryo-materials]"
  }
})

-- ==============================================================================
-- 2. ADVANCED HEAT PIPE
-- ==============================================================================
local base_heat_pipe = data.raw.item["heat-pipe"]
local advanced_heat_pipe_item = nil
if base_heat_pipe then
  advanced_heat_pipe_item = table.deepcopy(base_heat_pipe)
  advanced_heat_pipe_item.name = "advanced-heat-pipe"
  advanced_heat_pipe_item.place_result = "advanced-heat-pipe"
  advanced_heat_pipe_item.order = "f[nuclear-energy]-g[advanced-heat-pipe]"
  advanced_heat_pipe_item.icons = nil
  advanced_heat_pipe_item.icon = "__advanced-cryogenics__/graphics/icons/advanced-heat-pipe.png"
  advanced_heat_pipe_item.icon_size = 128
  advanced_heat_pipe_item.icon_mipmaps = 4
  data:extend({advanced_heat_pipe_item})
end

-- ==============================================================================
-- 3.  NANO PULSE REPAIR PACK
-- ==============================================================================
local base_repair_pack = data.raw["repair-tool"]["repair-pack"]
if base_repair_pack then
  local nano_pulse_repair_pack = table.deepcopy(base_repair_pack)
  nano_pulse_repair_pack.name = "nano-pulse-repair-pack"
  nano_pulse_repair_pack.icon = "__advanced-cryogenics__/graphics/icons/nano-pulse-repair-pack.png"
  nano_pulse_repair_pack.icon_size = 256
  nano_pulse_repair_pack.icon_mipmaps = 1
  nano_pulse_repair_pack.subgroup = "tool"
  nano_pulse_repair_pack.order = "b[repair]-c[nano-pulse]"
  nano_pulse_repair_pack.stack_size = 100
  nano_pulse_repair_pack.weight = 5000

  data:extend({nano_pulse_repair_pack})
end

-- ============================================================================
-- NUCLEAR RAILGUN AMMO ITEM DEFINITION
-- ============================================================================
local base_railgun_ammo = data.raw["ammo"]["railgun-ammo"]

if base_railgun_ammo then
  local nuclear_railgun_ammo = table.deepcopy(base_railgun_ammo)
  nuclear_railgun_ammo.name = "nuclear-railgun-ammo"
  nuclear_railgun_ammo.icons = nil
  nuclear_railgun_ammo.icon = "__advanced-cryogenics__/graphics/icons/nuclear-railgun-ammo.png"
  nuclear_railgun_ammo.icon_size = 256
  nuclear_railgun_ammo.icon_mipmaps = nil
  nuclear_railgun_ammo.subgroup = "ammo"
  nuclear_railgun_ammo.order = "g[railgun-ammo]-c[nuclear-ammo]"
  nuclear_railgun_ammo.stack_size = 200
  nuclear_railgun_ammo.weight = 2000

  data:extend({nuclear_railgun_ammo})
end

-- ============================================================================
-- ANTIMATTER RAILGUN AMMO ITEM DEFINITION
-- ============================================================================
local base_railgun_ammo = data.raw["ammo"]["railgun-ammo"]

if base_railgun_ammo then
  local antimatter_railgun_ammo = table.deepcopy(base_railgun_ammo)
  antimatter_railgun_ammo.name = "antimatter-railgun-ammo"
  antimatter_railgun_ammo.icons = nil
  antimatter_railgun_ammo.icon = "__advanced-cryogenics__/graphics/icons/antimatter-railgun-ammo.png"
  antimatter_railgun_ammo.icon_size = 256
  antimatter_railgun_ammo.icon_mipmaps = nil
  antimatter_railgun_ammo.subgroup = "ammo"
  antimatter_railgun_ammo.order = "g[railgun-ammo]-d[antimatter-ammo]"
  antimatter_railgun_ammo.stack_size = 200
  antimatter_railgun_ammo.weight = 2000

  data:extend({antimatter_railgun_ammo})
end

-- ==============================================================================
-- 4. UNIFIED PROTOTYPE EXTENSIONS
-- ==============================================================================
data:extend({

  -- Hardware & Quantum
  {
    type = "item",
    name = "lithium-qubit-enclosure",
    icon = "__advanced-cryogenics__/graphics/icons/lithium-qubit-enclosure.png",
    icon_size = 256,
    subgroup = "aquilo-processes",
    order = "q[lithium-qubit-enclosure]",
    stack_size = 50,
    weight = 5000
  },

  -- Bottled Gases
  {
    type = "item",
    name = "bottled-deuterium-gas",
    icon = "__advanced-cryogenics__/graphics/icons/deuterium-steel-gas-bottle.png",
    icon_size = 256,
    subgroup = "an-bottled-gases",
    order = "d[deuterium-bottle]",
    stack_size = 50,
    weight = 1000
  },
  {
    type = "item",
    name = "liquid-nitrogen-steel-gas-bottle",
    icon = "__advanced-cryogenics__/graphics/icons/liquid-nitrogen-steel-gas-bottle.png",
    icon_size = 256,
    subgroup = "an-bottled-gases",
    order = "n[liquid-nitrogen]",
    stack_size = 50,
    weight = 2000
  },
  {
    type = "item",
    name = "bottled-fluorine",
    icon = "__advanced-cryogenics__/graphics/icons/fluorine-steel-gas-bottle.png",
    icon_size = 256,
    subgroup = "an-bottled-gases",
    order = "f[fluorine-bottle]",
    stack_size = 50,
    weight = 1000
  },

  -- Immune Cryo Infrastructure
  {
    type = "item",
    name = "cryo-pipe",
    icon = "__advanced-cryogenics__/graphics/icons/cryo-pipe.png",
    icon_size = 64,
    subgroup = "energy-pipe-distribution",
    order = "b[pipe]-f[cryo-pipe]",
    place_result = "cryo-pipe",
    stack_size = 100,
    weight = 1000
  },
  {
    type = "item",
    name = "cryo-underground-pipe",
    icon = "__advanced-cryogenics__/graphics/icons/cryo-pipe-to-ground.png",
    icon_size = 64,
    subgroup = "energy-pipe-distribution",
    order = "b[pipe]-g[cryo-pipe-underground]",
    place_result = "cryo-underground-pipe",
    stack_size = 50,
    weight = 5000
  },
  {
    type = "item",
    name = "cryo-pump",
    icon = "__base__/graphics/icons/pump.png",
    icon_size = 64,
    icon_mipmaps = 4,
    subgroup = "energy-pipe-distribution",
    order = "b[pipe]-h[cryo-pump]",
    place_result = "cryo-pump",
    stack_size = 50,
    weight = 20000
  },

  -- Chests & Storage
  {
    type = "item",
    name = "cryo-chest-warm",
    icon = "__advanced-cryogenics__/graphics/icons/cryo-preservation-chest-unpowered.png",
    icon_size = 256,
    subgroup = "storage",
    order = "a[items]-z[cryo-chest-warm]",
    place_result = "cryo-chest-warm",
    stack_size = 50,
    weight = 20000
  },
{
    type = "item",
    name = "advanced-cryogenic-industrial-storage-tank",
    icon = "__advanced-cryogenics__/graphics/icons/advanced-cryogenic-industrial-storage-tank-icon.png",
    icon_size = 256,
    subgroup = "storage",
    order = "b[fluid]-b2[advanced-cryogenic-storage-tank]",
    place_result = "advanced-cryogenic-industrial-storage-tank",
    stack_size = 10,
    weight = 200000

  },
  {
    type = "item",
    name = "small-cryogenic-storage-tank",
    icon = "__advanced-cryogenics__/graphics/icons/small-cryogenic-storage-tank.png",
    icon_size = 256,
    subgroup = "storage",
    order = "b[fluid]-b1[small-cryogenic-storage-tank]",
    place_result = "small-cryogenic-storage-tank",
    stack_size = 50,
    weight = 20000

  }
})

data:extend({
  -- =========================================================================
  -- 1. CATALYSTS & REAGENTS
  -- =========================================================================
  {
    type = "item",
    name = "platinum-mesh",
    icon = "__advanced-cryogenics__/graphics/icons/platinum-mesh.png",
    icon_size = 256,
    subgroup = "aquilo-processes",
    order = "b[ostwald]-a[platinum-mesh]",
    stack_size = 20,
    weight = 1000
  },

  -- =========================================================================
  -- 2. SOLID ALKALI SALTS & NUCLEAR PRECURSORS
  -- =========================================================================
  {
    type = "item",
    name = "sodium-chloride",
    icon = "__advanced-cryogenics__/graphics/icons/sodium-chloride.png",
    icon_size = 256,
    subgroup = "aquilo-processes",
    order = "c[salts]-a[sodium-chloride]",
    stack_size = 100,
    weight = 500
  },
  {
    type = "item",
    name = "potassium-chloride",
    icon = "__advanced-cryogenics__/graphics/icons/potassium-chloride.png",
    icon_size = 256,
    subgroup = "aquilo-processes",
    order = "c[salts]-b[potassium-chloride]",
    stack_size = 100,
    weight = 500
  },
  {
    type = "item",
    name = "ammonium-chloride",
    icon = "__advanced-cryogenics__/graphics/icons/ammonium-chloride.png",
    icon_size = 256,
    subgroup = "aquilo-processes",
    order = "c[salts]-d[ammonium-chloride]",
    stack_size = 100,
    weight = 500
  },
  {
    type = "item",
    name = "chlorine-gas-steel-gas-bottle",
    icon = "__advanced-cryogenics__/graphics/icons/chlorine-gas-steel-gas-bottle.png",
    icon_size = 256,
    subgroup = "an-bottled-gases",
    order = "g[chlorine-gas]",
    stack_size = 50,
    weight = 2000
  },
  {
    type = "item",
    name = "hydrogen-chloride-steel-gas-bottle",
    icon = "__advanced-cryogenics__/graphics/icons/hydrogen-chloride-steel-gas-bottle.png",
    icon_size = 256,
    subgroup = "an-bottled-gases",
    order = "h[hydrogen-chloride]",
    stack_size = 50,
    weight = 2000
  },
  -- =========================================================================
  -- 2.5. THORIUM SHIT
  -- =========================================================================
  {
    type = "item",
    name = "thorium-fuel-pellet",
    icon = "__advanced-cryogenics__/graphics/icons/thorium-fuel-pellet.png",
    icon_size = 256,
	subgroup = "an-thorium",
    order = "f[thorium]-a[pellet]",
    stack_size = 100,
    weight = 500
  },
  {
    type = "item",
    name = "thorium-fuel-rod",
    icon = "__advanced-cryogenics__/graphics/icons/thorium-fuel-rod.png",
    icon_size = 256,
	subgroup = "an-thorium",
    order = "f[thorium]-b[rod]",
    stack_size = 50,
    weight = 1000
  },
  {
    type = "item",
    name = "thorium-fuel-cell",
    icon = "__advanced-cryogenics__/graphics/icons/thorium-fuel-cell.png",
    icon_size = 256,
	subgroup = "an-thorium",
    order = "f[thorium]-c[cell]",
    stack_size = 50,
    weight = 2000,
    fuel_categories = {"nuclear"},
    fuel_value = "16GJ",
    burnt_result = "depleted-thorium-fuel-cell"
  },
  {
    type = "item",
    name = "thorium-target-cell",
    icon = "__advanced-cryogenics__/graphics/icons/thorium-target-cell.png",
    icon_size = 256,
    subgroup = "an-thorium",
    order = "f[thorium]-d[target-cell]",
    stack_size = 50,
    weight = 2000,
    fuel_categories = {"fast-neutron-fuel"},
    fuel_value = "16GJ",
    burnt_result = "irradiated-thorium-target-cell"
  },
  {
    type = "item",
    name = "irradiated-thorium-target-cell",
    icon = "__advanced-cryogenics__/graphics/icons/depleted-thorium-target-cell.png",
    icon_size = 256,
    subgroup = "an-thorium",
    order = "f[thorium]-g[target-cell-depleted]",
    stack_size = 50,
    weight = 2000
  },
  {
    type = "item",
    name = "depleted-thorium-fuel-cell",
    icon = "__advanced-cryogenics__/graphics/icons/depleted-thorium-fuel-cell.png",
    icon_size = 256,
	subgroup = "an-thorium",
    order = "f[thorium]-e[depleted-cell]",
    stack_size = 50,
    weight = 2000
  },
  {
    type = "item",
    name = "thorium-232",
    icon = "__advanced-cryogenics__/graphics/icons/thorium-232.png",
    icon_size = 256,
	subgroup = "an-raw-materials",
    order = "f[thorium]-e[thorium-232]",
    stack_size = 100,
    weight = 1000
  },
  {
    type = "item",
    name = "uranium-233",
    icon = "__advanced-cryogenics__/graphics/icons/uranium-233.png",
    icon_size = 256,
	subgroup = "an-raw-materials",
    order = "f[thorium]-f[uranium-233]",
    stack_size = 100,
    weight = 1000
  },   
  -- =========================================================================
  -- 3. HYDROTHERMAL DREDGE MINERALS & ACTINIDES
  -- =========================================================================
  {
    type = "item",
    name = "magnetite",
    icon = "__advanced-cryogenics__/graphics/icons/magnetite.png",
    icon_size = 256,
    subgroup = "ac-cryo-materials",
    order = "a[hydrothermal]-01[magnetite]",
    stack_size = 50,
    weight = 4000
  },
  {
    type = "item",
    name = "trace-nickel",
    icon = "__advanced-cryogenics__/graphics/icons/nickel.png",
    icon_size = 256,
    subgroup = "ac-cryo-materials",
    order = "a[hydrothermal]-02[trace-nickel]",
    stack_size = 50,
    weight = 2000
  },
  {
    type = "item",
    name = "silica-precipitate",
    icon = "__advanced-cryogenics__/graphics/icons/silica-precipitate.png",
    icon_size = 256,
    subgroup = "ac-cryo-materials",
    order = "a[hydrothermal]-03[silica-precipitate]",
    stack_size = 50,
    weight = 2000
  },
  {
    type = "item",
    name = "actinide-tailings",
    icon = "__advanced-cryogenics__/graphics/icons/actinide-tailings.png",
    icon_size = 256,
    subgroup = "ac-cryo-materials",
    order = "a[hydrothermal]-04[actinide-tailings]",
    stack_size = 50,
    weight = 3000
  },
  {
    type = "item",
    name = "thorium-tetrafluoride",
    icon = "__advanced-cryogenics__/graphics/icons/thorium-tetrafluoride.png",
    icon_size = 256,
    subgroup = "ac-cryo-materials",
    order = "a[hydrothermal]-05[thorium-tetrafluoride]",
    stack_size = 50,
    weight = 2500
  },
  {
    type = "item",
    name = "nickel-mesh",
    icon = "__advanced-cryogenics__/graphics/icons/nickel-mesh.png",
    icon_size = 256,
    subgroup = "ac-cryo-materials",
    order = "b[alloys]-01[nickel-mesh]",
    stack_size = 50,
    weight = 1000
  },
  {
    type = "item",
    name = "cryo-invar-plate",
    icon = "__advanced-cryogenics__/graphics/icons/cryo-invar-plate.png",
    icon_size = 256,
    subgroup = "ac-cryo-materials",
    order = "b[alloys]-02[cryo-invar-plate]",
    stack_size = 50,
    weight = 3200
  },
    {
    type = "item",
    name = "iridium-clad-plating",
    icon = "__advanced-cryogenics__/graphics/icons/iridium-clad-plating.png",
    icon_size = 256,
    subgroup = "ac-cryo-materials",
    order = "b[alloys]-03[iridium-clad-plating]",
    stack_size = 20,
    weight = 5000
  },
  {
    type = "item",
    name = "invar-accelerator-rail",
    icon = "__advanced-cryogenics__/graphics/icons/invar-accelerator-rail.png",
    icon_size = 256,
    subgroup = "ac-cryo-materials",
    order = "b[alloys]-04[invar-accelerator-rail]",
    stack_size = 5,
    weight = 100000
  },
  {
    type = "item",
    name = "conductive-sabot",
    icon = "__advanced-cryogenics__/graphics/icons/conductive-sabot.png",
    icon_size = 256,
    subgroup = "ammo", 
    order = "g[railgun-ammo]-b[sabot]", 
    stack_size = 100,
    weight = 1000
  },
  {
    type = "item",
    name = "iridium-clad-invar-hull",
    icon = "__advanced-cryogenics__/graphics/icons/iridium-clad-invar-hull.png",
    icon_size = 256,
    subgroup = "space-platform",
    order = "g[hull]-b[iridium-clad-invar-hull]",
    place_result = "iridium-clad-invar-hull",
    stack_size = 50,
    weight = 20 * kg,
  },
  {
    type = "item",
    name = "spaceship-repair-bay",
	icon = "__advanced-cryogenics__/graphics/entity/repair-station/radio-station-icon-big.png",
    icon_size = 640,
	subgroup = "space-platform",
    order = "g[hull]-c[spaceship-repair-bay]",
    place_result = "spaceship-repair-bay",
    stack_size = 10,
    weight = 100 * kg,
  },
  {
    type = "item",
    name = "radiation-baffling-tile",
    icon = "__advanced-cryogenics__/graphics/icons/radiation-baffling-tile.png",
    icon_size = 256,
    subgroup = "ac-cryo-materials",
    order = "b[alloys]-05[radiation-baffling-tile]",
    stack_size = 50,
    weight = 3000
  },
  {
    type = "item",
    name = "industrial-explosives",
    icon = "__advanced-cryogenics__/graphics/icons/industrial-explosives.png",
    icon_size = 256,
    subgroup = "aquilo-processes",
    order = "c[salts]-e[industrial-explosives]",
    stack_size = 100,
    weight = 500
  }
})

data:extend({
  -- Checklist #5: Charged Lithium Power Cell
  {
    type = "item",
    name = "lithium-power-cell",
    icon = "__advanced-cryogenics__/graphics/icons/lithium-power-cell.png",
    icon_size = 256,
    subgroup = "aquilo-processes",
    order = "c[lithium]-e[power-cell]",
    stack_size = 50,
    weight = 1000,
    fuel_categories = {"chemical"},
    fuel_value = "20MJ",
    fuel_acceleration_multiplier = 2.8,
    fuel_top_speed_multiplier = 1.35,
    fuel_glow_color = {r = 0.2, g = 0.85, b = 1.0, a = 1.0},
    burnt_result = "depleted-lithium-power-cell"
  },

  -- Checklist #6: Depleted Lithium Power Cell
  {
    type = "item",
    name = "depleted-lithium-power-cell",
    icon = "__advanced-cryogenics__/graphics/icons/depleted-lithium-power-cell.png",
    icon_size = 256,
    subgroup = "aquilo-processes",
    order = "c[lithium]-f[depleted-power-cell]",
    stack_size = 50,
    weight = 1000
  }
})

data:extend({
  -- Liquid Fluoride Thorium Reactor (6x6 Fluid Reactor)
  {
    type = "item",
    name = "liquid-fluoride-thorium-reactor",
    icon = "__advanced-cryogenics__/graphics/icons/liquid-fluoride-thorium-reactor.png",
    icon_size = 64,
    subgroup = "energy",
    order = "f[nuclear-energy]-e[liquid-fluoride-thorium-reactor]",
    place_result = "liquid-fluoride-thorium-reactor",
    stack_size = 10,
    weight = 100000
  },

  -- Liquid Fluoride Burner Reactor (3x3 Solid/Companion Reactor)
  {
    type = "item",
    name = "liquid-fluoride-burner-reactor",
    icon = "__advanced-cryogenics__/graphics/icons/liquid-fluoride-burner-reactor.png",
    icon_size = 64,
    subgroup = "energy",
    order = "f[nuclear-energy]-f[liquid-fluoride-burner-reactor]",
    place_result = "liquid-fluoride-burner-reactor",
    stack_size = 10,
    weight = 50000
  }
})

-- =============================================================================
-- 1. MINING EXPLOSIVES PROJECTILE (2x Cliff Blast Radius + Massive Shockwave)
-- =============================================================================
if data.raw["projectile"]["cliff-explosives"] and data.raw["capsule"]["cliff-explosives"] then
local mining_explosives_projectile = table.deepcopy(data.raw["projectile"]["cliff-explosives"])
mining_explosives_projectile.name = "mining-explosives-projectile"
mining_explosives_projectile.animation = {
  filename = "__advanced-cryogenics__/graphics/icons/mining-explosives.png",
   size = 256,
  scale = 0.15,
  frame_count = 1,
  priority = "high"
}
mining_explosives_projectile.shadow = nil

mining_explosives_projectile.action = {
  {
    type = "direct",
    action_delivery = {
      type = "instant",
      target_effects = {
        {
          type = "create-entity",
          entity_name = "big-artillery-explosion"
        },
        {
          type = "create-entity",
          entity_name = "medium-scorchmark-tintable",
          check_buildability = true
        },
        {
          type = "destroy-cliffs",
          radius = 3.5,
          explosion = "explosion"
        },
        {
          type = "invoke-tile-trigger",
          repeat_count = 1
        },
        {
          type = "destroy-decoratives",
          from_render_layer = "decorative",
          to_render_layer = "object",
          include_soft_decoratives = true,
          include_decals = false,
          invoke_decorative_trigger = true,
          decoratives_with_trigger_only = false,
          radius = 4.0
        },
        -- Script hook here
        {
          type = "script",
          effect_id = "mining-explosives-detonated"
        }
      }
    }
  },
  {
    type = "area",
    radius = 4.0,
    action_delivery = {
      type = "instant",
      target_effects = {
        {
          type = "damage",
          damage = {amount = 500, type = "explosion"}
        },
        {
          type = "create-entity",
          entity_name = "explosion"
        }
      }
    }
  }
}

-- =============================================================================
-- 2. MINING EXPLOSIVES CAPSULE ITEM
-- =============================================================================
local mining_explosives_item = table.deepcopy(data.raw["capsule"]["cliff-explosives"])
mining_explosives_item.name = "mining-explosives"
mining_explosives_item.icon = "__advanced-cryogenics__/graphics/icons/mining-explosives.png"
mining_explosives_item.icon_size = 256
mining_explosives_item.icons = nil
mining_explosives_item.subgroup = "terrain"
mining_explosives_item.order = "d[cliff-explosives]-b[mining-explosives]"
mining_explosives_item.stack_size = 20
mining_explosives_item.weight = 10000

local attack_params = mining_explosives_item.capsule_action.attack_parameters
attack_params.range = 30
attack_params.ammo_type.action.action_delivery.projectile = "mining-explosives-projectile"
attack_params.ammo_type.action.radius = 3.5

data:extend({
  mining_explosives_projectile,
  mining_explosives_item
})
end

data:extend({
  -- 1. Placeable Strip-Mining Charge Item
  {
    type = "item",
    name = "strip-mining-charge",
    icon = "__advanced-cryogenics__/graphics/icons/mining-charge.png",
    icon_size = 256,
    subgroup = "terrain",
    order = "d[cliff-explosives]-c[strip-mining-charge]",
    place_result = "strip-mining-charge",
    stack_size = 50,
    weight = 10000
  },

  -- 2. Remote Blasting Detonator (Selection Tool)
  {
    type = "selection-tool",
    name = "strip-mining-detonator",
    -- Swap to "__advanced-cryogenics__/graphics/icons/mining-detonator-remote.png" (icon_size = 256) when ready
    icon = "__advanced-cryogenics__/graphics/icons/mining-detonator.png",
    icon_size = 256,
    subgroup = "terrain",
    order = "d[cliff-explosives]-d[mining-detonator-remote]",
    stack_size = 1,
    weight = 10 * kg,
    flags = {"not-stackable"},
    select = {
      border_color = {r = 1.0, g = 0.35, b = 0.1},
      cursor_box_type = "entity",
      mode = {"any-entity", "same-force"},
      entity_filters = {"strip-mining-charge"}
    },
    alt_select = {
      border_color = {r = 0.2, g = 0.85, b = 1.0},
      cursor_box_type = "copy",
      mode = {"any-entity", "same-force"},
      entity_filters = {"strip-mining-charge"}
    }
  }
})