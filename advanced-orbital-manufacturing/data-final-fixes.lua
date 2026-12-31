-- ===========================================================================
-- 1. LOCK CUSTOM CONTROLLERS OUT OF GENERIC MACHINES & BEACONS
-- ===========================================================================
local EXCLUSIVE_CATEGORIES = {
  ["tensor-stabilization"] = true,
  ["luminosity-optics"]    = true,
  ["blackbody-harmonic"]   = true,
  ["quantum-coherence"]    = true,
  ["deflector-harmonics"]  = true,
  ["mhd-plasma"]           = true,
  ["neutron-flux"]         = true,
  ["ai-agent"]             = true
}

local standard_categories = {}
for name in pairs(data.raw["module-category"]) do
  if not EXCLUSIVE_CATEGORIES[name] then
    table.insert(standard_categories, name)
  end
end

-- Free up native slots & beacons on assembling-machines that now use the side-panel controller
local FULL_VANILLA_SLOTS = { "particle-accelerator", "quantum-stabilizer" }
for _, name in ipairs(FULL_VANILLA_SLOTS) do
  local proto = data.raw["assembling-machine"][name]
  if proto then
    proto.allowed_effects = { "consumption", "speed", "productivity", "pollution", "quality" }
    proto.allowed_module_categories = table.deepcopy(standard_categories)
    proto.effect_receiver = proto.effect_receiver or {}
    proto.effect_receiver.uses_module_effects = true
    proto.effect_receiver.uses_beacon_effects = true
  end
end

-- Radiator uses the side-panel Blackbody slot instead of a native slot; allow Speed beacons only
local manifold = data.raw["assembling-machine"]["radiative-thermal-manifold"]
if manifold then
  manifold.module_slots = 0
  manifold.allowed_effects = { "consumption", "speed" }
  manifold.allowed_module_categories = { "speed" }
  manifold.effect_receiver = manifold.effect_receiver or {}
  manifold.effect_receiver.uses_module_effects = true
  manifold.effect_receiver.uses_beacon_effects = true
end

local machine_types = {
  "assembling-machine",
  "furnace",
  "rocket-silo",
  "lab",
  "mining-drill",
  "beacon"
}

for _, proto_type in ipairs(machine_types) do
  local group = data.raw[proto_type]
  if group then
    for _, proto in pairs(group) do
      if proto.allowed_module_categories == nil then
        local has_slots = (proto.module_slots and proto.module_slots > 0)
        if has_slots or proto_type == "beacon" then
          proto.allowed_module_categories = table.deepcopy(standard_categories)
        end
      end
    end
  end
end

-- ===========================================================================
-- 2. CONTROLLER HIDDEN CLONES (In-Place Fast-Replace Tiers for All 6 Entities)
-- ===========================================================================
local function scale_energy_string(str, mult)
  if type(str) ~= "string" then return str end
  local num, unit = str:match("^%s*([%d%.]+)%s*(%a+)%s*$")
  if not num then return str end
  return string.format("%.4g%s", tonumber(num) * mult, unit)
end

local CONTROLLER_CLONE_TIERS = {
  ["fusion-reactor"] = {
    proto_type = "fusion-reactor",
    tiers = {
      { idx = 1, label = "Mk1", fluid_mult = 1.35, neighbour_mult = 1.25, effectivity_mult = 1.20, power_input_mult = 1.40 },
      { idx = 2, label = "Mk2", fluid_mult = 1.65, neighbour_mult = 1.50, effectivity_mult = 1.40, power_input_mult = 1.75 },
      { idx = 3, label = "Mk3", fluid_mult = 2.00, neighbour_mult = 1.75, effectivity_mult = 1.65, power_input_mult = 2.15 }
    }
  },
  ["advanced-breeder-reactor"] = {
    proto_type = "reactor",
    tiers = {
      { idx = 1, label = "Mk1", consumption_mult = 1.40, neighbour_mult = 1.25, effectivity_mult = 1.25 },
      { idx = 2, label = "Mk2", consumption_mult = 1.75, neighbour_mult = 1.50, effectivity_mult = 1.50 },
      { idx = 3, label = "Mk3", consumption_mult = 2.15, neighbour_mult = 1.75, effectivity_mult = 1.80 }
    }
  },
  ["particle-accelerator"] = {
    proto_type = "assembling-machine",
    tiers = {
      { idx = 1, label = "Mk1", base_effect = { speed = 0.50, productivity = 0.35, consumption = 1.25 } },
      { idx = 2, label = "Mk2", base_effect = { speed = 0.90, productivity = 0.60, consumption = 2.00 } },
      { idx = 3, label = "Mk3", base_effect = { speed = 1.40, productivity = 0.90, consumption = 3.00 } }
    }
  },
  ["radiative-thermal-manifold"] = {
    proto_type = "assembling-machine",
    tiers = {
      { idx = 1, label = "Mk1", energy_usage_mult = 1.50 },
      { idx = 2, label = "Mk2", energy_usage_mult = 2.00 },
      { idx = 3, label = "Mk3", energy_usage_mult = 2.60 }
    }
  },
  ["quantum-stabilizer"] = {
    proto_type = "assembling-machine",
    tiers = {
      { idx = 1, label = "Mk1", base_effect = { speed = 0.30, productivity = 0.25, consumption = -0.20 } },
      { idx = 2, label = "Mk2", base_effect = { speed = 0.55, productivity = 0.45, consumption = -0.35 } },
      { idx = 3, label = "Mk3", base_effect = { speed = 0.85, productivity = 0.70, consumption = -0.50 } }
    }
  },
  ["orbital-research-laboratory"] = {
    proto_type = "lab",
    tiers = {
      { idx = 1, label = "Agent 1",              researching_speed = 2.5, drain = 70, energy_usage = "16MW" },
      { idx = 2, label = "Agent 2",              researching_speed = 4.0, drain = 75, energy_usage = "44MW" },
      { idx = 3, label = "Agent 3 (Supervised)", researching_speed = 5.5, drain = 60, energy_usage = "56MW" },
      { idx = 4, label = "Agent 3 (Autonomous)", researching_speed = 8.0, drain = 50, energy_usage = "50MW" }
    }
  }
}

local controller_clones = {}

for base_name, cfg in pairs(CONTROLLER_CLONE_TIERS) do
  local group = data.raw[cfg.proto_type]
  local base  = group and group[base_name]
  if base then
    base.fast_replaceable_group = base.fast_replaceable_group or base_name

    for _, t in ipairs(cfg.tiers) do
      local clone = table.deepcopy(base)
      clone.name = base_name .. "-aom-" .. t.idx
      clone.hidden = true
      clone.hidden_in_factoriopedia = true
      clone.factoriopedia_alternative = base_name
      clone.fast_replaceable_group = base.fast_replaceable_group
      clone.next_upgrade = nil
      clone.placeable_by = clone.placeable_by or { item = base_name, count = 1 }
      clone.localised_name = { "", { "entity-name." .. base_name }, " (" .. t.label .. ")" }
      clone.localised_description = { "?", { "entity-description." .. base_name }, "" }

      if cfg.proto_type == "fusion-reactor" then
        if clone.max_fluid_usage then
          clone.max_fluid_usage = clone.max_fluid_usage * t.fluid_mult
        end
        if clone.neighbour_bonus then
          clone.neighbour_bonus = clone.neighbour_bonus * t.neighbour_mult
        end
        if clone.burner then
          clone.burner.effectivity = (clone.burner.effectivity or 1) * t.effectivity_mult
        end
        if clone.power_input then
          clone.power_input = scale_energy_string(clone.power_input, t.power_input_mult)
        end
      elseif cfg.proto_type == "reactor" then
        if clone.consumption then
          clone.consumption = scale_energy_string(clone.consumption, t.consumption_mult)
        end
        if clone.neighbour_bonus then
          clone.neighbour_bonus = clone.neighbour_bonus * t.neighbour_mult
        end
        if clone.energy_source and clone.energy_source.type == "burner" then
          clone.energy_source.effectivity = (clone.energy_source.effectivity or 1) * t.effectivity_mult
        end
        if clone.heat_buffer and clone.heat_buffer.max_transfer then
          clone.heat_buffer.max_transfer = scale_energy_string(clone.heat_buffer.max_transfer, t.consumption_mult)
        end
      elseif cfg.proto_type == "assembling-machine" then
        if t.energy_usage_mult and clone.energy_usage then
          clone.energy_usage = scale_energy_string(clone.energy_usage, t.energy_usage_mult)
        end
        if t.base_effect then
          clone.effect_receiver = clone.effect_receiver or {
            uses_module_effects = true,
            uses_beacon_effects = true,
            uses_surface_effects = true
          }
          clone.effect_receiver.base_effect = clone.effect_receiver.base_effect or {}
          for eff_key, eff_val in pairs(t.base_effect) do
            clone.effect_receiver.base_effect[eff_key] = (clone.effect_receiver.base_effect[eff_key] or 0) + eff_val
          end
        end
      elseif cfg.proto_type == "lab" then
        if t.researching_speed then
          clone.researching_speed = t.researching_speed
        end
        if t.drain then
          clone.science_pack_drain_rate_percent = t.drain
        end
        if t.energy_usage then
          clone.energy_usage = t.energy_usage
        end
      end

      table.insert(controller_clones, clone)
    end
  end
end

if #controller_clones > 0 then
  data:extend(controller_clones)
end

-- Secret void-powered Orbital Research Lab clone
local base_lab = data.raw["lab"]["orbital-research-laboratory"]
if base_lab then
  local ai_lab = table.deepcopy(base_lab)
  ai_lab.name = "aom-ai-orbital-lab"
  ai_lab.hidden = true
  ai_lab.hidden_in_factoriopedia = true
  ai_lab.minable = nil
  ai_lab.flags = { "placeable-neutral", "placeable-off-grid", "not-blueprintable", "not-flammable" }
  ai_lab.researching_speed = 8.0
  ai_lab.science_pack_drain_rate_percent = 50
  ai_lab.energy_usage = "50MW"
  ai_lab.heating_energy = "0W"
  ai_lab.energy_source = {
    type = "void",
    emissions_per_minute = { pollution = 0 }
  }
  ai_lab.localised_name = { "entity-name.orbital-research-laboratory" }
  ai_lab.localised_description = { "entity-description.orbital-research-laboratory" }
  data:extend({ ai_lab })
end

-- ===========================================================================
-- 3. DARK OBSIDIAN MAP COLORS FOR NON-FRIEND INDUSTRIAL FORCES (`aom_ai_faction`)
-- Leaves biters (`unit`, `unit-spawner`, `turret`) untouched in bright red.
-- ===========================================================================
local AI_MAP_DARK = { r = 0.06, g = 0.07, b = 0.09 } -- Near-black obsidian (machines)
local AI_MAP_TRIM = { r = 0.18, g = 0.20, b = 0.23 } -- Dark charcoal grey (pipes, chests, roboports)

local DARK_MACHINE_TYPES = {
  "assembling-machine", "furnace", "lab", "mining-drill", "accumulator",
  "reactor", "fusion-reactor", "generator", "fusion-generator", "boiler",
  "solar-panel", "beacon", "radar", "rocket-silo", "electric-energy-interface",
  "simple-entity-with-force", "ammo-turret", "electric-turret", "fluid-turret",
  "artillery-turret"
}

local DARK_TRIM_TYPES = {
  "roboport", "container", "logistic-container", "pipe", "pipe-to-ground",
  "heat-pipe", "storage-tank", "inserter", "transport-belt", "underground-belt",
  "splitter", "electric-pole", "pump", "wall", "gate"
}

for _, t in ipairs(DARK_MACHINE_TYPES) do
  if data.raw[t] then
    for _, proto in pairs(data.raw[t]) do
      proto.enemy_map_color = AI_MAP_DARK
    end
  end
end

for _, t in ipairs(DARK_TRIM_TYPES) do
  if data.raw[t] then
    for _, proto in pairs(data.raw[t]) do
      proto.enemy_map_color = AI_MAP_TRIM
    end
  end
end

-- ===========================================================================
-- 4. MODEST OVERKILL HEADROOM FOR SHIELDABLE BUILDINGS (TIER-3 INTERCEPTION)
-- Gives buildings modest headroom during rocket interception without disabling
-- Factorio's native salvo reservation game-wide (`field-projector-dome-segment`
-- keeps its own higher value in prototypes/entity.lua).
-- ===========================================================================
local SHIELDABLE_BUILDING_TYPES = {
  "assembling-machine",
  "furnace",
  "mining-drill",
  "roboport",
  "electric-pole",
  "logistic-container",
  "container",
  "inserter",
  "pipe",
  "pipe-to-ground",
  "storage-tank",
  "pump",
  "transport-belt",
  "underground-belt",
  "splitter",
  "heat-pipe",
  "accumulator",
  "solar-panel",
  "generator",
  "fusion-reactor",
  "fusion-generator",
  "reactor",
  "beacon",
  "lab",
  "ammo-turret",
  "electric-turret",
  "fluid-turret",
  "artillery-turret",
  "wall",
  "gate",
  "electric-energy-interface"
}

local SHIELDABLE_BUILDING_OVERKILL = 6

for _, cat in ipairs(SHIELDABLE_BUILDING_TYPES) do
  local group = data.raw[cat]
  if type(group) == "table" then
    for name, proto in pairs(group) do
      if proto.max_health and name ~= "field-projector-dome-segment" then
        proto.overkill_fraction = math.max(proto.overkill_fraction or 0, SHIELDABLE_BUILDING_OVERKILL)
      end
    end
  end
end