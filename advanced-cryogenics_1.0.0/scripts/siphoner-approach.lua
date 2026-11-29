-- scripts/siphoner-approach.lua
local variants = require("__advanced-cryogenics__.prototypes.siphoner-variants")

local approach = {}

local NORTH = 16
local HALF = NORTH / 2
local SIDE = 6
local COAST = 0.0469 / 0.03
local EASE = 0.01
local CLOSE = 1 / 256
local SOUTH = 1 / 64
local SETTLING = 120
local ROUNDS = 4
local STUCK = 10 * 60
approach.NORTH = NORTH

local function go(unit, destination)
  unit.commandable.set_command{
    type = defines.command.go_to_location,
    destination = destination,
    radius = 0.2,
    distraction = defines.distraction.none
  }
end

local function near(p, target)
  return math.abs(p.x - target.x) < 2 and math.abs(p.y - target.y) < 2
end

function approach.on_frame_zero(variant, tick)
  local position = tick * variants.animation_speed(variant)
  local phase = position - math.floor(position)
  return variants.cruise_frame(variant, tick) == 0 and phase > 0.25 and phase < 0.75
end

function approach.start(entry, unit, point)
  entry.unit = unit
  entry.point = {x = point.x or point[1], y = point.y or point[2]}
  entry.leg = "north"
  entry.rounds, entry.anchor, entry.askew = 0, nil, nil
  go(unit, {entry.point.x, entry.point.y - NORTH})
end

function approach.step(entry, tick)
  local unit, point = entry.unit, entry.point
  local p = unit.position
  if not entry.anchor or math.abs(p.x - entry.anchor.x) + math.abs(p.y - entry.anchor.y) > 0.5 then
    entry.anchor, entry.moved = p, tick
  elseif entry.leg ~= "settle" and tick - entry.moved > STUCK then
    return "failed"
  end
  local north = {x = point.x, y = point.y - NORTH}
  local half = {x = point.x, y = point.y - HALF}
  local leg = entry.leg
  if leg == "north" or leg == "back" then
    if near(p, north) then
      if leg == "north" and math.abs(unit.orientation - 0.5) > 0.25 then
        go(unit, {north.x + SIDE, north.y})
        entry.leg = "side"
      else
        go(unit, half)
        entry.leg = "half"
      end
    end
  elseif leg == "side" then
    if near(p, {x = north.x + SIDE, y = north.y}) then
      go(unit, north)
      entry.leg = "back"
    end
  elseif leg == "half" then
    if p.y >= half.y - 1 then
      go(unit, {point.x, point.y - COAST})
      entry.leg = "in"
    end
  elseif leg == "in" then
    if p.y >= point.y - COAST - 0.25 then
      unit.commandable.set_command{
        type = defines.command.stop,
        ticks_to_wait = 60 * 60,
        distraction = defines.distraction.none
      }
      entry.leg = "coast"
      entry.last = p
    end
  elseif leg == "coast" then
    if math.abs(p.y - entry.last.y) + math.abs(p.x - entry.last.x) < 0.002 then
      entry.leg = "settle"
    end
    entry.last = p
  else
    local dx, dy = point.x - p.x, point.y - p.y
    local d = math.sqrt(dx * dx + dy * dy)
    if d > CLOSE then
      local s = math.min(d, EASE)
      unit.teleport({p.x + dx / d * s, p.y + dy / d * s})
    elseif math.abs(unit.orientation - 0.5) > SOUTH then
      entry.askew = entry.askew or tick
      unit.orientation = 0.5
      if tick - entry.askew >= SETTLING then
        entry.askew = nil
        entry.rounds = entry.rounds + 1
        if entry.rounds >= ROUNDS then
          return "failed"
        end
        go(unit, north)
        entry.leg = "north"
      end
    else
      entry.askew = nil
      if approach.on_frame_zero(variants.by_name[unit.name], tick) then
        return "ready"
      end
    end
  end
  return nil
end

return approach