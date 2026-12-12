local G = {}

local DOCK_NAME        = "subspace-aperture-gantry-dock"
local ANCHOR_NAME      = "subspace-aperture-anchor"
local POWER_SINK_NAME  = "subspace-aperture-power-sink"
local HEAT_SINK_NAME   = "subspace-aperture-heat-sink"
local HEAT_GLOW_SPRITE = "subspace-aperture-gantry-heat-glow"
local HEAT_ICON_SPRITE = "utility/heat_exchange_indication"

-- ===========================================================================
-- THERMAL SHUNT TUNING KNOBS
-- ===========================================================================
local HEAT_CONFIG = {
  -- North-oriented (unmirrored) local tile center of the single copper heat port
  port_offset_x    = -1.5,
  port_offset_y    = -3.5,

  -- Thermodynamics (must match specific_heat / max_temperature on subspace-aperture-heat-sink)
  heat_mw_per_gw   = 88.0, -- Waste heat per 1 GW umbilical draw
  specific_heat_mj = 40.0, -- Matches specific_heat = "40MJ" on prototype
  ambient_temp     = 15.0,
  max_temp         = 1000.0,
  passive_cool_mw  = 6.0,  -- Gentle radiative cooling at 1000C so disconnected idle docks cool off
  poll_interval    = 30,   -- 0.5s thermodynamic & overheat check

  -- Visual copper glow temperature ramp (C)
  glow_min_temp    = 100.0,
  glow_max_temp    = 900.0,

  -- Overheat thresholds (C) & structural damage
  warn_temp        = 750.0,
  damage_temp      = 850.0,
  damage_min_dps   = 25.0,  -- HP/s at 850C
  damage_max_dps   = 120.0, -- HP/s at 1000C
  warn_text_cd     = 180    -- Min ticks between floating overheat alerts per dock
}

-- ===========================================================================
-- HEAT PORT GEOMETRY & THERMAL SHUNT HELPERS
-- ===========================================================================
local function get_heat_port_position(dock)
  return {
    x = dock.position.x + HEAT_CONFIG.port_offset_x,
    y = dock.position.y + HEAT_CONFIG.port_offset_y
  }
end

local function destroy_heat_glow(entry)
  if entry.heat_glow and entry.heat_glow.valid then
    entry.heat_glow.destroy()
  end
  entry.heat_glow = nil
end

local function destroy_heat_icon(entry)
  if entry.heat_icon and entry.heat_icon.valid then
    entry.heat_icon.destroy()
  end
  entry.heat_icon = nil
end

-- Cleans up any always-on flame icons left over in your save from the previous version
local function ensure_heat_icon(entry)
  destroy_heat_icon(entry)
end

local function destroy_heat_sink(entry)
  destroy_heat_icon(entry)
  if entry.heat_sink and entry.heat_sink.valid then
    entry.heat_sink.destroy()
  end
  entry.heat_sink = nil
end

local function ensure_heat_sink(entry)
  local dock = entry.dock
  if not (dock and dock.valid) then return nil end
  if not prototypes.entity[HEAT_SINK_NAME] then return nil end

  local pos = get_heat_port_position(dock)

  if entry.heat_sink and entry.heat_sink.valid then
    local p = entry.heat_sink.position
    if math.abs(p.x - pos.x) < 0.1 and math.abs(p.y - pos.y) < 0.1 then
      ensure_heat_icon(entry)
      return entry.heat_sink
    end
    -- Dock rotated/flipped: preserve stored temperature and respawn at new edge tile
    local saved_temp = entry.heat_sink.temperature
    destroy_heat_icon(entry)
    entry.heat_sink.destroy()
    entry.heat_sink = nil

    local moved = dock.surface.create_entity({
      name = HEAT_SINK_NAME,
      position = pos,
      force = dock.force,
      create_build_effect_smoke = false
    })
    if moved and moved.valid then
      moved.destructible = false
      moved.temperature = saved_temp
    end
    entry.heat_sink = moved
    ensure_heat_icon(entry)
    return moved
  end

  local existing = dock.surface.find_entity(HEAT_SINK_NAME, pos)
  if existing and existing.valid then
    existing.destructible = false
    entry.heat_sink = existing
    ensure_heat_icon(entry)
    return existing
  end

  local sink = dock.surface.create_entity({
    name = HEAT_SINK_NAME,
    position = pos,
    force = dock.force,
    create_build_effect_smoke = false
  })
  if sink and sink.valid then
    sink.destructible = false
    sink.temperature = HEAT_CONFIG.ambient_temp
  end
  entry.heat_sink = sink
  ensure_heat_icon(entry)
  return sink
end

-- Maps real temperature (100C..900C+) -> normalized glow intensity (0..1)
local function temp_to_glow(temp)
  if not temp or temp <= HEAT_CONFIG.glow_min_temp then return 0 end
  local norm = (temp - HEAT_CONFIG.glow_min_temp) / (HEAT_CONFIG.glow_max_temp - HEAT_CONFIG.glow_min_temp)
  -- Gentle gamma curve so 250-500C reads as warm ember and 750C+ flares bright white-orange
  return math.max(0, math.min(1, norm ^ 0.85))
end

local function get_heat_tint(glow, temp, tick)
  local speed = (temp >= HEAT_CONFIG.warn_temp) and 0.45 or 0.22
  local amp   = (temp >= HEAT_CONFIG.damage_temp) and 0.10 or 0.04
  local shimmer = 1.0 + amp * math.sin((tick or 0) * speed) * glow
  local h = math.min(1.0, glow * shimmer)
  return {
    r = math.min(1.0, h * 1.15),
    g = math.min(1.0, h * (0.38 + 0.62 * h)),
    b = math.min(1.0, h * h * 0.88),
    a = 1
  }
end

local function update_dock_heat_glow(entry, temp, tick)
  local dock = entry.dock
  if not (dock and dock.valid) then
    destroy_heat_glow(entry)
    return
  end

  local glow = temp_to_glow(temp)
  if glow <= 0.005 then
    if entry.heat_glow and entry.heat_glow.valid then
      entry.heat_glow.visible = false
    end
    return
  end

  if not helpers.is_valid_sprite_path(HEAT_GLOW_SPRITE) then return end

  local tint = get_heat_tint(glow, temp, tick)
  if not (entry.heat_glow and entry.heat_glow.valid) then
    entry.heat_glow = rendering.draw_sprite({
      sprite = HEAT_GLOW_SPRITE,
      surface = dock.surface,
      target = dock,
      tint = tint,
      render_layer = "higher-object-under"
    })
  else
    entry.heat_glow.visible = true
    entry.heat_glow.color = tint
  end
end

-- ===========================================================================
-- POWER SINK HELPERS
-- ===========================================================================
local function ensure_power_sink(entry)
  if entry.power_sink and entry.power_sink.valid then return entry.power_sink end
  local dock = entry.dock
  if not (dock and dock.valid) then return nil end
  if not prototypes.entity[POWER_SINK_NAME] then return nil end

  local existing = dock.surface.find_entity(POWER_SINK_NAME, dock.position)
  if existing and existing.valid then
    entry.power_sink = existing
    return existing
  end

  local sink = dock.surface.create_entity({
    name = POWER_SINK_NAME,
    position = dock.position,
    force = dock.force,
    create_build_effect_smoke = false
  })
  if sink and sink.valid then
    sink.destructible = false
    sink.power_usage = 0
    sink.electric_buffer_size = 1e6
  end
  entry.power_sink = sink
  return sink
end

local function zero_power_sink(entry)
  if entry.power_sink and entry.power_sink.valid then
    entry.power_sink.power_usage = 0
    entry.power_sink.electric_buffer_size = 1e6
  end
end

local function destroy_power_sink(entry)
  if entry.power_sink and entry.power_sink.valid then
    entry.power_sink.destroy()
  end
  entry.power_sink = nil
end

-- The 8 Chevron Pylon slice entities (every 3rd slice out of 24)
local CHEVRON_NAMES = {
  "subspace-aperture-slice-01",
  "subspace-aperture-slice-04",
  "subspace-aperture-slice-07",
  "subspace-aperture-slice-10",
  "subspace-aperture-slice-13",
  "subspace-aperture-slice-16",
  "subspace-aperture-slice-19",
  "subspace-aperture-slice-22"
}

local CHEVRON_SET = {}
for _, name in ipairs(CHEVRON_NAMES) do
  CHEVRON_SET[name] = true
end

-- ===========================================================================
-- TUNING KNOBS
-- ===========================================================================
local CONFIG = {
  max_reach               = 44,      -- Matches radius_visualisation_specification.distance
  min_docks_per_aperture  = 4,       -- Minimum required to stabilize the aperture
  max_docks_per_aperture  = 8,       -- Up to 1 dock per Chevron Pylon (2 GW base max)
  anchor_search_radius    = 60,      -- Distance from chevron to parent anchor (ring R = 48)
  deploy_ticks            = 90,      -- 1.5s telescoping boom extension
  status_poll_interval    = 12,      -- ~5x/sec glow & status sync

  -- Phase 5 aperture state machine gates dock activity
  standby_until_gated     = true,

  -- 8x8 Megastructure Boom Scales & Seam Offsets
  yoke_scale              = 0.50,    -- 512x512 4x4 sheet frame sized for the 8x8 pad
  yoke_shift_x            = 0.31,    -- Shift right (+X) to center on the circular mount
  yoke_shift_y            = -0.32,   -- Shift up (-Y) to align with the mount
  truss_x_scale           = 0.105,   -- Heavy umbilical bridge (~3.5-4 tiles solid width)
  truss_effective_len     = 7.15,    -- Proportional to truss_x_scale (preserves 1664x2496 ratio)
  clamp_scale             = 0.115,   -- Oversized jaws wider than the truss beam
  clamp_rot_offset        = 0.0,     -- Set to 0.5 if docking clamp jaws point 180 deg backwards
  start_trim_tiles        = 2.60,    -- Truss emerges from inside the larger 8x8 yoke collar
  end_trim_tiles          = 3.00,    -- Truss stops cleanly behind the bigger docking clamp
  clamp_inset_from_tip    = 0.0      -- Fine-tune clamp along boom axis (+ toward chevron, - toward dock)
}

-- ===========================================================================
-- HELPERS
-- ===========================================================================
local function ensure_storage()
  storage.aperture_gantries = storage.aperture_gantries or {
    docks             = {}, -- [dock_unit_number] = entry
    claimed_chevrons  = {}, -- [chevron_unit_number] = dock_unit_number
    deploying         = {}, -- [dock_unit_number] = true (active telescoping animations only)
    hover_icons       = {}, -- [player_index] = LuaRenderObject
    next_poll_tick    = 0,
    next_thermal_tick = 0,
    last_thermal_tick = 0
  }
  return storage.aperture_gantries
end

local function set_dock_enabled(dock, enabled)
  if dock and dock.valid then
    dock.disabled_by_script = not enabled
  end
end

local function is_dock_enabled(dock)
  return dock and dock.valid and (not dock.disabled_by_script)
end

local function is_dock_circuit_disabled(dock)
  if not (dock and dock.valid) then return false end
  local cb = dock.get_control_behavior()
  return (cb ~= nil and cb.valid and cb.disabled == true)
end

local function play_sound_safe(surface, path, position, volume)
  if surface and surface.valid and helpers.is_valid_sound_path(path) then
    surface.play_sound({
      path = path,
      position = position,
      volume_modifier = volume or 1.0
    })
  end
end

local function show_status_text(surface, position, text, color)
  if not (surface and surface.valid) then return end
  rendering.draw_text({
    text = text,
    surface = surface,
    target = {position.x, position.y - 4.4},
    color = color or {r = 0.8, g = 0.95, b = 1.0},
    scale = 1.05,
    alignment = "center",
    time_to_live = 150
  })
end

local function step_dock_thermal(entry, tick, dt_sec)
  local dock = entry.dock
  if not (dock and dock.valid) then return false end

  local hsink = ensure_heat_sink(entry)
  if not (hsink and hsink.valid) then return true end

  local temp = hsink.temperature or HEAT_CONFIG.ambient_temp

  -- Inject waste heat proportional to this dock's live GW share
  local load_gw = entry.dock_load_gw or 0
  local heat_mw = load_gw * HEAT_CONFIG.heat_mw_per_gw

  -- Light passive radiative cooling toward ambient so disconnected idle docks cool down
  local excess_frac = math.max(0, (temp - HEAT_CONFIG.ambient_temp) / (HEAT_CONFIG.max_temp - HEAT_CONFIG.ambient_temp))
  local cool_mw = HEAT_CONFIG.passive_cool_mw * excess_frac

  local delta_t = ((heat_mw - cool_mw) * dt_sec) / HEAT_CONFIG.specific_heat_mj
  local new_temp = math.max(HEAT_CONFIG.ambient_temp, math.min(HEAT_CONFIG.max_temp, temp + delta_t))
  hsink.temperature = new_temp
  entry.last_temp = new_temp

  -- Periodic structural damage above 850C until cooled or destroyed
  if new_temp >= HEAT_CONFIG.damage_temp then
    local span = math.max(1, HEAT_CONFIG.max_temp - HEAT_CONFIG.damage_temp)
    local severity = math.max(0, math.min(1, (new_temp - HEAT_CONFIG.damage_temp) / span))
    local dps = HEAT_CONFIG.damage_min_dps + (HEAT_CONFIG.damage_max_dps - HEAT_CONFIG.damage_min_dps) * severity
    local dmg = dps * dt_sec

    if tick >= (entry.next_warn_text_tick or 0) then
      entry.next_warn_text_tick = tick + HEAT_CONFIG.warn_text_cd
      show_status_text(
        dock.surface,
        dock.position,
        string.format("OVERHEATING: %.0f°C", new_temp),
        {r = 1.0, g = 0.22, b = 0.12}
      )
    end

    dock.damage(dmg, dock.force, "fire")
    if not dock.valid then
      return false
    end
  end

  return true
end

local YOKE_SPRITES_16 = {
  "subspace-aperture-gantry-yoke-north",
  "subspace-aperture-gantry-yoke-north-northeast",
  "subspace-aperture-gantry-yoke-northeast",
  "subspace-aperture-gantry-yoke-east-northeast",
  "subspace-aperture-gantry-yoke-east",
  "subspace-aperture-gantry-yoke-east-southeast",
  "subspace-aperture-gantry-yoke-southeast",
  "subspace-aperture-gantry-yoke-south-southeast",
  "subspace-aperture-gantry-yoke-south",
  "subspace-aperture-gantry-yoke-south-southwest",
  "subspace-aperture-gantry-yoke-southwest",
  "subspace-aperture-gantry-yoke-west-southwest",
  "subspace-aperture-gantry-yoke-west",
  "subspace-aperture-gantry-yoke-west-northwest",
  "subspace-aperture-gantry-yoke-northwest",
  "subspace-aperture-gantry-yoke-north-northwest"
}

local function get_yoke_sprite_and_rotation(orientation)
  local slot = math.floor(orientation * 16 + 0.5) % 16
  local sprite = YOKE_SPRITES_16[slot + 1]
  local base_orientation = slot / 16
  local fine_rotation = (orientation - base_orientation) % 1
  if fine_rotation >= 1 then fine_rotation = 0 end
  return sprite, fine_rotation
end

local function count_docks_for_anchor(g, anchor_id)
  if not anchor_id then return 0 end
  local n = 0
  for _, entry in pairs(g.docks) do
    if entry.anchor_id == anchor_id and entry.chevron and entry.chevron.valid then
      n = n + 1
    end
  end
  return n
end

local function find_anchor_for_chevron(chevron)
  local anchors = chevron.surface.find_entities_filtered({
    name = ANCHOR_NAME,
    position = chevron.position,
    radius = CONFIG.anchor_search_radius
  })
  local best, best_d2 = nil, math.huge
  local cx, cy = chevron.position.x, chevron.position.y
  for _, a in pairs(anchors) do
    if a.valid then
      local dx = a.position.x - cx
      local dy = a.position.y - cy
      local d2 = dx * dx + dy * dy
      if d2 < best_d2 then
        best, best_d2 = a, d2
      end
    end
  end
  return best
end

-- ===========================================================================
-- VISUAL MANAGEMENT (Yoke + Tiled Telescoping Truss + Docking Clamp)
-- ===========================================================================
local function destroy_boom_visuals(entry)
  local v = entry.visuals
  if not v then return end

  if v.yoke and v.yoke.valid then v.yoke.destroy() end
  if v.clamp and v.clamp.valid then v.clamp.destroy() end
  if v.truss_segs then
    for _, seg in ipairs(v.truss_segs) do
      if seg.base and seg.base.valid then seg.base.destroy() end
      if seg.glow and seg.glow.valid then seg.glow.destroy() end
    end
  end

  entry.visuals = nil
end

local function spawn_idle_yoke(entry)
  local dock = entry.dock
  if not (dock and dock.valid) then return end
  entry.visuals = entry.visuals or {}
  if entry.visuals.yoke and entry.visuals.yoke.valid then return end

  entry.visuals.yoke = rendering.draw_sprite({
    sprite = "subspace-aperture-gantry-yoke-north",
    surface = dock.surface,
    target = {dock.position.x + CONFIG.yoke_shift_x, dock.position.y + CONFIG.yoke_shift_y},
    x_scale = CONFIG.yoke_scale,
    y_scale = CONFIG.yoke_scale,
    render_layer = "higher-object-above"
  })
end

local function update_boom_geometry(entry, progress)
  local v = entry.visuals
  local b = entry.boom
  if not (v and b) then return end

  -- Smooth cubic ease-out telescoping curve
  local p = math.max(0, math.min(1, progress))
  local ease = 1 - ((1 - p) ^ 3)
  local cur_len = b.span_len * ease

  if v.truss_segs then
    for i, seg in ipairs(v.truss_segs) do
      local dist_along = cur_len - ((i - 0.5) * b.seg_step)
      local visible = dist_along >= -0.25
      local px = b.start_x + b.ux * math.max(0, dist_along)
      local py = b.start_y + b.uy * math.max(0, dist_along)

      if seg.base and seg.base.valid then
        seg.base.visible = visible
        if visible then seg.base.target = {px, py} end
      end
      if seg.glow and seg.glow.valid then
        seg.glow.visible = visible
        if visible then seg.glow.target = {px, py} end
      end
    end
  end

  if v.clamp and v.clamp.valid then
    local clamp_dist = cur_len + CONFIG.clamp_inset_from_tip
    v.clamp.visible = (cur_len > 0.2)
    v.clamp.target = {
      b.start_x + b.ux * clamp_dist,
      b.start_y + b.uy * clamp_dist
    }
  end
end

local function set_truss_glow_tint(entry, color)
  local v = entry.visuals
  if not (v and v.truss_segs) then return end
  for _, seg in ipairs(v.truss_segs) do
    if seg.glow and seg.glow.valid then
      seg.glow.color = color
    end
  end
end

local function build_boom_visuals(entry, instant)
  destroy_boom_visuals(entry)
  local dock = entry.dock
  local chev = entry.chevron
  if not (dock and dock.valid and chev and chev.valid) then return end

  local surface = dock.surface
  local sx = dock.position.x + CONFIG.yoke_shift_x
  local sy = dock.position.y + CONFIG.yoke_shift_y
  local cx = chev.position.x
  local cy = chev.position.y

  local dx = cx - sx
  local dy = cy - sy
  local dist = math.sqrt(dx * dx + dy * dy)
  if dist < 0.1 then dist = 0.1 end

  local ux = dx / dist
  local uy = dy / dist
  local orientation = (math.atan2(dx, -dy) / (2 * math.pi)) % 1

  local span_len = math.max(1.0, dist - CONFIG.start_trim_tiles - CONFIG.end_trim_tiles)
  local seg_count = math.max(1, math.ceil(span_len / CONFIG.truss_effective_len))
  local seg_step = span_len / seg_count
  local seg_y_scale = CONFIG.truss_x_scale * (seg_step / CONFIG.truss_effective_len)

  entry.boom = {
    start_x     = sx + ux * CONFIG.start_trim_tiles,
    start_y     = sy + uy * CONFIG.start_trim_tiles,
    ux          = ux,
    uy          = uy,
    dist        = dist,
    span_len    = span_len,
    seg_count   = seg_count,
    seg_step    = seg_step,
    orientation = orientation
  }

  local segs = {}
  local initial_tint = {r = 0.18, g = 0.24, b = 0.28, a = 1}

  for i = 1, seg_count do
    local base_obj = rendering.draw_sprite({
      sprite = "subspace-aperture-gantry-truss",
      surface = surface,
      target = {entry.boom.start_x, entry.boom.start_y},
      x_scale = CONFIG.truss_x_scale,
      y_scale = seg_y_scale,
      orientation = orientation,
      visible = false,
      render_layer = "higher-object-under"
    })
    local glow_obj = rendering.draw_sprite({
      sprite = "subspace-aperture-gantry-truss-glow",
      surface = surface,
      target = {entry.boom.start_x, entry.boom.start_y},
      x_scale = CONFIG.truss_x_scale,
      y_scale = seg_y_scale,
      orientation = orientation,
      tint = initial_tint,
      visible = false,
      render_layer = "light-effect"
    })
    segs[i] = {base = base_obj, glow = glow_obj}
  end

  local yoke_sprite, yoke_rotation = get_yoke_sprite_and_rotation(orientation)

  local yoke_obj = rendering.draw_sprite({
    sprite = yoke_sprite,
    surface = surface,
    target = {sx, sy},
    x_scale = CONFIG.yoke_scale,
    y_scale = CONFIG.yoke_scale,
    orientation = yoke_rotation,
    render_layer = "higher-object-above"
  })

  local clamp_obj = rendering.draw_sprite({
    sprite = "subspace-aperture-gantry-clamp",
    surface = surface,
    target = {entry.boom.start_x, entry.boom.start_y},
    x_scale = CONFIG.clamp_scale,
    y_scale = CONFIG.clamp_scale,
    orientation = (orientation + CONFIG.clamp_rot_offset) % 1,
    visible = false,
    render_layer = "higher-object-above"
  })

  entry.visuals = {
    yoke = yoke_obj,
    clamp = clamp_obj,
    truss_segs = segs
  }

  if instant then
    entry.deployed = true
    update_boom_geometry(entry, 1.0)
  else
    entry.deployed = false
    entry.deploy_start_tick = game.tick
    update_boom_geometry(entry, 0.0)
    ensure_storage().deploying[entry.id] = true
  end
end

-- ===========================================================================
-- LINKING & UNLINKING
-- ===========================================================================
local function unlink_dock(entry, show_msg)
  local g = ensure_storage()
  if entry.chevron_id and g.claimed_chevrons[entry.chevron_id] == entry.id then
    g.claimed_chevrons[entry.chevron_id] = nil
  end
  g.deploying[entry.id] = nil

  entry.chevron = nil
  entry.chevron_id = nil
  entry.anchor = nil
  entry.anchor_id = nil
  entry.boom = nil
  entry.deployed = false
  entry.dock_load_gw = 0

  destroy_boom_visuals(entry)
  zero_power_sink(entry)
  if entry.dock and entry.dock.valid then
    set_dock_enabled(entry.dock, false)
    spawn_idle_yoke(entry)
    if show_msg then
      show_status_text(entry.dock.surface, entry.dock.position, "Gantry unlinked", {r = 1.0, g = 0.65, b = 0.25})
    end
  end
end

local function try_link_dock(entry, instant, quiet)
  local dock = entry.dock
  if not (dock and dock.valid) then return false end
  if entry.chevron and entry.chevron.valid then return true end

  local g = ensure_storage()
  local surface = dock.surface
  local candidates = surface.find_entities_filtered({
    name = CHEVRON_NAMES,
    position = dock.position,
    radius = CONFIG.max_reach
  })

  local best_chev, best_anchor, best_d2 = nil, nil, math.huge
  local cap_hit = false
  local dx0, dy0 = dock.position.x, dock.position.y

  for _, chev in pairs(candidates) do
    if chev.valid and not g.claimed_chevrons[chev.unit_number] then
      local anchor = find_anchor_for_chevron(chev)
      local anchor_id = anchor and anchor.unit_number or nil
      if anchor_id and count_docks_for_anchor(g, anchor_id) >= CONFIG.max_docks_per_aperture then
        cap_hit = true
      else
        local dx = chev.position.x - dx0
        local dy = chev.position.y - dy0
        local d2 = dx * dx + dy * dy
        if d2 < best_d2 then
          best_chev = chev
          best_anchor = anchor
          best_d2 = d2
        end
      end
    end
  end

  if not best_chev then
    set_dock_enabled(dock, false)
    spawn_idle_yoke(entry)
    if not quiet then
      if cap_hit then
        show_status_text(
          surface,
          dock.position,
          string.format("Aperture already has %d/%d Gantry Docks", CONFIG.max_docks_per_aperture, CONFIG.max_docks_per_aperture),
          {r = 1.0, g = 0.45, b = 0.2}
        )
      else
        show_status_text(
          surface,
          dock.position,
          string.format("No unclaimed Chevron Pylon within %d tiles", CONFIG.max_reach),
          {r = 1.0, g = 0.8, b = 0.3}
        )
      end
    end
    return false
  end

  entry.chevron = best_chev
  entry.chevron_id = best_chev.unit_number
  entry.anchor = best_anchor
  entry.anchor_id = best_anchor and best_anchor.unit_number or nil
  g.claimed_chevrons[entry.chevron_id] = entry.id

  -- Keep paused during telescoping deploy; unpause on clamp lock (or hold for Phase 5 gate)
  set_dock_enabled(dock, instant and (not CONFIG.standby_until_gated))

  build_boom_visuals(entry, instant)

  if not quiet then
    local linked = count_docks_for_anchor(g, entry.anchor_id)
    show_status_text(
      surface,
      dock.position,
      string.format("Gantry linked (%d/%d — min %d)", linked, CONFIG.max_docks_per_aperture, CONFIG.min_docks_per_aperture),
      {r = 0.35, g = 0.95, b = 1.0}
    )
    play_sound_safe(surface, "utility/build_medium", dock.position, 0.75)
  end

  return true
end

-- ===========================================================================
-- PUBLIC LIFECYCLE HOOKS
-- ===========================================================================
function G.register_dock(entity, instant)
  if not (entity and entity.valid and entity.name == DOCK_NAME) then return end
  local g = ensure_storage()
  local id = entity.unit_number
  if g.docks[id] then
    ensure_heat_sink(g.docks[id])
    return
  end

  local entry = {
    id = id,
    dock = entity,
    chevron = nil,
    chevron_id = nil,
    anchor = nil,
    anchor_id = nil,
    boom = nil,
    visuals = nil,
    power_sink = nil,
    heat_sink = nil,
    heat_icon = nil,
    heat_glow = nil,
    dock_load_gw = 0,
    last_temp = HEAT_CONFIG.ambient_temp,
    next_warn_text_tick = 0,
    deployed = false,
    deploy_start_tick = 0,
    gated_active = not CONFIG.standby_until_gated
  }

  g.docks[id] = entry
  ensure_heat_sink(entry)
  try_link_dock(entry, instant, instant)
end

function G.unregister_dock(entity)
  if not (entity and entity.valid and entity.name == DOCK_NAME) then return end
  local g = ensure_storage()
  local entry = g.docks[entity.unit_number]
  if not entry then return end

  unlink_dock(entry, false)
  destroy_boom_visuals(entry)
  destroy_power_sink(entry)
  destroy_heat_icon(entry)
  destroy_heat_sink(entry)
  destroy_heat_glow(entry)
  g.docks[entity.unit_number] = nil
end

function G.on_built(entity)
  if not (entity and entity.valid) then return end
  if entity.name == DOCK_NAME then
    G.register_dock(entity, false)
  elseif CHEVRON_SET[entity.name] or entity.name == ANCHOR_NAME then
    -- Wake any previously placed shoreline docks now within reach
    local g = ensure_storage()
    for _, entry in pairs(g.docks) do
      if entry.dock and entry.dock.valid and not (entry.chevron and entry.chevron.valid) then
        if entry.dock.surface == entity.surface then
          try_link_dock(entry, false, false)
        end
      end
    end
  end
end

function G.on_removed(entity)
  if not (entity and entity.valid) then return end
  local g = ensure_storage()

  if entity.name == DOCK_NAME then
    G.unregister_dock(entity)
  elseif CHEVRON_SET[entity.name] then
    local dock_id = g.claimed_chevrons[entity.unit_number]
    if dock_id and g.docks[dock_id] then
      unlink_dock(g.docks[dock_id], true)
    end
    g.claimed_chevrons[entity.unit_number] = nil
  elseif entity.name == ANCHOR_NAME then
    local aid = entity.unit_number
    for _, entry in pairs(g.docks) do
      if entry.anchor_id == aid then
        unlink_dock(entry, true)
      end
    end
  end
end

function G.on_rotated(entity)
  if not (entity and entity.valid and entity.name == DOCK_NAME) then return end
  local g = ensure_storage()
  local entry = g.docks[entity.unit_number]
  if entry then
    ensure_heat_sink(entry)
  end
end

function G.on_flipped(entity)
  G.on_rotated(entity)
end

function G.scan_all()
  local g = ensure_storage()
  for id, entry in pairs(g.docks) do
    if not (entry.dock and entry.dock.valid) then
      unlink_dock(entry, false)
      destroy_boom_visuals(entry)
      destroy_power_sink(entry)
      destroy_heat_icon(entry)
      destroy_heat_sink(entry)
      destroy_heat_glow(entry)
      g.docks[id] = nil
    else
      ensure_heat_sink(entry)
    end
  end
  for _, surface in pairs(game.surfaces) do
    local found = surface.find_entities_filtered({name = DOCK_NAME})
    for _, dock in pairs(found) do
      G.register_dock(dock, true)
    end
  end
end

function G.on_init()
  ensure_storage()
  G.scan_all()
end

function G.on_configuration_changed()
  ensure_storage()
  G.scan_all()
end

-- ===========================================================================
-- PER-TICK ANIMATION, THERMODYNAMICS & PERIODIC GLOW / STATUS SYNC
-- ===========================================================================
function G.on_tick(event)
  local g = storage.aperture_gantries
  if not g then return end
  local tick = event.tick

  -- 1. Active telescoping booms (zero cost when idle)
  if next(g.deploying) ~= nil then
    for id in pairs(g.deploying) do
      local entry = g.docks[id]
      if not (entry and entry.dock and entry.dock.valid and entry.chevron and entry.chevron.valid) then
        g.deploying[id] = nil
      else
        local progress = (tick - entry.deploy_start_tick) / CONFIG.deploy_ticks
        if progress >= 1.0 then
          update_boom_geometry(entry, 1.0)
          entry.deployed = true
          g.deploying[id] = nil
          set_dock_enabled(entry.dock, entry.gated_active)
          play_sound_safe(entry.dock.surface, "subspace-aperture-chevron-lock", entry.chevron.position, 0.85)
        else
          update_boom_geometry(entry, progress)
        end
      end
    end
  end

  -- 2. Low-frequency thermal shunt injection & overheat damage (~2x/sec)
  if tick >= (g.next_thermal_tick or 0) then
    local last = g.last_thermal_tick or tick
    local dt_sec = math.max(0, math.min(2.0, (tick - last) / 60))
    if dt_sec == 0 then dt_sec = HEAT_CONFIG.poll_interval / 60 end
    g.last_thermal_tick = tick
    g.next_thermal_tick = tick + HEAT_CONFIG.poll_interval

    for id, entry in pairs(g.docks) do
      local dock = entry.dock
      if not (dock and dock.valid) then
        unlink_dock(entry, false)
        destroy_boom_visuals(entry)
        destroy_power_sink(entry)
        destroy_heat_icon(entry)
        destroy_heat_sink(entry)
        destroy_heat_glow(entry)
        g.docks[id] = nil
      else
        step_dock_thermal(entry, tick, dt_sec)
      end
    end
  end

  -- 3. Per-dock live truss & copper heat-pipe glow feedback (~5x/sec)
  if tick >= (g.next_poll_tick or 0) then
    g.next_poll_tick = tick + CONFIG.status_poll_interval
    local pulse = 0.82 + 0.18 * math.sin(tick * 0.08)
    local blink = ((math.floor(tick / 15) % 2) == 0)

    for id, entry in pairs(g.docks) do
      local dock = entry.dock
      if not (dock and dock.valid) then
        unlink_dock(entry, false)
        destroy_boom_visuals(entry)
        destroy_power_sink(entry)
        destroy_heat_icon(entry)
        destroy_heat_sink(entry)
        destroy_heat_glow(entry)
        g.docks[id] = nil
      else
        local temp = (entry.heat_sink and entry.heat_sink.valid and entry.heat_sink.temperature)
          or entry.last_temp or HEAT_CONFIG.ambient_temp
        entry.last_temp = temp
        update_dock_heat_glow(entry, temp, tick)

        if entry.chevron and not entry.chevron.valid then
          unlink_dock(entry, true)
        elseif entry.deployed then
          local sink = entry.power_sink
          local sink_brownout = sink and sink.valid and sink.power_usage > 0
            and sink.electric_buffer_size > 0
            and (sink.energy / sink.electric_buffer_size) < 0.75

          if temp >= HEAT_CONFIG.damage_temp then
            -- Critical thermal alarm -> red-orange strobe
            local k = blink and 1.0 or 0.25
            set_truss_glow_tint(entry, {r = 1.0 * k, g = 0.18 * k, b = 0.06 * k, a = 1})
          elseif temp >= HEAT_CONFIG.warn_temp then
            -- Thermal warning -> hot amber pulse
            set_truss_glow_tint(entry, {r = 1.0 * pulse, g = 0.45 * pulse, b = 0.08 * pulse, a = 1})
          elseif is_dock_circuit_disabled(dock) then
            -- Circuit SCRAM active -> dim crimson hold indicator
            set_truss_glow_tint(entry, {r = 0.65, g = 0.12, b = 0.10, a = 1})
          elseif not is_dock_enabled(dock) then
            -- Standby (linked & pressurized, waiting for Aperture dial)
            set_truss_glow_tint(entry, {r = 0.14, g = 0.22, b = 0.26, a = 1})
          elseif dock.status == defines.entity_status.working and not sink_brownout then
            -- Healthy dock + umbilical power bus
            set_truss_glow_tint(entry, {r = 0.35 * pulse, g = 0.90 * pulse, b = 1.0 * pulse, a = 1})
          else
            -- Starved, fluid output full, or GW grid brownout -> warning amber flicker
            local k = blink and 0.95 or 0.30
            set_truss_glow_tint(entry, {r = 1.0 * k, g = 0.42 * k, b = 0.08 * k, a = 1})
          end
        end
      end
    end
  end
end

-- ===========================================================================
-- PHASE 5 GATING & THERMAL TELEMETRY API (Called by scripts/subspace-aperture.lua)
-- ===========================================================================
function G.get_aperture_status(anchor_unit_number)
  local g = ensure_storage()
  local linked, deployed, working = 0, 0, 0
  local circuit_disabled = 0
  local docks = {}
  local total_load_w = 0
  local ratio_sum, ratio_count = 0, 0
  local max_temp = HEAT_CONFIG.ambient_temp
  local temp_sum, temp_count = 0, 0
  local warning_docks, overheating_docks = 0, 0

  for _, entry in pairs(g.docks) do
    if entry.anchor_id == anchor_unit_number and entry.dock and entry.dock.valid and entry.chevron and entry.chevron.valid then
      linked = linked + 1
      docks[#docks + 1] = entry

      if is_dock_circuit_disabled(entry.dock) then
        circuit_disabled = circuit_disabled + 1
      end

      local t = (entry.heat_sink and entry.heat_sink.valid and entry.heat_sink.temperature)
        or entry.last_temp or HEAT_CONFIG.ambient_temp
      if t > max_temp then max_temp = t end
      temp_sum = temp_sum + t
      temp_count = temp_count + 1
      if t >= HEAT_CONFIG.damage_temp then
        overheating_docks = overheating_docks + 1
      elseif t >= HEAT_CONFIG.warn_temp then
        warning_docks = warning_docks + 1
      end

      if entry.deployed then
        deployed = deployed + 1
        if is_dock_enabled(entry.dock) and entry.dock.status == defines.entity_status.working then
          working = working + 1
        end
        local sink = entry.power_sink
        if sink and sink.valid and sink.power_usage > 0 then
          total_load_w = total_load_w + (sink.power_usage * 60)
          local buf = sink.electric_buffer_size
          if buf > 0 then
            ratio_sum = ratio_sum + math.min(1, sink.energy / buf)
            ratio_count = ratio_count + 1
          end
        end
      end
    end
  end

  local power_ratio = (ratio_count > 0) and (ratio_sum / ratio_count) or 1.0
  local min_req = CONFIG.min_docks_per_aperture or 4

  return {
    required          = min_req,
    max_allowed       = CONFIG.max_docks_per_aperture,
    linked            = linked,
    deployed          = deployed,
    working           = working,
    circuit_disabled  = circuit_disabled,
    circuit_scram     = (circuit_disabled > 0),
    overdrive_docks   = math.max(0, working - min_req),
    all_linked        = (linked >= min_req and deployed >= min_req),
    all_working       = (linked >= min_req and deployed >= min_req and working >= min_req),
    power_ratio       = power_ratio,
    power_ok          = (ratio_count == 0) or (power_ratio >= 0.75),
    load_gw           = total_load_w / 1e9,
    max_temp          = max_temp,
    avg_temp          = (temp_count > 0) and (temp_sum / temp_count) or HEAT_CONFIG.ambient_temp,
    warning_docks     = warning_docks,
    overheating_docks = overheating_docks,
    warn_temp         = HEAT_CONFIG.warn_temp,
    damage_temp       = HEAT_CONFIG.damage_temp,
    docks             = docks
  }
end

function G.set_aperture_power_load(anchor_unit_number, total_watts)
  local g = ensure_storage()
  local active_entries = {}

  for _, entry in pairs(g.docks) do
    if entry.anchor_id == anchor_unit_number and entry.dock and entry.dock.valid then
      if total_watts > 0 and entry.deployed and is_dock_enabled(entry.dock) then
        active_entries[#active_entries + 1] = entry
      else
        zero_power_sink(entry)
        entry.dock_load_gw = 0
      end
    end
  end

  local count = #active_entries
  if count == 0 or total_watts <= 0 then return end

  local per_dock_w  = total_watts / count
  local per_dock_gw = per_dock_w / 1e9
  local j_per_tick  = per_dock_w / 60
  local target_buf  = math.max(1e6, j_per_tick * 4) -- 4 ticks of headroom at any load level

  for _, entry in ipairs(active_entries) do
    entry.dock_load_gw = per_dock_gw
    local sink = ensure_power_sink(entry)
    if sink and sink.valid then
      if math.abs(sink.electric_buffer_size - target_buf) > 1e5 then
        sink.electric_buffer_size = target_buf
      end
      sink.power_usage = j_per_tick
    end
  end
end

function G.set_aperture_active(anchor_unit_number, active)
  local g = ensure_storage()
  for _, entry in pairs(g.docks) do
    if entry.anchor_id == anchor_unit_number and entry.dock and entry.dock.valid then
      entry.gated_active = active
      if entry.deployed then
        set_dock_enabled(entry.dock, active)
      end
      if not active then
        zero_power_sink(entry)
        entry.dock_load_gw = 0
      end
    end
  end
end

function G.relink_all(instant)
  local g = ensure_storage()
  G.scan_all()
  for _, entry in pairs(g.docks) do
    if entry.dock and entry.dock.valid then
      unlink_dock(entry, false)
      try_link_dock(entry, instant, false)
    end
  end
end

function G.get_dock_anchor_id(dock_unit_number)
  local g = storage.aperture_gantries
  local entry = g and g.docks and g.docks[dock_unit_number]
  return entry and entry.anchor_id or nil
end

function G.get_dock_temperature(dock_unit_number)
  local g = storage.aperture_gantries
  local entry = g and g.docks and g.docks[dock_unit_number]
  if not entry then return HEAT_CONFIG.ambient_temp end
  if entry.heat_sink and entry.heat_sink.valid then
    return entry.heat_sink.temperature or HEAT_CONFIG.ambient_temp
  end
  return entry.last_temp or HEAT_CONFIG.ambient_temp
end

-- ===========================================================================
-- HOVER-ONLY HEAT PORT INDICATOR
-- ===========================================================================
local function destroy_hover_icon(player_index)
  local g = storage.aperture_gantries
  if not (g and g.hover_icons) then return end
  local obj = g.hover_icons[player_index]
  if obj and obj.valid then
    obj.destroy()
  end
  g.hover_icons[player_index] = nil
end

function G.on_selected_entity_changed(event)
  local player_index = event.player_index
  destroy_hover_icon(player_index)

  local player = game.get_player(player_index)
  if not (player and player.valid) then return end

  local sel = player.selected
  if not (sel and sel.valid) then return end

  local is_dock = (sel.name == DOCK_NAME)
    or (sel.name == "entity-ghost" and sel.ghost_name == DOCK_NAME)
  if not is_dock then return end

  if not helpers.is_valid_sprite_path(HEAT_ICON_SPRITE) then return end

  local g = ensure_storage()
  g.hover_icons = g.hover_icons or {}

  g.hover_icons[player_index] = rendering.draw_sprite({
    sprite = HEAT_ICON_SPRITE,
    surface = sel.surface,
    target = {
      entity = sel,
      offset = { HEAT_CONFIG.port_offset_x, HEAT_CONFIG.port_offset_y - 0.50 }
    },
    x_scale = 0.7,
    y_scale = 0.7,
    render_layer = "entity-info-icon",
    players = { player }
  })
end

script.on_event(defines.events.on_selected_entity_changed, G.on_selected_entity_changed)

return G