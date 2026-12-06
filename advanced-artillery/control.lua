local on_artillery_tick

local function ensure_tick_registered()
  if storage.pending_task_count and storage.pending_task_count > 0 then
    script.on_event(defines.events.on_tick, on_artillery_tick)
  else
    script.on_event(defines.events.on_tick, nil)
  end
end

local function schedule_task(target_tick, task)
  local buckets = storage.tasks_by_tick
  if not buckets then
    buckets = {}
    storage.tasks_by_tick = buckets
  end

  local bucket = buckets[target_tick]
  if not bucket then
    bucket = {}
    buckets[target_tick] = bucket
  end
  bucket[#bucket + 1] = task

  local prev = storage.pending_task_count or 0
  storage.pending_task_count = prev + 1
  if prev == 0 then
    script.on_event(defines.events.on_tick, on_artillery_tick)
  end
end

local function init_storage()
  storage.tasks_by_tick = storage.tasks_by_tick or {}
  storage.pending_task_count = storage.pending_task_count or 0
  storage.emp_reboot_ticks = storage.emp_reboot_ticks or {}

  if not game.forces["plague_frenzy"] then
    game.create_force("plague_frenzy")
  end

  if storage.artillery_dots then
    for i = 1, #storage.artillery_dots do
      local legacy = storage.artillery_dots[i]
      if legacy and legacy.tick then
        if legacy.type == "chemical_tick" and not legacy.surface_index then
          legacy.surface_index = 1
        end
        local due = math.max(game.tick + 1, legacy.tick)
        schedule_task(due, legacy)
      end
    end
    storage.artillery_dots = nil
  end

  ensure_tick_registered()
end

-- ============================================================================
-- TICK-BUCKETED DELAYED TASK DISPATCHER (DYNAMIC on_tick)
-- ============================================================================
on_artillery_tick = function(event)
  local buckets = storage.tasks_by_tick
  if not buckets then
    storage.pending_task_count = 0
    script.on_event(defines.events.on_tick, nil)
    return
  end

  local bucket = buckets[event.tick]
  if not bucket then return end

  buckets[event.tick] = nil
  local count = #bucket

  for i = 1, count do
    local task = bucket[i]
    local task_type = task.type

    if task_type == "chemical_tick" then
      local surface = game.surfaces[task.surface_index]
      if surface and surface.valid then
        local dmg_force = (task.force and task.force.valid) and task.force or game.forces.player
        local targets = surface.find_entities_filtered({
          position = task.pos,
          radius = task.radius,
          type = {"unit", "unit-spawner", "turret"}
        })
        for j = 1, #targets do
          local t = targets[j]
          if t.valid then
            t.damage(150, dmg_force, "acid")
          end
        end
      end

    elseif task_type == "reboot" then
      local entity = task.entity
      if entity and entity.valid and entity.is_updatable then
        entity.disabled_by_script = false
      end

    elseif task_type == "reboot_batch" then
      local reboot_ticks = storage.emp_reboot_ticks
      local list = task.entities
      if list then
        for j = 1, #list do
          local entity = list[j]
          if entity and entity.valid and entity.is_updatable then
            local uid = entity.unit_number
            if not uid or not reboot_ticks or reboot_ticks[uid] == event.tick then
              entity.disabled_by_script = false
              if uid and reboot_ticks then
                reboot_ticks[uid] = nil
              end
            end
          end
        end
      end

    elseif task_type == "destroy_entity" then
      local entity = task.entity
      if entity and entity.valid then
        entity.destroy()
      end

    elseif task_type == "kill_plague" then
      local entity = task.entity
      if entity and entity.valid then
        entity.die()
      end

    elseif task_type == "napalm_ignite" then
      local surface = game.surfaces[task.surface_index]
      if surface and surface.valid then
        local points = task.points
        if points then
          for j = 1, #points do
            local pt = points[j]
            local p = {pt[1], pt[2]}
            surface.create_entity({name = "napalm-fire", position = p})
            if pt[3] == 2 then
              surface.create_entity({name = "big-explosion", position = p})
            elseif pt[3] == 1 then
              surface.create_entity({name = "explosion", position = p})
            end
          end
        end
      end
    end
  end

  local remaining = (storage.pending_task_count or count) - count
  if remaining <= 0 then
    storage.pending_task_count = 0
    script.on_event(defines.events.on_tick, nil)
  else
    storage.pending_task_count = remaining
  end
end

script.on_init(init_storage)
script.on_configuration_changed(init_storage)
script.on_load(ensure_tick_registered)

-- ============================================================================
-- ARTILLERY IMPACT EFFECTS (SCRIPTED MECHANICS ONLY)
-- ============================================================================
local NEST_TYPES = {"unit-spawner", "turret"}
local COMBAT_TYPES = {"unit", "unit-spawner", "turret"}

local EMP_BLACKOUT_RADIUS = 100
local EMP_BLACKOUT_TICKS = 1200 -- 20 seconds local machine blackout
local EMP_GRID_DRAIN_TICKS = 300 -- 5 seconds connected grid surge drain

local EMP_ELECTRIC_TYPES = {
  "accumulator", "assembling-machine", "beacon", "electric-turret",
  "furnace", "inserter", "lab", "lamp", "mining-drill", "pump",
  "radar", "roboport", "rocket-silo", "agricultural-tower"
}

local function spawn_cloud_positions(origin, spread_radius)
  local positions = {origin}
  local num_extra = math.random(5, 8)
  for _ = 1, num_extra do
    local angle = math.random() * 2 * math.pi
    local dist = math.random() * spread_radius
    positions[#positions + 1] = {
      x = origin.x + (math.cos(angle) * dist),
      y = origin.y + (math.sin(angle) * dist)
    }
  end
  return positions
end

script.on_event(defines.events.on_script_trigger_effect, function(event)
  local effect_id = event.effect_id
  local surface_index = event.surface_index
  local surface = game.surfaces[surface_index]
  local pos = event.target_position

  if not surface or not pos then return end

  local force = (event.source_entity and event.source_entity.valid) and event.source_entity.force or game.forces.player
  local tick = event.tick

  if effect_id == "cluster_artillery" then
    for _ = 1, 15 do
      local r = math.random(2, 14)
      local theta = math.random() * 2 * math.pi
      local offset = {x = pos.x + (r * math.cos(theta)), y = pos.y + (r * math.sin(theta))}
      surface.create_entity({
        name = "cluster-grenade",
        position = pos,
        target = offset,
        force = force,
        speed = 0.5
      })
    end

  elseif effect_id == "chemical_artillery" then
    local nest_targets = surface.find_entities_filtered({position = pos, radius = 12, type = NEST_TYPES})
    for i = 1, #nest_targets do
      local nest = nest_targets[i]
      if nest.valid and nest.health then
        nest.damage(15000, force, "acid")
      end
    end

    local cloud_positions = spawn_cloud_positions(pos, 18)
    for i = 1, #cloud_positions do
      local c_pos = cloud_positions[i]
      surface.create_entity({name = "poison-cloud", position = c_pos})
      for s = 1, 15 do
        schedule_task(tick + (s * 120), {
          type = "chemical_tick",
          surface_index = surface_index,
          pos = c_pos,
          radius = 8,
          force = force
        })
      end
    end

  elseif effect_id == "emp_artillery" then
    local force_name = force.name
    local reboot_ticks = storage.emp_reboot_ticks
    if not reboot_ticks then
      reboot_ticks = {}
      storage.emp_reboot_ticks = reboot_ticks
    end

    local wake_tick = tick + EMP_BLACKOUT_TICKS
    local disabled_batch = {}

    -- 1. Enemy lightning arcs + unit stun (Radius 20)
    local targets = surface.find_entities_filtered({position = pos, radius = 20})
    for i = 1, #targets do
      local t = targets[i]
      if t.valid and t.health and t.health > 0 and t.force.name ~= force_name then
        surface.create_entity({
          name = "electric-beam",
          position = pos,
          source_position = pos,
          target = t,
          duration = 30
        })
        t.damage(800, force, "electric")

        if t.valid and t.health > 0 and t.type == "unit" and t.is_updatable then
          t.disabled_by_script = true
          if t.unit_number then reboot_ticks[t.unit_number] = wake_tick end
          disabled_batch[#disabled_batch + 1] = t
        end
      end
    end

    -- 2. Local EMP blackout & capacitor/buffer wipe (Radius 100, affects all forces)
    local electric_entities = surface.find_entities_filtered({
      position = pos,
      radius = EMP_BLACKOUT_RADIUS,
      type = EMP_ELECTRIC_TYPES
    })
    for i = 1, #electric_entities do
      local e = electric_entities[i]
      if e.valid then
        local buf = e.electric_buffer_size
        if buf and buf > 0 then
          e.energy = 0
          if e.is_updatable then
            e.disabled_by_script = true
            if e.unit_number then reboot_ticks[e.unit_number] = wake_tick end
            disabled_batch[#disabled_batch + 1] = e
          end
        end
      end
    end

    if #disabled_batch > 0 then
      schedule_task(wake_tick, {
        type = "reboot_batch",
        entities = disabled_batch
      })
    end

    -- 3. Connected grid surge drain (1 hidden C++ drain per unique electric network)
    local poles = surface.find_entities_filtered({
      position = pos,
      radius = EMP_BLACKOUT_RADIUS,
      type = "electric-pole"
    })
    local drained_networks = {}
    for i = 1, #poles do
      local pole = poles[i]
      if pole.valid then
        local net_id = pole.electric_network_id
        if net_id and not drained_networks[net_id] then
          drained_networks[net_id] = true
          local drain = surface.create_entity({
            name = "emp-grid-drain",
            position = pole.position,
            force = pole.force
          })
          if drain and drain.valid then
            schedule_task(tick + EMP_GRID_DRAIN_TICKS, {
              type = "destroy_entity",
              entity = drain
            })
          end
        end
      end
    end

  elseif effect_id == "plague_artillery" then
    local nest_targets = surface.find_entities_filtered({position = pos, radius = 12, type = NEST_TYPES})
    for i = 1, #nest_targets do
      local nest = nest_targets[i]
      if nest.valid and nest.health then
        nest.damage(15000, force, "acid")
      end
    end

    local frenzy_force = game.forces["plague_frenzy"]
    local cloud_positions = spawn_cloud_positions(pos, 18)
    for i = 1, #cloud_positions do
      local c_pos = cloud_positions[i]
      surface.create_entity({name = "plague-cloud", position = c_pos})

      local targets = surface.find_entities_filtered({
        position = c_pos,
        radius = 12,
        force = "enemy",
        type = COMBAT_TYPES
      })
      for j = 1, #targets do
        local t = targets[j]
        if t.valid and t.health then
          t.damage(150, force, "acid")
        end

        if t.valid and frenzy_force and math.random() <= 0.35 then
          t.force = frenzy_force
          if t.type == "unit" then
            schedule_task(tick + 1800, {
              type = "kill_plague",
              entity = t
            })
          end
        end
      end

      for s = 1, 10 do
        schedule_task(tick + (s * 60), {
          type = "chemical_tick",
          surface_index = surface_index,
          pos = c_pos,
          radius = 12,
          force = force
        })
      end
    end

  elseif effect_id == "napalm_artillery" then
    local max_radius = 18
    local wave_speed = 0.45 -- Synced to napalm shockwave speed in data-final-fixes.lua
    local buckets_by_delay = {}

    local function queue_flame(x, y, boom_tier)
      local dx = x - pos.x
      local dy = y - pos.y
      local dist = math.sqrt(dx * dx + dy * dy)
      local delay = math.floor((dist / wave_speed) + math.random(0, 8))

      if delay <= 2 then
        local p = {x, y}
        surface.create_entity({name = "napalm-fire", position = p})
        if boom_tier == 2 then
          surface.create_entity({name = "big-explosion", position = p})
        elseif boom_tier == 1 then
          surface.create_entity({name = "explosion", position = p})
        end
      else
        local slice = math.max(1, math.floor(delay / 4) * 4)
        local list = buckets_by_delay[slice]
        if not list then
          list = {}
          buckets_by_delay[slice] = list
        end
        list[#list + 1] = {x, y, boom_tier}
      end
    end

    -- 1. Scorching ground-zero core (radius 0–6)
    local core_count = math.random(18, 26)
    for _ = 1, core_count do
      local angle = math.random() * 2 * math.pi
      local r = math.sqrt(math.random()) * 6
      local boom = (math.random() < 0.22) and 1 or 0
      queue_flame(pos.x + math.cos(angle) * r, pos.y + math.sin(angle) * r, boom)
    end

    -- 2. Asymmetric conflagration lobes (5–7 stretched fire pockets)
    local lobe_count = math.random(5, 7)
    local base_rot = math.random() * 2 * math.pi
    for l = 1, lobe_count do
      local lobe_angle = base_rot + (l * (2 * math.pi / lobe_count)) + (math.random() - 0.5) * 0.9
      local lobe_dist = 5 + math.random() * (max_radius * 0.58)
      local cx = pos.x + math.cos(lobe_angle) * lobe_dist
      local cy = pos.y + math.sin(lobe_angle) * lobe_dist

      local lobe_rx = 3.5 + math.random() * 4
      local lobe_ry = 2.5 + math.random() * 2.5
      local stretch_rot = lobe_angle + (math.random() - 0.5) * 1.2
      local cos_r, sin_r = math.cos(stretch_rot), math.sin(stretch_rot)

      local pocket_flames = math.random(12, 18)
      for _ = 1, pocket_flames do
        local a = math.random() * 2 * math.pi
        local d = math.random() ^ 0.65
        local lx = math.cos(a) * d * lobe_rx
        local ly = math.sin(a) * d * lobe_ry
        local fx = cx + (lx * cos_r - ly * sin_r)
        local fy = cy + (lx * sin_r + ly * cos_r)

        local roll = math.random()
        local boom = 0
        if roll < 0.06 then
          boom = 2 -- Occasional secondary fuel-air fireball
        elseif roll < 0.22 then
          boom = 1 -- Standard explosion flash & smoke puff
        end
        queue_flame(fx, fy, boom)
      end
    end

    -- 3. Ragged outer splatter & burning embers (reaches ~11–20 tiles)
    local ember_count = math.random(18, 28)
    for _ = 1, ember_count do
      local angle = math.random() * 2 * math.pi
      local r = (max_radius * 0.6) + math.random() * (max_radius * 0.5)
      local boom = (math.random() < 0.14) and 1 or 0
      queue_flame(pos.x + math.cos(angle) * r, pos.y + math.sin(angle) * r, boom)
    end

	for slice, points in pairs(buckets_by_delay) do
      schedule_task(tick + slice, {
        type = "napalm_ignite",
        surface_index = surface_index,
        points = points
      })
    end
  end
end)