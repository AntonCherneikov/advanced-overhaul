local gantry = require("scripts.subspace-aperture-gantry")
local opening_fx = require("scripts.subspace-aperture-opening")
local closing_fx = require("scripts.subspace-aperture-closing")
local manifest = require("prototypes.subspace-aperture-manifest")

local M = {}

local ANCHOR_NAME     = "subspace-aperture-anchor"
local DOCK_NAME       = "subspace-aperture-gantry-dock"
local HUM_ENTITY_NAME = "subspace-aperture-ambient-hum"
local SLICE_PREFIX    = "subspace-aperture-slice-"
local CHEVRON_INDICES = {1, 4, 7, 10, 13, 16, 19, 22}

local GUI_FRAME_NAME  = "subspace_aperture_dock_panel"
local BTN_DIAL_NAME   = "subspace_aperture_btn_dial"
local BTN_STOP_NAME   = "subspace_aperture_btn_shutdown"

-- Gantry power & stability gating knobs
local MIN_REQUIRED_GANTRIES  = 4    -- Minimum actively working docks to dial & sustain throat
local PRIME_TIMEOUT_TICKS    = 300  -- 5.0s for docks to spin up after clicking Dial
local BROWNOUT_WARN_TICKS    = 60   -- 1.0s debounce before warning/flickering (ignores 1-tick blips)
local DIAL_STALL_ABORT_TICKS = 300  -- 5.0s stalled mid-dial before aborting cleanly back to standby
local BROWNOUT_GRACE_TICKS   = 420  -- 7.0s fallback grace window while open before wormhole collapses

-- Dynamic multi-GW power draw curve (split across all active shoreline Gantry Docks)
local CHEVRON_POWER_GW       = {0.25, 0.5, 1, 2, 4, 8, 16, 32} -- Doubles every chevron
local IGNITION_POWER_GW      = 64.0 -- Peak GW surge during 2.07s throat tear-open on orb impact
local OPEN_POWER_GW          = 16.0 -- Steady GW to hold the throat open (+ 1-2 GW dock base)
local IGNITION_FAIL_TICKS    = 45   -- 0.75s underpowered during launch/ignition surge aborts cleanly

-- Timing & audio handoff knobs
local CHARGE_DURATION_TICKS   = 95   -- ~1.6s voltage ramp before each chevron locks
local LOCK_PAUSE_TICKS        = 25   -- ~0.4s beat after each lock before next chevron ramps
local THUMP_FLASH_TICKS       = 26   -- Duration of chevron overdrive flash + expanding lock ring
local OPENING_DURATION_TICKS  = 424  -- Matches T_TOTAL in scripts/subspace-aperture-opening.lua (7.07s)
local OPEN_SOUND_DURATION_SEC = 15.0 -- Set to exact length (seconds) of wormhole-open.ogg
local HUM_CROSSFADE_TICKS     = 30   -- Matches fade_in_ticks on subspace-aperture-ambient-hum (0.5s overlap)

-- Active Open-State Rim Whirling Knobs (tweak freely & reload save)
local IDLE_WHIRLPOOL_BRIGHT   = 0.26 -- Additive whirlpool presence while open (0.0 = rim arcs only, 0.45 = strong)
local IDLE_WHIRLPOOL_RPS      = 0.15 -- Steady clockwise rotations/sec while open
local IDLE_WHIRLPOOL_SCALE    = 1.02 -- Matches Beat 4 handoff scale in opening.lua
local RIM_WHIRL_SPEED_MULT    = 1.00 -- Overall speed multiplier for all 9 inner-rim caustic streams

local function clamp(val, lo, hi)
  if val < lo then return lo end
  if val > hi then return hi end
  return val
end

local function rgba(r, g, b, a)
  a = clamp(a or 1, 0, 1)
  return {r = r * a, g = g * a, b = b * a, a = a}
end

local function play_sound(surface, path, position, volume)
  if not helpers.is_valid_sound_path(path) then return end
  surface.play_sound({
    path = path,
    position = position,
    volume_modifier = volume or 1.0
  })
end

local function parse_slice_index(name)
  if not name or name:sub(1, #SLICE_PREFIX) ~= SLICE_PREFIX then
    return nil
  end
  return tonumber(name:sub(#SLICE_PREFIX + 1))
end

local function ensure_storage()
  storage.apertures = storage.apertures or {}
  storage.aperture_slice_owner = storage.aperture_slice_owner or {}
  storage.aperture_open_dock_guis = storage.aperture_open_dock_guis or {}
end

local function set_aperture_power(ap, id, watts)
  if watts <= 0 then
    if not ap.power_zeroed then
      gantry.set_aperture_power_load(id, 0)
      ap.power_zeroed = true
    end
  else
    ap.power_zeroed = false
    gantry.set_aperture_power_load(id, watts)
  end
end

local function force_zero_aperture_power(ap, id)
  gantry.set_aperture_power_load(id, 0)
  if ap then
    ap.power_zeroed = true
  end
end

local function set_render_glow(render_obj, r, g, b)
  if not (render_obj and render_obj.valid) then return end
  if r <= 0.002 and g <= 0.002 and b <= 0.002 then
    render_obj.visible = false
  else
    render_obj.visible = true
    render_obj.color = {
      r = clamp(r, 0, 1),
      g = clamp(g, 0, 1),
      b = clamp(b, 0, 1),
      a = 1
    }
  end
end

local function set_render_brightness(render_obj, brightness)
  set_render_glow(render_obj, brightness, brightness, brightness)
end

local function sync_dock_power(ap, anchor_id, want_active, deployed_count)
  deployed_count = deployed_count or 0
  if ap.docks_active ~= want_active or ap.last_deployed_count ~= deployed_count then
    ap.docks_active = want_active
    ap.last_deployed_count = deployed_count
    gantry.set_aperture_active(anchor_id, want_active)
  end
end

local function destroy_ambient_hum(ap)
  if ap.hum_entity and ap.hum_entity.valid then
    ap.hum_entity.destroy()
  end
  ap.hum_entity = nil
  ap.hum_start_tick = nil

  local surface = ap.surface_index and game.surfaces[ap.surface_index]
  if surface and surface.valid and ap.position and prototypes.entity[HUM_ENTITY_NAME] then
    local leftover = surface.find_entities_filtered({
      name = HUM_ENTITY_NAME,
      position = ap.position,
      radius = 1.5
    })
    for _, ent in pairs(leftover) do
      if ent.valid then ent.destroy() end
    end
  end
end

local function spawn_ambient_hum(ap)
  if ap.hum_entity and ap.hum_entity.valid then return end
  local anchor = ap.anchor
  if not (anchor and anchor.valid) then return end
  if not prototypes.entity[HUM_ENTITY_NAME] then return end

  ap.hum_entity = anchor.surface.create_entity({
    name = HUM_ENTITY_NAME,
    position = anchor.position,
    create_build_effect_smoke = false
  })
end

local function destroy_iris_rings(ap)
  if ap.iris_rings then
    for _, obj in pairs(ap.iris_rings) do
      if obj and obj.valid then obj.destroy() end
    end
  end
  ap.iris_rings = nil
end

local function destroy_lensing_arcs(ap)
  if ap.lensing_arcs then
    for _, entry in pairs(ap.lensing_arcs) do
      if entry.obj and entry.obj.valid then entry.obj.destroy() end
    end
  end
  ap.lensing_arcs = nil
end

local function destroy_idle_whirlpool(ap)
  if ap.whirlpool_sprite and ap.whirlpool_sprite.valid then
    ap.whirlpool_sprite.destroy()
  end
  ap.whirlpool_sprite = nil
end

local function destroy_thump_rings(ap)
  if ap.thump_rings then
    for _, entry in pairs(ap.thump_rings) do
      if entry.obj and entry.obj.valid then entry.obj.destroy() end
    end
  end
  ap.thump_rings = {}
end

local function clear_active_effects(ap)
  opening_fx.cleanup(ap)
  closing_fx.cleanup(ap)
  destroy_ambient_hum(ap)
  destroy_idle_whirlpool(ap)
  if ap.gateway_sprite and ap.gateway_sprite.valid then
    ap.gateway_sprite.destroy()
  end
  ap.gateway_sprite = nil
  destroy_iris_rings(ap)
  destroy_lensing_arcs(ap)
  destroy_thump_rings(ap)
  ap.tear_played = false
  ap.brownout_start_tick = nil
  ap.brownout_warned = false
  ap.stall_start_tick = nil
  ap.stall_warned = false
  ap.prime_start_tick = nil
end

local function destroy_aperture_visuals(ap)
  clear_active_effects(ap)
  if ap.glows then
    for _, obj in pairs(ap.glows) do
      if obj and obj.valid then obj.destroy() end
    end
  end
  ap.glows = {}
end

local function attach_slice_glow(ap, index, entity)
  ap.glows = ap.glows or {}
  if ap.glows[index] and ap.glows[index].valid then
    ap.glows[index].destroy()
  end

  local s = manifest.slices[index]
  local sprite_name = SLICE_PREFIX .. s.id .. "-glow"
  local obj = rendering.draw_sprite({
    sprite = sprite_name,
    target = entity,
    surface = entity.surface,
    render_layer = "light-effect",
    tint = {r = 0, g = 0, b = 0, a = 1}
  })
  obj.visible = false
  ap.glows[index] = obj
end

local function count_built_slices(ap)
  local n = 0
  for i = 1, 24 do
    local ent = ap.slices[i]
    if ent and ent.valid then
      n = n + 1
    else
      ap.slices[i] = nil
    end
  end
  return n
end

local function spawn_chevron_thump(ap, chev_ent, tick)
  ap.thump_rings = ap.thump_rings or {}
  local obj = rendering.draw_circle({
    color = rgba(1.0, 0.78, 0.35, 0.85),
    radius = 2.4,
    width = 4.5,
    filled = false,
    target = chev_ent,
    surface = chev_ent.surface,
    render_layer = "light-effect"
  })
  ap.thump_rings[#ap.thump_rings + 1] = {
    obj = obj,
    start_tick = tick,
    duration = THUMP_FLASH_TICKS
  }
end

local function update_thump_rings(ap, tick)
  local rings = ap.thump_rings
  if not rings or #rings == 0 then return end
  for i = #rings, 1, -1 do
    local tr = rings[i]
    local t = (tick - tr.start_tick) / tr.duration
    if not (tr.obj and tr.obj.valid) or t >= 1.0 then
      if tr.obj and tr.obj.valid then tr.obj.destroy() end
      local last = #rings
      rings[i] = rings[last]
      rings[last] = nil
    else
      local ease = 1 - (1 - t) * (1 - t)
      tr.obj.radius = 2.4 + 5.8 * ease
      tr.obj.width  = 4.5 * (1 - 0.65 * t)
      tr.obj.color  = rgba(1.0, 0.76, 0.32, 0.85 * (1 - t) * (1 - t))
    end
  end
end

-- ===========================================================================
-- ACTIVE OPEN-STATE RIM WHIRLING (9 Staggered Shear Filaments + Glassy Whirlpool)
-- ===========================================================================
local LENSING_ARC_SPECS = {
  -- Outer steel-lip fast shear filaments (bright silver-white & pale cyan)
  { min_r = 29.12, max_r = 29.44, span = 0.95, speed =  0.0210, phase = 0.15, base_a = 0.38, r = 0.88, g = 0.97, b = 1.00 },
  { min_r = 28.92, max_r = 29.26, span = 1.35, speed =  0.0175, phase = 2.25, base_a = 0.32, r = 0.68, g = 0.91, b = 1.00 },
  { min_r = 28.72, max_r = 29.02, span = 0.78, speed =  0.0235, phase = 4.40, base_a = 0.34, r = 0.82, g = 0.95, b = 1.00 },

  -- Mid-rim whirling caustic band (clockwise primary + subtle counter-shear eddy + warm chevron reflection)
  { min_r = 28.35, max_r = 28.62, span = 1.10, speed =  0.0145, phase = 1.05, base_a = 0.22, r = 1.00, g = 0.86, b = 0.64 },
  { min_r = 27.95, max_r = 28.38, span = 1.55, speed =  0.0130, phase = 3.50, base_a = 0.27, r = 0.62, g = 0.88, b = 1.00 },
  { min_r = 27.55, max_r = 27.92, span = 1.25, speed = -0.0095, phase = 5.10, base_a = 0.21, r = 0.56, g = 0.84, b = 1.00 },

  -- Inner-rim trailing wisps fading smoothly into the dark starfield
  { min_r = 26.85, max_r = 27.32, span = 1.70, speed =  0.0105, phase = 0.65, base_a = 0.19, r = 0.60, g = 0.86, b = 1.00 },
  { min_r = 26.25, max_r = 26.70, span = 1.95, speed =  0.0082, phase = 2.95, base_a = 0.15, r = 0.52, g = 0.80, b = 1.00 },
  { min_r = 25.60, max_r = 26.05, span = 1.45, speed = -0.0068, phase = 4.85, base_a = 0.12, r = 0.70, g = 0.90, b = 1.00 }
}

local function ensure_lensing_arcs(ap)
  local anchor = ap.anchor
  if not (anchor and anchor.valid) then return end

  if ap.lensing_arcs and #ap.lensing_arcs == #LENSING_ARC_SPECS then
    local all_valid = true
    for i = 1, #LENSING_ARC_SPECS do
      local e = ap.lensing_arcs[i]
      if not (e and e.obj and e.obj.valid) then
        all_valid = false
        break
      end
    end
    if all_valid then return end
  end

  destroy_lensing_arcs(ap)
  ap.lensing_arcs = {}
  for i, spec in ipairs(LENSING_ARC_SPECS) do
    local obj = rendering.draw_arc({
      color = rgba(spec.r, spec.g, spec.b, spec.base_a),
      min_radius = spec.min_r,
      max_radius = spec.max_r,
      start_angle = spec.phase,
      angle = spec.span,
      target = anchor,
      surface = anchor.surface,
      render_layer = "lower-object-overlay"
    })
    ap.lensing_arcs[i] = { obj = obj, spec = spec }
  end
end

local function update_lensing_arcs(ap, tick, destabilizing)
  ensure_lensing_arcs(ap)
  if not ap.lensing_arcs then return end

  local jitter = destabilizing and (0.35 + 0.65 * math.abs(math.sin(tick * 0.45))) or 1.0
  local speed_mult = (destabilizing and 2.8 or 1.0) * RIM_WHIRL_SPEED_MULT

  for i, entry in ipairs(ap.lensing_arcs) do
    if entry.obj and entry.obj.valid then
      local spec = entry.spec
      entry.obj.visible = true
      entry.obj.min_radius = spec.min_r
      entry.obj.max_radius = spec.max_r
      entry.obj.start_angle = (spec.phase + tick * spec.speed * speed_mult) % (2 * math.pi)
      local stretch = 0.88 + 0.18 * math.sin(tick * 0.045 + i * 1.7)
      entry.obj.angle = spec.span * stretch

      local breath = 0.62 + 0.38 * math.sin(tick * 0.055 + i * 1.9)
      if destabilizing then
        entry.obj.color = rgba(1.0, 0.42, 0.15, math.min(0.95, spec.base_a * 1.9 * jitter))
      else
        entry.obj.color = rgba(spec.r, spec.g, spec.b, spec.base_a * breath)
      end
    end
  end
end

local function ensure_idle_whirlpool(ap)
  if IDLE_WHIRLPOOL_BRIGHT <= 0.005 then
    destroy_idle_whirlpool(ap)
    return
  end
  if ap.whirlpool_sprite and ap.whirlpool_sprite.valid then return end
  local anchor = ap.anchor
  if not (anchor and anchor.valid) then return end
  if not helpers.is_valid_sprite_path("subspace-aperture-whirlpool") then return end

  ap.whirlpool_sprite = rendering.draw_sprite({
    sprite = "subspace-aperture-whirlpool",
    surface = anchor.surface,
    target = anchor,
    x_scale = IDLE_WHIRLPOOL_SCALE,
    y_scale = IDLE_WHIRLPOOL_SCALE,
    orientation = ap.whirlpool_angle or 0,
    tint = {
      r = 0.82 * IDLE_WHIRLPOOL_BRIGHT,
      g = 0.93 * IDLE_WHIRLPOOL_BRIGHT,
      b = 1.00 * IDLE_WHIRLPOOL_BRIGHT,
      a = 1
    },
    render_layer = "lower-object-overlay"
  })
end

local function update_idle_whirlpool(ap, tick, dt_ticks, destabilizing)
  ensure_idle_whirlpool(ap)
  local spr = ap.whirlpool_sprite
  if not (spr and spr.valid) then return end

  local dt_sec = math.max(0, dt_ticks or 0) / 60
  local rps = IDLE_WHIRLPOOL_RPS * (destabilizing and 2.6 or 1.0)
  ap.whirlpool_angle = ((ap.whirlpool_angle or 0) + rps * dt_sec) % 1
  spr.visible = true
  spr.orientation = ap.whirlpool_angle

  local pulse = 0.86 + 0.14 * math.sin(tick * 0.048)
  local scale_breath = IDLE_WHIRLPOOL_SCALE + 0.008 * math.sin(tick * 0.036)
  spr.x_scale = scale_breath
  spr.y_scale = scale_breath

  if destabilizing then
    local flicker = 0.45 + 0.55 * math.abs(math.sin(tick * 0.52))
    local b = math.min(0.85, IDLE_WHIRLPOOL_BRIGHT * 2.1) * flicker
    spr.color = { r = 1.0 * b, g = 0.48 * b, b = 0.20 * b, a = 1 }
  else
    local b = IDLE_WHIRLPOOL_BRIGHT * pulse
    spr.color = { r = 0.82 * b, g = 0.93 * b, b = 1.00 * b, a = 1 }
  end
end

local function update_ring_glows(ap, tick)
  local locked = ap.locked_chevrons or 0
  ap.chevron_lock_ticks = ap.chevron_lock_ticks or {}

  if ap.state == "closing" then
    closing_fx.apply_ring_glows(ap, tick, CHEVRON_INDICES, set_render_glow, set_render_brightness)
    return
  end

  local warn_thresh   = (ap.state == "opening") and 15 or BROWNOUT_WARN_TICKS
  local destabilizing = ap.brownout_start_tick and ((tick - ap.brownout_start_tick) >= warn_thresh)
  local stalled       = ap.stall_start_tick and ((tick - ap.stall_start_tick) >= BROWNOUT_WARN_TICKS)

  if ap.state == "open" then
    local flicker = destabilizing and (0.35 + 0.65 * (0.5 + 0.5 * math.sin(tick * 0.55))) or 1.0
    for c = 1, 8 do
      local chev_idx = CHEVRON_INDICES[c]
      local coil_a   = (chev_idx % 24) + 1
      local coil_b   = ((chev_idx + 1) % 24) + 1

      if destabilizing then
        set_render_glow(ap.glows[chev_idx], 1.0 * flicker, 0.32 * flicker, 0.10 * flicker)
        set_render_brightness(ap.glows[coil_a], 0.45 * flicker)
        set_render_brightness(ap.glows[coil_b], 0.45 * flicker)
      else
        local chev_val = 0.91 + 0.09 * math.sin(tick * 0.065 + c * 0.85)
        set_render_brightness(ap.glows[chev_idx], chev_val)

        local angle_a = (coil_a - 1) * (2 * math.pi / 24)
        local angle_b = (coil_b - 1) * (2 * math.pi / 24)
        local wave_a = 0.68 + 0.32 * (0.5 + 0.5 * math.sin(angle_a * 2 - tick * 0.055))
        local wave_b = 0.68 + 0.32 * (0.5 + 0.5 * math.sin(angle_b * 2 - tick * 0.055))
        set_render_brightness(ap.glows[coil_a], wave_a)
        set_render_brightness(ap.glows[coil_b], wave_b)
      end
    end
    return
  end

  if ap.state == "opening" then
    local progress = clamp((tick - (ap.open_start_tick or tick)) / OPENING_DURATION_TICKS, 0, 1)
    local flicker = destabilizing and (0.45 + 0.55 * (0.5 + 0.5 * math.sin(tick * 0.60))) or 1.0
    if not ap.tear_played then
      local build = 0.84 + 0.16 * clamp(progress / 0.71, 0, 1)
      local throb = 0.95 + 0.05 * math.sin(tick * 0.22)
      for i = 1, 24 do
        set_render_brightness(ap.glows[i], build * throb * flicker)
      end
    else
      local post_p = clamp((progress - 0.71) / 0.29, 0, 1)
      local surge = 1.0 - 0.12 * post_p
      local shimmer = 0.96 + 0.04 * math.sin(tick * 0.45)
      for i = 1, 24 do
        set_render_brightness(ap.glows[i], surge * shimmer * flicker)
      end
    end
    return
  end

  if ap.state == "dialing" then
    local next_c = locked + 1
    local charge_start = ap.charge_start_tick or tick
    local next_lock    = ap.next_lock_tick or (tick + CHARGE_DURATION_TICKS)
    local charge_span  = math.max(1, next_lock - charge_start)
    local charge_p     = clamp((tick - charge_start) / charge_span, 0, 1)
    local stall_flicker = stalled and (0.35 + 0.55 * (0.5 + 0.5 * math.sin(tick * 0.50))) or 1.0

    for c = 1, 8 do
      local chev_idx = CHEVRON_INDICES[c]
      local coil_a   = (chev_idx % 24) + 1
      local coil_b   = ((chev_idx + 1) % 24) + 1

      if c <= locked then
        local lock_age = tick - (ap.chevron_lock_ticks[c] or 0)
        if not stalled and lock_age >= 0 and lock_age < THUMP_FLASH_TICKS then
          local decay = 1 - (lock_age / THUMP_FLASH_TICKS)
          set_render_glow(ap.glows[chev_idx], 1.0, 0.94 + 0.06 * decay, 0.85 + 0.15 * decay)
          local coil_kick = 0.78 + 0.22 * decay
          set_render_brightness(ap.glows[coil_a], coil_kick)
          set_render_brightness(ap.glows[coil_b], coil_kick)
        else
          local pulse = (0.76 + 0.12 * math.sin(tick * 0.075 - c * 0.6)) * stall_flicker
          set_render_brightness(ap.glows[chev_idx], 0.94 * stall_flicker)
          set_render_brightness(ap.glows[coil_a], pulse)
          set_render_brightness(ap.glows[coil_b], pulse)
        end
      elseif c == next_c and tick >= charge_start then
        local curve = charge_p * charge_p
        local flutter = 0.04 * math.sin(tick * 0.95) * charge_p
        local chev_ramp = clamp(0.06 + 0.64 * curve + flutter, 0, 0.78) * stall_flicker
        local coil_ramp = clamp(0.28 * curve, 0, 0.30) * stall_flicker
        set_render_brightness(ap.glows[chev_idx], chev_ramp)
        set_render_brightness(ap.glows[coil_a], coil_ramp)
        set_render_brightness(ap.glows[coil_b], coil_ramp)
      else
        set_render_brightness(ap.glows[chev_idx], 0)
        set_render_brightness(ap.glows[coil_a], 0)
        set_render_brightness(ap.glows[coil_b], 0)
      end
    end
    return
  end

  -- Building, standby, or priming dormant state
  for i = 1, 24 do
    set_render_brightness(ap.glows[i], 0)
  end
end

local function close_wormhole(ap, play_close_sound, target_state, reason_msg, instant)
  local prev_state = ap.state
  local had_horizon = (prev_state == "open") or (prev_state == "opening" and ap.tear_played)
  local was_active  = (prev_state == "opening" or prev_state == "open")

  -- Chaotic stuttering horizon collapse when an active throat shuts down or browns out
  if not instant and had_horizon and ap.anchor and ap.anchor.valid then
    local tick = game.tick
    local fast_mode = (prev_state == "opening")

    destroy_ambient_hum(ap)
    opening_fx.cleanup(ap)
    destroy_iris_rings(ap)
    destroy_thump_rings(ap)

    ap.state = "closing"
    ap.close_target_state = target_state or "standby"
    ap.tear_played = false
    ap.brownout_start_tick = nil
    ap.brownout_warned = false
    ap.stall_start_tick = nil
    ap.stall_warned = false
    ap.prime_start_tick = nil

    closing_fx.start(ap, tick, fast_mode)

    if play_close_sound then
      play_sound(ap.anchor.surface, "subspace-aperture-close", ap.anchor.position, 1.0)
      game.print({"", reason_msg or "[Subspace Aperture] Throat destabilized. Event horizon collapsing..."})
    end

    update_ring_glows(ap, tick)
    return
  end

  clear_active_effects(ap)
  ap.locked_chevrons = 0
  ap.state = target_state or "standby"

  if play_close_sound and was_active then
    local surface = ap.surface_index and game.surfaces[ap.surface_index]
    if surface and surface.valid and ap.position then
      play_sound(surface, "subspace-aperture-close", ap.position, 1.0)
    end
    game.print({"", reason_msg or "[Subspace Aperture] Throat destabilized. Wormhole collapsed."})
  end

  update_ring_glows(ap, game.tick)
end

local function begin_opening(ap, tick)
  local anchor = ap.anchor
  if not (anchor and anchor.valid) then return end

  ap.state = "opening"
  ap.locked_chevrons = 8
  ap.open_start_tick = tick
  ap.tear_played = false
  ap.stall_start_tick = nil
  ap.stall_warned = false
  ap.brownout_start_tick = nil
  ap.brownout_warned = false

  closing_fx.cleanup(ap)
  destroy_ambient_hum(ap)
  destroy_idle_whirlpool(ap)
  destroy_iris_rings(ap)
  destroy_lensing_arcs(ap)

  -- Play 7s bass drop (5.0s orb launch + 2.0s fade-out tail during whirlpool tear-open)
  play_sound(anchor.surface, "subspace-aperture-drop", anchor.position, 1.0)
  opening_fx.start(ap, tick)
end

local function finish_opening(ap)
  ap.state = "open"
  ap.locked_chevrons = 8
  ap.last_error = nil
  opening_fx.cleanup(ap)
  destroy_iris_rings(ap)

  local anchor = ap.anchor
  if not (anchor and anchor.valid) then return end

  if not (ap.gateway_sprite and ap.gateway_sprite.valid) then
    ap.gateway_sprite = rendering.draw_sprite({
      sprite = "subspace-aperture-gateway",
      target = anchor,
      surface = anchor.surface,
      x_scale = 1.0,
      y_scale = 1.0,
      render_layer = "lower-object-above-shadow"
    })
  else
    ap.gateway_sprite.x_scale = 1.0
    ap.gateway_sprite.y_scale = 1.0
    ap.gateway_sprite.visible = true
  end

  ensure_idle_whirlpool(ap)
  ensure_lensing_arcs(ap)
  game.print({"", "[Subspace Aperture] All 8 chevrons locked. Metric throat stabilized."})
end

local function update_opening(ap, id, tick, power_mult)
  local anchor = ap.anchor
  if not (anchor and anchor.valid) then return end

  local done, impact_now = opening_fx.update(ap, tick)
  if impact_now then
    ap.tear_played = true
    set_aperture_power(ap, id, IGNITION_POWER_GW * (power_mult or 1.0) * 1e9)
    play_sound(anchor.surface, "subspace-aperture-open", anchor.position, 1.0)
    local open_ticks = math.floor(OPEN_SOUND_DURATION_SEC * 60)
    ap.hum_start_tick = tick + math.max(1, open_ticks - HUM_CROSSFADE_TICKS)
  end

  if done then
    finish_opening(ap)
  end
end

local function start_dialing(ap, tick)
  ap.state = "dialing"
  ap.locked_chevrons = 0
  ap.chevron_lock_ticks = {}
  ap.charge_start_tick = tick + 20
  ap.next_lock_tick = ap.charge_start_tick + CHARGE_DURATION_TICKS
  ap.stall_start_tick = nil
  ap.stall_warned = false
  ap.brownout_start_tick = nil
  ap.brownout_warned = false
  ap.prime_start_tick = nil
end

local function initiate_manual_dial(id, ap, tick)
  if not (ap and ap.anchor and ap.anchor.valid) then return false, "Aperture not found." end
  local built = count_built_slices(ap)
  if built < 24 then
    return false, string.format("Ring incomplete (%d/24 segments).", built)
  end

  local st = gantry.get_aperture_status(id)
  local deployed = st.deployed or 0
  if deployed < MIN_REQUIRED_GANTRIES then
    return false, string.format("Need at least %d deployed Gantry Docks (%d/%d).", MIN_REQUIRED_GANTRIES, deployed, MIN_REQUIRED_GANTRIES)
  end

  if not st.stabilized_ok then
    return false, string.format(
      "Need Tensor Stabilization Controllers in %d+ deployed docks (%d/%d).",
      MIN_REQUIRED_GANTRIES, st.stabilized or 0, MIN_REQUIRED_GANTRIES
    )
  end

  if st.circuit_scram then
    return false, "Circuit SCRAM active on a linked Gantry Dock."
  end

  if ap.state == "closing" then
    return false, "Aperture is still collapsing."
  end
  if ap.state == "priming" or ap.state == "dialing" or ap.state == "opening" or ap.state == "open" then
    return false, "Aperture is already active."
  end

  clear_active_effects(ap)
  ap.last_error = nil
  ap.state = "priming"
  ap.prime_start_tick = tick
  force_zero_aperture_power(ap, id)
  sync_dock_power(ap, id, true, deployed)
  game.print({"", "[Subspace Aperture] Priming Gantry Docks for manual dial..."})
  return true
end

local function manual_shutdown(id, ap, reason_label)
  if not ap or ap.state == "closing" then return end
  force_zero_aperture_power(ap, id)
  ap.last_error = reason_label or "Manual shutdown."
  close_wormhole(ap, true, "standby", "[Subspace Aperture] Manual shutdown initiated. Collapsing event horizon...")
  sync_dock_power(ap, id, false, 0)
end

-- ===========================================================================
-- GANTRY DOCK RELATIVE CONTROL GUI
-- ===========================================================================
local function destroy_dock_gui(player)
  if not (player and player.valid) then return end
  local existing = player.gui.relative[GUI_FRAME_NAME]
  if existing and existing.valid then
    existing.destroy()
  end
  if storage and storage.aperture_open_dock_guis then
    storage.aperture_open_dock_guis[player.index] = nil
  end
end

local function update_dock_gui(player, dock)
  if not (player and player.valid and dock and dock.valid) then
    destroy_dock_gui(player)
    return
  end

  local frame = player.gui.relative[GUI_FRAME_NAME]
  if frame and frame.valid then
    local is_remote = (player.controller_type == defines.controllers.remote)
    frame.style.left_margin = is_remote and 0 or 435
    local anchor = frame.anchor
    if not (frame.inner and frame.inner.lbl_temp and anchor and anchor.position == defines.relative_gui_position.bottom) then
      frame.destroy()
      frame = nil
    end
  end

  if not (frame and frame.valid) then
    frame = player.gui.relative.add({
      type = "frame",
      name = GUI_FRAME_NAME,
      caption = "Subspace Aperture Control",
      direction = "vertical",
      anchor = {
        gui = defines.relative_gui_type.assembling_machine_gui,
        position = defines.relative_gui_position.bottom,
        name = DOCK_NAME
      }
    })
    frame.style.minimal_width = 440
    frame.style.maximal_width = 448
    local is_remote = (player.controller_type == defines.controllers.remote)
    frame.style.left_margin = is_remote and 0 or 435

    local inner = frame.add({
      type = "frame",
      name = "inner",
      style = "inside_shallow_frame_with_padding",
      direction = "vertical"
    })

    inner.add({ type = "label", name = "lbl_state" })
    inner.add({ type = "label", name = "lbl_ring" })
    inner.add({ type = "label", name = "lbl_docks" })

    local stab_lbl = inner.add({ type = "label", name = "lbl_stab" })
    stab_lbl.style.single_line = false
    stab_lbl.style.maximal_width = 270

    inner.add({ type = "label", name = "lbl_power" })

    local temp_lbl = inner.add({ type = "label", name = "lbl_temp" })
    temp_lbl.style.single_line = false
    temp_lbl.style.maximal_width = 270

    local err = inner.add({ type = "label", name = "lbl_error" })
    err.style.single_line = false
    err.style.maximal_width = 270
    err.style.font_color = {r = 1.0, g = 0.55, b = 0.25}

    inner.add({ type = "line", direction = "horizontal" })

    local btn_flow = inner.add({ type = "flow", name = "btn_flow", direction = "horizontal" })
    btn_flow.style.horizontal_spacing = 8

    local btn_dial = btn_flow.add({
      type = "button",
      name = BTN_DIAL_NAME,
      caption = "Dial Aperture",
      style = "confirm_button"
    })
    btn_dial.style.minimal_width = 115

    local btn_stop = btn_flow.add({
      type = "button",
      name = BTN_STOP_NAME,
      caption = "Shutdown",
      style = "red_button"
    })
    btn_stop.style.minimal_width = 95
  end

  local inner     = frame.inner
  local anchor_id = gantry.get_dock_anchor_id(dock.unit_number)
  local ap        = anchor_id and storage.apertures and storage.apertures[anchor_id] or nil
  local dock_temp = gantry.get_dock_temperature(dock.unit_number)
  local dock_ctrl = gantry.get_dock_controller(dock.unit_number)

  frame.tags = { anchor_id = anchor_id or 0, dock_id = dock.unit_number }

  if not (ap and ap.anchor and ap.anchor.valid) then
    inner.lbl_state.caption = "Status: [color=orange]Unlinked Dock[/color]"
    inner.lbl_ring.caption  = "Ring Segments: —"
    inner.lbl_docks.caption = "Gantry Docks: Place within 44 tiles of a Chevron"
    if dock_ctrl then
      local q_str = (dock_ctrl.quality_level > 0) and string.format(" Q%d", dock_ctrl.quality_level) or ""
      inner.lbl_stab.caption = string.format("Tensor Lock: %s%s installed (Unlinked)", dock_ctrl.label, q_str)
      inner.lbl_stab.style.font_color = {r = 0.65, g = 0.90, b = 1.0}
    else
      inner.lbl_stab.caption = "Tensor Lock: None installed"
      inner.lbl_stab.style.font_color = {r = 1.0, g = 0.68, b = 0.20}
    end
    inner.lbl_power.caption = "Umbilical Load: 0.00 GW"
    inner.lbl_temp.caption  = string.format("Thermal Shunt: %.0f°C", dock_temp)
    inner.lbl_temp.style.font_color = {r = 0.85, g = 0.92, b = 1.0}
    inner.lbl_error.visible = false
    inner.btn_flow[BTN_DIAL_NAME].enabled = false
    inner.btn_flow[BTN_STOP_NAME].enabled = false
    return
  end

  local built     = count_built_slices(ap)
  local st        = gantry.get_aperture_status(anchor_id)
  local deployed  = st.deployed or 0
  local working   = st.working or 0
  local stab      = st.stabilized or 0
  local stab_ok   = (st.stabilized_ok == true)
  local pmult     = st.power_mult or 1.0
  local grace_sec = (st.grace_ticks or BROWNOUT_GRACE_TICKS) / 60
  local load_gw   = st.load_gw or 0
  local buf_pct   = math.floor((st.power_ratio or 1) * 100 + 0.5)
  local max_temp  = st.max_temp or dock_temp
  local warn_t    = st.warn_temp or 750
  local dmg_t     = st.damage_temp or 850
  local this_ctrl = dock_ctrl and dock_ctrl.label or "None"

  local state_text = ap.state
  if ap.state == "building" then
    state_text = "[color=orange]Assembling Ring[/color]"
  elseif ap.state == "standby" then
    if st.circuit_scram then
      state_text = "[color=red]Standby — Circuit SCRAM[/color]"
    elseif deployed < MIN_REQUIRED_GANTRIES then
      state_text = "[color=yellow]Standby — Need 4+ Docks[/color]"
    elseif not stab_ok then
      state_text = string.format("[color=yellow]Standby — Need Controllers (%d/%d)[/color]", stab, MIN_REQUIRED_GANTRIES)
    else
      state_text = "[color=cyan]Standby — Ready to Dial[/color]"
    end
  elseif ap.state == "priming" then
    state_text = "[color=yellow]Priming Gantry Docks...[/color]"
  elseif ap.state == "dialing" then
    local next_c = clamp((ap.locked_chevrons or 0) + 1, 1, 8)
    state_text = string.format("[color=orange]Dialing — Chevron %d/8[/color]", next_c)
  elseif ap.state == "opening" then
    if ap.tear_played then
      state_text = string.format("[color=cyan]IGNITING THROAT (%.0f GW)[/color]", IGNITION_POWER_GW * pmult)
    else
      state_text = string.format("[color=yellow]LAUNCHING SEED ORB (%.0f GW)[/color]", CHEVRON_POWER_GW[8] * pmult)
    end
  elseif ap.state == "open" then
    state_text = "[color=green]WORMHOLE OPEN[/color]"
  elseif ap.state == "closing" then
    state_text = "[color=red]COLLAPSING THROAT...[/color]"
  end

  inner.lbl_state.caption = "Status: " .. state_text
  inner.lbl_ring.caption  = string.format("Ring Segments: %d / 24", built)
  inner.lbl_docks.caption = string.format("Gantry Docks: %d deployed / %d working (min %d)", deployed, working, MIN_REQUIRED_GANTRIES)

  if stab_ok then
    inner.lbl_stab.caption = string.format(
      "Tensor Lock: %d/%d+ (%s | %.0f%% GW · %.0fs grace)",
      stab, MIN_REQUIRED_GANTRIES, this_ctrl, pmult * 100, grace_sec
    )
    inner.lbl_stab.style.font_color = {r = 0.40, g = 0.95, b = 1.0}
  else
    inner.lbl_stab.caption = string.format(
      "Tensor Lock: %d/%d — Insert Controllers (Dock: %s)",
      stab, MIN_REQUIRED_GANTRIES, this_ctrl
    )
    inner.lbl_stab.style.font_color = {r = 1.0, g = 0.65, b = 0.20}
  end

  inner.lbl_power.caption = string.format("Aperture Load: %.2f GW (Buffer %d%%)", load_gw, buf_pct)

  if max_temp >= dmg_t then
    inner.lbl_temp.caption = string.format("Thermal: %.0f°C (Peak %.0f°C — OVERHEATING!)", dock_temp, max_temp)
    inner.lbl_temp.style.font_color = {r = 1.0, g = 0.25, b = 0.18}
  elseif max_temp >= warn_t then
    inner.lbl_temp.caption = string.format("Thermal: %.0f°C (Peak %.0f°C — HIGH)", dock_temp, max_temp)
    inner.lbl_temp.style.font_color = {r = 1.0, g = 0.68, b = 0.20}
  else
    inner.lbl_temp.caption = string.format("Thermal: %.0f°C (Peak %.0f°C)", dock_temp, max_temp)
    inner.lbl_temp.style.font_color = {r = 0.85, g = 0.92, b = 1.0}
  end

  if ap.last_error and ap.last_error ~= "" then
    inner.lbl_error.caption = "Last Event: " .. ap.last_error
    inner.lbl_error.visible = true
  else
    inner.lbl_error.visible = false
  end

  local is_idle   = (ap.state == "standby")
  local is_active = (ap.state == "priming" or ap.state == "dialing" or ap.state == "opening" or ap.state == "open")

  inner.btn_flow[BTN_DIAL_NAME].enabled = is_idle and (built == 24) and (deployed >= MIN_REQUIRED_GANTRIES) and stab_ok and (not st.circuit_scram)
  inner.btn_flow[BTN_STOP_NAME].enabled = is_active
end

function M.on_gui_opened(event)
  local player = game.get_player(event.player_index)
  if not (player and player.valid) then return end

  if event.gui_type == defines.gui_type.entity and event.entity and event.entity.valid and event.entity.name == DOCK_NAME then
    ensure_storage()
    update_dock_gui(player, event.entity)
    storage.aperture_open_dock_guis[player.index] = true
  else
    destroy_dock_gui(player)
  end
end

function M.on_gui_closed(event)
  local player = game.get_player(event.player_index)
  if not (player and player.valid) then return end
  if (event.entity and event.entity.valid and event.entity.name == DOCK_NAME)
    or (storage.aperture_open_dock_guis and storage.aperture_open_dock_guis[event.player_index]) then
    destroy_dock_gui(player)
  end
end

function M.on_player_left_game(event)
  if storage and storage.aperture_open_dock_guis then
    storage.aperture_open_dock_guis[event.player_index] = nil
  end
end

function M.on_gui_click(event)
  local el = event.element
  if not (el and el.valid) then return end
  if el.name ~= BTN_DIAL_NAME and el.name ~= BTN_STOP_NAME then return end

  local player = game.get_player(event.player_index)
  if not (player and player.valid) then return end
  local frame = player.gui.relative[GUI_FRAME_NAME]
  if not (frame and frame.valid) then return end

  local anchor_id = frame.tags and frame.tags.anchor_id or 0
  local ap = (anchor_id > 0) and storage.apertures and storage.apertures[anchor_id] or nil
  if not ap then return end

  if el.name == BTN_DIAL_NAME then
    local ok, err = initiate_manual_dial(anchor_id, ap, event.tick)
    if not ok and err then
      player.print("[Subspace Aperture] " .. err)
    end
  elseif el.name == BTN_STOP_NAME then
    manual_shutdown(anchor_id, ap, "Manual shutdown.")
  end

  if player.opened_gui_type == defines.gui_type.entity and player.opened and player.opened.valid and player.opened.name == DOCK_NAME then
    update_dock_gui(player, player.opened)
  end
end

function M.has_open_dock_guis()
  local map = storage and storage.aperture_open_dock_guis
  return map ~= nil and next(map) ~= nil
end

function M.refresh_open_dock_guis()
  local map = storage and storage.aperture_open_dock_guis
  if not (map and next(map) ~= nil) then return end

  for p_idx in pairs(map) do
    local player = game.get_player(p_idx)
    if player and player.valid and player.connected
      and player.opened_gui_type == defines.gui_type.entity
      and player.opened and player.opened.valid
      and player.opened.name == DOCK_NAME then
      update_dock_gui(player, player.opened)
    else
      if player and player.valid then
        destroy_dock_gui(player)
      end
      map[p_idx] = nil
    end
  end
end

function M.has_active_work()
  if storage and storage.apertures and next(storage.apertures) ~= nil then
    return true
  end
  return gantry.has_docks()
end

-- ===========================================================================
-- ANCHOR & SLICE LIFECYCLE
-- ===========================================================================
local function stamp_ring_ghosts(anchor)
  local surface = anchor.surface
  local pos = anchor.position
  local force = anchor.force

  for _, s in ipairs(manifest.slices) do
    local slice_pos = {x = pos.x + s.offset[1], y = pos.y + s.offset[2]}
    local slice_name = SLICE_PREFIX .. s.id

    local existing = surface.find_entity(slice_name, slice_pos)
    if not existing then
      local ghosts = surface.find_entities_filtered({
        name = "entity-ghost",
        ghost_name = slice_name,
        position = slice_pos,
        radius = 0.5
      })
      if #ghosts == 0 then
        surface.create_entity({
          name = "entity-ghost",
          inner_name = slice_name,
          position = slice_pos,
          force = force,
          raise_built = false
        })
      end
    end
  end
end

local function register_anchor(anchor)
  ensure_storage()
  local id = anchor.unit_number
  if storage.apertures[id] then return end

  local ap = {
    anchor = anchor,
    surface_index = anchor.surface.index,
    position = {x = anchor.position.x, y = anchor.position.y},
    slices = {},
    glows = {},
    gateway_sprite = nil,
    whirlpool_sprite = nil,
    whirlpool_angle = 0,
    opening_fx = nil,
    closing_fx = nil,
    close_target_state = "standby",
    hum_entity = nil,
    hum_start_tick = nil,
    iris_rings = nil,
    lensing_arcs = nil,
    thump_rings = {},
    chevron_lock_ticks = {},
    state = "building",
    locked_chevrons = 0,
    charge_start_tick = 0,
    next_lock_tick = 0,
    open_start_tick = 0,
    tear_played = false,
    docks_active = nil,
    last_deployed_count = -1,
    power_zeroed = false,
    last_tick = nil,
    prime_start_tick = nil,
    stall_start_tick = nil,
    stall_warned = false,
    brownout_start_tick = nil,
    brownout_warned = false,
    last_error = nil
  }
  storage.apertures[id] = ap

  local surface = anchor.surface
  for i, s in ipairs(manifest.slices) do
    local slice_pos = {x = anchor.position.x + s.offset[1], y = anchor.position.y + s.offset[2]}
    local ent = surface.find_entity(SLICE_PREFIX .. s.id, slice_pos)
    if ent and ent.valid then
      ap.slices[i] = ent
      storage.aperture_slice_owner[ent.unit_number] = id
      attach_slice_glow(ap, i, ent)
    end
  end

  if count_built_slices(ap) == 24 then
    ap.state = "standby"
  end

  stamp_ring_ghosts(anchor)
end

local function register_slice(entity)
  ensure_storage()
  local idx = parse_slice_index(entity.name)
  if not idx then return end

  local s = manifest.slices[idx]
  local expected_ax = entity.position.x - s.offset[1]
  local expected_ay = entity.position.y - s.offset[2]

  for id, ap in pairs(storage.apertures) do
    if ap.anchor and ap.anchor.valid and ap.surface_index == entity.surface.index then
      local dx = math.abs(ap.position.x - expected_ax)
      local dy = math.abs(ap.position.y - expected_ay)
      if dx <= 1.5 and dy <= 1.5 then
        ap.slices[idx] = entity
        storage.aperture_slice_owner[entity.unit_number] = id
        attach_slice_glow(ap, idx, entity)

        if ap.state == "building" and count_built_slices(ap) == 24 then
          ap.state = "standby"
          game.print({"", string.format(
            "[Subspace Aperture] 24/24 ring segments assembled. Link %d+ Gantry Docks with Tensor Stabilization Controllers to dial.",
            MIN_REQUIRED_GANTRIES
          )})
        end
        return
      end
    end
  end
end

function M.on_built(entity)
  if not (entity and entity.valid) then return end
  if entity.name == ANCHOR_NAME then
    register_anchor(entity)
  elseif parse_slice_index(entity.name) then
    register_slice(entity)
  end
  gantry.on_built(entity)
end

function M.on_removed(entity)
  if not (entity and entity.valid) then return end
  ensure_storage()

  if entity.name == ANCHOR_NAME then
    local id = entity.unit_number
    local ap = storage.apertures[id]
    if ap then
      force_zero_aperture_power(ap, id)
      if ap.state == "opening" or ap.state == "open" then
        play_sound(entity.surface, "subspace-aperture-close", entity.position, 1.0)
      end
      destroy_aperture_visuals(ap)
      local surface = entity.surface
      for _, s in ipairs(manifest.slices) do
        local gpos = {x = ap.position.x + s.offset[1], y = ap.position.y + s.offset[2]}
        local ghosts = surface.find_entities_filtered({
          name = "entity-ghost",
          ghost_name = SLICE_PREFIX .. s.id,
          position = gpos,
          radius = 1.0
        })
        for _, g in pairs(ghosts) do
          if g.valid then g.destroy() end
        end
      end
      storage.apertures[id] = nil
    end
  else
    local idx = parse_slice_index(entity.name)
    if idx then
      local owner_id = storage.aperture_slice_owner[entity.unit_number]
      storage.aperture_slice_owner[entity.unit_number] = nil
      local ap = owner_id and storage.apertures[owner_id]
      if ap then
        ap.slices[idx] = nil
        if ap.glows[idx] and ap.glows[idx].valid then
          ap.glows[idx].destroy()
        end
        ap.glows[idx] = nil

        force_zero_aperture_power(ap, owner_id)
        if ap.state == "closing" then
          ap.close_target_state = "building"
        elseif ap.state ~= "building" then
          ap.last_error = "Ring segment removed."
          close_wormhole(ap, true, "building")
        end
        sync_dock_power(ap, owner_id, false, 0)
      end
    end
  end

  gantry.on_removed(entity)
end

function M.on_rotated(entity)
  gantry.on_rotated(entity)
end

function M.on_flipped(entity)
  gantry.on_flipped(entity)
end

local function check_open_power_health(ap, id, st, tick, is_ignition)
  local working  = st.working or 0
  local power_ok = (st.power_ok ~= false)
  local stab_ok  = (st.stabilized_ok == true)
  local healthy  = (working >= MIN_REQUIRED_GANTRIES) and power_ok and stab_ok

  if healthy then
    if ap.brownout_warned then
      game.print({"", string.format(
        "[Subspace Aperture] Power, tensor lock & gantry feed restored (%d/%d+ working, %.1f GW). Throat stabilized.",
        working, MIN_REQUIRED_GANTRIES, st.load_gw or 0
      )})
    end
    ap.brownout_start_tick = nil
    ap.brownout_warned = false
    return true
  end

  if not ap.brownout_start_tick then
    ap.brownout_start_tick = tick
    return true
  end

  local elapsed = tick - ap.brownout_start_tick
  local grace   = is_ignition and IGNITION_FAIL_TICKS or (st.grace_ticks or BROWNOUT_GRACE_TICKS)

  if not ap.brownout_warned and elapsed >= (is_ignition and 15 or BROWNOUT_WARN_TICKS) then
    ap.brownout_warned = true
    if not stab_ok then
      game.print({"", string.format(
        "[Subspace Aperture] Warning: Tensor Stabilization lock lost (%d/%d controllers)! Throat destabilizing!",
        st.stabilized or 0, MIN_REQUIRED_GANTRIES
      )})
    elseif not power_ok then
      game.print({"", string.format(
        "[Subspace Aperture] Warning: Grid brownout during %.1f GW load (%.0f%% buffer)!",
        st.load_gw or 0, (st.power_ratio or 0) * 100
      )})
    else
      game.print({"", string.format(
        "[Subspace Aperture] Warning: Gantry feed below minimum (%d/%d working). Throat destabilizing!",
        working, MIN_REQUIRED_GANTRIES
      )})
    end
  end

  if elapsed >= grace then
    local fail_gw = st.load_gw or (IGNITION_POWER_GW * (st.power_mult or 1.0))
    local err_short
    if not stab_ok then
      err_short = string.format("Tensor lock lost (%d/%d controllers installed).", st.stabilized or 0, MIN_REQUIRED_GANTRIES)
    elseif is_ignition then
      err_short = string.format("Ignition failed at %.0f GW (%.0f%% buffer) — add more burst power!", fail_gw, (st.power_ratio or 0) * 100)
    else
      err_short = string.format("Collapsed — %d/%d docks working, %.0f%% buffer at %.1f GW.", working, MIN_REQUIRED_GANTRIES, (st.power_ratio or 0) * 100, fail_gw)
    end
    ap.last_error = err_short
    force_zero_aperture_power(ap, id)
    close_wormhole(ap, true, "standby", "[Subspace Aperture] " .. err_short .. " Collapsing event horizon...")
    sync_dock_power(ap, id, false, 0)
    return false
  end

  return true
end

function M.on_nth_tick(event)
  gantry.on_tick(event)

  if not storage.apertures then return end
  local tick = event.tick

  for id, ap in pairs(storage.apertures) do
    if not (ap.anchor and ap.anchor.valid) then
      force_zero_aperture_power(ap, id)
      destroy_aperture_visuals(ap)
      storage.apertures[id] = nil
    else
      local dt = ap.last_tick and math.max(0, tick - ap.last_tick) or 0
      ap.last_tick = tick

      if ap.thump_rings and #ap.thump_rings > 0 then
        update_thump_rings(ap, tick)
      end

      -- Idle apertures ("building" / "standby" / "closed"): zero power once on entry and poll at 1 Hz
      local state = ap.state
      if state == "building" or state == "standby" or state == "closed" then
        if state == "closed" then
          ap.state = "standby"
          state = "standby"
        end
        set_aperture_power(ap, id, 0)
        if tick % 60 == 0 then
          local st       = gantry.get_aperture_status(id)
          local deployed = st.deployed or 0
          local built    = count_built_slices(ap)
          sync_dock_power(ap, id, false, deployed)
          if state == "building" and built == 24 then
            ap.state = "standby"
          elseif state == "standby" and built < 24 then
            ap.state = "building"
          end
        end
      else
        if ap.hum_start_tick and tick >= ap.hum_start_tick then
          ap.hum_start_tick = nil
          if state == "opening" or state == "open" then
            spawn_ambient_hum(ap)
          end
        end

        local st       = gantry.get_aperture_status(id)
        local deployed = st.deployed or 0
        local working  = st.working or 0
        local stab_ok  = (st.stabilized_ok == true)
        local pmult    = st.power_mult or 1.0
        local built    = count_built_slices(ap)

        -- Immediate master SCRAM if any linked Gantry Dock is disabled by circuit condition
        if st.circuit_scram and (state == "priming" or state == "dialing" or state == "opening" or state == "open") then
          local was_pre_horizon = (state == "priming" or state == "dialing")
          force_zero_aperture_power(ap, id)
          ap.last_error = "Circuit SCRAM active on a linked Gantry Dock."
          close_wormhole(ap, true, "standby", "[Subspace Aperture] Circuit SCRAM triggered — collapsing event horizon...")
          sync_dock_power(ap, id, false, 0)
          if was_pre_horizon then
            game.print({"", "[Subspace Aperture] Circuit SCRAM triggered — dial aborted."})
          end

        elseif state == "closing" then
          -- Docks stay off at 0 W while the 15.2s chaotic stutter collapse plays out
          set_aperture_power(ap, id, 0)
          sync_dock_power(ap, id, false, deployed)
          local done = closing_fx.update(ap, tick)
          update_ring_glows(ap, tick)
          if done then
            clear_active_effects(ap)
            ap.locked_chevrons = 0
            local next_state = ap.close_target_state or "standby"
            ap.state = (built < 24) and "building" or next_state
            update_ring_glows(ap, tick)
          end

        elseif state == "priming" then
          set_aperture_power(ap, id, 0)
          if built < 24 then
            ap.last_error = "Ring incomplete."
            ap.state = "building"
            sync_dock_power(ap, id, false, deployed)
          elseif deployed < MIN_REQUIRED_GANTRIES then
            ap.last_error = string.format("Priming aborted — fewer than %d docks deployed.", MIN_REQUIRED_GANTRIES)
            ap.state = "standby"
            sync_dock_power(ap, id, false, deployed)
          elseif not stab_ok then
            ap.last_error = string.format("Priming aborted — need %d+ Tensor Stabilization Controllers (%d/%d).", MIN_REQUIRED_GANTRIES, st.stabilized or 0, MIN_REQUIRED_GANTRIES)
            ap.state = "standby"
            sync_dock_power(ap, id, false, deployed)
          else
            sync_dock_power(ap, id, true, deployed)
            if working >= MIN_REQUIRED_GANTRIES then
              start_dialing(ap, tick)
              set_aperture_power(ap, id, CHEVRON_POWER_GW[1] * pmult * 1e9)
              game.print({"", string.format(
                "[Subspace Aperture] %d/%d+ Gantry Docks online (%.0f%% GW load). Initiating chevron lock sequence...",
                working, MIN_REQUIRED_GANTRIES, pmult * 100
              )})
            elseif (tick - (ap.prime_start_tick or tick)) >= PRIME_TIMEOUT_TICKS then
              ap.last_error = string.format("Priming failed — only %d/%d docks working (check fluids/cells/power).", working, MIN_REQUIRED_GANTRIES)
              ap.state = "standby"
              sync_dock_power(ap, id, false, deployed)
              game.print({"", "[Subspace Aperture] " .. ap.last_error})
            end
          end

        elseif state == "dialing" then
          if built < 24 then
            force_zero_aperture_power(ap, id)
            ap.last_error = "Ring incomplete."
            close_wormhole(ap, false, "building", nil, true)
            sync_dock_power(ap, id, false, deployed)
          elseif deployed < MIN_REQUIRED_GANTRIES then
            force_zero_aperture_power(ap, id)
            ap.last_error = string.format("Dial aborted — fewer than %d docks linked.", MIN_REQUIRED_GANTRIES)
            close_wormhole(ap, false, "standby", nil, true)
            sync_dock_power(ap, id, false, deployed)
            game.print({"", "[Subspace Aperture] " .. ap.last_error})
          else
            sync_dock_power(ap, id, true, deployed)

            local next_c    = clamp((ap.locked_chevrons or 0) + 1, 1, 8)
            local target_gw = CHEVRON_POWER_GW[next_c] * pmult
            set_aperture_power(ap, id, target_gw * 1e9)

            if working < MIN_REQUIRED_GANTRIES or (st.power_ok == false) or (not stab_ok) then
              ap.charge_start_tick = (ap.charge_start_tick or tick) + dt
              ap.next_lock_tick    = (ap.next_lock_tick or (tick + CHARGE_DURATION_TICKS)) + dt

              if not ap.stall_start_tick then
                ap.stall_start_tick = tick
              else
                local stall_elapsed = tick - ap.stall_start_tick
                if not ap.stall_warned and stall_elapsed >= BROWNOUT_WARN_TICKS then
                  ap.stall_warned = true
                  if not stab_ok then
                    game.print({"", string.format(
                      "[Subspace Aperture] Tensor Stabilization lock lost (%d/%d controllers). Chevron %d lock stalled...",
                      st.stabilized or 0, MIN_REQUIRED_GANTRIES, next_c
                    )})
                  elseif st.power_ok == false then
                    game.print({"", string.format(
                      "[Subspace Aperture] Grid brownout at %.2f GW (%.0f%% buffer). Chevron %d lock stalled...",
                      target_gw, (st.power_ratio or 0) * 100, next_c
                    )})
                  else
                    game.print({"", string.format(
                      "[Subspace Aperture] Gantry feed insufficient (%d/%d working). Chevron %d lock stalled...",
                      working, MIN_REQUIRED_GANTRIES, next_c
                    )})
                  end
                end
                if stall_elapsed >= DIAL_STALL_ABORT_TICKS then
                  local err_msg
                  if not stab_ok then
                    err_msg = string.format("Tensor lock lost at Chevron %d (%d/%d controllers).", next_c, st.stabilized or 0, MIN_REQUIRED_GANTRIES)
                  elseif st.power_ok == false then
                    err_msg = string.format("Brownout at Chevron %d (%.2f GW, %.0f%% buffer).", next_c, target_gw, (st.power_ratio or 0) * 100)
                  else
                    err_msg = string.format("Gantry feed starved at Chevron %d (%d/%d working).", next_c, working, MIN_REQUIRED_GANTRIES)
                  end
                  ap.last_error = err_msg
                  force_zero_aperture_power(ap, id)
                  close_wormhole(ap, false, "standby", nil, true)
                  sync_dock_power(ap, id, false, deployed)
                  game.print({"", "[Subspace Aperture] Dial aborted — " .. err_msg .. " Returning to standby."})
                end
              end
              update_ring_glows(ap, tick)
            else
              ap.stall_start_tick = nil
              ap.stall_warned = false

              if tick >= (ap.next_lock_tick or 0) then
                ap.locked_chevrons = (ap.locked_chevrons or 0) + 1
                ap.chevron_lock_ticks = ap.chevron_lock_ticks or {}
                ap.chevron_lock_ticks[ap.locked_chevrons] = tick

                local chev_idx = CHEVRON_INDICES[ap.locked_chevrons]
                local chev_ent = ap.slices[chev_idx]
                if chev_ent and chev_ent.valid then
                  play_sound(chev_ent.surface, "subspace-aperture-chevron-lock", chev_ent.position, 1.0)
                  play_sound(chev_ent.surface, "field-projector-impact-sound", chev_ent.position, 1.0)
                  spawn_chevron_thump(ap, chev_ent, tick)
                end

                if ap.locked_chevrons >= 8 then
                  begin_opening(ap, tick)
                  set_aperture_power(ap, id, CHEVRON_POWER_GW[8] * pmult * 1e9)
                else
                  ap.charge_start_tick = tick + LOCK_PAUSE_TICKS
                  ap.next_lock_tick = ap.charge_start_tick + CHARGE_DURATION_TICKS
                  set_aperture_power(ap, id, CHEVRON_POWER_GW[ap.locked_chevrons + 1] * pmult * 1e9)
                end
              end
              update_ring_glows(ap, tick)
            end
          end

        elseif state == "opening" then
          if built < 24 then
            force_zero_aperture_power(ap, id)
            ap.last_error = "Ring incomplete."
            close_wormhole(ap, true, "building")
            sync_dock_power(ap, id, false, deployed)
          else
            sync_dock_power(ap, id, true, deployed)
            local target_gw = (ap.tear_played and IGNITION_POWER_GW or CHEVRON_POWER_GW[8]) * pmult
            set_aperture_power(ap, id, target_gw * 1e9)
            if check_open_power_health(ap, id, st, tick, true) then
              update_opening(ap, id, tick, pmult)
              update_ring_glows(ap, tick)
            end
          end

        elseif state == "open" then
          if built < 24 then
            force_zero_aperture_power(ap, id)
            ap.last_error = "Ring incomplete."
            close_wormhole(ap, true, "building")
            sync_dock_power(ap, id, false, deployed)
          else
            sync_dock_power(ap, id, true, deployed)
            set_aperture_power(ap, id, OPEN_POWER_GW * pmult * 1e9)
            if check_open_power_health(ap, id, st, tick, false) then
              if ap.gateway_sprite and ap.gateway_sprite.valid then
                ap.gateway_sprite.visible = true
                ap.gateway_sprite.x_scale = 1.0
                ap.gateway_sprite.y_scale = 1.0
              end
              if not ap.hum_start_tick and not (ap.hum_entity and ap.hum_entity.valid) then
                spawn_ambient_hum(ap)
              end
              local destabilizing = ap.brownout_start_tick and ((tick - ap.brownout_start_tick) >= BROWNOUT_WARN_TICKS)
              update_idle_whirlpool(ap, tick, dt, destabilizing)
              update_lensing_arcs(ap, tick, destabilizing)
              update_ring_glows(ap, tick)
            end
          end
        end
      end
    end
  end
end

function M.on_init()
  ensure_storage()
  gantry.on_init()
end

function M.on_configuration_changed()
  ensure_storage()
  for _, surface in pairs(game.surfaces) do
    for _, anchor in pairs(surface.find_entities_filtered({name = ANCHOR_NAME})) do
      register_anchor(anchor)
    end
  end
  for _, ap in pairs(storage.apertures) do
    ap.docks_active = nil
    ap.last_deployed_count = -1
    ap.power_zeroed = false
    if ap.state == "building" and count_built_slices(ap) == 24 then
      ap.state = "standby"
    elseif ap.state == "closed" then
      ap.state = "standby"
    end
  end
  storage.aperture_open_dock_guis = {}
  for _, player in pairs(game.connected_players) do
    if player.valid and player.opened_gui_type == defines.gui_type.entity
      and player.opened and player.opened.valid and player.opened.name == DOCK_NAME then
      storage.aperture_open_dock_guis[player.index] = true
    end
  end
  gantry.on_configuration_changed()
end

remote.add_interface("subspace_aperture", {
  build_all = function()
    ensure_storage()
    for _, ap in pairs(storage.apertures) do
      if ap.anchor and ap.anchor.valid then
        local surface = ap.anchor.surface
        local force = ap.anchor.force
        for i, s in ipairs(manifest.slices) do
          if not (ap.slices[i] and ap.slices[i].valid) then
            local pos = {x = ap.position.x + s.offset[1], y = ap.position.y + s.offset[2]}
            local ghosts = surface.find_entities_filtered({
              name = "entity-ghost",
              ghost_name = SLICE_PREFIX .. s.id,
              position = pos,
              radius = 1.5
            })
            for _, g in pairs(ghosts) do
              if g.valid then g.destroy() end
            end
            local ent = surface.create_entity({
              name = SLICE_PREFIX .. s.id,
              position = pos,
              force = force,
              raise_built = false
            })
            if ent then
              register_slice(ent)
              gantry.on_built(ent)
            end
          end
        end
      end
    end
  end,
  dial = function()
    ensure_storage()
    for id, ap in pairs(storage.apertures) do
      local ok, err = initiate_manual_dial(id, ap, game.tick)
      if not ok and err then
        game.print("[Subspace Aperture] " .. err)
      end
    end
  end,
  reset_dial = function()
    ensure_storage()
    for id, ap in pairs(storage.apertures) do
      force_zero_aperture_power(ap, id)
      clear_active_effects(ap)
      ap.locked_chevrons = 0
      ap.chevron_lock_ticks = {}
      ap.last_error = nil
      ap.docks_active = nil
      ap.last_deployed_count = -1
      ap.state = (count_built_slices(ap) == 24) and "standby" or "building"
      sync_dock_power(ap, id, false, 0)
      update_ring_glows(ap, game.tick)
    end
  end,
  close = function()
    ensure_storage()
    for id, ap in pairs(storage.apertures) do
      manual_shutdown(id, ap, "Manual shutdown.")
    end
  end,
  gantry_status = function()
    ensure_storage()
    for _, surface in pairs(game.surfaces) do
      for _, a in pairs(surface.find_entities_filtered({name = ANCHOR_NAME})) do
        local st = gantry.get_aperture_status(a.unit_number)
        local ap = storage.apertures[a.unit_number]
        local state = ap and ap.state or "unregistered"
        game.print(string.format(
          "Aperture #%d [%s]: linked=%d deployed=%d working=%d (min %d) | stab=%d/%d (%.0f%% GW) | load=%.2f GW (%.0f%%) | temp=%.0f°C avg / %.0f°C peak (overheat=%d) | scram=%s",
          a.unit_number, state, st.linked or 0, st.deployed or 0, st.working or 0,
          MIN_REQUIRED_GANTRIES, st.stabilized or 0, MIN_REQUIRED_GANTRIES, (st.power_mult or 1) * 100,
          st.load_gw or 0, (st.power_ratio or 1) * 100,
          st.avg_temp or 15, st.max_temp or 15, st.overheating_docks or 0,
          st.circuit_scram and "YES" or "no"
        ))
      end
    end
  end,
  relink_gantries = function()
    gantry.relink_all(false)
  end
})

return M