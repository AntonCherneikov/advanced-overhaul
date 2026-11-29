local Siphoner = require("scripts.siphoner")
local SiphonerEmerge = require("scripts.siphoner-emerge")
local SiphonerLife = require("scripts.siphoner-life")
local SiphonerPerch = require("scripts.siphoner-perch")
local SiphonerDive = require("scripts.siphoner-dive")
local OpenPit = require("scripts.open-pit-mining")

-- ==============================================================================
-- 1. CONSTANTS & MAPPINGS
-- ==============================================================================
local VANILLA_CONDUITS = {
  ["pipe"]           = "frozen-pipe", 
  ["pipe-to-ground"] = "frozen-pipe-to-ground", 
  ["pump"]           = "frozen-pump", 
  ["storage-tank"]   = "frozen-storage-tank"
}

local FROZEN_CONDUITS = {
  ["frozen-pipe"]           = "pipe", 
  ["frozen-pipe-to-ground"] = "pipe-to-ground", 
  ["frozen-pump"]           = "pump", 
  ["frozen-storage-tank"]   = "storage-tank"
}

local CRYO_FLUIDS = {
  ["liquid-nitrogen"]   = true, 
  ["liquid-methane"]    = true, 
  ["liquid-oxygen"]     = true, 
  ["liquid-helium"]     = true, 
  ["superfluid-helium"] = true, 
  ["fluoroketone-cold"] = true, 
  ["liquid-hydrogen"]   = true
}

-- ==============================================================================
-- 2. UTILITY FUNCTIONS
-- ==============================================================================
local function destroy_snowflake(u_id)
  local sprite = storage.frozen_sprites[u_id]
  if sprite then
    if type(sprite) == "userdata" and sprite.valid then
      sprite.destroy()
    elseif type(sprite) == "number" then
      pcall(rendering.destroy, sprite)
    end
    storage.frozen_sprites[u_id] = nil
  end
end

local function is_pipe_heated(pipe)
  if not pipe or not pipe.valid then return false end
  if pipe.temperature and pipe.temperature >= 50 then return true end

  local pos = pipe.position
  local heaters = pipe.surface.find_entities_filtered{
    position = pos, 
    radius = 8.0, 
    type = {"reactor", "heat-pipe"}
  }

  for _, heater in ipairs(heaters) do
    if heater.valid and heater.temperature and heater.temperature >= 50 then
      local dx = heater.position.x - pos.x
      local dy = heater.position.y - pos.y
      local dist = math.sqrt(dx * dx + dy * dy)
      
      local max_range = 2.5
      if heater.name == "nuclear-reactor" then max_range = 7.5
      elseif heater.type == "reactor" then max_range = 4.5
      elseif heater.name == "advanced-heat-pipe" then max_range = 3.0 end
      
      if dist <= max_range then return true end
    end
  end
  return false
end

local function attach_snowflake(entity)
  local u_id = entity.unit_number
  if not u_id then return end
  
  destroy_snowflake(u_id)
  
  local render_obj = rendering.draw_sprite{
    sprite = "custom-frozen-alert-icon", 
    target = entity, 
    surface = entity.surface, 
    target_offset = {0, -0.4}, 
    x_scale = 0.5, 
    y_scale = 0.5, 
    render_layer = "entity-info-icon"
  }
  
  if render_obj then 
    storage.frozen_sprites[u_id] = render_obj 
  end
end

-- ==============================================================================
-- 3. INITIALIZATION & STATE MANAGEMENT
-- ==============================================================================
local function init_storage()
  storage.cryo_chests = storage.cryo_chests or {}
  storage.vanilla_conduits = storage.vanilla_conduits or {}
  storage.frozen_pipes = storage.frozen_pipes or {}
  storage.frozen_sprites = storage.frozen_sprites or {}
  storage.conduit_index = storage.conduit_index or nil
  storage.repair_bays = storage.repair_bays or {}
  storage.bay_cooldowns = storage.bay_cooldowns or {}
  storage.scheduled_pulses = storage.scheduled_pulses or {}
  storage.heat_sources = storage.heat_sources or {}
  storage.thermal_aggro = storage.thermal_aggro or 0
  OpenPit.on_init()

  -- Clear deprecated arrays if they exist
  storage.hub_cooldowns = nil
  storage.cryo_reactors = nil
  storage.cryo_boiloff_tanks = nil
  storage.cryo_tanks = nil

  -- Initialize all Siphoner subsystem storages
  if Siphoner.on_init then Siphoner.on_init() end
  if SiphonerEmerge.on_init then SiphonerEmerge.on_init() end
  if SiphonerLife.on_init then SiphonerLife.on_init() end
  if SiphonerPerch.on_init then SiphonerPerch.on_init() end
  if SiphonerDive.on_init then SiphonerDive.on_init() end
end

script.on_init(init_storage)

script.on_configuration_changed(function()
  init_storage()
  if Siphoner.on_configuration_changed then Siphoner.on_configuration_changed() end
  if SiphonerEmerge.on_configuration_changed then SiphonerEmerge.on_configuration_changed() end
  if SiphonerLife.on_configuration_changed then SiphonerLife.on_configuration_changed() end
  if SiphonerPerch.on_configuration_changed then SiphonerPerch.on_configuration_changed() end
  if SiphonerDive.on_configuration_changed then SiphonerDive.on_configuration_changed() end

  for _, surface in pairs(game.surfaces) do
    for _, entity in pairs(surface.find_entities_filtered{name = {"pipe", "pipe-to-ground", "pump", "storage-tank"}}) do
      storage.vanilla_conduits[entity.unit_number] = entity
    end

    for _, entity in pairs(surface.find_entities_filtered{type = {"reactor", "boiler", "heat-interface"}}) do
      if entity.valid and entity.unit_number then
        storage.heat_sources[entity.unit_number] = entity
      end
    end

    for _, entity in pairs(surface.find_entities_filtered{name = {"frozen-pipe", "frozen-pipe-to-ground", "frozen-pump", "frozen-storage-tank"}}) do
      storage.frozen_pipes[entity.unit_number] = entity
      attach_snowflake(entity)
    end

    for _, entity in pairs(surface.find_entities_filtered{name = {"cryo-chest-warm", "cryo-chest-cold"}}) do
      if entity.valid then
        local interface = surface.find_entity("cryo-chest-fluid-interface", entity.position) 
          or surface.create_entity{name = "cryo-chest-fluid-interface", position = entity.position, force = entity.force}
        storage.cryo_chests[entity.unit_number] = {chest = entity, interface = interface}
      end
    end

    for _, entity in pairs(surface.find_entities_filtered{name = "spaceship-repair-bay"}) do
      storage.repair_bays[entity.unit_number] = entity
    end
  end
end)

-- ==============================================================================
-- 4. ENTITY EVENTS (BUILD & DESTROY)
-- ==============================================================================
local build_events = {
  defines.events.on_built_entity, 
  defines.events.on_robot_built_entity, 
  defines.events.script_raised_built, 
  defines.events.script_raised_revive, 
  defines.events.on_space_platform_built_entity
}

local HEAT_SOURCE_TYPES = {
  ["reactor"] = true,
  -- ["heat-pipe"] = true,
  ["boiler"] = true,
  ["heat-interface"] = true
}

script.on_event(build_events, function(event)
  local entity = event.entity or event.created_entity or event.destination
  if not entity or not entity.valid then return end

  if OpenPit.on_built_entity(event) then return end

  local name = entity.name
  if name == "heating-tower" or name == "advanced-heating-tower" then
    entity.temperature = 80
  end

  local u_id = entity.unit_number
  if not u_id then return end

  if HEAT_SOURCE_TYPES[entity.type] then
    storage.heat_sources[u_id] = entity
  end

  if VANILLA_CONDUITS[name] then
    storage.vanilla_conduits[u_id] = entity
  elseif FROZEN_CONDUITS[name] then
    storage.frozen_pipes[u_id] = entity
    attach_snowflake(entity)
  elseif name == "cryo-chest-warm" or name == "cryo-chest-cold" then
    local interface = entity.surface.create_entity{
      name = "cryo-chest-fluid-interface", 
      position = entity.position, 
      force = entity.force
    }
    storage.cryo_chests[u_id] = {chest = entity, interface = interface}
  elseif name == "spaceship-repair-bay" then
    storage.repair_bays[u_id] = entity
  end
end)

local destroy_events = {
  defines.events.on_player_mined_entity, 
  defines.events.on_robot_mined_entity, 
  defines.events.on_entity_died, 
  defines.events.script_raised_destroy, 
  defines.events.on_space_platform_mined_entity
}

script.on_event(destroy_events, function(event)
  if event.name == defines.events.on_entity_died
     and SiphonerPerch.events
     and SiphonerPerch.events[defines.events.on_entity_died] then
    SiphonerPerch.events[defines.events.on_entity_died](event)
  end

  local entity = event.entity
  if not entity or not entity.valid then return end
  
  local u_id = entity.unit_number
  if not u_id then return end

  if storage.heat_sources and storage.heat_sources[u_id] then
    storage.heat_sources[u_id] = nil
  end
 
  if storage.vanilla_conduits[u_id] then
    storage.vanilla_conduits[u_id] = nil
  elseif storage.frozen_pipes[u_id] then
    storage.frozen_pipes[u_id] = nil
    destroy_snowflake(u_id)
  elseif storage.cryo_chests[u_id] then
    if storage.cryo_chests[u_id].interface and storage.cryo_chests[u_id].interface.valid then 
      storage.cryo_chests[u_id].interface.destroy() 
    end
    storage.cryo_chests[u_id] = nil
  elseif storage.repair_bays[u_id] then
    storage.repair_bays[u_id] = nil
    storage.bay_cooldowns[u_id] = nil
  end
end)

script.on_event(defines.events.on_player_selected_area, OpenPit.on_player_selected_area)
script.on_event(defines.events.on_player_alt_selected_area, OpenPit.on_player_alt_selected_area)

-- ==============================================================================
-- 5. CRYOGENIC FREEZE & THAW LOOPS
-- ==============================================================================
script.on_nth_tick(2, function()
  local key = storage.conduit_index
  local conduits = storage.vanilla_conduits

  for i = 1, 100 do
    local k, entity = next(conduits, key)
    if not k then key = nil break end
    key = k

    if entity.valid then
      for fname, amount in pairs(entity.get_fluid_contents()) do
        if CRYO_FLUIDS[fname] and amount > 0 then
          if not is_pipe_heated(entity) and math.random() < 0.20 then
            local frozen_name = VANILLA_CONDUITS[entity.name]
            local pos, dir, f, surf = entity.position, entity.direction, entity.force, entity.surface
            
            entity.destroy()
            local new_ent = surf.create_entity{name = frozen_name, position = pos, direction = dir, force = f}
            
            if new_ent then
              storage.frozen_pipes[new_ent.unit_number] = new_ent
              attach_snowflake(new_ent)
              conduits[k] = nil
            end
          end
          break 
        end
      end
    else
      conduits[k] = nil
    end
  end
  storage.conduit_index = key
end)

script.on_nth_tick(60, function()
  local to_remove_pipes = {}
  for u_id, entity in pairs(storage.frozen_pipes) do
    if entity.valid then
      if is_pipe_heated(entity) then
        local vanilla_name = FROZEN_CONDUITS[entity.name]
        local pos, dir, f, surf = entity.position, entity.direction, entity.force, entity.surface
        
        destroy_snowflake(u_id)
        entity.destroy()
        
        local new_ent = surf.create_entity{name = vanilla_name, position = pos, direction = dir, force = f}
        if new_ent then
          storage.vanilla_conduits[new_ent.unit_number] = new_ent
          to_remove_pipes[#to_remove_pipes + 1] = u_id
        end
      end
    else
      destroy_snowflake(u_id)
      to_remove_pipes[#to_remove_pipes + 1] = u_id
    end
  end
  for _, id in ipairs(to_remove_pipes) do storage.frozen_pipes[id] = nil end

  local replacements = {}
  local to_remove_chests = {}
  local current_tick = game.tick
  
  for u_id, pair in pairs(storage.cryo_chests) do
    local chest, interface = pair.chest, pair.interface
    if not chest or not chest.valid or not interface or not interface.valid then
      if interface and interface.valid then interface.destroy() end
      to_remove_chests[#to_remove_chests + 1] = u_id
    else
      if (interface.get_fluid_contents()["liquid-nitrogen"] or 0) >= 0.5 then
        interface.remove_fluid(1, 0.5)
        local active_chest = chest
        if chest.name == "cryo-chest-warm" then
          local new_chest = chest.surface.create_entity{
            name = "cryo-chest-cold", 
            position = chest.position, 
            force = chest.force, 
            fast_replace = true, 
            spill = false, 
            create_build_effect_smoke = false
          }
          if new_chest then 
            replacements[#replacements + 1] = {old_id = u_id, new_id = new_chest.unit_number, chest = new_chest, interface = interface}
            active_chest = new_chest
          end
        end

        -- Halt spoilage on every spoilable item inside the cooled chest
        if active_chest and active_chest.valid then
          local inv = active_chest.get_inventory(defines.inventory.chest)
          if inv and inv.valid then
            for i = 1, #inv do
              local stack = inv[i]
              if stack.valid_for_read and stack.spoil_tick and stack.spoil_tick > 0 then
                local max_spoil_tick = current_tick + stack.prototype.get_spoil_ticks(stack.quality)
                stack.spoil_tick = math.min(stack.spoil_tick + 60, max_spoil_tick)
              end
            end
          end
        end
      elseif chest.name == "cryo-chest-cold" then
        local new_chest = chest.surface.create_entity{
          name = "cryo-chest-warm", 
          position = chest.position, 
          force = chest.force, 
          fast_replace = true, 
          spill = false, 
          create_build_effect_smoke = false
        }
        if new_chest then 
          replacements[#replacements + 1] = {old_id = u_id, new_id = new_chest.unit_number, chest = new_chest, interface = interface} 
        end
      end
    end
  end
  
  for _, old_id in ipairs(to_remove_chests) do storage.cryo_chests[old_id] = nil end
  for _, rep in ipairs(replacements) do
    storage.cryo_chests[rep.old_id] = nil
    storage.cryo_chests[rep.new_id] = {chest = rep.chest, interface = rep.interface}
  end
end)

-- ==============================================================================
-- 6. SPACESHIP REPAIR BAY & SIPHONER TICK LOGIC
-- ==============================================================================
script.on_event(defines.events.on_tick, function(event)
  OpenPit.on_tick(event)
  if Siphoner.events and Siphoner.events[defines.events.on_tick] then
    Siphoner.events[defines.events.on_tick](event)
  end
  
  if SiphonerEmerge.events and SiphonerEmerge.events[defines.events.on_tick] then
    SiphonerEmerge.events[defines.events.on_tick](event)
  end
  
  if SiphonerPerch.events and SiphonerPerch.events[defines.events.on_tick] then
    SiphonerPerch.events[defines.events.on_tick](event)
  end

  if SiphonerDive.events and SiphonerDive.events[defines.events.on_tick] then
    SiphonerDive.events[defines.events.on_tick](event)
  end

  if not storage.scheduled_pulses then return end
  for i = #storage.scheduled_pulses, 1, -1 do
    local pulse = storage.scheduled_pulses[i]
    if event.tick >= pulse.execute_tick then
      if pulse.bay and pulse.bay.valid and pulse.target and pulse.target.valid then
        rendering.draw_light({
          sprite = "utility/light_medium", 
          color = {r = 0.2, g = 1.0, b = 0.2}, 
          intensity = pulse.intensity, 
          size = pulse.size, 
          target = pulse.bay, 
          target_offset = {0, -1.0}, 
          surface = pulse.bay.surface, 
          time_to_live = 5
        })
        rendering.draw_light({
          sprite = "utility/light_medium", 
          color = {r = 0.2, g = 1.0, b = 0.2}, 
          intensity = pulse.intensity * 0.7, 
          size = pulse.size * 0.5, 
          target = pulse.target, 
          surface = pulse.bay.surface, 
          time_to_live = 5
        })
      end
      table.remove(storage.scheduled_pulses, i)
    end
  end
end)

script.on_nth_tick(30, function(event)
  if SiphonerLife.on_nth_tick and SiphonerLife.on_nth_tick[30] then
    SiphonerLife.on_nth_tick[30](event)
  end

  if not storage.repair_bays then return end
  local played_sound = false
  
  for unit_number, bay in pairs(storage.repair_bays) do
    if not bay.valid then
      storage.repair_bays[unit_number] = nil
    elseif event.tick >= (storage.bay_cooldowns[unit_number] or 0) then
      local inv = bay.get_inventory(defines.inventory.roboport_material)
      if inv and inv.get_item_count("repair-pack") > 0 then
        local targets = bay.surface.find_entities_filtered({position = bay.position, radius = 8, force = bay.force})
        for _, target in pairs(targets) do
          if target.valid and target.health and target.health < target.max_health then
            local heal_applied = math.min(400, target.max_health - target.health)
            target.health = target.health + heal_applied
            
            rendering.draw_text({
              text = "+" .. math.floor(heal_applied), 
              surface = bay.surface, 
              target = target, 
              target_offset = {0, -0.5}, 
              color = {r = 0.2, g = 1.0, b = 0.2}, 
              scale = 1.2, 
              time_to_live = 60, 
              alignment = "center"
            })
            
            for _, start_tick in pairs({event.tick, event.tick + 30}) do
              table.insert(storage.scheduled_pulses, {execute_tick = start_tick, bay = bay, target = target, intensity = 0.8, size = 12})
              table.insert(storage.scheduled_pulses, {execute_tick = start_tick + 5, bay = bay, target = target, intensity = 0.5, size = 10})
              table.insert(storage.scheduled_pulses, {execute_tick = start_tick + 10, bay = bay, target = target, intensity = 0.2, size = 8})
            end
            
            inv.remove({name = "repair-pack", count = 1})
            storage.bay_cooldowns[unit_number] = event.tick + 90
            
            if not played_sound then
              bay.surface.play_sound({path = "spaceship-repair-beam-sound", position = bay.position, volume_modifier = 1.0})
              played_sound = true
            end
            break 
          end
        end
      end
    end
  end
end)

script.on_nth_tick(120, function(event)
  if not storage.repair_bays then return end
  
  for unit_number, bay in pairs(storage.repair_bays) do
    if not bay.valid then
      storage.repair_bays[unit_number] = nil
    else
      local inv = bay.get_inventory(defines.inventory.roboport_material)
      if inv and inv.valid and inv.get_item_count("nano-pulse-repair-pack") > 0 then
        local force = bay.force
        local damage_threshold = 1000
        local max_targets = 50
        
        if force.technologies["nano-pulse-efficiency-2"] and force.technologies["nano-pulse-efficiency-2"].researched then
          damage_threshold = 100
          max_targets = 200
        elseif force.technologies["nano-pulse-efficiency-1"] and force.technologies["nano-pulse-efficiency-1"].researched then
          damage_threshold = 500
          max_targets = 100
        end
        
        local area = {{bay.position.x - 12, bay.position.y - 12}, {bay.position.x + 12, bay.position.y + 12}}
        local all_entities = bay.surface.find_entities_filtered({area = area, force = force})
        local damaged_entities = {}
        local total_missing_health = 0
        
        for _, entity in pairs(all_entities) do
          if entity.valid and entity.health and entity.health < entity.max_health then
            total_missing_health = total_missing_health + (entity.max_health - entity.health)
            table.insert(damaged_entities, entity)
          end
        end
        
        if total_missing_health >= damage_threshold then
          inv.remove({name = "nano-pulse-repair-pack", count = 1})
          
          local targets_healed = 0
          for _, entity in pairs(damaged_entities) do
            if targets_healed >= max_targets then break end
            
            local heal_amount = math.min(100, entity.max_health - entity.health)
            entity.health = entity.health + heal_amount
            
            rendering.draw_text({
              text = "+" .. math.floor(heal_amount), 
              surface = bay.surface, 
              target = entity, 
              target_offset = {0, -0.5 - (math.random() * 0.5)}, 
              color = {r = 0.2, g = 1.0, b = 0.2}, 
              time_to_live = 60, 
              alignment = "center"
            })
            targets_healed = targets_healed + 1
          end
          
          bay.surface.create_entity({name = "spaceship-repair-pulse-bay", position = bay.position})
          bay.surface.play_sound({path = "spaceship-repair-beam-sound", position = bay.position, volume_modifier = 1.0})
        end
      end
    end
  end
end)

-- ==============================================================================
-- 7. SIPHONER EVENT HOOKS
-- ==============================================================================
script.on_event(
  defines.events.on_script_trigger_effect,
  Siphoner.events[defines.events.on_script_trigger_effect]
)

script.on_event(defines.events.on_entity_damaged, function(event)
  if Siphoner.events and Siphoner.events[defines.events.on_entity_damaged] then
    Siphoner.events[defines.events.on_entity_damaged](event)
  end
  if SiphonerLife.events and SiphonerLife.events[defines.events.on_entity_damaged] then
    SiphonerLife.events[defines.events.on_entity_damaged](event)
  end
end)

script.on_event(
  defines.events.on_marked_for_deconstruction,
  SiphonerPerch.events[defines.events.on_marked_for_deconstruction]
)

script.on_event(defines.events.on_object_destroyed, function(event)
  if Siphoner.events and Siphoner.events[defines.events.on_object_destroyed] then
    Siphoner.events[defines.events.on_object_destroyed](event)
  end
  if SiphonerPerch.events and SiphonerPerch.events[defines.events.on_object_destroyed] then
    SiphonerPerch.events[defines.events.on_object_destroyed](event)
  end
  if SiphonerLife.events and SiphonerLife.events[defines.events.on_object_destroyed] then
    SiphonerLife.events[defines.events.on_object_destroyed](event)
  end
end)

if SiphonerEmerge.on_emerged and SiphonerLife.events[SiphonerEmerge.on_emerged] then
  script.on_event(SiphonerEmerge.on_emerged, SiphonerLife.events[SiphonerEmerge.on_emerged])
end
if SiphonerPerch.on_left and SiphonerLife.events[SiphonerPerch.on_left] then
  script.on_event(SiphonerPerch.on_left, SiphonerLife.events[SiphonerPerch.on_left])
end
if SiphonerPerch.on_gave_up and SiphonerLife.events[SiphonerPerch.on_gave_up] then
  script.on_event(SiphonerPerch.on_gave_up, SiphonerLife.events[SiphonerPerch.on_gave_up])
end
if Siphoner.on_calmed and SiphonerLife.events[Siphoner.on_calmed] then
  script.on_event(Siphoner.on_calmed, SiphonerLife.events[Siphoner.on_calmed])
end
if SiphonerDive.on_failed and SiphonerLife.events[SiphonerDive.on_failed] then
  script.on_event(SiphonerDive.on_failed, SiphonerLife.events[SiphonerDive.on_failed])
end

-- ==============================================================================
-- 8. THERMAL FOOTPRINT & SIPHONER SWARM TRIGGER
-- ==============================================================================
local THERMAL_CHECK_INTERVAL = 300       -- Check every 5 seconds (300 ticks)
local THERMAL_AGGRO_THRESHOLD = 2500000  -- Raised 6x (tune up/down as desired)
local SWARM_MIN_COOLDOWN = 8 * 60 * 60   -- Minimum 8 minutes (28,800 ticks) between swarms

local IGNORED_HEAT_ENTITIES = {
  ["cryo-pipe"] = true,
  ["aicst-heat-interface"] = true,
  ["hydrothermal-vent-heater"] = true
}

local function trigger_siphoner_swarm(surface, heated_positions)
  if not surface or not surface.valid then return false end

  local aggro_factor = math.floor((storage.thermal_aggro or 0) / 100000)
  local structure_factor = math.floor(#heated_positions / 15)
  local target_count = math.min(100, math.max(40, math.random(40, 80) + aggro_factor + structure_factor))

  if SiphonerLife and SiphonerLife.spawn and SiphonerLife.spawn(surface, heated_positions, target_count) then
    storage.last_thermal_swarm_tick = game.tick
    if storage.siphoner_life then
      storage.siphoner_life.last = game.tick
    end
    return true
  end

  return false
end

script.on_nth_tick(THERMAL_CHECK_INTERVAL, function(event)
  if not storage.heat_sources then return end

  if not storage.heat_sources_pruned then
    for u_id, entity in pairs(storage.heat_sources) do
      if not entity.valid or entity.type == "heat-pipe" then
        storage.heat_sources[u_id] = nil
      end
    end
    storage.heat_sources_pruned = true
  end

  local last_swarm = storage.last_thermal_swarm_tick or 0
  if event.tick < last_swarm + SWARM_MIN_COOLDOWN then
    return
  end

  local total_excess_heat = 0
  local heated_positions = {}
  local target_surface = nil

  for u_id, entity in pairs(storage.heat_sources) do
    if entity.valid and not IGNORED_HEAT_ENTITIES[entity.name] then
      if entity.surface.name == "aquilo" then
        local temp = entity.temperature or 15
        if temp > 15 then
          local multiplier = (entity.type == "reactor") and 5.0 or 0.025
          total_excess_heat = total_excess_heat + ((temp - 15) * multiplier)

          if temp >= 50 then
            heated_positions[#heated_positions + 1] = entity.position
            target_surface = entity.surface
          end
        end
      end
    else
      storage.heat_sources[u_id] = nil
    end
  end

  storage.thermal_aggro = (storage.thermal_aggro or 0) + total_excess_heat

  if storage.thermal_aggro >= THERMAL_AGGRO_THRESHOLD and target_surface then
    if trigger_siphoner_swarm(target_surface, heated_positions) then
      storage.thermal_aggro = 0
    end
  end
end)

-- ==============================================================================
-- ANTIMATTER RAILGUN MICRO-BARRAGE (Ship-Safe Rolling Purple Ripple)
-- ==============================================================================
script.on_event(defines.events.on_script_trigger_effect, function(event)
  if event.effect_id ~= "antimatter-railgun-barrage" then return end

  -- Throttle to max 2 barrages per tick in case a single beam pierces a stack of asteroids
  if storage.am_railgun_tick == event.tick then
    storage.am_railgun_count = (storage.am_railgun_count or 0) + 1
    if storage.am_railgun_count > 2 then return end
  else
    storage.am_railgun_tick = event.tick
    storage.am_railgun_count = 1
  end

  local surface = game.surfaces[event.surface_index]
  if not surface then return end

  local origin = event.target_position
    or (event.target_entity and event.target_entity.valid and event.target_entity.position)
  if not origin then return end

  if not prototypes.entity["antimatter-railgun-micronuke-projectile"] then return end

  local source_entity = (event.source_entity and event.source_entity.valid) and event.source_entity or nil
  local force = source_entity and source_entity.force or "player"

  local count = math.random(3, 6)
  local base_radius = 16
  local swath_angle = math.random() * 2 * math.pi
  local stretch_x = 0.85 + math.random() * 0.30
  local stretch_y = 0.65 + math.random() * 0.30
  local cos_s, sin_s = math.cos(swath_angle), math.sin(swath_angle)

  for _ = 1, count do
    local angle = math.random() * 2 * math.pi
    local dist = 4 + math.sqrt(math.random()) * (base_radius - 4)

    local local_x = math.cos(angle) * dist * stretch_x
    local local_y = math.sin(angle) * dist * stretch_y

    local target_pos = {
      x = origin.x + (local_x * cos_s - local_y * sin_s),
      y = origin.y + (local_x * sin_s + local_y * cos_s)
    }

    surface.create_entity({
      name = "antimatter-railgun-micronuke-projectile",
      position = origin,
      force = force,
      source = source_entity,
      target = target_pos,
      speed = 0.70 + math.random() * 0.60
    })
  end
end)