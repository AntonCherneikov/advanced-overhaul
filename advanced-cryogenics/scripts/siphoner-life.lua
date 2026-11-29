-- scripts/siphoner-life.lua
local variants = require("__advanced-cryogenics__.prototypes.siphoner-variants")
local perch_sheets = require("__advanced-cryogenics__.graphics.entity.floater.floater-perch-sheets")
local floater = require("scripts.siphoner")
local perch = require("scripts.siphoner-perch")
local emerge = require("scripts.siphoner-emerge")
local dive = require("scripts.siphoner-dive")

local life = {}

local WAIT = {first = 2.5, each = 0.5, spread = {0.7, 1.3}} 
local SWARM_SIZE = {min = 40, max = 80}
local RETRY = 30 * 60
local SURFACE = "aquilo"
local NEAR = {20, 110} 
local SEEK = 96       

local SPAWNS_PER_BATCH = 3       -- Max Siphoners to emerge every 30 ticks (6 per second)
local MAX_ATTEMPTS_PER_BATCH = 8 -- Caps deep-water tile searches per tick to protect UPS

local TIMING = {
  survey = {15, 35},  
  linger = {2, 5},    
  wander = {45, 90},
}

local LOOK = 32
local CLOSE = 6
local THERE = 2.5
local GIVE_UP = 30 * 60
local STROLL = 16
local WARM = {"heat-pipe", "reactor", "boiler", "heat-interface"}

local FREEZE_RADIUS = 2
local FREEZE_CHANCE = 0.12
local WAKE_CHILL_RADIUS = 6.0
local WAKE_PIPE_DRAIN   = 35  

local function is_freezable_liquid(name)
  return string.find(name, "water") 
      or string.find(name, "ocean") 
      or string.find(name, "ammonia")
end

function life.freeze_wake(unit, batch_tiles)
  if not (unit and unit.valid) then return end
  local surface = unit.surface
  local pos = unit.position
  local min_x = math.floor(pos.x - FREEZE_RADIUS)
  local max_x = math.floor(pos.x + FREEZE_RADIUS)
  local min_y = math.floor(pos.y - FREEZE_RADIUS)
  local max_y = math.floor(pos.y + FREEZE_RADIUS)
  local radius_sq = FREEZE_RADIUS * FREEZE_RADIUS
  local tiles_to_set = batch_tiles or {}

  for tx = min_x, max_x do
    for ty = min_y, max_y do
      local dx = (tx + 0.5) - pos.x
      local dy = (ty + 0.5) - pos.y
      
      if (dx * dx + dy * dy) <= radius_sq and math.random() < FREEZE_CHANCE then
        local tile = surface.get_tile(tx, ty)
        if tile.valid and tile.name ~= "brash-ice" and is_freezable_liquid(tile.name) then
          tiles_to_set[#tiles_to_set + 1] = {
            name = "brash-ice",
            position = {x = tx, y = ty}
          }
        end
      end
    end
  end

  if not batch_tiles and #tiles_to_set > 0 then
    surface.set_tiles(tiles_to_set, true)
  end

  local pipes = surface.find_entities_filtered{
    type = "heat-pipe",
    position = pos,
    radius = WAKE_CHILL_RADIUS
  }
  for _, pipe in pairs(pipes) do
    if pipe.valid and pipe.temperature and pipe.temperature > 15 and pipe.name ~= "cryo-pipe" then
      pipe.temperature = math.max(15, pipe.temperature - WAKE_PIPE_DRAIN)
    end
  end
end

if perch.set_freeze_wake then
  perch.set_freeze_wake(life.freeze_wake)
end
if dive.set_freeze_wake then
  dive.set_freeze_wake(life.freeze_wake)
end

local function setup()
  storage.siphoner_life = storage.siphoner_life or {shooed = {}}
  local state = storage.siphoner_life
  state.roaming = state.roaming or {}
  state.spawn_queue = state.spawn_queue or nil
  state.wandering = nil
  state.next = nil
  state.last = state.last or game.tick
  state.retry = state.retry or 0
  state.factor = state.factor or WAIT.spread[1] + (WAIT.spread[2] - WAIT.spread[1]) * math.random()
end

local function wait(count)
  return math.floor((WAIT.first + WAIT.each * count) * storage.siphoner_life.factor * 60 * 60)
end

local function ticks(key)
  local range = (storage.siphoner_life.timing or {})[key] or TIMING[key]
  return math.floor((range[1] + (range[2] - range[1]) * math.random()) * 60)
end

local function perch_names()
  local names = {}
  for name in pairs(perch_sheets) do
    if prototypes.entity[name] then
      names[#names + 1] = name
    end
  end
  return names
end

local function free_perches(surface, position, radius)
  local found = {}
  for _, entity in pairs(surface.find_entities_filtered{name = perch_names(), position = position, radius = radius}) do
    if not perch.state(entity) and not entity.to_be_deconstructed() and perch.cosy(entity) then
      found[#found + 1] = entity
    end
  end
  return found
end

local function roam(unit, tick, mode, length)
  setup()
  storage.siphoner_life.roaming[unit.unit_number] = {
    unit = unit,
    mode = mode,
    ends = tick + (length or ticks(mode)),
    next = tick
  }
end

local function wander(unit, tick)
  roam(unit, tick, "wander")
end

local function builders()
  local forces = {}
  for _, force in pairs(game.forces) do
    if #force.players > 0 then
      forces[#forces + 1] = force
    end
  end
  return forces
end

local function look_at(unit, survey)
  local p = unit.position
  if survey then
    local forces = builders()
    for _, filter in pairs({{type = WARM}, {force = forces}}) do
      if filter.type or #forces > 0 then
        filter.position, filter.radius, filter.limit = p, LOOK, 400
        local found = unit.surface.find_entities_filtered(filter)
        for _ = 1, math.min(#found, 12) do
          local entity = found[math.random(#found)]
          local dx, dy = entity.position.x - p.x, entity.position.y - p.y
          if entity.type ~= "character" and dx * dx + dy * dy > CLOSE * CLOSE then
            return entity.position
          end
        end
      end
    end
  end
  local a = math.random() * 2 * math.pi
  return {x = p.x + STROLL * math.cos(a), y = p.y + STROLL * math.sin(a)}
end

local function seek(unit, tick)
  local best, best_distance
  for _, entity in pairs(free_perches(unit.surface, unit.position, SEEK)) do
    local dx, dy = entity.position.x - unit.position.x, entity.position.y - unit.position.y
    local distance = dx * dx + dy * dy
    if not best or distance < best_distance then
      best, best_distance = entity, distance
    end
  end
  if not (best and perch.send(unit, best)) then
    wander(unit, tick)
  end
end

local function leave(unit, tick)
  storage.siphoner_life.roaming[unit.unit_number] = nil
  if not dive.send(unit) then
    wander(unit, tick)
  end
end

local function shoo(unit)
  setup()
  storage.siphoner_life.shooed[unit.unit_number] = true
  storage.siphoner_life.roaming[unit.unit_number] = nil
  script.register_on_object_destroyed(unit)
end

local function step(entry, tick)
  local unit = entry.unit
  if tick >= entry.ends then
    storage.siphoner_life.roaming[unit.unit_number] = nil
    if entry.mode == "survey" then
      seek(unit, tick)
    else
      leave(unit, tick)
    end
    return
  end

  local p = unit.position
  if entry.target then
    local dx, dy = entry.target.x - p.x, entry.target.y - p.y
    if dx * dx + dy * dy < THERE * THERE or tick - entry.since > GIVE_UP then
      local linger = ticks("linger")
      unit.commandable.set_command{
        type = defines.command.stop,
        ticks_to_wait = linger,
        distraction = defines.distraction.none
      }
      entry.target, entry.next = nil, tick + linger
    end
  elseif tick >= entry.next then
    entry.target, entry.since = look_at(unit, entry.mode == "survey"), tick
    unit.commandable.set_command{
      type = defines.command.go_to_location,
      destination = entry.target,
      radius = 1,
      distraction = defines.distraction.none
    }
  end
end

local function spot_near(surface, centre, tries)
  for _ = 1, tries do
    local a = math.random() * 2 * math.pi
    local r = NEAR[1] + (NEAR[2] - NEAR[1]) * math.random()
    local p = {x = math.floor(centre.x + r * math.cos(a)) + 0.5, y = math.floor(centre.y + r * math.sin(a)) + 0.5}
    if emerge.water_spot(surface, p) then
      return p
    end
  end
  return nil
end

function life.spawn(surface, custom_centres, custom_count)
  setup()
  if not (surface and surface.valid) then return false end

  local centres = {}
  if custom_centres and #custom_centres > 0 then
    -- Sample up to 40 positions so we never shuffle thousands of heat pipes
    local step_size = math.max(1, math.floor(#custom_centres / 40))
    for i = 1, #custom_centres, step_size do
      centres[#centres + 1] = custom_centres[i]
    end
  else
    for _, entity in pairs(free_perches(surface)) do
      centres[#centres + 1] = entity.position
    end
    if #centres == 0 then
      for _, player in pairs(game.connected_players) do
        if player.physical_surface == surface then
          centres[#centres + 1] = player.physical_position
        end
      end
    end
  end

  if #centres == 0 then return false end

  -- Shuffle the chosen centres
  for k = #centres, 2, -1 do
    local pick = math.random(k)
    centres[k], centres[pick] = centres[pick], centres[k]
  end

  local target_count = custom_count or (math.random(SWARM_SIZE.min, SWARM_SIZE.max) + math.floor(#centres / 2))

  storage.siphoner_life.spawn_queue = {
    surface = surface,
    centres = centres,
    remaining = target_count,
    attempts_left = target_count * 4,
    index = 1,
    warned = false
  }

  return true
end

local function step_spawn_queue()
  local state = storage.siphoner_life
  local q = state.spawn_queue
  if not q then return end

  if not (q.surface and q.surface.valid) or q.remaining <= 0 or q.attempts_left <= 0 or #q.centres == 0 then
    state.spawn_queue = nil
    return
  end

  local spawned_this_tick = 0
  local attempts_this_tick = 0

  while spawned_this_tick < SPAWNS_PER_BATCH and attempts_this_tick < MAX_ATTEMPTS_PER_BATCH and q.remaining > 0 and q.attempts_left > 0 do
    attempts_this_tick = attempts_this_tick + 1
    q.attempts_left = q.attempts_left - 1

    local centre = q.centres[q.index]
    q.index = (q.index % #q.centres) + 1

    local spot = spot_near(q.surface, centre, 15)
    if spot and emerge.emerge(q.surface, spot) then
      spawned_this_tick = spawned_this_tick + 1
      q.remaining = q.remaining - 1

      if not q.warned then
        q.warned = true
        game.print({"message.siphoner-attack-warning"})
        game.forces["player"].play_sound({path = "siphoner-attack", volume_modifier = 1.0})
        game.forces["player"].play_sound({path = "drone-alarm", volume_modifier = 0.85})
      end
    end
  end

  if q.remaining <= 0 or q.attempts_left <= 0 then
    state.spawn_queue = nil
  end
end

life.on_init = setup
life.on_configuration_changed = setup

life.events = {
  [emerge.on_emerged] = function(event)
    roam(event.unit, event.tick, "survey")
  end,

  [perch.on_left] = function(event)
    if event.cold then
      roam(event.unit, event.tick, "survey", 0)
    else
      shoo(event.unit)
    end
  end,

  [perch.on_gave_up] = function(event)
    leave(event.unit, event.tick)
  end,

  [dive.on_failed] = function(event)
    wander(event.unit, event.tick)
  end,

  [floater.on_calmed] = function(event)
    setup()
    local unit = event.unit
    if unit and unit.valid and storage.siphoner_life.shooed[unit.unit_number] then
      storage.siphoner_life.shooed[unit.unit_number] = nil
      leave(unit, event.tick)
    end
  end,

  [defines.events.on_entity_damaged] = function(event)
    local unit = event.entity
    if unit and unit.valid and unit.health > 0 and variants.by_name[unit.name] then
      shoo(unit)
      if perch.abort_unit then
        perch.abort_unit(unit)
      end
      dive.send(unit, true)
    end
  end,
}

life.on_nth_tick = {
  [30] = function(event)
    local tick = event.tick
    setup()
    step_spawn_queue()

    local state = storage.siphoner_life
    local tiles_by_surface = {}

    for key, entry in pairs(state.roaming) do
      if not entry.unit.valid then
        state.roaming[key] = nil
      else
        local s_index = entry.unit.surface.index
        local batch = tiles_by_surface[s_index]
        if not batch then
          batch = {surface = entry.unit.surface, tiles = {}}
          tiles_by_surface[s_index] = batch
        end

        life.freeze_wake(entry.unit, batch.tiles)
        if not floater.fleeing(entry.unit) then
          step(entry, tick)
        end
      end
    end

    for _, batch in pairs(tiles_by_surface) do
      if #batch.tiles > 0 then
        batch.surface.set_tiles(batch.tiles, true)
      end
    end
  end,
}

remote.add_interface("advanced-cryogenics-siphoner-life", {
  spawn = life.spawn,
  adopt = function(unit)
    roam(unit, game.tick, "survey")
  end,
  wait = function(surface)
    return wait(perch.count(surface))
  end,
  timing = function(t)
    setup()
    storage.siphoner_life.timing = t
  end,
})

commands.add_command("test-swarm", "Triggers a full wide-area Siphoner swarm wave", function(cmd)
  local player = game.get_player(cmd.player_index)
  if not (player and player.valid) then return end
  setup()
  if life.spawn(player.surface) then
    player.print("[Advanced Cryogenics] A Siphoner swarm wave has been queued and is emerging around your heat sources!")
  else
    player.print("[Advanced Cryogenics] Could not find any warm perches or players on this surface.")
  end
end)

return life