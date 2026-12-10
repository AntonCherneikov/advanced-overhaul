local C = {}

-- Restrained 4-Phase Collapse (Total = 900 ticks / 15.0s at 60 UPS)
-- Timed to the active 15s of wormhole-close.ogg before its quiet 15s->30s tail.
local T_WOBBLE_END    = 270  -- 0.0s -> 4.5s: Subtle horizon wobble; whirlpool drags slightly
local T_FLICKER_END   = 630  -- 4.5s -> 10.5s: 5 spaced flickers on whirlpool & edge tracers only
local T_PINCH_TICK    = 792  -- 10.5s -> 13.2s: Smooth inward collapse -> clean pinch-off
local T_TOTAL         = 900  -- 13.2s -> 15.0s: Restrained pinpoint flash + 1 pale recoil ring

local FAST_START_OFF  = 600  -- Mid-opening aborts jump straight into the final ~5.0s collapse
local INNER_RIM_RAD   = 29.8

-- Pale silver-white monochrome palette (minimal saturation, zero warning reds/oranges)
local MONO_R, MONO_G, MONO_B = 0.86, 0.90, 0.93

-- More frequent, crisp drop-outs across 4.0s -> 10.5s (whirlpool & edge tracers only)
local FLICKER_WINDOWS = {
  { s = 240, e = 250, dip = 0.00 }, -- Early warning blink (4.0s)
  { s = 290, e = 304, dip = 0.00 }, -- Flicker 2
  { s = 342, e = 352, dip = 0.00 }, -- Flicker 3 (quick double-tap)
  { s = 362, e = 380, dip = 0.00 }, -- Flicker 4
  { s = 420, e = 432, dip = 0.00 }, -- Flicker 5
  { s = 456, e = 468, dip = 0.00 }, -- Flicker 6 (triple-stutter cluster)
  { s = 480, e = 496, dip = 0.00 }, -- Flicker 7
  { s = 510, e = 522, dip = 0.00 }, -- Flicker 8
  { s = 556, e = 576, dip = 0.00 }, -- Flicker 9
  { s = 590, e = 616, dip = 0.00 }  -- Flicker 10: heavy drop-out right before collapse
}

-- Calm staggered dim-down windows (0..1 of T_PINCH_TICK) for Chevrons 1..8
local CHEVRON_DIM_ORDER = {
  { start = 0.18, done = 0.48 },
  { start = 0.44, done = 0.74 },
  { start = 0.26, done = 0.56 },
  { start = 0.58, done = 0.88 },
  { start = 0.12, done = 0.42 },
  { start = 0.50, done = 0.80 },
  { start = 0.34, done = 0.64 },
  { start = 0.66, done = 0.96 }
}

local function clamp(x, lo, hi)
  if x < lo then return lo end
  if x > hi then return hi end
  return x
end

local function rgba(r, g, b, a)
  a = clamp(a or 1, 0, 1)
  return {r = r * a, g = g * a, b = b * a, a = a}
end

local function ease_out_cubic(t)
  return 1 - ((1 - t) ^ 3)
end

local function ease_in_out_cubic(t)
  if t < 0.5 then return 4 * t * t * t end
  return 1 - ((-2 * t + 2) ^ 3) / 2
end

-- Returns a 0..1 brightness multiplier for the deliberate flicker windows
local function eval_flicker(elapsed, offset_ticks)
  local t = elapsed + (offset_ticks or 0)
  for _, win in ipairs(FLICKER_WINDOWS) do
    if t >= win.s and t <= win.e then
      return win.dip
    end
  end
  return 1.0
end

local function destroy_obj(obj)
  if obj and obj.valid then obj.destroy() end
end

function C.cleanup(ap)
  local fx = ap and ap.closing_fx
  if not fx then return end

  destroy_obj(fx.pinch_core)
  destroy_obj(fx.pinch_halo)
  destroy_obj(fx.recoil_ring)

  ap.closing_fx = nil
end

function C.start(ap, tick, fast_mode)
  C.cleanup(ap)
  local anchor = ap and ap.anchor
  if not (anchor and anchor.valid) then return end

  local surface = anchor.surface
  local pos = anchor.position
  local cx, cy = pos.x, pos.y

  local init_scale = 1.0
  if ap.gateway_sprite and ap.gateway_sprite.valid then
    init_scale = clamp(ap.gateway_sprite.x_scale or 1.0, 0.15, 1.0)
  else
    ap.gateway_sprite = rendering.draw_sprite({
      sprite = "subspace-aperture-gateway",
      surface = surface,
      target = {cx, cy},
      x_scale = 1.0,
      y_scale = 1.0,
      render_layer = "lower-object-above-shadow"
    })
  end

  if not (ap.whirlpool_sprite and ap.whirlpool_sprite.valid)
    and helpers.is_valid_sprite_path("subspace-aperture-whirlpool") then
    ap.whirlpool_sprite = rendering.draw_sprite({
      sprite = "subspace-aperture-whirlpool",
      surface = surface,
      target = {cx, cy},
      x_scale = init_scale * 1.02,
      y_scale = init_scale * 1.02,
      orientation = ap.whirlpool_angle or 0,
      tint = {r = MONO_R * 0.26, g = MONO_G * 0.26, b = MONO_B * 0.26, a = 1},
      render_layer = "lower-object-overlay"
    })
  end

  local start_offset = fast_mode and FAST_START_OFF or 0
  local fx = {
    start_tick = tick - start_offset,
    cx = cx,
    cy = cy,
    init_scale = init_scale,
    angle = ap.whirlpool_angle or 0,
    last_tick = tick,
    pinch_fired = false
  }

  -- Restrained pale-white pinpoint flash & single recoil ring at pinch-off
  fx.pinch_halo = rendering.draw_circle({
    surface = surface,
    target = {cx, cy},
    radius = 0.2,
    filled = true,
    visible = false,
    color = rgba(MONO_R, MONO_G, MONO_B, 0.6),
    render_layer = "light-effect"
  })
  fx.pinch_core = rendering.draw_circle({
    surface = surface,
    target = {cx, cy},
    radius = 0.1,
    filled = true,
    visible = false,
    color = rgba(0.95, 0.97, 0.99, 0.95),
    render_layer = "light-effect"
  })
  fx.recoil_ring = rendering.draw_circle({
    surface = surface,
    target = {cx, cy},
    radius = 0.5,
    width = 2.0,
    filled = false,
    visible = false,
    color = rgba(MONO_R, MONO_G, MONO_B, 0.55),
    render_layer = "lower-object-overlay"
  })

  ap.closing_fx = fx
end

-- Smooth staggered power-down of all 24 ring segments (no red/orange strobing)
function C.apply_ring_glows(ap, tick, chevron_indices, _set_render_glow, set_render_brightness)
  local fx = ap and ap.closing_fx
  if not fx or not ap.glows then return end

  local elapsed = tick - fx.start_tick
  if elapsed >= T_PINCH_TICK then
    for i = 1, 24 do
      set_render_brightness(ap.glows[i], 0)
    end
    return
  end

  local p = clamp(elapsed / T_PINCH_TICK, 0, 1)
  for c = 1, 8 do
    local chev_idx = chevron_indices[c]
    local coil_a   = (chev_idx % 24) + 1
    local coil_b   = ((chev_idx + 1) % 24) + 1
    local win      = CHEVRON_DIM_ORDER[c]

    local dim_t = clamp((p - win.start) / math.max(0.01, win.done - win.start), 0, 1)
    local level = (1 - dim_t) * (1 - dim_t)

    set_render_brightness(ap.glows[chev_idx], 0.90 * level)
    set_render_brightness(ap.glows[coil_a],   0.72 * level)
    set_render_brightness(ap.glows[coil_b],   0.72 * level)
  end
end

-- Returns done (bool)
function C.update(ap, tick)
  local fx = ap and ap.closing_fx
  if not fx then return true end

  local elapsed = tick - fx.start_tick
  local dt = math.max(0, tick - (fx.last_tick or tick)) / 60
  fx.last_tick = tick

  -- =========================================================================
  -- PHASES 1–3 (0.0s -> 13.2s): GENTLE WOBBLE -> ISOLATED FLICKERS -> COLLAPSE
  -- =========================================================================
  if elapsed < T_PINCH_TICK then
    local base_scale
    local wobble_amp
    local spin_rps
    local whirl_base_bright
    local arc_base_mult

    if elapsed < T_WOBBLE_END then
      -- Phase 1
      local p = elapsed / T_WOBBLE_END
      base_scale        = 1.00 - 0.02 * p
      wobble_amp        = 0.004 + 0.011 * p
      spin_rps          = 0.15 - 0.05 * p
      whirl_base_bright = 0.26 - 0.02 * p
      arc_base_mult     = 1.00
    elseif elapsed < T_FLICKER_END then
      -- Phase 2
      local p = (elapsed - T_WOBBLE_END) / (T_FLICKER_END - T_WOBBLE_END)
      base_scale        = 0.98 - 0.08 * p
      wobble_amp        = 0.015 + 0.008 * math.sin(p * math.pi)
      spin_rps          = 0.10 - 0.05 * p
      whirl_base_bright = 0.24
      arc_base_mult     = 0.95 - 0.10 * p
    else
      -- Phase 3
      local p = (elapsed - T_FLICKER_END) / (T_PINCH_TICK - T_FLICKER_END)
      local e = ease_in_out_cubic(p)
      base_scale        = 0.90 * (1 - 0.98 * e)
      wobble_amp        = 0.012 * (1 - p)
      spin_rps          = 0.05 + 0.18 * p
      whirl_base_bright = 0.24 * (1 - 0.35 * p)
      arc_base_mult     = 0.85 * (1 - 0.55 * p)
    end

    -- Smooth, slow out-of-phase sine wobble (never snaps or stutters)
    local wx = math.sin(elapsed * 0.075) * wobble_amp
    local wy = math.sin(elapsed * 0.092 + 1.4) * wobble_amp
    local sx = clamp((base_scale + wx) * fx.init_scale, 0.015, 1.03)
    local sy = clamp((base_scale + wy) * fx.init_scale, 0.015, 1.03)
    local avg_s = (sx + sy) * 0.5

    -- Gateway stays 100% solid (never flickers)
    if ap.gateway_sprite and ap.gateway_sprite.valid then
      ap.gateway_sprite.visible = true
      ap.gateway_sprite.x_scale = sx
      ap.gateway_sprite.y_scale = sy
    end

    -- Whirlpool graphic: desaturated silver-white + deliberate flicker windows
    local whirl_flick = eval_flicker(elapsed, 0)
    fx.angle = (fx.angle + spin_rps * (0.25 + 0.75 * whirl_flick) * dt) % 1
    ap.whirlpool_angle = fx.angle

    if ap.whirlpool_sprite and ap.whirlpool_sprite.valid then
      local b = whirl_base_bright * whirl_flick
      if b <= 0.005 then
        ap.whirlpool_sprite.visible = false
      else
        ap.whirlpool_sprite.visible = true
        ap.whirlpool_sprite.x_scale = clamp(sx * 1.02, 0.02, 1.05)
        ap.whirlpool_sprite.y_scale = clamp(sy * 1.02, 0.02, 1.05)
        ap.whirlpool_sprite.orientation = fx.angle
        ap.whirlpool_sprite.color = {
          r = MONO_R * b,
          g = MONO_G * b,
          b = MONO_B * b,
          a = 1
        }
      end
    end

    -- Einstein tracers around the edge: desaturated pale silver-white + slightly staggered flickers
    if ap.lensing_arcs then
      for i, entry in ipairs(ap.lensing_arcs) do
        if entry.obj and entry.obj.valid then
          local spec = entry.spec
          -- Small per-arc offset (-4..+4 ticks) so tracers ripple out cleanly during each flicker
          local arc_flick = eval_flicker(elapsed, ((i % 3) - 1) * 4)
          local alpha = spec.base_a * arc_base_mult * arc_flick
          if alpha <= 0.008 then
            entry.obj.visible = false
          else
            entry.obj.visible = true
            local min_r = math.max(0.20, spec.min_r * avg_s)
            local thick = math.max(0.16, (spec.max_r - spec.min_r) * math.max(0.35, avg_s))
            entry.obj.min_radius  = min_r
            entry.obj.max_radius  = min_r + thick
            entry.obj.start_angle = (spec.phase + tick * spec.speed * 0.85) % (2 * math.pi)
            entry.obj.angle       = spec.span
            entry.obj.color       = rgba(MONO_R, MONO_G, MONO_B, alpha)
          end
        end
      end
    end

    return false
  end

  -- =========================================================================
  -- SNAP-SHUT MOMENT (t = 13.2s): CLEAR HORIZON & REVEAL ANCHOR SPIRE
  -- =========================================================================
  if not fx.pinch_fired then
    fx.pinch_fired = true
    if ap.gateway_sprite and ap.gateway_sprite.valid then
      ap.gateway_sprite.visible = false
    end
    if ap.whirlpool_sprite and ap.whirlpool_sprite.valid then
      ap.whirlpool_sprite.visible = false
    end
    if ap.lensing_arcs then
      for _, entry in pairs(ap.lensing_arcs) do
        if entry.obj and entry.obj.valid then entry.obj.visible = false end
      end
    end
  end

  local post = elapsed - T_PINCH_TICK

  -- =========================================================================
  -- PHASE 4 (13.2s -> 15.0s): SUBTLE PINPOINT FLASH + 1 GHOST RECOIL RING
  -- =========================================================================
  if post <= 22 then
    local pt = post / 22
    local fade = (1 - pt) * (1 - pt)
    local ease = ease_out_cubic(pt)

    if fx.pinch_core and fx.pinch_core.valid then
      fx.pinch_core.visible = true
      fx.pinch_core.radius  = math.max(0.06, 0.95 * (1 - ease) + 0.06)
      fx.pinch_core.color   = rgba(0.95, 0.97, 0.99, fade * 0.90)
    end
    if fx.pinch_halo and fx.pinch_halo.valid then
      fx.pinch_halo.visible = true
      fx.pinch_halo.radius  = math.max(0.12, 2.2 * (1 - 0.65 * ease))
      fx.pinch_halo.color   = rgba(MONO_R, MONO_G, MONO_B, fade * 0.42)
    end
  else
    if fx.pinch_core and fx.pinch_core.valid then fx.pinch_core.visible = false end
    if fx.pinch_halo and fx.pinch_halo.valid then fx.pinch_halo.visible = false end
  end

  if fx.recoil_ring and fx.recoil_ring.valid then
    local rt = post / 92
    if rt > 0 and rt < 1 then
      local rease = ease_out_cubic(rt)
      local alpha = (1 - rt) * (1 - rt) * 0.42
      fx.recoil_ring.visible = true
      fx.recoil_ring.radius  = math.max(0.3, 0.5 + rease * (INNER_RIM_RAD - 0.5))
      fx.recoil_ring.width   = math.max(0.7, 2.2 * (1 - 0.6 * rt))
      fx.recoil_ring.color   = rgba(MONO_R, MONO_G, MONO_B, alpha)
    else
      fx.recoil_ring.visible = false
    end
  end

  if elapsed >= T_TOTAL then
    C.cleanup(ap)
    return true
  end

  return false
end

return C