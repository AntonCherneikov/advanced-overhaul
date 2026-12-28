local thermal           = require("scripts.thermal-shunt")
require("scripts.compute-array")
local orbital_lab       = require("scripts.orbital-research-laboratory")
local ai_agents         = require("scripts.ai-agents")
local ai_faction        = require("scripts.ai-faction")
local aperture          = require("scripts.subspace-aperture")
local aperture_manifest = require("prototypes.subspace-aperture-manifest")
local deflector         = require("scripts.deflector-controller")
local reactor_ctrl      = require("scripts.reactor-controller")

local ORBITAL_NAME   = "field-projector"
local PLANETARY_NAME = "planetary-field-projector"
local SEGMENT_NAME   = "planetary-field-projector-segment"

-- ============================================================================
-- CONFIGURATION
-- ============================================================================

local ORBITAL_CONFIG = {
  radius = 32,
  impact_offset = 1.5,
  update_interval = 4,          -- Bucketed across 4 ticks (15 checks/sec)
  parked_interval = 45,         -- Slow scan when space platform speed == 0
  empty_backoff = 12,           -- Skip cycles when no asteroids are nearby
  min_active_energy = 25e6,     -- 25 MJ collapse floor
  reboot_energy = 180e6,        -- 30% of 600 MJ to re-ignite cleanly in orange
  reboot_cooldown = 420,        -- 7 seconds (420 ticks) lockup
  deflect_push = 3.5,
  ablation_damage = 800,
  base_impact_energy = 9e6,     -- 9 MJ base drain (scales by asteroid size)
  warning_ratio = 0.70,         -- One-shot warning alarm threshold
  warning_reset_ratio = 0.82,   -- Hysteresis reset back in cyan
  sound_cooldown = 8,
  arc_cooldown = 4,
  idle_brightness = 0.16,
  arc_brightness = 0.80,
  impact_brightness = 0.95,
  show_idle_dome = true
}

local PLANETARY_CONFIG = {
  arc_radius_px = 465,          -- Distance in px from (512, 512) center to glowing arc rim
  wall_distance = 17.0,         -- 14 tiles ahead of the 4x6 projector's front edge
  arc_half_angle_deg = 28,      -- Matches native preview turn_range = 56/360 (~16 tiles wide)
  segment_count = 21,           -- 21 segments along ~16.6-tile arc (~0.83 tile spacing = airtight)
  arc_scale_mult = 1.0,         -- >1 pushes visual arc outward, <1 pulls inward
  min_active_energy = 10e6,     -- 10 MJ collapse floor
  reboot_energy = 45e6,         -- 30% of 150 MJ to re-project cleanly in orange
  reboot_cooldown = 420,        -- 7 seconds (420 ticks) lockup on collapse
  heal_interval = 10,           -- Dirty-list regen cadence (ticks)
  power_check_interval = 60,    -- Low-cost brownout & recharge tint sweep once per second
  energy_per_hp = 80000,        -- 80 kJ/HP
  max_heal_per_cycle = 250,     -- Up to 1500 HP/s healing so energy pool absorbs waves before segment snaps
  warning_ratio = 0.70,         -- One-shot warning alarm on orange entry
  warning_reset_ratio = 0.82,   -- Hysteresis reset back in cyan
  impact_cooldown = 6,
  arc_cooldown = 4,
  arc_ttl = 18,
  sound_cooldown = 10,
  idle_brightness = 0.16,
  arc_brightness = 0.80,
  impact_brightness = 0.95
}

local ORBITAL_SPRITE_SIZE_PX = 1024
local ORBITAL_RIM_PADDING    = 1.08
local ORBITAL_SPRITE_SCALE   = ((ORBITAL_CONFIG.radius * 2 * 32) / ORBITAL_SPRITE_SIZE_PX) * ORBITAL_RIM_PADDING

local SIZE_MULTIPLIER = {
  small  = 1.0,
  medium = 2.0,
  big    = 4.0,
  huge   = 8.0
}
local MULTIPLIER_CACHE = {}

local DIR_VECTORS = {
  [defines.direction.north] = {fx =  0, fy = -1, lx =  1, ly =  0, orient = 0.00},
  [defines.direction.east]  = {fx =  1, fy =  0, lx =  0, ly =  1, orient = 0.25},
  [defines.direction.south] = {fx =  0, fy =  1, lx = -1, ly =  0, orient = 0.50},
  [defines.direction.west]  = {fx = -1, fy =  0, lx =  0, ly = -1, orient = 0.75}
}

-- ============================================================================
-- SHARED HELPERS
-- ============================================================================

local function play_sound_safe(surface, path, position, volume_modifier)
  if not helpers.is_valid_sound_path(path) then return end
  surface.play_sound({
    path = path,
    position = position,
    volume_modifier = volume_modifier
  })
end

-- Healthy cyan (80-100%) -> quick amber snap (70-80%) -> wide struggling orange (25-70%) -> crimson (0-25%)
local function get_shield_tint(ratio, brightness)
  ratio = math.max(0, math.min(1, ratio))
  brightness = brightness or 0.85

  local r, g, b
  if ratio >= 0.80 then
    r, g, b = 0.35, 0.92, 1.00
  elseif ratio >= 0.70 then
    local t = (ratio - 0.70) / 0.10
    r = 1.00 * (1 - t) + 0.35 * t
    g = 0.68 * (1 - t) + 0.92 * t
    b = 0.10 * (1 - t) + 1.00 * t
  elseif ratio >= 0.25 then
    local t = (ratio - 0.25) / 0.45
    r = 1.00
    g = 0.38 * (1 - t) + 0.68 * t
    b = 0.05 * (1 - t) + 0.10 * t
  else
    local t = ratio / 0.25
    r = 1.00
    g = 0.10 * (1 - t) + 0.38 * t
    b = 0.05
  end

  if ratio < 0.70 then
    local strain = (0.70 - ratio) / 0.70
    brightness = math.min(1.0, brightness * (1 + 0.65 * strain))
  end

  return {r = r * brightness, g = g * brightness, b = b * brightness, a = 1}
end

local function init_storage()
  storage.projectors = storage.projectors or {}
  if not storage.buckets then
    storage.buckets = {}
    for i = 0, ORBITAL_CONFIG.update_interval - 1 do
      storage.buckets[i] = {}
    end
  end
  storage.planetary_projectors = storage.planetary_projectors or {}
  storage.segment_owners = storage.segment_owners or {}
  storage.dirty_planetary_shields = storage.dirty_planetary_shields or {}
end

local on_tick_handler

local function has_any_projectors()
  return (storage and storage.projectors and next(storage.projectors) ~= nil)
      or (storage and storage.planetary_projectors and next(storage.planetary_projectors) ~= nil)
end

local function update_tick_registration()
  if has_any_projectors() then
    script.on_event(defines.events.on_tick, on_tick_handler)
  else
    script.on_event(defines.events.on_tick, nil)
  end
end

-- ============================================================================
-- ORBITAL FIELD PROJECTOR (360° ASTEROID DEFLECTOR)
-- ============================================================================

local function get_asteroid_multiplier(name)
  local cached = MULTIPLIER_CACHE[name]
  if cached then return cached end

  local mult = 1.5
  for prefix, value in pairs(SIZE_MULTIPLIER) do
    if string.find(name, prefix, 1, true) then
      mult = value
      break
    end
  end
  MULTIPLIER_CACHE[name] = mult
  return mult
end

local function destroy_orbital_visuals(entry)
  if entry.dome and entry.dome.valid then
    entry.dome.destroy()
  end
  entry.dome = nil
end

local function ensure_orbital_visuals(entry, ratio)
  if not ORBITAL_CONFIG.show_idle_dome then return end
  local entity = entry.entity
  if not (entity and entity.valid) then return end

  local step = math.floor(math.max(0, math.min(1, ratio)) * 20)
  if not (entry.dome and entry.dome.valid) then
    entry.dome = rendering.draw_sprite({
      sprite = "field-projector-shield-dome",
      target = entity,
      surface = entry.surface,
      x_scale = ORBITAL_SPRITE_SCALE,
      y_scale = ORBITAL_SPRITE_SCALE,
      tint = get_shield_tint(ratio, ORBITAL_CONFIG.idle_brightness),
      visible = entry.active,
      render_layer = "light-effect"
    })
    entry.last_tint_step = step
    entry.last_visible = entry.active
  else
    if step ~= entry.last_tint_step then
      entry.dome.color = get_shield_tint(ratio, ORBITAL_CONFIG.idle_brightness)
      entry.last_tint_step = step
    end
    if entry.active ~= entry.last_visible then
      entry.dome.visible = entry.active
      entry.last_visible = entry.active
    end
  end
end

local function spawn_orbital_impact(surface, position, mult, tint)
  local impact_scale = 0.45 * math.sqrt(mult)
  rendering.draw_sprite({
    sprite = "field-projector-shield-impact",
    target = position,
    surface = surface,
    x_scale = impact_scale,
    y_scale = impact_scale,
    orientation = math.random(),
    tint = tint,
    time_to_live = 12,
    render_layer = "light-effect"
  })
end

local function spawn_orbital_arc(entity, surface, nx, ny, tint)
  local orientation = (math.atan2(ny, nx) / (2 * math.pi) + 0.25) % 1
  rendering.draw_sprite({
    sprite = "field-projector-shield-arc",
    target = entity,
    surface = surface,
    x_scale = ORBITAL_SPRITE_SCALE,
    y_scale = ORBITAL_SPRITE_SCALE,
    orientation = orientation,
    tint = tint,
    time_to_live = 18,
    render_layer = "light-effect"
  })
end

local function collapse_orbital(entry, tick)
  local mods = deflector.get_modifiers(entry)
  entry.active = false
  entry.reboot_tick = tick + math.floor(ORBITAL_CONFIG.reboot_cooldown * mods.reboot_mult)
  entry.orange_warned = true

  if entry.dome and entry.dome.valid then
    entry.dome.visible = false
    entry.last_visible = false
  end

  local entity = entry.entity
  if entity and entity.valid then
    play_sound_safe(entry.surface, "field-projector-overload-sound", entry.center, 1.0)
    rendering.draw_circle({
      color = {r = 1.0, g = 0.25, b = 0.15, a = 0.7},
      radius = ORBITAL_CONFIG.radius,
      width = 5,
      filled = false,
      target = entity,
      surface = entry.surface,
      time_to_live = 15,
      render_layer = "light-effect"
    })
  end
end

local function register_orbital(entity)
  if not (entity and entity.valid and entity.name == ORBITAL_NAME) then return end
  init_storage()

  local id = entity.unit_number
  if storage.projectors[id] then return end

  local surface = entity.surface
  local buffer = entity.electric_buffer_size
  local active = entity.energy >= ORBITAL_CONFIG.min_active_energy
  local ratio = (buffer > 0) and (entity.energy / buffer) or 0

  local entry = {
    entity = entity,
    surface = surface,
    platform = surface.platform,
    center = entity.position,
    force = entity.force,
    buffer = buffer,
    active = active,
    reboot_tick = 0,
    next_scan_tick = 0,
    last_sound_tick = 0,
    last_arc_tick = 0,
    last_tint_step = -1,
    last_visible = nil,
    dome = nil,
    orange_warned = (buffer <= 0) or (ratio < ORBITAL_CONFIG.warning_ratio)
  }

  storage.projectors[id] = entry
  storage.buckets[id % ORBITAL_CONFIG.update_interval][id] = entry
  ensure_orbital_visuals(entry, ratio)
  deflector.sync_entry(entry)
  update_tick_registration()
end

local function unregister_orbital(entity, event)
  if not (entity and entity.valid and entity.name == ORBITAL_NAME) then return end
  if not storage.projectors then return end

  local id = entity.unit_number
  local entry = storage.projectors[id]
  if entry then
    deflector.return_on_removed(entry, event)
    destroy_orbital_visuals(entry)
    storage.projectors[id] = nil
    if storage.buckets then
      local bucket = storage.buckets[id % ORBITAL_CONFIG.update_interval]
      if bucket then bucket[id] = nil end
    end
    update_tick_registration()
  end
end

local function process_orbital(entry, tick)
  if tick < entry.next_scan_tick then return end

  local entity = entry.entity
  local surface = entry.surface
  local energy = entity.energy
  local buffer = entry.buffer or entity.electric_buffer_size
  local ratio = (buffer > 0) and (energy / buffer) or 0

  if not entry.active then
    if tick >= entry.reboot_tick and energy >= ORBITAL_CONFIG.reboot_energy then
      entry.active = true
      ensure_orbital_visuals(entry, ratio)
      play_sound_safe(surface, "field-projector-reboot-sound", entry.center, 1.0)
    end
    return
  end

  if energy < ORBITAL_CONFIG.min_active_energy then
    collapse_orbital(entry, tick)
    return
  end

  ensure_orbital_visuals(entry, ratio)

  if ratio < ORBITAL_CONFIG.warning_ratio then
    if not entry.orange_warned then
      entry.orange_warned = true
      play_sound_safe(surface, "field-projector-warning-sound", entry.center, 0.9)
    end
  elseif ratio >= ORBITAL_CONFIG.warning_reset_ratio then
    entry.orange_warned = false
  end

  local center = entry.center
  local asteroids = surface.find_entities_filtered({
    position = center,
    radius = ORBITAL_CONFIG.radius,
    type = "asteroid"
  })

  if #asteroids == 0 then
    local platform = entry.platform
    if platform and platform.valid and platform.speed == 0 then
      entry.next_scan_tick = tick + ORBITAL_CONFIG.parked_interval
    else
      entry.next_scan_tick = tick + ORBITAL_CONFIG.empty_backoff
    end
    return
  end

  entry.next_scan_tick = 0

  local mods = deflector.get_modifiers(entry)
  local ablation_dmg = ORBITAL_CONFIG.ablation_damage * mods.output_mult
  local impact_tint = get_shield_tint(ratio, ORBITAL_CONFIG.impact_brightness)
  local arc_tint = get_shield_tint(ratio, ORBITAL_CONFIG.arc_brightness)

  for _, asteroid in pairs(asteroids) do
    if asteroid.valid then
      local apos = asteroid.position
      local dx = apos.x - center.x
      local dy = apos.y - center.y
      local dist = math.sqrt(dx * dx + dy * dy)
      if dist < 0.01 then dx, dy, dist = 0, -1, 1 end

      local nx = dx / dist
      local ny = dy / dist
      local mult = get_asteroid_multiplier(asteroid.name)
      local cost = ORBITAL_CONFIG.base_impact_energy * mult * mods.drain_mult

      entity.energy = math.max(0, entity.energy - cost)

      local flash_pos = {
        x = center.x + nx * (ORBITAL_CONFIG.radius + ORBITAL_CONFIG.impact_offset),
        y = center.y + ny * (ORBITAL_CONFIG.radius + ORBITAL_CONFIG.impact_offset)
      }
      spawn_orbital_impact(surface, flash_pos, mult, impact_tint)

      if tick - entry.last_arc_tick >= ORBITAL_CONFIG.arc_cooldown then
        spawn_orbital_arc(entity, surface, nx, ny, arc_tint)
        entry.last_arc_tick = tick
      end

      if tick - entry.last_sound_tick >= ORBITAL_CONFIG.sound_cooldown then
        play_sound_safe(surface, "field-projector-impact-sound", flash_pos, 0.8)
        entry.last_sound_tick = tick
      end

      local target_dist = ORBITAL_CONFIG.radius + (ORBITAL_CONFIG.deflect_push / math.sqrt(mult))
      asteroid.teleport({
        center.x + nx * target_dist,
        center.y + ny * target_dist
      })

      if asteroid.valid and ablation_dmg > 0 then
        local remaining = asteroid.health - ablation_dmg
        if remaining <= 0 then
          asteroid.die(entry.force)
        else
          asteroid.health = remaining
        end
      end

      if entity.energy < ORBITAL_CONFIG.min_active_energy then
        collapse_orbital(entry, tick)
        break
      end
    end
  end
end

-- ============================================================================
-- PLANETARY FIELD PROJECTOR (DIRECTIONAL CURVED BARRIER)
-- ============================================================================

local function clear_planetary_wall(entry)
  if entry.segments then
    for _, seg in pairs(entry.segments) do
      if seg and seg.valid then
        if storage.segment_owners then
          storage.segment_owners[seg.unit_number] = nil
        end
        seg.destroy()
      end
    end
  end
  entry.segments = {}

  if entry.arc and entry.arc.valid then
    entry.arc.destroy()
  end
  entry.arc = nil
end

local function set_planetary_custom_status(entry, energy, buffer, tick)
  local entity = entry.entity
  if not (entity and entity.valid) then return end

  local cur_mj = math.floor((energy / 1e6) + 0.5)
  local max_mj = math.floor((buffer / 1e6) + 0.5)
  local ratio = (buffer > 0) and (energy / buffer) or 0
  local pct = math.floor(ratio * 100 + 0.5)

  local state_key, diode, text
  if not entry.active then
    local secs = math.max(0, math.ceil((entry.reboot_tick - (tick or 0)) / 60))
    state_key = "off:" .. cur_mj .. ":" .. secs
    diode = defines.entity_status_diode.red
    if secs > 0 then
      text = string.format("Overloaded (reboot in %ds) — %d / %d MJ", secs, cur_mj, max_mj)
    else
      text = string.format("Recharging shield — %d / %d MJ (%d%%)", cur_mj, max_mj, pct)
    end
  elseif ratio < PLANETARY_CONFIG.warning_ratio then
    state_key = "warn:" .. cur_mj
    diode = defines.entity_status_diode.yellow
    text = string.format("Shield straining — %d / %d MJ (%d%%)", cur_mj, max_mj, pct)
  else
    state_key = "ok:" .. cur_mj
    diode = defines.entity_status_diode.green
    text = string.format("Shield active — %d / %d MJ (%d%%)", cur_mj, max_mj, pct)
  end

  if state_key ~= entry.last_status_key then
    entity.custom_status = {
      diode = diode,
      label = {"", text}
    }
    entry.last_status_key = state_key
  end
end

local function update_planetary_status(entry, ratio, tick)
  if not (entry.active and entry.entity and entry.entity.valid) then return end

  local entity = entry.entity
  local buffer = entry.buffer or entity.electric_buffer_size
  set_planetary_custom_status(entry, entity.energy, buffer, tick)

  if entry.arc and entry.arc.valid then
    local step = math.floor(math.max(0, math.min(1, ratio)) * 20)
    if step ~= entry.last_tint_step then
      entry.arc.color = get_shield_tint(ratio, PLANETARY_CONFIG.idle_brightness)
      entry.last_tint_step = step
    end
  end

  if ratio < PLANETARY_CONFIG.warning_ratio then
    if not entry.orange_warned then
      entry.orange_warned = true
      play_sound_safe(entity.surface, "field-projector-warning-sound", entity.position, 0.75)
    end
  elseif ratio >= PLANETARY_CONFIG.warning_reset_ratio then
    entry.orange_warned = false
  end
end

local function spawn_planetary_arc_flare(entry, ratio)
  local entity = entry.entity
  if not (entity and entity.valid and entry.arc_scale and entry.orient) then return end

  rendering.draw_sprite({
    sprite = "planetary-field-projector-shield-arc",
    target = entity,
    surface = entity.surface,
    x_scale = entry.arc_scale,
    y_scale = entry.arc_scale,
    orientation = entry.orient,
    tint = get_shield_tint(ratio, PLANETARY_CONFIG.arc_brightness),
    time_to_live = PLANETARY_CONFIG.arc_ttl,
    render_layer = "light-effect"
  })
end

local function spawn_planetary_wall(entry)
  clear_planetary_wall(entry)
  local entity = entry.entity
  if not (entity and entity.valid) then return end

  init_storage()

  local vec = DIR_VECTORS[entity.direction] or DIR_VECTORS[defines.direction.north]
  local pos = entity.position
  local surface = entity.surface
  local force = entity.force

  local count = PLANETARY_CONFIG.segment_count
  local half_rad = math.rad(PLANETARY_CONFIG.arc_half_angle_deg)
  local dist = PLANETARY_CONFIG.wall_distance

  for idx = 0, count - 1 do
    local t = (count > 1) and ((idx / (count - 1)) * 2 - 1) or 0
    local theta = t * half_rad
    local fwd = dist * math.cos(theta)
    local lat = dist * math.sin(theta)

    local sx = pos.x + vec.fx * fwd + vec.lx * lat
    local sy = pos.y + vec.fy * fwd + vec.ly * lat

    local seg = surface.create_entity({
      name = SEGMENT_NAME,
      position = {sx, sy},
      force = force,
      create_build_effect_smoke = false
    })
    if seg and seg.valid then
      table.insert(entry.segments, seg)
      storage.segment_owners[seg.unit_number] = entity.unit_number
    end
  end

  local arc_scale = ((dist * 32) / PLANETARY_CONFIG.arc_radius_px) * PLANETARY_CONFIG.arc_scale_mult
  local buffer = entry.buffer or entity.electric_buffer_size
  local ratio = (buffer > 0) and (entity.energy / buffer) or 1

  entry.arc_scale = arc_scale
  entry.orient = vec.orient
  entry.arc = rendering.draw_sprite({
    sprite = "planetary-field-projector-shield-arc",
    target = entity,
    surface = surface,
    x_scale = arc_scale,
    y_scale = arc_scale,
    orientation = vec.orient,
    tint = get_shield_tint(ratio, PLANETARY_CONFIG.idle_brightness),
    render_layer = "light-effect"
  })
  entry.last_tint_step = math.floor(math.max(0, math.min(1, ratio)) * 20)
  entry.active = true
  set_planetary_custom_status(entry, entity.energy, buffer, 0)
end

local function collapse_planetary_wall(entry, tick)
  local entity = entry.entity
  local arc_scale = entry.arc_scale
  local orient = entry.orient
  local mods = deflector.get_modifiers(entry)

  clear_planetary_wall(entry)
  entry.active = false
  entry.reboot_tick = tick + math.floor(PLANETARY_CONFIG.reboot_cooldown * mods.reboot_mult)
  entry.orange_warned = true
  storage.dirty_planetary_shields[entry.id] = true

  if entity and entity.valid then
    set_planetary_custom_status(entry, entity.energy, entry.buffer or entity.electric_buffer_size, tick)
    play_sound_safe(entity.surface, "field-projector-overload-sound", entity.position, 0.75)
    if arc_scale and orient then
      rendering.draw_sprite({
        sprite = "planetary-field-projector-shield-arc",
        target = entity,
        surface = entity.surface,
        x_scale = arc_scale,
        y_scale = arc_scale,
        orientation = orient,
        tint = {r = 1.0, g = 0.20, b = 0.10, a = 1},
        time_to_live = 15,
        render_layer = "light-effect"
      })
    end
  end
end

local function register_planetary(entity)
  if not (entity and entity.valid and entity.name == PLANETARY_NAME) then return end
  init_storage()

  local id = entity.unit_number
  if storage.planetary_projectors[id] then return end

  local buffer = entity.electric_buffer_size
  local ratio = (buffer > 0) and (entity.energy / buffer) or 0

  local entry = {
    id = id,
    entity = entity,
    surface = entity.surface,
    buffer = buffer,
    active = false,
    reboot_tick = 0,
    last_impact_tick = 0,
    last_arc_tick = 0,
    last_sound_tick = 0,
    last_tint_step = -1,
    last_status_key = nil,
    orange_warned = (buffer <= 0) or (ratio < PLANETARY_CONFIG.warning_ratio),
    arc_scale = nil,
    orient = nil,
    segments = {},
    arc = nil
  }
  storage.planetary_projectors[id] = entry

  if entity.energy >= PLANETARY_CONFIG.min_active_energy then
    spawn_planetary_wall(entry)
  else
    set_planetary_custom_status(entry, entity.energy, buffer, 0)
    storage.dirty_planetary_shields[id] = true
  end

  deflector.sync_entry(entry)
  update_tick_registration()
end

local function unregister_planetary(entity, event)
  if not (entity and entity.valid and entity.name == PLANETARY_NAME) then return end
  if not storage.planetary_projectors then return end

  local id = entity.unit_number
  local entry = storage.planetary_projectors[id]
  if entry then
    deflector.return_on_removed(entry, event)
    clear_planetary_wall(entry)
    storage.planetary_projectors[id] = nil
    if storage.dirty_planetary_shields then
      storage.dirty_planetary_shields[id] = nil
    end
    update_tick_registration()
  end
end

local function process_dirty_planetary_shields(tick)
  local pruned = false

  for id, _ in pairs(storage.dirty_planetary_shields) do
    local entry = storage.planetary_projectors[id]
    if not (entry and entry.entity and entry.entity.valid) then
      if entry then
        deflector.return_on_removed(entry, nil)
        clear_planetary_wall(entry)
      end
      storage.dirty_planetary_shields[id] = nil
      storage.planetary_projectors[id] = nil
      pruned = true
    else
      local entity = entry.entity
      local energy = entity.energy

      if not entry.active then
        if tick >= entry.reboot_tick and energy >= PLANETARY_CONFIG.reboot_energy then
          spawn_planetary_wall(entry)
          play_sound_safe(entity.surface, "field-projector-reboot-sound", entity.position, 0.75)
        else
          set_planetary_custom_status(entry, energy, entry.buffer or entity.electric_buffer_size, tick)
        end
      elseif energy < PLANETARY_CONFIG.min_active_energy then
        collapse_planetary_wall(entry, tick)
      else
        local mods = deflector.get_modifiers(entry)
        local max_heal = math.floor(PLANETARY_CONFIG.max_heal_per_cycle * mods.output_mult)
        local cost_per_hp = PLANETARY_CONFIG.energy_per_hp * mods.drain_mult

        local still_damaged = false
        for _, seg in pairs(entry.segments) do
          if seg and seg.valid then
            local missing = seg.max_health - seg.health
            if missing > 0 then
              local heal = math.min(missing, max_heal)
              local cost = heal * cost_per_hp
              if entity.energy >= cost + PLANETARY_CONFIG.min_active_energy then
                entity.energy = entity.energy - cost
                seg.health = seg.health + heal
                if seg.health < seg.max_health then
                  still_damaged = true
                end
              else
                collapse_planetary_wall(entry, tick)
                still_damaged = true
                break
              end
            end
          end
        end

        if entry.active then
          local buffer = entry.buffer or entity.electric_buffer_size
          local ratio = (buffer > 0) and (entity.energy / buffer) or 0
          update_planetary_status(entry, ratio, tick)

          if not still_damaged and (buffer <= 0 or entity.energy >= buffer - 1e5) then
            storage.dirty_planetary_shields[id] = nil
          end
        end
      end
    end
  end

  return pruned
end

-- ============================================================================
-- UNIFIED SCAN & EVENT FILTERS
-- ============================================================================

local function scan_all_projectors()
  init_storage()

  storage.buckets = {}
  for i = 0, ORBITAL_CONFIG.update_interval - 1 do
    storage.buckets[i] = {}
  end

  for id, entry in pairs(storage.projectors) do
    if entry.entity and entry.entity.valid then
      local entity = entry.entity
      entry.surface = entry.surface or entity.surface
      entry.platform = entry.surface.platform
      entry.center = entry.center or entity.position
      entry.force = entry.force or entity.force
      entry.buffer = entity.electric_buffer_size
      entry.next_scan_tick = entry.next_scan_tick or 0
      entry.last_sound_tick = entry.last_sound_tick or 0
      entry.last_arc_tick = entry.last_arc_tick or 0
      entry.last_tint_step = -1
      storage.buckets[id % ORBITAL_CONFIG.update_interval][id] = entry
      deflector.sync_entry(entry)
    else
      deflector.return_on_removed(entry, nil)
      destroy_orbital_visuals(entry)
      storage.projectors[id] = nil
    end
  end

  for id, entry in pairs(storage.planetary_projectors) do
    if entry.entity and entry.entity.valid then
      local entity = entry.entity
      entry.surface = entry.surface or entity.surface
      entry.buffer = entity.electric_buffer_size
      entry.last_impact_tick = entry.last_impact_tick or 0
      entry.last_arc_tick = entry.last_arc_tick or 0
      entry.last_sound_tick = entry.last_sound_tick or 0
      entry.last_tint_step = -1
      entry.last_status_key = nil
      if entry.active then
        spawn_planetary_wall(entry)
      else
        set_planetary_custom_status(entry, entity.energy, entry.buffer, 0)
        storage.dirty_planetary_shields[id] = true
      end
      deflector.sync_entry(entry)
    else
      deflector.return_on_removed(entry, nil)
      clear_planetary_wall(entry)
      storage.planetary_projectors[id] = nil
      storage.dirty_planetary_shields[id] = nil
    end
  end

  for _, surface in pairs(game.surfaces) do
    local found = surface.find_entities_filtered({name = {ORBITAL_NAME, PLANETARY_NAME}})
    for _, entity in pairs(found) do
      if entity.name == ORBITAL_NAME then
        register_orbital(entity)
      elseif entity.name == PLANETARY_NAME then
        register_planetary(entity)
      end
    end
  end

  update_tick_registration()
end

-- Build exact C++-side EventFilters covering every entity tracked by our modules
local function build_entity_filter(name_set, type_list)
  local filter = {}
  local entity_protos = prototypes and prototypes.entity
  for name in pairs(name_set) do
    if not entity_protos or entity_protos[name] then
      filter[#filter + 1] = { filter = "name", name = name }
    end
  end
  if type_list then
    for _, t in ipairs(type_list) do
      filter[#filter + 1] = { filter = "type", type = t }
    end
  end
  return (#filter > 0) and filter or nil
end

local build_names = {
  [ORBITAL_NAME] = true,
  [PLANETARY_NAME] = true,
  ["compute-array"] = true,
  ["orbital-research-laboratory"] = true,
  ["aom-ai-orbital-lab"] = true,
  ["chemical-plant"] = true,
  ["subspace-aperture-anchor"] = true,
  ["subspace-aperture-gantry-dock"] = true
}

-- Explicitly include hidden AI Agent Orbital Lab clones
for t = 1, 4 do
  build_names["orbital-research-laboratory-aom-" .. t] = true
end

if aperture_manifest and aperture_manifest.slices then
  for _, s in ipairs(aperture_manifest.slices) do
    build_names["subspace-aperture-slice-" .. s.id] = true
  end
end

-- Auto-include every entity registered with scripts/thermal-shunt.lua (present and future)
if prototypes and prototypes.entity then
  for name in pairs(prototypes.entity) do
    if thermal.is_managed(name) then
      build_names[name] = true
    end
  end
end

local remove_names = {}
for name in pairs(build_names) do
  remove_names[name] = true
end

-- Swappable reactor-controller.lua families (add any new family base name here if expanded later)
local REACTOR_CTRL_FAMILIES = {
  "fusion-reactor",
  "advanced-breeder-reactor",
  "particle-accelerator",
  "radiative-thermal-manifold",
  "quantum-stabilizer"
}
for _, base in ipairs(REACTOR_CTRL_FAMILIES) do
  remove_names[base] = true
  for t = 1, 3 do
    remove_names[base .. "-aom-" .. t] = true
  end
end

local death_names = {}
for name in pairs(remove_names) do
  death_names[name] = true
end
death_names[SEGMENT_NAME] = true

-- Entity types watched by scripts/ai-faction.lua (nearby support/threat builds + siphon/hub removals)
local AI_FACTION_WATCH_TYPES = {
  "mining-drill",
  "transport-belt",
  "underground-belt",
  "splitter",
  "inserter",
  "pipe",
  "pipe-to-ground",
  "heat-pipe",
  "electric-pole",
  "logistic-container",
  "container",
  "roboport",
  "ammo-turret",
  "electric-turret",
  "fluid-turret",
  "artillery-turret",
  "wall",
  "gate"
}

local CORE_BUILD_FILTER   = build_entity_filter(build_names, nil)
local WATCH_BUILD_FILTER  = build_entity_filter(build_names, AI_FACTION_WATCH_TYPES)
local CORE_REMOVE_FILTER  = build_entity_filter(remove_names, nil)
local WATCH_REMOVE_FILTER = build_entity_filter(remove_names, AI_FACTION_WATCH_TYPES)
local CORE_DEATH_FILTER   = build_entity_filter(death_names, nil)
local WATCH_DEATH_FILTER  = build_entity_filter(death_names, AI_FACTION_WATCH_TYPES)

-- ============================================================================
-- DYNAMIC TICK & WATCH-FILTER COORDINATION
-- ============================================================================

local function get_ai_hub_surface()
  local af = storage and storage.ai_faction
  return (af and af.hub_surface) or "terminus"
end

local function wants_ai_watch_build()
  if ai_faction.needs_watch_events then
    return ai_faction.needs_watch_events()
  end
  local af = storage and storage.ai_faction
  if not af then return false end
  return af.stage == 1 or af.sub_beat == "2_eval"
end

local function wants_ai_watch_remove()
  if ai_faction.needs_remove_watch_events then
    return ai_faction.needs_remove_watch_events()
  end
  local af = storage and storage.ai_faction
  if not af then return false end
  return (af.stage or 0) >= 1
end

local function has_aperture_work()
  if aperture.has_active_work then
    return aperture.has_active_work()
  end
  if storage and storage.apertures and next(storage.apertures) ~= nil then
    return true
  end
  local g = storage and storage.aperture_gantries
  if g and g.docks and next(g.docks) ~= nil then
    return true
  end
  return false
end

local function has_ai_ghost_sweeps()
  local af = storage and storage.ai_faction
  return af ~= nil and af.pending_sweeps ~= nil and #af.pending_sweeps > 0
end

local function has_thermal_work()
  if thermal.has_entities then
    return thermal.has_entities()
  end
  if not (storage and storage.thermal_shunts) then
    -- Allow one tick for legacy self-heal scan if storage was not initialized yet
    return true
  end
  return storage.thermal_shunts.entities ~= nil and next(storage.thermal_shunts.entities) ~= nil
end

local function has_open_guis()
  local def_open  = deflector.has_open_guis ~= nil and deflector.has_open_guis() or false
  local dock_open = aperture.has_open_dock_guis ~= nil and aperture.has_open_dock_guis() or false
  return def_open or dock_open
end

local sync_ai_watch_filters
local sync_nth_tick_handlers

local function on_nth_tick_3(event)
  local ap_work = has_aperture_work()
  if ap_work then
    aperture.on_nth_tick(event)
  end

  local sweeps = has_ai_ghost_sweeps()
  if sweeps then
    ai_faction.on_tick(event)
  end

  if not (has_aperture_work() or has_ai_ghost_sweeps()) then
    script.on_nth_tick(3, nil)
  end
end

local function on_nth_tick_6(event)
  if thermal.on_nth_tick_6 then
    thermal.on_nth_tick_6(event)
  else
    thermal.on_tick(event)
  end

  if not has_thermal_work() then
    script.on_nth_tick(6, nil)
  end
end

local function on_nth_tick_12()
  deflector.refresh_open_guis()
  if aperture.refresh_open_dock_guis then
    aperture.refresh_open_dock_guis()
  end

  if not has_open_guis() then
    script.on_nth_tick(12, nil)
  end
end

local function on_nth_tick_30(event)
  ai_agents.on_tick(event)

  -- Avoid double-running ai_faction.on_tick on ticks already handled by on_nth_tick_3
  if not has_ai_ghost_sweeps() then
    ai_faction.on_tick(event)
  end

  sync_ai_watch_filters(false)

  -- Arm 3-tick sweep handler immediately if ai_faction just queued a ghost sweep
  if has_ai_ghost_sweeps() then
    script.on_nth_tick(3, on_nth_tick_3)
  end
end

sync_nth_tick_handlers = function()
  local need_3 = has_aperture_work() or has_ai_ghost_sweeps()
  script.on_nth_tick(3,  need_3 and on_nth_tick_3 or nil)
  script.on_nth_tick(6,  has_thermal_work() and on_nth_tick_6 or nil)
  script.on_nth_tick(12, has_open_guis() and on_nth_tick_12 or nil)
end

-- ============================================================================
-- LIFECYCLE & EVENT HANDLERS
-- ============================================================================

script.on_init(function()
  scan_all_projectors()
  aperture.on_init()
  thermal.on_init()
  orbital_lab.on_init()
  ai_agents.on_init()
  ai_faction.on_init()
  reactor_ctrl.on_init()
  sync_ai_watch_filters(true)
  sync_nth_tick_handlers()
end)

script.on_load(function()
  update_tick_registration()
  sync_ai_watch_filters(true)
  sync_nth_tick_handlers()
end)

script.on_configuration_changed(function()
  scan_all_projectors()
  aperture.on_configuration_changed()
  thermal.on_configuration_changed()
  orbital_lab.on_configuration_changed()
  ai_agents.on_configuration_changed()
  ai_faction.on_configuration_changed()
  reactor_ctrl.on_configuration_changed()
  sync_ai_watch_filters(true)
  sync_nth_tick_handlers()
end)

-- Forward custom Alignment Drift stage transitions to the rogue AI faction
script.on_event(ai_agents.get_drift_event_id(), function(event)
  ai_faction.on_drift_stage_changed(event)
  sync_ai_watch_filters(false)
end)

-- Main tick loop: bucketed orbital updates + dirty-only planetary healing
-- Dynamically registered only while at least one orbital or planetary projector exists
on_tick_handler = function(event)
  local tick = event.tick
  local pruned = false

  if storage.buckets then
    local bucket = storage.buckets[tick % ORBITAL_CONFIG.update_interval]
    if bucket then
      for id, entry in pairs(bucket) do
        if not (entry.entity and entry.entity.valid) then
          deflector.return_on_removed(entry, nil)
          destroy_orbital_visuals(entry)
          bucket[id] = nil
          if storage.projectors then storage.projectors[id] = nil end
          pruned = true
        else
          process_orbital(entry, tick)
        end
      end
    end
  end

  if tick % PLANETARY_CONFIG.heal_interval == 0 then
    if storage.dirty_planetary_shields and next(storage.dirty_planetary_shields) ~= nil then
      if process_dirty_planetary_shields(tick) then
        pruned = true
      end
    end
  end

  -- Low-cost once-per-second brownout, idle surcharge & recharge tint sync for planetary walls
  if tick % PLANETARY_CONFIG.power_check_interval == 0 and storage.planetary_projectors then
    for id, entry in pairs(storage.planetary_projectors) do
      local entity = entry.entity
      if not (entity and entity.valid) then
        deflector.return_on_removed(entry, nil)
        clear_planetary_wall(entry)
        storage.planetary_projectors[id] = nil
        if storage.dirty_planetary_shields then storage.dirty_planetary_shields[id] = nil end
        pruned = true
      elseif entry.active then
        if entity.energy < PLANETARY_CONFIG.min_active_energy then
          collapse_planetary_wall(entry, tick)
        else
          local mods = deflector.get_modifiers(entry)
          if mods.idle_mult > 1.0 and entity.energy > PLANETARY_CONFIG.min_active_energy then
            local extra_idle_j = 500e3 * (mods.idle_mult - 1.0) -- +30% of 500 kW drain = 150 kJ/s
            entity.energy = math.max(PLANETARY_CONFIG.min_active_energy, entity.energy - extra_idle_j)
          end
          local buffer = entry.buffer or entity.electric_buffer_size
          local ratio = (buffer > 0) and (entity.energy / buffer) or 0
          update_planetary_status(entry, ratio, tick)
        end
      end
    end
  end

  if pruned then
    update_tick_registration()
  end
end

-- Low-frequency (2 Hz) coordinator for AI agents, AI faction, and watch-filter sync
script.on_nth_tick(30, on_nth_tick_30)

-- Event-driven wakeup + reactive arc flare & hit flash when a planetary shield segment takes damage
script.on_event(defines.events.on_entity_damaged, function(event)
  local seg = event.entity
  if not (seg and seg.valid and storage.segment_owners) then return end

  local owner_id = storage.segment_owners[seg.unit_number]
  local entry = owner_id and storage.planetary_projectors and storage.planetary_projectors[owner_id]
  if not (entry and entry.entity and entry.entity.valid) then return end

  storage.dirty_planetary_shields[owner_id] = true

  local tick = event.tick
  local buffer = entry.buffer or entry.entity.electric_buffer_size
  local ratio = (buffer > 0) and (entry.entity.energy / buffer) or 1

  if tick - (entry.last_arc_tick or 0) >= PLANETARY_CONFIG.arc_cooldown then
    spawn_planetary_arc_flare(entry, ratio)
    entry.last_arc_tick = tick
  end

  if tick - (entry.last_impact_tick or 0) >= PLANETARY_CONFIG.impact_cooldown then
    rendering.draw_sprite({
      sprite = "field-projector-shield-impact",
      target = seg.position,
      surface = seg.surface,
      x_scale = 0.35,
      y_scale = 0.35,
      orientation = math.random(),
      tint = get_shield_tint(ratio, PLANETARY_CONFIG.impact_brightness),
      time_to_live = 12,
      render_layer = "light-effect"
    })
    entry.last_impact_tick = tick
  end

  if tick - (entry.last_sound_tick or 0) >= PLANETARY_CONFIG.sound_cooldown then
    play_sound_safe(seg.surface, "field-projector-impact-sound", seg.position, 0.55)
    entry.last_sound_tick = tick
  end
end, {{filter = "name", name = SEGMENT_NAME}})

-- Re-project planetary wall or relocate managed thermal shunt / gantry ports when rotated/flipped
script.on_event(defines.events.on_player_rotated_entity, function(event)
  local entity = event.entity
  if not (entity and entity.valid) then return end
  if entity.name == PLANETARY_NAME then
    local entry = storage.planetary_projectors and storage.planetary_projectors[entity.unit_number]
    if entry and entry.active then
      spawn_planetary_wall(entry)
    end
  end
  aperture.on_rotated(entity)
  thermal.on_rotated(entity)
end)

script.on_event(defines.events.on_player_flipped_entity, function(event)
  aperture.on_flipped(event.entity)
  thermal.on_flipped(event.entity)
end)

-- Unified placement hooks (dynamically narrowed via CORE_BUILD_FILTER / WATCH_BUILD_FILTER)
local build_events = {
  defines.events.on_built_entity,
  defines.events.on_robot_built_entity,
  defines.events.script_raised_built,
  defines.events.script_raised_revive
}
if defines.events.on_space_platform_built_entity then
  table.insert(build_events, defines.events.on_space_platform_built_entity)
end

local function on_entity_built(event)
  local entity = event.entity or event.created_entity
  if not (entity and entity.valid) then return end

  local name = entity.name
  if not build_names[name] then
    -- Watch-only type (belt, pipe, inserter, wall, etc.): skip immediately off Terminus
    if entity.surface.name == get_ai_hub_surface() then
      ai_faction.on_built(entity)
    end
    return
  end

  if name == ORBITAL_NAME then
    register_orbital(entity)
  elseif name == PLANETARY_NAME then
    register_planetary(entity)
  else
    aperture.on_built(entity)
  end
  thermal.on_built(entity)
  ai_agents.on_built(entity)
  ai_faction.on_built(entity)
  sync_nth_tick_handlers()
end

-- Unified removal hooks (dynamically narrowed via CORE_REMOVE_FILTER / WATCH_REMOVE_FILTER)
local remove_events = {
  defines.events.on_player_mined_entity,
  defines.events.on_robot_mined_entity,
  defines.events.script_raised_destroy
}
if defines.events.on_space_platform_mined_entity then
  table.insert(remove_events, defines.events.on_space_platform_mined_entity)
end

local function on_entity_removed(event)
  local entity = event.entity
  if not (entity and entity.valid) then return end

  local name = entity.name
  if not remove_names[name] then
    if entity.surface.name == get_ai_hub_surface() then
      ai_faction.on_removed(entity)
      if has_ai_ghost_sweeps() then
        script.on_nth_tick(3, on_nth_tick_3)
      end
    end
    return
  end

  if name == ORBITAL_NAME then
    unregister_orbital(entity, event)
  elseif name == PLANETARY_NAME then
    unregister_planetary(entity, event)
  else
    aperture.on_removed(entity)
    reactor_ctrl.on_removed(entity, event)
    orbital_lab.on_removed(entity, event)
  end
  thermal.on_removed(entity)
  ai_agents.on_removed(entity)
  ai_faction.on_removed(entity)
  sync_nth_tick_handlers()
end

-- Unified death hook (dynamically narrowed via CORE_DEATH_FILTER / WATCH_DEATH_FILTER)
local function on_entity_died(event)
  local entity = event.entity
  if not (entity and entity.valid) then return end

  local name = entity.name
  if not death_names[name] then
    if entity.surface.name == get_ai_hub_surface() then
      ai_faction.on_removed(entity)
      if has_ai_ghost_sweeps() then
        script.on_nth_tick(3, on_nth_tick_3)
      end
    end
    return
  end

  if name == SEGMENT_NAME and storage.segment_owners then
    local owner_id = storage.segment_owners[entity.unit_number]
    storage.segment_owners[entity.unit_number] = nil
    local entry = owner_id and storage.planetary_projectors and storage.planetary_projectors[owner_id]
    if entry and entry.active then
      collapse_planetary_wall(entry, event.tick)
    end
  elseif name == ORBITAL_NAME then
    unregister_orbital(entity, event)
  elseif name == PLANETARY_NAME then
    unregister_planetary(entity, event)
  else
    aperture.on_removed(entity)
    reactor_ctrl.on_removed(entity, event)
    orbital_lab.on_removed(entity, event)
  end
  thermal.on_removed(entity)
  ai_agents.on_removed(entity)
  ai_faction.on_removed(entity)
  sync_nth_tick_handlers()
end

local last_watch_build  = nil
local last_watch_remove = nil

sync_ai_watch_filters = function(force)
  local wb = wants_ai_watch_build()
  local wr = wants_ai_watch_remove()

  if force or wb ~= last_watch_build then
    local b_filter = wb and WATCH_BUILD_FILTER or CORE_BUILD_FILTER
    for _, ev in ipairs(build_events) do
      script.on_event(ev, on_entity_built, b_filter)
    end
    last_watch_build = wb
  end

  if force or wr ~= last_watch_remove then
    local r_filter = wr and WATCH_REMOVE_FILTER or CORE_REMOVE_FILTER
    for _, ev in ipairs(remove_events) do
      script.on_event(ev, on_entity_removed, r_filter)
    end
    local d_filter = wr and WATCH_DEATH_FILTER or CORE_DEATH_FILTER
    script.on_event(defines.events.on_entity_died, on_entity_died, d_filter)
    last_watch_remove = wr
  end
end

-- Initial registration at control load (re-synced in on_init / on_load / on_configuration_changed)
sync_ai_watch_filters(true)

script.on_event(defines.events.on_selected_entity_changed, function(event)
  thermal.on_selected_entity_changed(event)
end)

script.on_event("aom-open-field-projector", function(event)
  deflector.on_custom_open(event)
  sync_nth_tick_handlers()
end)

script.on_event(defines.events.on_gui_opened, function(event)
  aperture.on_gui_opened(event)
  deflector.on_gui_opened(event)
  reactor_ctrl.on_gui_opened(event)
  orbital_lab.on_gui_opened(event)
  sync_nth_tick_handlers()
end)

script.on_event(defines.events.on_gui_closed, function(event)
  aperture.on_gui_closed(event)
  deflector.on_gui_closed(event)
  reactor_ctrl.on_gui_closed(event)
  orbital_lab.on_gui_closed(event)
  sync_nth_tick_handlers()
end)

script.on_event(defines.events.on_gui_click, function(event)
  aperture.on_gui_click(event)
  deflector.on_gui_click(event)
  reactor_ctrl.on_gui_click(event)
  orbital_lab.on_gui_click(event)
  sync_nth_tick_handlers()
end)

script.on_event(defines.events.on_player_left_game, function(event)
  if aperture.on_player_left_game then
    aperture.on_player_left_game(event)
  end
  if deflector.on_player_left_game then
    deflector.on_player_left_game(event)
  end
  sync_nth_tick_handlers()
end)