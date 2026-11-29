-- scripts/siphoner-dive.lua
local variants = require("__advanced-cryogenics__.prototypes.siphoner-variants")
local sheet = require("__advanced-cryogenics__.graphics.entity.floater.floater-dive-sheets")
local approach = require("scripts.siphoner-approach")
local emerge = require("scripts.siphoner-emerge")
local floater = require("scripts.siphoner")

local dive = {}
dive.on_failed = script.generate_event_name()

local REACH = 96 
local freeze_wake_fn = nil

function dive.set_freeze_wake(fn)
  freeze_wake_fn = fn
end

local function setup()
  storage.siphoner_dive = storage.siphoner_dive or {dives = {}}
end

local function water_near(surface, position)
  if emerge.water_spot(surface, position) then
    return position
  end
  for r = 4, REACH, 4 do
    local count = math.max(8, math.floor(r * 1.5))
    local turn = math.random()
    for k = 0, count - 1 do
      local a = (k + turn) / count * 2 * math.pi
      local p = {x = math.floor(position.x + r * math.cos(a)) + 0.5, y = math.floor(position.y + r * math.sin(a)) + 0.5}
      if emerge.water_spot(surface, p) then
        return p
      end
    end
  end
  return nil
end

local function random_relocate_spot(surface, position)
  for _ = 1, 30 do
    local a = math.random() * 2 * math.pi
    local r = math.random(20, 65)
    local p = {
      x = math.floor(position.x + r * math.cos(a)) + 0.5,
      y = math.floor(position.y + r * math.sin(a)) + 0.5
    }
    if emerge.water_spot(surface, p) then
      return p
    end
  end
  return water_near(surface, position)
end

local function apply_flee_speed_sticker(unit)
  for _, sticker in pairs(unit.stickers or {}) do
    if sticker.name == "siphoner-drift" or sticker.name == "siphoner-flee" then
      sticker.destroy()
    end
  end
  unit.surface.create_entity{name = "siphoner-flee", position = unit.position, target = unit}
end

function dive.send(unit, evasive)
  setup()
  if not (unit and unit.valid and variants.by_name[unit.name]) then
    return false
  end
  if storage.siphoner_dive.dives[unit.unit_number] then
    return true
  end
  local spot = water_near(unit.surface, {x = unit.position.x, y = unit.position.y + approach.NORTH})
  if not spot then
    return false
  end
  if evasive then
    apply_flee_speed_sticker(unit)
  end
  local entry = {
    surface = unit.surface,
    variant = variants.by_name[unit.name].index,
    state = "approaching",
    evasive = evasive or false
  }
  storage.siphoner_dive.dives[unit.unit_number] = entry
  approach.start(entry, unit, spot)
  return true
end

local function splash(entry, name, offset)
  local size = variants.size
  entry.surface.create_entity{
    name = name,
    position = {entry.point.x + offset[1] * size, entry.point.y + offset[2] * size}
  }
end

local function step(entry, tick)
  if not entry.surface.valid then
    return true
  end
  local variant = variants.get(entry.variant)
  local speed = variants.animation_speed(variant)
  if entry.state == "approaching" then
    local unit = entry.unit
    if not unit.valid or (not entry.evasive and not entry.ignore_fleeing and floater.fleeing(unit)) then
      return true
    end
    if tick % 30 == 0 and freeze_wake_fn then
      freeze_wake_fn(unit)
    end
    local result = approach.step(entry, tick)
    if result == "ready" and not emerge.water_spot(entry.surface, entry.point) then
      result = "failed"
    end
    if result == "failed" then
      script.raise_event(dive.on_failed, {unit = unit})
      return true
    elseif result == "ready" then
      entry.started = math.floor(tick * speed)
      entry.animation = rendering.draw_animation{
        animation = "siphoner-diving",
        target = entry.point,
        surface = entry.surface,
        render_layer = "object",
        animation_speed = variant.speed,
        animation_offset = (-entry.started) % sheet.frames
      }
      unit.destroy()
      entry.unit = nil
      entry.tips = 1
      entry.state = "diving"

      if entry.evasive then
        local new_spot = random_relocate_spot(entry.surface, entry.point)
        if new_spot then
          emerge.emerge(entry.surface, new_spot)
        end
      end
    end
    return false
  end
  local frame = math.floor(tick * speed) - entry.started
  if not entry.entered and frame >= sheet.entry.frame then
    splash(entry, "siphoner-splash-in", sheet.entry.offset)
    entry.entered = true
  end
  if not entry.under and frame >= sheet.under.frame then
    splash(entry, "siphoner-splash-small", sheet.under.offset)
    entry.under = true
  end
  for k = entry.tips, #sheet.tips do
    local tip = sheet.tips[k]
    if frame < tip[1] then
      break
    end
    splash(entry, "siphoner-splash-small", {tip[2], tip[3]})
    entry.tips = k + 1
  end
  if frame >= sheet.frames - 1 then
    if entry.animation and entry.animation.valid then
      entry.animation.destroy()
    end
    return true
  end
  return false
end

dive.on_init = setup
dive.on_configuration_changed = setup

dive.events =
{
  [defines.events.on_tick] = function(event)
    if not storage.siphoner_dive then return end
    local dives = storage.siphoner_dive.dives
    for key, entry in pairs(dives) do
      if step(entry, event.tick) then
        dives[key] = nil
      end
    end
  end,
}

remote.add_interface("advanced-cryogenics-siphoner-dive", {send = dive.send})

commands.add_command("test-dive", "Sends nearby siphoners to dive back into the ocean", function(cmd)
  local player = game.get_player(cmd.player_index)
  if not (player and player.valid) then return end
  setup()

  local units = player.surface.find_entities_filtered{
    type = "spider-unit",
    position = player.position,
    radius = 64
  }
  local sent = 0
  for _, unit in pairs(units) do
    if variants.by_name[unit.name] and dive.send(unit) then
      sent = sent + 1
    end
  end

  if sent == 0 then
    player.print("[Advanced Cryogenics] No siphoners found near deep water within 64 tiles to dive! Spawn one near water first.")
  else
    player.print("[Advanced Cryogenics] Sent " .. sent .. " Siphoner(s) to dive into the ocean!")
  end
end)

return dive