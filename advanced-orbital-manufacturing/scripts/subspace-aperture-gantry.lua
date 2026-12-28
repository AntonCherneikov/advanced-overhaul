local thermal = require("scripts.thermal-shunt")
local reactor_ctrl = require("scripts.reactor-controller")

local G = {}

local DOCK_NAME       = "subspace-aperture-gantry-dock"
local ANCHOR_NAME     = "subspace-aperture-anchor"
local POWER_SINK_NAME = "subspace-aperture-power-sink"

-- ===========================================================================
-- TENSOR STABILIZATION CONTROLLER SPECS (Mk1–Mk3 + Quality Scaling)
-- ===========================================================================
local CONTROLLER_SPECS = {
  ["tensor-stabilization-controller-1"] = { tier = 1, label = "Mk1", power_mult = 1.00, grace_ticks = 420 },
  ["tensor-stabilization-controller-2"] = { tier = 2, label = "Mk2", power_mult = 0.78, grace_ticks = 600 },
  ["tensor-stabilization-controller-3"] = { tier = 3, label = "Mk3", power_mult = 0.65, grace_ticks = 840 }
}

local QUALITY_POWER_STEP_PCT = 0.03 -- -3% GW per quality level (max -15% at Legendary)
local QUALITY_GRACE_STEP_TICKS = 60 -- +1s brownout grace per quality level

local function get_dock_controller_info(dock)
  if not (dock and dock.valid) then return nil end

  local side_ctrl = reactor_ctrl.get_controller(dock.unit_number)
  if side_ctrl then
    local spec = CONTROLLER_SPECS[side_ctrl.name]
    if spec then
      local q_lvl = side_ctrl.quality_level or 0
      local q_power_mult = 1.0 - math.min(0.15, q_lvl * QUALITY_POWER_STEP_PCT)
      return {
        name          = side_ctrl.name,
        tier          = spec.tier,
        label         = spec.label,
        quality       = side_ctrl.quality,
        quality_level = q_lvl,
        power_mult    = spec.power_mult * q_power_mult,
        grace_ticks   = spec.grace_ticks + (q_lvl * QUALITY_GRACE_STEP_TICKS)
      }
    end
  end

  local inv = dock.get_module_inventory()
  if not (inv and inv.valid) then return nil end

  for i = 1, #inv do
    local stack = inv[i]
    if stack and stack.valid_for_read then
      local spec = CONTROLLER_SPECS[stack.name]
      if spec then
        local q_lvl = (stack.quality and stack.quality.level) or 0
        local q_power_mult = 1.0 - math.min(0.15, q_lvl * QUALITY_POWER_STEP_PCT)
        return {
          name          = stack.name,
          tier          = spec.tier,
          label         = spec.label,
          quality_level = q_lvl,
          power_mult    = spec.power_mult * q_power_mult,
          grace_ticks   = spec.grace_ticks + (q_lvl * QUALITY_GRACE_STEP_TICKS)
        }
      end
    end
  end

  return nil
end

-- ===========================================================================
-- GANTRY DOCK THERMAL SHUNT PROFILE (Shared via scripts/thermal-shunt.lua)
-- ===========================================================================
local HEAT_MW_PER_GW = 88.0 -- Waste heat per 1 GW umbilical draw

local DOCK_THERMAL_PROFILE = {
  heat_sink_name    = "subspace-aperture-heat-sink",
  heat_glow_sprite  = "subspace-aperture-gantry-heat-glow",
  heat_icon_sprite  = "utility/heat_exchange_indication",
  glow_render_layer = "higher-object-under",

  -- North-oriented (unmirrored) local tile center of the single copper heat port
  port_offset_x     = -1.5,
  port_offset_y     = -3.5,
  rotate_port       = false,
  hover_icon_dy     = -0.50,
  hover_icon_scale  = 0.7,

  -- Thermodynamics (must match specific_heat / max_temperature on subspace-aperture-heat-sink)
  specific_heat_mj  = 40.0,
  ambient_temp      = 15.0,
  max_temp          = 1000.0,
  passive_cool_mw   = 6.0,

  -- Visual copper glow temperature ramp (C)
  glow_min_temp     = 100.0,
  glow_max_temp     = 900.0,

  -- Overheat thresholds (C) & structural damage
  warn_temp         = 750.0,
  damage_temp       = 850.0,
  damage_min_dps    = 25.0,
  damage_max_dps    = 120.0,
  warn_text_cd      = 180,
  warn_text_dy      = -4.4
}

thermal.register_profile(DOCK_NAME, DOCK_THERMAL_PROFILE)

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
    docks            = {}, -- [dock_unit_number] = entry
    claimed_chevrons = {}, -- [chevron_unit_number] = dock_unit_number
    deploying        = {}, -- [dock_unit_number] = true (active telescoping animations only)
    next_poll_tick   = 0
  }
  return storage.aperture_gantries
end

local function cleanup_legacy_thermal_fields(g)
  if g.hover_icons then
    for _, obj in pairs(g.hover_icons) do
      if obj and obj.valid then obj.destroy() end
    end
    g.hover_icons = nil
  end
  for _, entry in pairs(g.docks) do
    if entry.heat_glow and entry.heat_glow.valid then
      entry.heat_glow.destroy()
    end
    if entry.heat_icon and entry.heat_icon.valid then
      entry.heat_icon.destroy()
    end
    entry.heat_glow = nil
    entry.heat_icon = nil
    entry.heat_sink = nil
  end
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
    target = { position.x, position.y - 4.4 },
    color = color or { r = 0.8, g = 0.95, b = 1.0 },
    scale = 1.05,
    alignment = "center",
    time_to_live = 150
  })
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
  entry.last_static_glow = nil
end

local function spawn_idle_yoke(entry)
  local dock = entry.dock
  if not (dock and dock.valid) then return end
  entry.visuals = entry.visuals or {}
  if entry.visuals.yoke and entry.visuals.yoke.valid then return end

  entry.visuals.yoke = rendering.draw_sprite({
    sprite = "subspace-aperture-gantry-yoke-north",
    surface = dock.surface,
    target = { dock.position.x + CONFIG.yoke_shift_x, dock.position.y + CONFIG.yoke_shift_y },
    x_scale = CONFIG.yoke_scale,
    y_scale = CONFIG.yoke_scale,
    render_layer = "higher-object-above"
  })
end

local function update_boom_geometry(entry, progress)
  local v = entry.visuals
  local b = entry.boom
  if not (v and b) then return end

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
        if visible then seg.base.target = { px, py } end
      end
      if seg.glow and seg.glow.valid then
        seg.glow.visible = visible
        if visible then seg.glow.target = { px, py } end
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
  local initial_tint = { r = 0.18, g = 0.24, b = 0.28, a = 1 }

  for i = 1, seg_count do
    local base_obj = rendering.draw_sprite({
      sprite = "subspace-aperture-gantry-truss",
      surface = surface,
      target = { entry.boom.start_x, entry.boom.start_y },
      x_scale = CONFIG.truss_x_scale,
      y_scale = seg_y_scale,
      orientation = orientation,
      visible = false,
      render_layer = "higher-object-under"
    })
    local glow_obj = rendering.draw_sprite({
      sprite = "subspace-aperture-gantry-truss-glow",
      surface = surface,
      target = { entry.boom.start_x, entry.boom.start_y },
      x_scale = CONFIG.truss_x_scale,
      y_scale = seg_y_scale,
      orientation = orientation,
      tint = initial_tint,
      visible = false,
      render_layer = "light-effect"
    })
    segs[i] = { base = base_obj, glow = glow_obj }
  end

  local yoke_sprite, yoke_rotation = get_yoke_sprite_and_rotation(orientation)

  local yoke_obj = rendering.draw_sprite({
    sprite = yoke_sprite,
    surface = surface,
    target = { sx, sy },
    x_scale = CONFIG.yoke_scale,
    y_scale = CONFIG.yoke_scale,
    orientation = yoke_rotation,
    render_layer = "higher-object-above"
  })

  local clamp_obj = rendering.draw_sprite({
    sprite = "subspace-aperture-gantry-clamp",
    surface = surface,
    target = { entry.boom.start_x, entry.boom.start_y },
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
  entry.last_static_glow = nil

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
  entry.last_static_glow = nil
  thermal.set_heat_mw(entry.id, 0)

  destroy_boom_visuals(entry)
  zero_power_sink(entry)
  if entry.dock and entry.dock.valid then
    set_dock_enabled(entry.dock, false)
    spawn_idle_yoke(entry)
    if show_msg then
      show_status_text(entry.dock.surface, entry.dock.position, "Gantry unlinked", { r = 1.0, g = 0.65, b = 0.25 })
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
          { r = 1.0, g = 0.45, b = 0.2 }
        )
      else
        show_status_text(
          surface,
          dock.position,
          string.format("No unclaimed Chevron Pylon within %d tiles", CONFIG.max_reach),
          { r = 1.0, g = 0.8, b = 0.3 }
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

  set_dock_enabled(dock, instant and (not CONFIG.standby_until_gated))
  build_boom_visuals(entry, instant)

  if not quiet then
    local linked = count_docks_for_anchor(g, entry.anchor_id)
    show_status_text(
      surface,
      dock.position,
      string.format("Gantry linked (%d/%d — min %d)", linked, CONFIG.max_docks_per_aperture, CONFIG.min_docks_per_aperture),
      { r = 0.35, g = 0.95, b = 1.0 }
    )
    play_sound_safe(surface, "utility/build_medium", dock.position, 0.75)
  end

  return true
end

-- ===========================================================================
-- PUBLIC LIFECYCLE HOOKS
-- ===========================================================================
function G.has_docks()
  local g = storage and storage.aperture_gantries
  return g ~= nil and g.docks ~= nil and next(g.docks) ~= nil
end

function G.register_dock(entity, instant)
  if not (entity and entity.valid and entity.name == DOCK_NAME) then return end
  local g = ensure_storage()
  local id = entity.unit_number
  if g.docks[id] then
    thermal.attach(entity)
    return
  end

  local entry = {
    id                = id,
    dock              = entity,
    chevron           = nil,
    chevron_id        = nil,
    anchor            = nil,
    anchor_id         = nil,
    boom              = nil,
    visuals           = nil,
    power_sink        = nil,
    dock_load_gw      = 0,
    deployed          = false,
    deploy_start_tick = 0,
    gated_active      = not CONFIG.standby_until_gated,
    last_static_glow  = nil
  }

  g.docks[id] = entry
  thermal.attach(entity)
  thermal.set_heat_mw(id, 0)
  try_link_dock(entry, instant, instant)
end

function G.unregister_dock(entity)
  if not (entity and entity.valid and entity.name == DOCK_NAME) then return end
  local g = ensure_storage()
  local entry = g.docks[entity.unit_number]
  thermal.detach(entity)
  if not entry then return end

  unlink_dock(entry, false)
  destroy_boom_visuals(entry)
  destroy_power_sink(entry)
  g.docks[entity.unit_number] = nil
end

function G.on_built(entity)
  if not (entity and entity.valid) then return end
  if entity.name == DOCK_NAME then
    G.register_dock(entity, false)
  elseif CHEVRON_SET[entity.name] or entity.name == ANCHOR_NAME then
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

function G.on_rotated(_entity)
  -- thermal.on_rotated is dispatched directly by scripts/force-projector.lua
end

function G.on_flipped(_entity)
  -- thermal.on_flipped is dispatched directly by scripts/force-projector.lua
end

function G.scan_all()
  local g = ensure_storage()
  cleanup_legacy_thermal_fields(g)

  for id, entry in pairs(g.docks) do
    if not (entry.dock and entry.dock.valid) then
      unlink_dock(entry, false)
      destroy_boom_visuals(entry)
      destroy_power_sink(entry)
      thermal.detach(id)
      g.docks[id] = nil
    else
      entry.last_static_glow = nil
      thermal.attach(entry.dock)
      thermal.set_heat_mw(id, (entry.dock_load_gw or 0) * HEAT_MW_PER_GW)
    end
  end

  for _, surface in pairs(game.surfaces) do
    local found = surface.find_entities_filtered({ name = DOCK_NAME })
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
-- PER-TICK ANIMATION & TRUSS STATUS SYNC (Thermal runs in force-projector.lua)
-- ===========================================================================
function G.on_tick(event)
  local g = storage.aperture_gantries
  if not g then return end
  local tick = event.tick

  -- 1. Active telescoping booms (zero cost when idle)
  if g.deploying and next(g.deploying) ~= nil then
    for id in pairs(g.deploying) do
      local entry = g.docks[id]
      if not (entry and entry.dock and entry.dock.valid and entry.chevron and entry.chevron.valid) then
        g.deploying[id] = nil
      else
        local progress = (tick - entry.deploy_start_tick) / CONFIG.deploy_ticks
        if progress >= 1.0 then
          update_boom_geometry(entry, 1.0)
          entry.deployed = true
          entry.last_static_glow = nil
          g.deploying[id] = nil
          set_dock_enabled(entry.dock, entry.gated_active)
          play_sound_safe(entry.dock.surface, "subspace-aperture-chevron-lock", entry.chevron.position, 0.85)
        else
          update_boom_geometry(entry, progress)
        end
      end
    end
  end

  -- 2. Per-dock live truss glow feedback (~5x/sec)
  if tick >= (g.next_poll_tick or 0) then
    g.next_poll_tick = tick + CONFIG.status_poll_interval
    if not (g.docks and next(g.docks) ~= nil) then return end

    local pulse = 0.82 + 0.18 * math.sin(tick * 0.08)
    local blink = ((math.floor(tick / 15) % 2) == 0)

    for id, entry in pairs(g.docks) do
      local dock = entry.dock
      if not (dock and dock.valid) then
        unlink_dock(entry, false)
        destroy_boom_visuals(entry)
        destroy_power_sink(entry)
        thermal.detach(id)
        g.docks[id] = nil
      elseif entry.chevron and not entry.chevron.valid then
        unlink_dock(entry, true)
      elseif entry.deployed then
        local temp = thermal.get_temperature(id, DOCK_THERMAL_PROFILE.ambient_temp)

        if temp >= DOCK_THERMAL_PROFILE.damage_temp then
          local k = blink and 1.0 or 0.25
          entry.last_static_glow = nil
          set_truss_glow_tint(entry, { r = 1.0 * k, g = 0.18 * k, b = 0.06 * k, a = 1 })
        elseif temp >= DOCK_THERMAL_PROFILE.warn_temp then
          entry.last_static_glow = nil
          set_truss_glow_tint(entry, { r = 1.0 * pulse, g = 0.45 * pulse, b = 0.08 * pulse, a = 1 })
        elseif is_dock_circuit_disabled(dock) then
          if entry.last_static_glow ~= "circuit" then
            entry.last_static_glow = "circuit"
            set_truss_glow_tint(entry, { r = 0.65, g = 0.12, b = 0.10, a = 1 })
          end
        elseif not is_dock_enabled(dock) then
          if entry.last_static_glow ~= "standby" then
            entry.last_static_glow = "standby"
            set_truss_glow_tint(entry, { r = 0.14, g = 0.22, b = 0.26, a = 1 })
          end
        else
          entry.last_static_glow = nil
          local sink = entry.power_sink
          local sink_brownout = sink and sink.valid and sink.power_usage > 0
            and sink.electric_buffer_size > 0
            and (sink.energy / sink.electric_buffer_size) < 0.75
          local has_ctrl = (get_dock_controller_info(dock) ~= nil)

          if dock.status == defines.entity_status.working and not sink_brownout and has_ctrl then
            set_truss_glow_tint(entry, { r = 0.35 * pulse, g = 0.90 * pulse, b = 1.0 * pulse, a = 1 })
          else
            local k = blink and 0.95 or 0.30
            set_truss_glow_tint(entry, { r = 1.0 * k, g = 0.42 * k, b = 0.08 * k, a = 1 })
          end
        end
      end
    end
  end
end

-- ===========================================================================
-- PHASE 5 GATING, CONTROLLER & THERMAL TELEMETRY API
-- ===========================================================================
function G.get_aperture_status(anchor_unit_number)
  local g = ensure_storage()
  local linked, deployed, working = 0, 0, 0
  local stabilized = 0
  local tier_sum, pmult_sum, grace_sum = 0, 0, 0
  local circuit_disabled = 0
  local docks = {}
  local total_load_w = 0
  local ratio_sum, ratio_count = 0, 0
  local max_temp = DOCK_THERMAL_PROFILE.ambient_temp
  local temp_sum, temp_count = 0, 0
  local warning_docks, overheating_docks = 0, 0

  for _, entry in pairs(g.docks) do
    if entry.anchor_id == anchor_unit_number and entry.dock and entry.dock.valid and entry.chevron and entry.chevron.valid then
      linked = linked + 1
      docks[#docks + 1] = entry

      if is_dock_circuit_disabled(entry.dock) then
        circuit_disabled = circuit_disabled + 1
      end

      local t = thermal.get_temperature(entry.id, DOCK_THERMAL_PROFILE.ambient_temp)
      if t > max_temp then max_temp = t end
      temp_sum = temp_sum + t
      temp_count = temp_count + 1
      if t >= DOCK_THERMAL_PROFILE.damage_temp then
        overheating_docks = overheating_docks + 1
      elseif t >= DOCK_THERMAL_PROFILE.warn_temp then
        warning_docks = warning_docks + 1
      end

      if entry.deployed then
        deployed = deployed + 1

        local ctrl = get_dock_controller_info(entry.dock)
        if ctrl then
          stabilized = stabilized + 1
          tier_sum   = tier_sum + ctrl.tier
          pmult_sum  = pmult_sum + ctrl.power_mult
          grace_sum  = grace_sum + ctrl.grace_ticks
        end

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
    required            = min_req,
    max_allowed         = CONFIG.max_docks_per_aperture,
    linked              = linked,
    deployed            = deployed,
    working             = working,
    stabilized          = stabilized,
    stabilized_ok       = (stabilized >= min_req),
    avg_controller_tier = (stabilized > 0) and (tier_sum / stabilized) or 0,
    power_mult          = (stabilized > 0) and (pmult_sum / stabilized) or 1.0,
    grace_ticks         = (stabilized > 0) and math.floor(grace_sum / stabilized) or 420,
    circuit_disabled    = circuit_disabled,
    circuit_scram       = (circuit_disabled > 0),
    overdrive_docks     = math.max(0, working - min_req),
    all_linked          = (linked >= min_req and deployed >= min_req),
    all_working         = (linked >= min_req and deployed >= min_req and working >= min_req),
    power_ratio         = power_ratio,
    power_ok            = (ratio_count == 0) or (power_ratio >= 0.75),
    load_gw             = total_load_w / 1e9,
    max_temp            = max_temp,
    avg_temp            = (temp_count > 0) and (temp_sum / temp_count) or DOCK_THERMAL_PROFILE.ambient_temp,
    warning_docks       = warning_docks,
    overheating_docks   = overheating_docks,
    warn_temp           = DOCK_THERMAL_PROFILE.warn_temp,
    damage_temp         = DOCK_THERMAL_PROFILE.damage_temp,
    docks               = docks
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
        thermal.set_heat_mw(entry.id, 0)
      end
    end
  end

  local count = #active_entries
  if count == 0 or total_watts <= 0 then return end

  local per_dock_w  = total_watts / count
  local per_dock_gw = per_dock_w / 1e9
  local j_per_tick  = per_dock_w / 60
  local target_buf  = math.max(1e6, j_per_tick * 4)

  for _, entry in ipairs(active_entries) do
    entry.dock_load_gw = per_dock_gw
    thermal.set_heat_mw(entry.id, per_dock_gw * HEAT_MW_PER_GW)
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
        thermal.set_heat_mw(entry.id, 0)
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
  return thermal.get_temperature(dock_unit_number, DOCK_THERMAL_PROFILE.ambient_temp)
end

function G.get_dock_controller(dock_unit_number)
  local g = storage.aperture_gantries
  local entry = g and g.docks and g.docks[dock_unit_number]
  return (entry and entry.dock and entry.dock.valid) and get_dock_controller_info(entry.dock) or nil
end

return G