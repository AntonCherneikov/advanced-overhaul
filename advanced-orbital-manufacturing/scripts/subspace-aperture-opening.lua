local O = {}

-- 4-Beat Opening Timeline (Total = 424 ticks / 7.07s at 60 UPS)
-- Synced to 7s subspace-drop.ogg (5.0s active bass launch + 2.0s fade-out tail)
local T_DROP_END      = 300  -- 0.00s -> 5.00s: Seed orb launches from pit, climbs, compresses & strikes {0, 0}
local T_IMPACT_END    = 320  -- 5.00s -> 5.33s: Pinpoint glint + 3 concentric void ripples + dark core pinch
local T_SWIRL_END     = 392  -- 5.33s -> 6.53s: Swirling whirlpool + opaque gateway swallow anchor to rim
local T_TOTAL         = 424  -- 6.53s -> 7.07s: Whirlpool decelerates smoothly into open-state idle whirl

local PIT_START_Y     = 1.65 -- Deep inside the anchor's recessed octagonal shaft
local INNER_RIM_RAD   = 29.8 -- Matches the 60-tile inner void radius behind the ring lip

-- Match these two values with scripts/subspace-aperture.lua for a seamless handoff
local HANDOFF_WHIRL_BRIGHT = 0.26
local HANDOFF_WHIRL_RPS    = 0.15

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

local function destroy_obj(obj)
  if obj and obj.valid then obj.destroy() end
end

function O.cleanup(ap)
  local fx = ap and ap.opening_fx
  if not fx then return end

  destroy_obj(fx.drop_core)
  destroy_obj(fx.drop_halo)
  destroy_obj(fx.drop_tail)
  destroy_obj(fx.drop_ring)
  destroy_obj(fx.impact_glint)
  destroy_obj(fx.whirlpool)
  destroy_obj(fx.einstein_ring)
  if fx.ripples then
    for _, r in ipairs(fx.ripples) do
      destroy_obj(r)
    end
  end

  ap.opening_fx = nil
end

function O.start(ap, tick)
  O.cleanup(ap)
  local anchor = ap and ap.anchor
  if not (anchor and anchor.valid) then return end

  local surface = anchor.surface
  local pos = anchor.position
  local cx, cy = pos.x, pos.y

  -- Gateway sits on "lower-object-above-shadow" so it hides the recessed
  -- anchor ("lower-object") while keeping the whirlpool ("lower-object-overlay") on top.
  if ap.gateway_sprite and ap.gateway_sprite.valid then
    ap.gateway_sprite.destroy()
  end
  ap.gateway_sprite = rendering.draw_sprite({
    sprite = "subspace-aperture-gateway",
    surface = surface,
    target = {cx, cy},
    x_scale = 0.01,
    y_scale = 0.01,
    visible = false,
    render_layer = "lower-object-above-shadow"
  })

  local fx = {
    start_tick = tick,
    cx = cx,
    cy = cy,
    angle = 0,
    last_tick = tick,
    impact_fired = false,
    ripples = {}
  }

  -- Beat 1 visuals (5.0s bass orb launch): converging ring, wake, halo & dense core
  fx.drop_ring = rendering.draw_circle({
    surface = surface,
    target = {cx, cy + PIT_START_Y},
    radius = 2.6,
    width = 1.5,
    filled = false,
    color = rgba(0.55, 0.85, 1.0, 0.0),
    render_layer = "lower-object-overlay"
  })
  fx.drop_tail = rendering.draw_circle({
    surface = surface,
    target = {cx, cy + PIT_START_Y + 0.35},
    radius = 0.20,
    filled = true,
    color = rgba(0.45, 0.80, 1.0, 0.0),
    render_layer = "lower-object-overlay"
  })
  fx.drop_halo = rendering.draw_circle({
    surface = surface,
    target = {cx, cy + PIT_START_Y},
    radius = 0.35,
    filled = true,
    color = rgba(1.0, 0.88, 0.62, 0.0),
    render_layer = "lower-object-overlay"
  })
  fx.drop_core = rendering.draw_circle({
    surface = surface,
    target = {cx, cy + PIT_START_Y},
    radius = 0.14,
    filled = true,
    color = rgba(1.0, 0.98, 0.92, 0.0),
    render_layer = "lower-object-overlay"
  })

  -- Beat 2 visuals: pinpoint impact glint + 3 staggered membrane ripples
  fx.impact_glint = rendering.draw_circle({
    surface = surface,
    target = {cx, cy},
    radius = 0.15,
    filled = true,
    visible = false,
    color = rgba(0.92, 0.97, 1.0, 1.0),
    render_layer = "lower-object-overlay"
  })

  for i = 1, 3 do
    fx.ripples[i] = rendering.draw_circle({
      surface = surface,
      target = {cx, cy},
      radius = 0.2,
      width = 2.6 - (i - 1) * 0.5,
      filled = false,
      visible = false,
      color = rgba(0.75, 0.90, 1.0, 0.8),
      render_layer = "lower-object-overlay"
    })
  end

  -- Beat 3/4 visuals: additive swirling void whirlpool + leading Einstein ring
  if helpers.is_valid_sprite_path("subspace-aperture-whirlpool") then
    fx.whirlpool = rendering.draw_sprite({
      sprite = "subspace-aperture-whirlpool",
      surface = surface,
      target = {cx, cy},
      x_scale = 0.03,
      y_scale = 0.03,
      orientation = 0,
      tint = {r = 0, g = 0, b = 0, a = 1},
      visible = false,
      render_layer = "lower-object-overlay"
    })
  end

  fx.einstein_ring = rendering.draw_circle({
    surface = surface,
    target = {cx, cy},
    radius = 0.5,
    width = 2.2,
    filled = false,
    visible = false,
    color = rgba(0.80, 0.93, 1.0, 0.85),
    render_layer = "lower-object-overlay"
  })

  ap.opening_fx = fx
end

-- Returns: done (bool), impact_just_happened (bool), progress (0..1)
function O.update(ap, tick)
  local fx = ap and ap.opening_fx
  if not fx then
    O.start(ap, tick)
    fx = ap.opening_fx
    if not fx then return true, false, 1.0 end
  end

  local elapsed = tick - fx.start_tick
  local dt = math.max(0, tick - (fx.last_tick or tick)) / 60
  fx.last_tick = tick
  local cx, cy = fx.cx, fx.cy
  local impact_just_happened = false

  -- =========================================================================
  -- BEAT 1 (0.00s -> 5.00s): 5-SECOND SEED ORB LAUNCH & BASS COMPRESSION
  -- =========================================================================
  if elapsed < T_DROP_END then
    local t = clamp(elapsed / T_DROP_END, 0, 1)
    local emerge = clamp(t / 0.12, 0, 1)

    local climb_p = clamp(t / 0.87, 0, 1)
    local climb_ease = 1 - ((1 - climb_p) ^ 2.1)
    local pinch_p = clamp((t - 0.87) / 0.13, 0, 1)
    local pinch_ease = pinch_p * pinch_p

    local y = cy + PIT_START_Y * (1 - climb_ease)
    local bass_pulse = 0.88 + 0.12 * math.sin(elapsed * (0.14 + 0.45 * t))
    local grow = (0.45 + 0.85 * climb_ease) * (1 - 0.58 * pinch_ease)

    local cr = 1.00 - 0.10 * pinch_ease
    local cg = 0.95 + 0.04 * pinch_ease
    local cb = 0.85 + 0.15 * pinch_ease

    local hr = 1.00 - 0.35 * pinch_ease
    local hg = 0.86 + 0.09 * pinch_ease
    local hb = 0.58 + 0.42 * pinch_ease

    if fx.drop_core and fx.drop_core.valid then
      fx.drop_core.target = {cx, y}
      fx.drop_core.radius = math.max(0.08, 0.34 * grow)
      fx.drop_core.color  = rgba(cr, cg, cb, emerge)
    end

    if fx.drop_halo and fx.drop_halo.valid then
      fx.drop_halo.target = {cx, y}
      fx.drop_halo.radius = math.max(0.16, 0.92 * grow * bass_pulse)
      fx.drop_halo.color  = rgba(hr, hg, hb, emerge * (0.38 + 0.34 * t))
    end

    if fx.drop_tail and fx.drop_tail.valid then
      local tail_lag = 0.55 * (1 - climb_ease) + 0.14 * (1 - pinch_ease)
      fx.drop_tail.target = {cx, y + tail_lag}
      fx.drop_tail.radius = math.max(0.10, 0.48 * grow * (1 - 0.7 * pinch_ease))
      fx.drop_tail.color  = rgba(0.48, 0.82, 1.0, emerge * 0.32 * (1 - 0.85 * pinch_ease))
    end

    if fx.drop_ring and fx.drop_ring.valid then
      local ring_r = (3.2 * (1 - 0.65 * climb_ease) + 0.35 * math.sin(elapsed * 0.10)) * (1 - 0.92 * pinch_ease)
      local ring_a = emerge * (0.22 + 0.58 * t)
      fx.drop_ring.target = {cx, y}
      fx.drop_ring.radius = math.max(0.12, ring_r)
      fx.drop_ring.width  = 1.4 + 2.2 * pinch_ease
      fx.drop_ring.color  = rgba(0.65, 0.90, 1.0, ring_a)
    end

    return false, false, clamp(elapsed / T_TOTAL, 0, 1)
  end

  -- Hide orb & containment ring on exact impact tick (t = 5.00s)
  if not fx.impact_fired then
    fx.impact_fired = true
    impact_just_happened = true
    if fx.drop_core and fx.drop_core.valid then fx.drop_core.visible = false end
    if fx.drop_halo and fx.drop_halo.valid then fx.drop_halo.visible = false end
    if fx.drop_tail and fx.drop_tail.valid then fx.drop_tail.visible = false end
    if fx.drop_ring and fx.drop_ring.valid then fx.drop_ring.visible = false end
  end

  local since_impact = elapsed - T_DROP_END

  -- =========================================================================
  -- BEAT 2: PINPOINT IMPACT ON "NOTHING" + 3 CONCENTRIC MEMBRANE RIPPLES
  -- =========================================================================
  if fx.impact_glint and fx.impact_glint.valid then
    if since_impact <= 18 then
      local gt = since_impact / 18
      fx.impact_glint.visible = true
      fx.impact_glint.radius = math.max(0.06, 1.35 * (1 - ease_out_cubic(gt)) + 0.08)
      fx.impact_glint.color  = rgba(0.95, 0.98, 1.0, 1 - gt)
    else
      fx.impact_glint.visible = false
    end
  end

  for i = 1, 3 do
    local r_obj = fx.ripples and fx.ripples[i]
    if r_obj and r_obj.valid then
      local delay = (i - 1) * 7
      local rt = (since_impact - delay) / 52
      if rt > 0 and rt < 1 then
        local rease = ease_out_cubic(rt)
        local max_r = 22 + (i - 1) * 4.5
        local alpha = (1 - rt) * (1 - rt) * (0.82 - (i - 1) * 0.14)
        r_obj.visible = true
        r_obj.radius = math.max(0.15, 0.4 + rease * max_r)
        r_obj.color  = rgba(0.74, 0.91, 1.0, alpha)
      else
        r_obj.visible = false
      end
    end
  end

  -- =========================================================================
  -- BEAT 3 & 4: SWIRLING VOID WHIRLPOOL + SMOOTH HANDOFF TO IDLE WHIRL
  -- =========================================================================
  local iris_scale
  local swirl_scale
  local swirl_bright
  local spin_rps

  if elapsed < T_IMPACT_END then
    local t = clamp((elapsed - T_DROP_END) / (T_IMPACT_END - T_DROP_END), 0, 1)
    local e = ease_out_cubic(t)
    iris_scale   = 0.02 + 0.12 * e
    swirl_scale  = 0.04 + 0.14 * e
    swirl_bright = 0.95 * e
    spin_rps     = 1.45
  elseif elapsed < T_SWIRL_END then
    local t = clamp((elapsed - T_IMPACT_END) / (T_SWIRL_END - T_IMPACT_END), 0, 1)
    local e = ease_out_cubic(t)
    iris_scale   = 0.14 + 0.86 * e
    swirl_scale  = 0.18 + 0.84 * e
    swirl_bright = 0.95 - 0.12 * t
    spin_rps     = 1.45 - 1.05 * e
  else
    -- Ease cleanly down to the open-state idle brightness & spin rate
    local t = clamp((elapsed - T_SWIRL_END) / (T_TOTAL - T_SWIRL_END), 0, 1)
    local ease = (1 - t) * (1 - t)
    iris_scale   = 1.0
    swirl_scale  = 1.02
    swirl_bright = HANDOFF_WHIRL_BRIGHT + (0.83 - HANDOFF_WHIRL_BRIGHT) * ease
    spin_rps     = HANDOFF_WHIRL_RPS + (0.40 - HANDOFF_WHIRL_RPS) * (1 - t)
  end

  fx.angle = (fx.angle + spin_rps * dt) % 1
  ap.whirlpool_angle = fx.angle

  if ap.gateway_sprite and ap.gateway_sprite.valid then
    ap.gateway_sprite.visible = true
    ap.gateway_sprite.x_scale = iris_scale
    ap.gateway_sprite.y_scale = iris_scale
  end

  if fx.whirlpool and fx.whirlpool.valid then
    fx.whirlpool.visible = (swirl_bright > 0.01)
    fx.whirlpool.x_scale = swirl_scale
    fx.whirlpool.y_scale = swirl_scale
    fx.whirlpool.orientation = fx.angle
    fx.whirlpool.color = {
      r = 0.82 * swirl_bright,
      g = 0.93 * swirl_bright,
      b = 1.00 * swirl_bright,
      a = 1
    }
  end

  if fx.einstein_ring and fx.einstein_ring.valid then
    if elapsed < T_SWIRL_END then
      local t = clamp((elapsed - T_DROP_END) / (T_SWIRL_END - T_DROP_END), 0, 1)
      local alpha = math.sin(t * math.pi) * 0.72
      fx.einstein_ring.visible = (alpha > 0.02)
      fx.einstein_ring.radius = math.max(0.2, iris_scale * INNER_RIM_RAD)
      fx.einstein_ring.color  = rgba(0.82, 0.94, 1.0, alpha)
    else
      fx.einstein_ring.visible = false
    end
  end

  if elapsed >= T_TOTAL then
    O.cleanup(ap)
    if ap.gateway_sprite and ap.gateway_sprite.valid then
      ap.gateway_sprite.visible = true
      ap.gateway_sprite.x_scale = 1.0
      ap.gateway_sprite.y_scale = 1.0
    end
    return true, impact_just_happened, 1.0
  end

  return false, impact_just_happened, clamp(elapsed / T_TOTAL, 0, 1)
end

return O