-- scripts/siphoner-perch.lua
local variants = require("__advanced-cryogenics__.prototypes.siphoner-variants")
local perch_sheets = require("__advanced-cryogenics__.graphics.entity.floater.floater-perch-sheets")
local unperch_sheets = require("__advanced-cryogenics__.graphics.entity.floater.floater-unperch-sheets")
local approach = require("scripts.siphoner-approach")
local floater = require("scripts.siphoner")

local perch = {}
perch.on_left = script.generate_event_name()
perch.on_gave_up = script.generate_event_name()

local freeze_wake_fn = nil

function perch.set_freeze_wake(fn)
  freeze_wake_fn = fn
end

local PERCENT = math.floor(variants.size * 100 + 0.5)
local CALLS = {6, 18}
local COLD = 40  
local COSY = 65  

-- Thermodynamic Siphoning & Base Chilling tuning
local SIPHON_INTERVAL = 15   -- Drain heat 4 times per second (every 15 ticks)
local REACTOR_DRAIN   = 18.0  -- Degrees C drained from the perched reactor/tower per 15 ticks (36 C/sec)
local PIPE_DRAIN_MAX  = 27.0  -- Max degrees C drained from nearby heat-pipes per 15 ticks (28 C/sec)
local CHILL_RADIUS    = 22.0 -- Radius of heat-pipes chilled around the perched siphoner
local AMBIENT_FLOOR   = 15.0 -- Minimum temperature floor

local function setup()
  storage.siphoner_perch = storage.siphoner_perch or {perches = {}}
  storage.siphoner_perch.hitboxes = storage.siphoner_perch.hitboxes or {}
end

local function sheet(entry)
  return perch_sheets[entry.name][PERCENT]
end

local function variant(entry)
  return variants.get(entry.variant)
end

local function speed(entry)
  return variants.animation_speed(variant(entry))
end

local function destroy(entry, key)
  if entry[key] and entry[key].valid then
    entry[key].destroy()
  end
  entry[key] = nil
end

local function draw(entry, kind, offset)
  return rendering.draw_animation
  {
    animation = "siphoner-" .. kind .. "-" .. entry.name,
    target = entry.position,
    surface = entry.surface,
    render_layer = "higher-object-under",
    animation_speed = variant(entry).speed,
    animation_offset = offset,
  }
end

local function start_point(entry)
  local offset = sheet(entry).start_offset
  return {x = entry.position.x + offset[1], y = entry.position.y + offset[2]}
end

function perch.cosy(entity)
  return entity.temperature ~= nil and entity.temperature >= COSY
end

function perch.send(unit, entity)
  setup()
  if not (unit.valid and entity.valid and variants.by_name[unit.name] and perch_sheets[entity.name]
          and perch_sheets[entity.name][PERCENT] and unit.surface == entity.surface) then
    return false
  end
  local perches = storage.siphoner_perch.perches
  if perches[entity.unit_number] then
    return false
  end
  local entry = {
    entity = entity,
    key = entity.unit_number,
    name = entity.name,
    surface = entity.surface,
    position = entity.position,
    variant = variants.by_name[unit.name].index,
    state = "approaching",
    health = unit.health
  }
  perches[entry.key] = entry
  script.register_on_object_destroyed(entity)
  approach.start(entry, unit, start_point(entry))
  return true
end

local function land(entry, tick)
  local s = sheet(entry)
  if entry.unit and entry.unit.valid then
    entry.health = entry.unit.health
    entry.unit.destroy()
  end
  entry.unit = nil
  entry.offset = (-math.floor(tick * speed(entry))) % s.land_frames
  entry.animation = draw(entry, "landing", entry.offset)
  entry.ends = math.floor(tick * speed(entry)) + s.land_frames
  entry.state = "landing"
end

local function come_in(entry, tick)
  local unit = entry.unit
  if not (unit and unit.valid) or floater.fleeing(unit) then
    storage.siphoner_perch.perches[entry.key] = nil
    return
  end
  if entry.lost then
    storage.siphoner_perch.perches[entry.key] = nil
    script.raise_event(perch.on_gave_up, {unit = unit})
    return
  end
  if tick % 30 == 0 and freeze_wake_fn then
    freeze_wake_fn(unit)
  end
  local result = approach.step(entry, tick)
  if result == "ready" then
    land(entry, tick)
  elseif result == "failed" then
    storage.siphoner_perch.perches[entry.key] = nil
    script.raise_event(perch.on_gave_up, {unit = unit})
  end
end

local function hitbox(entry)
  local y_offset = -2.6
  if entry.name == "liquid-fluoride-burner-reactor" then
    y_offset = -1.5
  elseif entry.name == "liquid-fluoride-thorium-reactor" then
    y_offset = -3.0
  end
  local box = entry.surface.create_entity{
    name = "siphoner-perched",
    force = "enemy",
    position = {entry.position.x, entry.position.y + y_offset}
  }
  if box then
    if entry.health then box.health = entry.health end
    storage.siphoner_perch.hitboxes[box.unit_number] = entry.key
    entry.hitbox_key = box.unit_number
  end
  return box
end

local function forget_hitbox(entry)
  if entry.hitbox_key then
    storage.siphoner_perch.hitboxes[entry.hitbox_key] = nil
    entry.hitbox_key = nil
  end
  destroy(entry, "hitbox")
end

local function siphon_heat(entry)
  local host = entry.entity
  if not (host and host.valid) then return end

  if host.temperature and host.temperature > AMBIENT_FLOOR then
    host.temperature = math.max(AMBIENT_FLOOR, host.temperature - REACTOR_DRAIN)

    if host.health and host.max_health and host.health > (host.max_health * 0.25) then
      host.damage(0.25, "enemy", "physical")
    end
  end

  local pipes = entry.surface.find_entities_filtered{
    type = "heat-pipe",
    position = entry.position,
    radius = CHILL_RADIUS
  }
  for _, pipe in pairs(pipes) do
    if pipe.valid and pipe.temperature and pipe.temperature > AMBIENT_FLOOR then
      local dx = pipe.position.x - entry.position.x
      local dy = pipe.position.y - entry.position.y
      local dist = math.sqrt(dx * dx + dy * dy)
      local falloff = math.max(0.42, 1.0 - (dist / CHILL_RADIUS))
      pipe.temperature = math.max(AMBIENT_FLOOR, pipe.temperature - (PIPE_DRAIN_MAX * falloff))
    end
  end
end

local function take_off(entry, tick)
  local s = unperch_sheets[entry.name][PERCENT]
  if entry.hitbox and entry.hitbox.valid then
    entry.health = entry.hitbox.health
  end
  forget_hitbox(entry)
  destroy(entry, "animation")
  entry.animation = draw(entry, "unperching", entry.offset % s.frames)
  entry.ends = math.floor(tick * speed(entry)) + s.frames
  entry.state = "taking off"
end

local function leave(entry)
  local offset = unperch_sheets[entry.name][PERCENT].end_offset
  destroy(entry, "animation")
  storage.siphoner_perch.perches[entry.key] = nil
  local unit = entry.surface.create_entity{
    name = variant(entry).name,
    force = "enemy",
    direction = defines.direction.south,
    position = {entry.position.x + offset[1], entry.position.y + offset[2]},
    raise_built = true
  }
  if unit then
    if entry.health and entry.health > 0 then
      unit.health = entry.health
    end
    local cold = entry.lost == "cold"
    if not cold then
      floater.flee(unit, entry.position)
    end
    script.raise_event(perch.on_left, {unit = unit, position = entry.position, cold = cold})
  end
end

local function step(entry, tick)
  if not entry.surface.valid then
    forget_hitbox(entry)
    storage.siphoner_perch.perches[entry.key] = nil
    return
  end
  local state = entry.state
  if state == "approaching" then
    come_in(entry, tick)
  elseif state == "landing" then
    if math.floor(tick * speed(entry)) >= entry.ends - 2 then
      destroy(entry, "animation")
      entry.offset = entry.offset % sheet(entry).perched_frames
      entry.animation = draw(entry, "perched", entry.offset)
      entry.state = "perched"
      entry.call = tick + math.random(CALLS[1] * 60, CALLS[2] * 60)
      entry.next_siphon = tick + SIPHON_INTERVAL
      entry.hitbox = hitbox(entry)
    end
  elseif state == "perched" then
    local temperature = not entry.lost and entry.entity.valid and entry.entity.temperature
    if temperature and temperature < COLD then
      entry.lost = "cold"
    end
    if entry.lost then
      entry.state = "leaving"
    else
      if tick >= (entry.next_siphon or 0) then
        siphon_heat(entry)
        entry.next_siphon = tick + SIPHON_INTERVAL
      end
      if tick >= entry.call then
        entry.surface.play_sound{path = "siphoner-idle", position = entry.position}
        entry.call = tick + math.random(CALLS[1] * 60, CALLS[2] * 60)
      end
    end
  elseif state == "leaving" then
    if approach.on_frame_zero(variant(entry), tick) then
      take_off(entry, tick)
    end
  elseif state == "taking off" then
    if math.floor(tick * speed(entry)) >= entry.ends - 2 then
      leave(entry)
    end
  end
end

function perch.abort_unit(unit)
  setup()
  if not (unit and unit.valid) then return end
  for key, entry in pairs(storage.siphoner_perch.perches) do
    if entry.unit == unit then
      storage.siphoner_perch.perches[key] = nil
    end
  end
end

function perch.take_off(entity)
  setup()
  local entry = storage.siphoner_perch.perches[entity.unit_number]
  if entry then
    entry.lost = true
  end
end

function perch.count(surface)
  setup()
  local count = 0
  for _, entry in pairs(storage.siphoner_perch.perches) do
    if entry.surface == surface and entry.state ~= "taking off" and entry.state ~= "leaving" then
      count = count + 1
    end
  end
  return count
end

function perch.state(entity)
  setup()
  local entry = storage.siphoner_perch.perches[entity.unit_number]
  if not entry then
    return nil
  end
  return entry.state == "taking off" and "leaving" or entry.state
end

perch.on_init = setup
perch.on_configuration_changed = setup

perch.events =
{
  [defines.events.on_entity_died] = function(event)
    local box = event.entity
    if box and box.valid and box.name == "siphoner-perched" then
      setup()
      local key = storage.siphoner_perch.hitboxes[box.unit_number]
      local entry = key and storage.siphoner_perch.perches[key]
      if entry then
        local offset = sheet(entry).start_offset
        local death_pos = {
          x = entry.position.x + offset[1],
          y = entry.position.y + offset[2]
        }

        forget_hitbox(entry)
        destroy(entry, "animation")
        storage.siphoner_perch.perches[key] = nil

        if entry.surface and entry.surface.valid then
          entry.surface.create_entity{
            name = "siphoner-death",
            position = death_pos
          }
          for _, corpse_name in ipairs({"siphoner-corpse", "siphoner-corpse-sinking"}) do
            entry.surface.create_entity{
              name = corpse_name,
              position = death_pos,
              direction = defines.direction.south
            }
          end
        end
      end
    end
  end,

  [defines.events.on_marked_for_deconstruction] = function(event)
    local entity = event.entity
    if entity and entity.valid and entity.unit_number and storage.siphoner_perch and storage.siphoner_perch.perches[entity.unit_number] then
      perch.take_off(entity)
    end
  end,

  [defines.events.on_object_destroyed] = function(event)
    if not storage.siphoner_perch then return end
    local entry = storage.siphoner_perch.perches[event.useful_id]
    if entry and event.type == defines.target_type.entity then
      entry.lost = true
    end
  end,

  [defines.events.on_tick] = function(event)
    if not storage.siphoner_perch then return end
    for _, entry in pairs(storage.siphoner_perch.perches) do
      step(entry, event.tick)
    end
  end,
}

commands.add_command("test-perch", "Sends a siphoner to perch on and drain the nearest heating tower or reactor", function(cmd)
  local player = game.get_player(cmd.player_index)
  if not (player and player.valid) then return end
  setup()

  local surface = player.surface
  local reactors = surface.find_entities_filtered{
    name = {"heating-tower", "nuclear-reactor", "liquid-fluoride-thorium-reactor", "liquid-fluoride-burner-reactor"},
    position = player.position,
    radius = 60
  }
  if #reactors == 0 then
    player.print("[Advanced Cryogenics] Place a heating-tower or nuclear-reactor within 60 tiles first!")
    return
  end
  local target = reactors[1]
  if target.temperature < COSY then
    target.temperature = 300
  end

  local spawn_pos = {x = target.position.x, y = target.position.y - 18}
  local unit = surface.create_entity{
    name = "siphoner",
    position = spawn_pos,
    force = "enemy",
    raise_built = true
  }
  if unit and perch.send(unit, target) then
    player.print("[Advanced Cryogenics] Siphoner approaching " .. target.name .. " to perch and drain heat!")
  end
end)

return perch