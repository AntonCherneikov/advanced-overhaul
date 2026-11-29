-- scripts/siphoner-emerge.lua
local variants = require("__advanced-cryogenics__.prototypes.siphoner-variants")
local sheet = require("__advanced-cryogenics__.graphics.entity.floater.floater-emerge-sheets")

local emerge = {}
emerge.on_emerged = script.generate_event_name()

local function setup()
  storage.siphoner_emerge = storage.siphoner_emerge or {pending = {}}
end

local SPOT = 3

local function deep_water(tile)
  return tile.collides_with("water_tile") and tile.collides_with("player") and not tile.collides_with("out_of_map")
         and not (prototypes.collision_layer["lava_tile"] and tile.collides_with("lava_tile"))
end

function emerge.water_spot(surface, position)
  local x, y = math.floor(position.x or position[1]), math.floor(position.y or position[2])
  for cx = math.floor((x - SPOT) / 32), math.floor((x + SPOT) / 32) do
    for cy = math.floor((y - SPOT) / 32), math.floor((y + SPOT) / 32) do
      if not surface.is_chunk_generated({cx, cy}) then
        return false
      end
    end
  end
  if not deep_water(surface.get_tile(x, y)) then
    return false
  end
  for dx = -SPOT, SPOT do
    for dy = -SPOT, SPOT do
      if not deep_water(surface.get_tile(x + dx, y + dy)) then
        return false
      end
    end
  end
  return true
end

function emerge.emerge(surface, position, variant)
  position = {x = position.x or position[1], y = position.y or position[2]}
  if not emerge.water_spot(surface, position) then
    return false
  end
  local pending = storage.siphoner_emerge.pending
  pending[#pending + 1] = {surface = surface, position = position, variant = variant or math.random(variants.count),
                           state = "waiting"}
  return true
end

local function splash(entry, name, offset)
  local size = variants.size
  entry.surface.create_entity{name = name, position = {entry.position.x + offset[1] * size,
                                                       entry.position.y + offset[2] * size}}
end


local function step(entry, tick)
  if not entry.surface.valid then
    return true
  end
   local variant = variants.get(entry.variant)
  local speed = variants.animation_speed(variant)
  if entry.state == "waiting" then
    local phase = tick * speed - math.floor(tick * speed)
if variants.cruise_frame(variant, tick) == 0 and phase > 0.25 and phase < 0.75 then
      entry.started = math.floor(tick * speed)
      entry.animation = rendering.draw_animation{animation = "siphoner-emerging", target = entry.position,
                                                 surface = entry.surface, render_layer = "object",
                                                 animation_speed = variant.speed,
                                                 animation_offset = (-entry.started) % sheet.frames}
      entry.tips = 1
      entry.state = "emerging"
    end
    return false
  end

 local frame = math.floor(tick * speed) - entry.started
  if not entry.breached and frame >= sheet.breach.frame then
    splash(entry, "siphoner-splash", sheet.breach.offset)
    entry.breached = true
  end
  if not entry.crowned and frame >= sheet.crown.frame then
    splash(entry, "siphoner-splash-small", sheet.crown.offset)
    entry.crowned = true
  end
  for k = entry.tips, #sheet.tips do
    local tip = sheet.tips[k]
    if frame < tip[1] then
      break
    end
    splash(entry, "siphoner-splash-small", {tip[2], tip[3]})
    entry.tips = k + 1
  end
  if frame >= sheet.frames - 2 then
    if entry.animation.valid then
      entry.animation.destroy()
    end
    local unit = entry.surface.create_entity{name = variant.name, position = entry.position, force = "enemy",
                                             direction = defines.direction.south}
    if unit then
      script.raise_event(emerge.on_emerged, {unit = unit})
    end
    return true
  end
  return false
end

emerge.on_init = setup
emerge.on_configuration_changed = setup

emerge.events =
{
  [defines.events.on_tick] = function(event)
    local pending = storage.siphoner_emerge.pending
    for k = #pending, 1, -1 do
      if step(pending[k], event.tick) then
        table.remove(pending, k)
      end
    end
  end,
}

remote.add_interface("advanced-cryogenics-siphoner-emerge", {emerge = emerge.emerge})

commands.add_command("test-emerge", "Emerges siphoners from nearby deep water", function(cmd)
  local player = game.get_player(cmd.player_index)
  if not (player and player.valid) then return end
  setup()

  local target_count = tonumber(cmd.parameter) or 1
  local spawned = 0
  local surface = player.surface
  local px, py = player.position.x, player.position.y

  for r = 6, 45, 4 do
    for a = 0, math.pi * 2 - 0.1, math.pi / 6 do
      local pos = {x = px + math.cos(a) * r, y = py + math.sin(a) * r}
      if emerge.emerge(surface, pos) then
        spawned = spawned + 1
        if spawned >= target_count then
          player.print("[Advanced Cryogenics] Emerging " .. spawned .. " Siphoner(s) from deep water!")
          return
        end
      end
    end
  end
end)

return emerge