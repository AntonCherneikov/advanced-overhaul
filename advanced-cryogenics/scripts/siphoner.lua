-- scripts/siphoner.lua
local SiphonerEmerge = require("scripts.siphoner-emerge")
local variants = require("__advanced-cryogenics__.prototypes.siphoner-variants")
local sheets = require("__advanced-cryogenics__.graphics.entity.floater.floater-sheets")

local siphoner = {}
siphoner.on_calmed = script.generate_event_name()

local FLEE_DISTANCE = 24
local FLEE_TIME = 6 * 60
local PUFF_LEAD = 12

-- Set to false so enemy siphoners don't run away when your turrets shoot them!
local FLEE_WHEN_SHOT = false

local function setup()
  storage.siphoner = storage.siphoner or {puffs = {}, calm = {}, fleeing = {}}
end

local function at(list, tick, entry)
  local due = list[tick]
  if not due then
    due = {}
    list[tick] = due
  end
  due[#due + 1] = entry
end

local function next_frame(variant, tick, f)
  local speed = variants.animation_speed(variant)
  local now = math.floor(tick * speed)
  local k = now + (f - variant.first - now) % sheets.frames
  if math.ceil(k / speed) <= tick then
    k = k + sheets.frames
  end
  return math.ceil(k / speed)
end

local function schedule_puff(unit, tick)
  local variant = variants.by_name[unit.name]
  if not variant then return end
  local gas = next_frame(variant, tick + PUFF_LEAD, sheets.puff_frame)
  at(storage.siphoner.puffs, gas - PUFF_LEAD, {unit = unit, sound = true})
  at(storage.siphoner.puffs, gas, {unit = unit})
end

local function shown_at(unit, p)
  local size = variants.size
  local a = unit.orientation * 2 * math.pi
  local x = p[1] * math.cos(a) + p[2] * math.sin(a)
  local y = -p[1] * math.sin(a) + p[2] * math.cos(a)
  return {unit.position.x + x * size, unit.position.y - (y + p[3]) / math.sqrt(2) * size}
end

local function puff(entry, tick)
  local unit = entry.unit
  if not unit.valid then
    return
  end
  if entry.sound then
    unit.surface.play_sound{path = "siphoner-puff", position = shown_at(unit, {0, -0.6, 2.8})}
    return
  end
  for _, nozzle in pairs(sheets.puffs) do
    unit.surface.create_trivial_smoke{name = "siphoner-puff", position = shown_at(unit, nozzle)}
  end
  schedule_puff(unit, tick)
end

local function stickers(unit, name)
  local found = {}
  for _, sticker in pairs(unit.stickers or {}) do
    if sticker.name == name then
      found[#found + 1] = sticker
    end
  end
  return found
end

function siphoner.flee(unit, from)
  setup()
  local position = unit.position
  local dx, dy = 0, 0
  if from then
    dx, dy = position.x - from.x, position.y - from.y
  end
  if dx * dx + dy * dy < 0.01 then
    local a = math.random() * 2 * math.pi
    dx, dy = math.cos(a), math.sin(a)
  end
  local length = math.sqrt(dx * dx + dy * dy)
  unit.commandable.set_command{
    type = defines.command.go_to_location,
    radius = 2,
    destination = {position.x + dx / length * FLEE_DISTANCE, position.y + dy / length * FLEE_DISTANCE},
    distraction = defines.distraction.none
  }
  for _, name in pairs({"siphoner-drift", "siphoner-flee"}) do
    for _, sticker in pairs(stickers(unit, name)) do
      sticker.destroy()
    end
  end
  unit.surface.create_entity{name = "siphoner-flee", position = position, target = unit}
  local calm = game.tick + FLEE_TIME + 1
  storage.siphoner.fleeing[unit.unit_number] = calm
  at(storage.siphoner.calm, calm, unit)
  script.register_on_object_destroyed(unit)
end

function siphoner.fleeing(unit)
  setup()
  return storage.siphoner.fleeing[unit.unit_number] ~= nil
end

local function calm_down(unit, tick)
  if not unit.valid or storage.siphoner.fleeing[unit.unit_number] ~= tick then
    return
  end
  storage.siphoner.fleeing[unit.unit_number] = nil
  for _, sticker in pairs(stickers(unit, "siphoner-flee")) do
    sticker.destroy()
  end
  unit.surface.create_entity{name = "siphoner-drift", position = unit.position, target = unit}
  script.raise_event(siphoner.on_calmed, {unit = unit})
end

siphoner.on_init = function()
  setup()
end

siphoner.on_configuration_changed = function()
  setup()
  local puffing = {}
  for _, due in pairs(storage.siphoner.puffs) do
    for _, entry in pairs(due) do
      if entry.unit.valid then
        puffing[entry.unit.unit_number] = true
      end
    end
  end
  for _, surface in pairs(game.surfaces) do
    for _, unit in pairs(surface.find_entities_filtered{type = "spider-unit"}) do
      if variants.by_name[unit.name] and not puffing[unit.unit_number] then
        schedule_puff(unit, game.tick)
      end
    end
  end
end

siphoner.events =
{
  [defines.events.on_script_trigger_effect] = function(event)
    if event.effect_id == "siphoner-created" then
      setup()
      local unit = event.target_entity or event.source_entity
      if unit and unit.valid then
        schedule_puff(unit, event.tick)
      end
    end
  end,

  [defines.events.on_entity_damaged] = function(event)
    if not FLEE_WHEN_SHOT then return end
    local unit = event.entity
    if unit and unit.valid and variants.by_name[unit.name] then
      local cause = event.cause
      siphoner.flee(unit, cause and cause.valid and cause.position or nil)
    end
  end,

  [defines.events.on_object_destroyed] = function(event)
    if storage.siphoner and storage.siphoner.fleeing then
      storage.siphoner.fleeing[event.useful_id] = nil
    end
  end,

  [defines.events.on_tick] = function(event)
    local state = storage.siphoner
    if not state then return end
    local tick = event.tick
    local due = state.puffs[tick]
    if due then
      state.puffs[tick] = nil
      for _, entry in pairs(due) do
        puff(entry, tick)
      end
    end
    local calm = state.calm[tick]
    if calm then
      state.calm[tick] = nil
      for _, unit in pairs(calm) do
        calm_down(unit, tick)
      end
    end
  end,
}

commands.add_command("test-siphoner", "Tests siphoner emergence and pathing", function(cmd)
  local player = game.get_player(cmd.player_index)
  if not (player and player.valid) then return end
  setup()

  local count = tonumber(cmd.parameter) or 3
  local reactors = player.surface.find_entities_filtered{
    type = "reactor",
    position = player.position,
    radius = 100
  }
  local target = reactors[1] or nil

  for i = 1, count do
    local spawn_pos = {x = player.position.x + (i * 4), y = player.position.y + 8}
    SiphonerEmerge.start_emergence(player.surface, spawn_pos, target)
  end

  player.print("[Advanced Cryogenics] Triggered emergence for " .. count .. " Siphoner(s)!")
end)

return siphoner