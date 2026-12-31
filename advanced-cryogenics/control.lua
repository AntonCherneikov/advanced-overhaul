local Siphoner = require("scripts.siphoner")
local SiphonerEmerge = require("scripts.siphoner-emerge")
local SiphonerLife = require("scripts.siphoner-life")
local SiphonerPerch = require("scripts.siphoner-perch")
local SiphonerDive = require("scripts.siphoner-dive")
local OpenPit = require("scripts.open-pit-mining")
local SiphonerVariants = require("__advanced-cryogenics__.prototypes.siphoner-variants")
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

local ALL_CONDUIT_NAMES = {
  "pipe", "pipe-to-ground", "pump", "storage-tank",
  "frozen-pipe", "frozen-pipe-to-ground", "frozen-pump", "frozen-storage-tank"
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

local HEAT_SOURCE_TYPES = {
  ["reactor"]        = true,
  ["boiler"]         = true,
  ["heat-interface"] = true
}

local HEATER_CACHE_TYPES = {
  ["reactor"]   = true,
  ["heat-pipe"] = true
}

-- ==============================================================================
-- 2. UTILITY FUNCTIONS & HEAT-ZONE CACHE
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

local function get_heater_range(heater)
  local name = heater.name
  if name == "nuclear-reactor" then return 7.5 end
  if heater.type == "reactor" then return 4.5 end
  if name == "advanced-heat-pipe" then return 3.0 end
  return 2.5
end

-- Invalidates cached heater lists for conduits within range of a built/removed heater
local function invalidate_pipe_heat_cache(heater)
  local cache = storage.pipe_heaters
  if not cache or next(cache) == nil then return end

  local radius = get_heater_range(heater) + 0.5
  local conduits = heater.surface.find_entities_filtered{
    position = heater.position,
    radius = radius,
    name = ALL_CONDUIT_NAMES
  }

  for i = 1, #conduits do
    local u_id = conduits[i].unit_number
    if u_id then
      cache[u_id] = nil
    end
  end
end

-- Uses lazy per-pipe heater cache; only runs find_entities_filtered on cache miss
local function is_pipe_heated(pipe)
  if not pipe or not pipe.valid then return false end
  if pipe.temperature and pipe.temperature >= 50 then return true end

  local u_id = pipe.unit_number
  if not u_id then return false end

  local cache = storage.pipe_heaters
  local cached = cache[u_id]

  if cached == nil then
    local pos = pipe.position
    local px, py = pos.x, pos.y
    local heaters = pipe.surface.find_entities_filtered{
      position = pos,
      radius = 8.0,
      type = {"reactor", "heat-pipe"}
    }

    local nearby = nil
    for i = 1, #heaters do
      local heater = heaters[i]
      if heater.valid then
        local hpos = heater.position
        local dx = hpos.x - px
        local dy = hpos.y - py
        local max_range = get_heater_range(heater)
        if (dx * dx + dy * dy) <= (max_range * max_range) then
          if not nearby then nearby = {} end
          nearby[#nearby + 1] = heater
        end
      end
    end

    cached = nearby or false
    cache[u_id] = cached
  end

  if cached == false then return false end

  for i = #cached, 1, -1 do
    local heater = cached[i]
    if heater.valid then
      if heater.temperature and heater.temperature >= 50 then
        return true
      end
    else
      table.remove(cached, i)
    end
  end

  if #cached == 0 then
    cache[u_id] = false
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
-- 3. DYNAMIC ON_TICK & ON_NTH_TICK MANAGEMENT
-- ==============================================================================
local on_tick_registered = false
local on_tick_handler

-- Fallback inspector for submodule storage tables that do not expose has_active_jobs()
local function table_has_active_work(tbl)
  if type(tbl) ~= "table" then return false end
  for k, v in pairs(tbl) do
    if type(k) == "number" then
      return true
    elseif type(v) == "table" and next(v) ~= nil then
      return true
    end
  end
  return false
end

local function has_active_tick_jobs()
  if storage.scheduled_pulses and #storage.scheduled_pulses > 0 then
    return true
  end

  -- Prefer explicit submodule hooks if present; fall back to storage inspection
  if OpenPit.has_active_jobs then
    if OpenPit.has_active_jobs() then return true end
  elseif table_has_active_work(storage.open_pit) or table_has_active_work(storage.open_pits) then
    return true
  end

  if Siphoner.has_active_jobs then
    if Siphoner.has_active_jobs() then return true end
  elseif table_has_active_work(storage.siphoner) then
    return true
  end

  if SiphonerEmerge.has_active_jobs then
    if SiphonerEmerge.has_active_jobs() then return true end
  elseif table_has_active_work(storage.siphoner_emerge) then
    return true
  end

  if SiphonerPerch.has_active_jobs then
    if SiphonerPerch.has_active_jobs() then return true end
  elseif table_has_active_work(storage.siphoner_perch) then
    return true
  end

  if SiphonerDive.has_active_jobs then
    if SiphonerDive.has_active_jobs() then return true end
  elseif table_has_active_work(storage.siphoner_dive) then
    return true
  end

  return false
end

local function update_on_tick_registration(force_enable)
  local should_run = force_enable or has_active_tick_jobs()
  if should_run and not on_tick_registered then
    script.on_event(defines.events.on_tick, on_tick_handler)
    on_tick_registered = true
  elseif not should_run and on_tick_registered then
    script.on_event(defines.events.on_tick, nil)
    on_tick_registered = false
  end
end

local conduit_tick_registered = false
local on_conduit_nth_tick

local function sync_conduit_tick()
  local has_conduits = storage.vanilla_conduits ~= nil and next(storage.vanilla_conduits) ~= nil
  if has_conduits and not conduit_tick_registered then
    script.on_nth_tick(2, on_conduit_nth_tick)
    conduit_tick_registered = true
  elseif not has_conduits and conduit_tick_registered then
    script.on_nth_tick(2, nil)
    conduit_tick_registered = false
  end
end

-- ==============================================================================
-- 4. INITIALIZATION & STATE MANAGEMENT
-- ==============================================================================
local function init_storage()
  storage.cryo_chests = storage.cryo_chests or {}
  storage.vanilla_conduits = storage.vanilla_conduits or {}
  storage.frozen_pipes = storage.frozen_pipes or {}
  storage.frozen_sprites = storage.frozen_sprites or {}
  storage.pipe_heaters = storage.pipe_heaters or {}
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

script.on_init(function()
  init_storage()
  update_on_tick_registration()
  sync_conduit_tick()
end)

script.on_load(function()
  -- Read-only: restore dynamic handlers if active when saved
  update_on_tick_registration()
  sync_conduit_tick()
end)

script.on_configuration_changed(function()
  init_storage()
  storage.pipe_heaters = {} -- Rebuild lazily if heater ranges/entities changed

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

  update_on_tick_registration()
  sync_conduit_tick()
end)

-- ==============================================================================
-- 5. ENTITY EVENTS (BUILD & DESTROY WITH C++ FILTERS)
-- ==============================================================================
local build_events = {
  defines.events.on_built_entity,
  defines.events.on_robot_built_entity,
  defines.events.script_raised_built,
  defines.events.script_raised_revive,
  defines.events.on_space_platform_built_entity
}

local BUILD_EVENT_FILTERS = {
  {filter = "name", name = "pipe"},
  {filter = "name", name = "pipe-to-ground"},
  {filter = "name", name = "pump"},
  {filter = "name", name = "storage-tank"},
  {filter = "name", name = "frozen-pipe"},
  {filter = "name", name = "frozen-pipe-to-ground"},
  {filter = "name", name = "frozen-pump"},
  {filter = "name", name = "frozen-storage-tank"},
  {filter = "name", name = "cryo-chest-warm"},
  {filter = "name", name = "cryo-chest-cold"},
  {filter = "name", name = "spaceship-repair-bay"},
  {filter = "type", type = "reactor"},
  {filter = "type", type = "heat-pipe"},
  {filter = "type", type = "boiler"},
  {filter = "type", type = "heat-interface"},
  {filter = "type", type = "mining-drill"} -- OpenPit placement support
}

if OpenPit.build_filters then
  for _, f in ipairs(OpenPit.build_filters) do
    BUILD_EVENT_FILTERS[#BUILD_EVENT_FILTERS + 1] = f
  end
end

local function on_entity_built(event)
  local entity = event.entity or event.created_entity or event.destination
  if not entity or not entity.valid then return end

  if OpenPit.on_built_entity(event) then
    update_on_tick_registration(true)
    return
  end

  local name = entity.name
  local etype = entity.type

  if name == "heating-tower" or name == "advanced-heating-tower" then
    entity.temperature = 80
  end

  if HEATER_CACHE_TYPES[etype] then
    invalidate_pipe_heat_cache(entity)
  end

  local u_id = entity.unit_number
  if not u_id then return end

  if HEAT_SOURCE_TYPES[etype] then
    storage.heat_sources[u_id] = entity
  end

  if VANILLA_CONDUITS[name] then
    storage.vanilla_conduits[u_id] = entity
    sync_conduit_tick()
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
end

for _, ev in ipairs(build_events) do
  script.on_event(ev, on_entity_built, BUILD_EVENT_FILTERS)
end

local destroy_events = {
  defines.events.on_player_mined_entity,
  defines.events.on_robot_mined_entity,
  defines.events.on_entity_died,
  defines.events.script_raised_destroy,
  defines.events.on_space_platform_mined_entity
}

local DESTROY_EVENT_FILTERS = {
  {filter = "name", name = "pipe"},
  {filter = "name", name = "pipe-to-ground"},
  {filter = "name", name = "pump"},
  {filter = "name", name = "storage-tank"},
  {filter = "name", name = "frozen-pipe"},
  {filter = "name", name = "frozen-pipe-to-ground"},
  {filter = "name", name = "frozen-pump"},
  {filter = "name", name = "frozen-storage-tank"},
  {filter = "name", name = "cryo-chest-warm"},
  {filter = "name", name = "cryo-chest-cold"},
  {filter = "name", name = "spaceship-repair-bay"},
  {filter = "type", type = "reactor"},
  {filter = "type", type = "heat-pipe"},
  {filter = "type", type = "boiler"},
  {filter = "type", type = "heat-interface"}
}

-- on_entity_died also includes units for SiphonerPerch death handling
local DIED_EVENT_FILTERS = {
  {filter = "type", type = "unit"}
}
for _, f in ipairs(DESTROY_EVENT_FILTERS) do
  DIED_EVENT_FILTERS[#DIED_EVENT_FILTERS + 1] = f
end

local function on_entity_destroyed(event)
  if event.name == defines.events.on_entity_died
     and SiphonerPerch.events
     and SiphonerPerch.events[defines.events.on_entity_died] then
    SiphonerPerch.events[defines.events.on_entity_died](event)
    update_on_tick_registration(true)
  end

  local entity = event.entity
  if not entity or not entity.valid then return end

  if HEATER_CACHE_TYPES[entity.type] then
    invalidate_pipe_heat_cache(entity)
  end

  local u_id = entity.unit_number
  if not u_id then return end

  if storage.heat_sources and storage.heat_sources[u_id] then
    storage.heat_sources[u_id] = nil
  end

  if storage.pipe_heaters then
    storage.pipe_heaters[u_id] = nil
  end

  if storage.vanilla_conduits[u_id] then
    storage.vanilla_conduits[u_id] = nil
    if storage.conduit_index == u_id then
      storage.conduit_index = nil
    end
    sync_conduit_tick()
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
end

for _, ev in ipairs(destroy_events) do
  local filters = (ev == defines.events.on_entity_died) and DIED_EVENT_FILTERS or DESTROY_EVENT_FILTERS
  script.on_event(ev, on_entity_destroyed, filters)
end

script.on_event(defines.events.on_player_selected_area, function(event)
  OpenPit.on_player_selected_area(event)
  update_on_tick_registration(true)
end)

script.on_event(defines.events.on_player_alt_selected_area, function(event)
  OpenPit.on_player_alt_selected_area(event)
  update_on_tick_registration(true)
end)

-- ==============================================================================
-- 6. CRYOGENIC FREEZE & THAW LOOPS
-- ==============================================================================
on_conduit_nth_tick = function()
  local conduits = storage.vanilla_conduits
  if not conduits or next(conduits) == nil then
    storage.conduit_index = nil
    sync_conduit_tick()
    return
  end

  local key = storage.conduit_index

  -- Guard against a stale key if that conduit was destroyed between ticks
  if key ~= nil and conduits[key] == nil then
    key = nil
  end

  local pruned = false

  for _ = 1, 100 do
    local k, entity = next(conduits, key)
    if not k then
      key = nil
      break
    end

    if entity.valid then
      -- Fast-path: skip empty conduits without allocating a fluid table
      if entity.get_fluid_count() > 0 then
        local fluid = entity.get_fluid(1)
        if fluid and fluid.amount > 0 and CRYO_FLUIDS[fluid.name] then
          if not is_pipe_heated(entity) and math.random() < 0.20 then
            local frozen_name = VANILLA_CONDUITS[entity.name]
            local pos, dir, f, surf = entity.position, entity.direction, entity.force, entity.surface

            entity.destroy()
            local new_ent = surf.create_entity{name = frozen_name, position = pos, direction = dir, force = f}

            if new_ent then
              storage.frozen_pipes[new_ent.unit_number] = new_ent
              attach_snowflake(new_ent)
            end
            conduits[k] = nil
            storage.pipe_heaters[k] = nil
            pruned = true
          else
            key = k
          end
        else
          key = k
        end
      else
        key = k
      end
    else
      conduits[k] = nil
      storage.pipe_heaters[k] = nil
      pruned = true
    end
  end

  storage.conduit_index = key

  if pruned then
    sync_conduit_tick()
  end
end

script.on_nth_tick(60, function()
  local to_remove_pipes = {}
  local thawed_any = false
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
          storage.pipe_heaters[u_id] = nil
          to_remove_pipes[#to_remove_pipes + 1] = u_id
          thawed_any = true
        end
      end
    else
      destroy_snowflake(u_id)
      storage.pipe_heaters[u_id] = nil
      to_remove_pipes[#to_remove_pipes + 1] = u_id
    end
  end
  for _, id in ipairs(to_remove_pipes) do storage.frozen_pipes[id] = nil end
  if thawed_any then sync_conduit_tick() end

  local replacements = {}
  local to_remove_chests = {}
  local current_tick = game.tick

  for u_id, pair in pairs(storage.cryo_chests) do
    local chest, interface = pair.chest, pair.interface
    if not chest or not chest.valid or not interface or not interface.valid then
      if interface and interface.valid then interface.destroy() end
      to_remove_chests[#to_remove_chests + 1] = u_id
    else
      -- Fast-path: avoid get_fluid_contents() table allocation
      if interface.get_fluid_count("liquid-nitrogen") >= 0.5 then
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
-- 7. SPACESHIP REPAIR BAY & SIPHONER TICK LOGIC
-- ==============================================================================
on_tick_handler = function(event)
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

  local pulses = storage.scheduled_pulses
  if pulses and #pulses > 0 then
    for i = #pulses, 1, -1 do
      local pulse = pulses[i]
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
        table.remove(pulses, i)
      end
    end
  end

  -- Sleep when no jobs remain
  if not has_active_tick_jobs() then
    update_on_tick_registration(false)
  end
end

script.on_nth_tick(30, function(event)
  if SiphonerLife.on_nth_tick and SiphonerLife.on_nth_tick[30] then
    SiphonerLife.on_nth_tick[30](event)
    update_on_tick_registration()
  end

  if not storage.repair_bays then return end
  local played_sound = false
  local queued_pulse = false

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
            queued_pulse = true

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

  if queued_pulse then
    update_on_tick_registration(true)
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
              scale = 1.2,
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
-- 8. SIPHONER EVENT HOOKS & ANTIMATTER RAILGUN MICRO-BARRAGE
-- ==============================================================================
local function handle_antimatter_railgun_barrage(event)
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
end

-- Unified handler so Siphoner and Antimatter Railgun do not overwrite each other
script.on_event(defines.events.on_script_trigger_effect, function(event)
  if event.effect_id == "antimatter-railgun-barrage" then
    handle_antimatter_railgun_barrage(event)
    return
  end

  if Siphoner.events and Siphoner.events[defines.events.on_script_trigger_effect] then
    Siphoner.events[defines.events.on_script_trigger_effect](event)
    update_on_tick_registration(true)
  end
end)

local SIPHONER_DAMAGE_FILTERS = {}
for name in pairs(SiphonerVariants.by_name) do
  if prototypes.entity[name] then
    SIPHONER_DAMAGE_FILTERS[#SIPHONER_DAMAGE_FILTERS + 1] = {
      filter = "name",
      name = name
    }
  end
end

if #SIPHONER_DAMAGE_FILTERS > 0 then
  script.on_event(defines.events.on_entity_damaged, function(event)
    if Siphoner.events and Siphoner.events[defines.events.on_entity_damaged] then
      Siphoner.events[defines.events.on_entity_damaged](event)
    end
    if SiphonerLife.events and SiphonerLife.events[defines.events.on_entity_damaged] then
      SiphonerLife.events[defines.events.on_entity_damaged](event)
    end
    update_on_tick_registration()
  end, SIPHONER_DAMAGE_FILTERS)
end

script.on_event(defines.events.on_marked_for_deconstruction, function(event)
  if SiphonerPerch.events and SiphonerPerch.events[defines.events.on_marked_for_deconstruction] then
    SiphonerPerch.events[defines.events.on_marked_for_deconstruction](event)
    update_on_tick_registration()
  end
end)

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
  update_on_tick_registration()
end)

local function register_siphoner_handoff(event_id)
  if event_id and SiphonerLife.events and SiphonerLife.events[event_id] then
    script.on_event(event_id, function(event)
      SiphonerLife.events[event_id](event)
      update_on_tick_registration()
    end)
  end
end

register_siphoner_handoff(SiphonerEmerge.on_emerged)
register_siphoner_handoff(SiphonerPerch.on_left)
register_siphoner_handoff(SiphonerPerch.on_gave_up)
register_siphoner_handoff(Siphoner.on_calmed)
register_siphoner_handoff(SiphonerDive.on_failed)

-- ==============================================================================
-- 9. THERMAL FOOTPRINT & SIPHONER SWARM TRIGGER
-- ==============================================================================
local THERMAL_CHECK_INTERVAL = 300       -- Check every 5 seconds (300 ticks)
local THERMAL_AGGRO_THRESHOLD = 2500000  -- Raised 6x (tune up/down as desired)
local SWARM_MIN_COOLDOWN = 8 * 60 * 60   -- Minimum 8 minutes (28,800 ticks) between swarms

local IGNORED_HEAT_ENTITIES = {
  ["cryo-pipe"]                = true,
  ["aicst-heat-interface"]     = true,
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
    update_on_tick_registration(true)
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