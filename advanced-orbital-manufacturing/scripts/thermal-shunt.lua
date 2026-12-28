-- scripts/thermal-shunt.lua
-- Reusable hidden heat-pipe thermal reservoir, heat-glow overlay, hover port icon,
-- and overheat structural damage system. Events are dispatched by scripts/force-projector.lua.

local T = {}

local THERMAL_TICK_CADENCE  = 6  -- Driven by script.on_nth_tick(6, ...) in force-projector.lua
local THERMAL_BUCKETS       = 5  -- 5 buckets * 6 ticks = 30 ticks (0.5s thermodynamic step per entity)
local DEFAULT_POLL_INTERVAL = THERMAL_TICK_CADENCE * THERMAL_BUCKETS -- 30 ticks
local DEFAULT_GLOW_INTERVAL = 12 -- ~5x/sec heat-glow shimmer sync (every 2nd 6-tick call)
local AI_FACTION_FORCE      = "aom_ai_faction"
local SCHEMA_VERSION        = 2

-- Runtime-only profile registry populated at load time via T.register_profile
local PROFILES = {}

-- ===========================================================================
-- STORAGE & INDEXING
-- ===========================================================================
local function is_ai_faction_entity(entity)
  return entity ~= nil and entity.valid
     and entity.force ~= nil and entity.force.valid
     and entity.force.name == AI_FACTION_FORCE
end

local function ensure_storage()
  storage.thermal_shunts = storage.thermal_shunts or {
    schema_version    = SCHEMA_VERSION,
    entities          = {}, -- [unit_number] = state
    glow_entities     = {}, -- [unit_number] = state (ONLY profiles with heat_glow_sprite)
    buckets           = {}, -- [0..4] = { [unit_number] = state }
    bucket_last_ticks = {}, -- [0..4] = tick
    hover_icons       = {}  -- [player_index] = LuaRenderObject
  }
  local s = storage.thermal_shunts
  s.entities          = s.entities or {}
  s.glow_entities     = s.glow_entities or {}
  s.hover_icons       = s.hover_icons or {}
  s.bucket_last_ticks = s.bucket_last_ticks or {}
  s.buckets           = s.buckets or {}
  for b = 0, THERMAL_BUCKETS - 1 do
    s.buckets[b] = s.buckets[b] or {}
  end
  return s
end

local function index_state(s, id, state, profile)
  s.entities[id] = state
  local bucket = s.buckets[id % THERMAL_BUCKETS]
  if bucket then
    bucket[id] = state
  end
  if profile and profile.heat_glow_sprite then
    s.glow_entities[id] = state
  else
    s.glow_entities[id] = nil
  end
end

-- ===========================================================================
-- GEOMETRY & VISUAL HELPERS
-- ===========================================================================
local function compute_port_offset(entity, profile)
  local ox = profile.port_offset_x or 0
  local oy = profile.port_offset_y or 0

  if profile.rotate_port and entity and entity.valid then
    local dir = entity.direction
    if dir == defines.direction.east then
      ox, oy = -oy, ox
    elseif dir == defines.direction.south then
      ox, oy = -ox, -oy
    elseif dir == defines.direction.west then
      ox, oy = oy, -ox
    end

    if entity.mirroring then
      if dir == defines.direction.east or dir == defines.direction.west then
        oy = -oy
      else
        ox = -ox
      end
    end
  end

  return ox, oy
end

local function get_port_position(entity, profile)
  local ox, oy = compute_port_offset(entity, profile)
  return {
    x = entity.position.x + ox,
    y = entity.position.y + oy
  }
end

local function destroy_glow(state)
  if state.heat_glow and state.heat_glow.valid then
    state.heat_glow.destroy()
  end
  state.heat_glow = nil
end

local function destroy_sink(state)
  if state.heat_sink and state.heat_sink.valid then
    state.heat_sink.destroy()
  end
  state.heat_sink = nil
end

local function destroy_state(s, id)
  local state = s.entities[id]
  if state then
    destroy_glow(state)
    destroy_sink(state)
    s.entities[id] = nil
  end
  if s.glow_entities then
    s.glow_entities[id] = nil
  end
  if s.buckets then
    local bucket = s.buckets[id % THERMAL_BUCKETS]
    if bucket then
      bucket[id] = nil
    end
  end
end

local function show_overheat_text(entity, profile, temp)
  if not (entity and entity.valid) then return end
  local dy = profile.warn_text_dy or -4.4
  rendering.draw_text({
    text = string.format("OVERHEATING: %.0f°C", temp),
    surface = entity.surface,
    target = { entity.position.x, entity.position.y + dy },
    color = { r = 1.0, g = 0.22, b = 0.12 },
    scale = 1.05,
    alignment = "center",
    time_to_live = 150
  })
end

-- Maps real temperature -> normalized glow intensity (0..1)
local function temp_to_glow(temp, profile)
  local min_t = profile.glow_min_temp or 100.0
  local max_t = profile.glow_max_temp or 900.0
  if not temp or temp <= min_t or max_t <= min_t then return 0 end
  local norm = (temp - min_t) / (max_t - min_t)
  return math.max(0, math.min(1, norm ^ 0.85))
end

local function get_heat_tint(glow, temp, profile, tick)
  local warn_t  = profile.warn_temp or 750.0
  local dmg_t   = profile.damage_temp or 850.0
  local speed   = (temp >= warn_t) and 0.45 or 0.22
  local amp     = (temp >= dmg_t) and 0.10 or 0.04
  local shimmer = 1.0 + amp * math.sin((tick or 0) * speed) * glow
  local h = math.min(1.0, glow * shimmer)
  return {
    r = math.min(1.0, h * 1.15),
    g = math.min(1.0, h * (0.38 + 0.62 * h)),
    b = math.min(1.0, h * h * 0.88),
    a = 1
  }
end

local function update_glow(state, profile, temp, tick)
  local entity = state.entity
  if not (entity and entity.valid) then
    destroy_glow(state)
    return
  end

  local sprite = profile.heat_glow_sprite
  if not sprite then return end

  local glow = temp_to_glow(temp, profile)
  if glow <= 0.005 then
    if state.heat_glow and state.heat_glow.valid then
      state.heat_glow.visible = false
    end
    return
  end

  if not helpers.is_valid_sprite_path(sprite) then return end

  local tint = get_heat_tint(glow, temp, profile, tick)
  if not (state.heat_glow and state.heat_glow.valid) then
    state.heat_glow = rendering.draw_sprite({
      sprite = sprite,
      surface = entity.surface,
      target = entity,
      tint = tint,
      render_layer = profile.glow_render_layer or "higher-object-under"
    })
  else
    state.heat_glow.visible = true
    state.heat_glow.color = tint
  end
end

-- ===========================================================================
-- SHARED HOVER-ONLY HEAT PORT INDICATOR (All Registered Profiles + Ghosts)
-- ===========================================================================
local function destroy_hover_icon(player_index)
  local s = storage.thermal_shunts
  if not (s and s.hover_icons) then return end
  local obj = s.hover_icons[player_index]
  if obj and obj.valid then
    obj.destroy()
  end
  s.hover_icons[player_index] = nil
end

local function draw_hover_icon_for_player(player, sel)
  local player_index = player.index
  destroy_hover_icon(player_index)

  if not (sel and sel.valid) then return end
  if is_ai_faction_entity(sel) then return end

  local target_name = (sel.name == "entity-ghost") and sel.ghost_name or sel.name
  local profile = PROFILES[target_name]
  if not profile then return end

  local icon_sprite = profile.heat_icon_sprite
  if not (icon_sprite and helpers.is_valid_sprite_path(icon_sprite)) then return end

  local ox, oy = compute_port_offset(sel, profile)
  local dy = profile.hover_icon_dy or -0.50

  local s = ensure_storage()
  s.hover_icons[player_index] = rendering.draw_sprite({
    sprite = icon_sprite,
    surface = sel.surface,
    target = {
      entity = sel,
      offset = { ox, oy + dy }
    },
    x_scale = profile.hover_icon_scale or 0.7,
    y_scale = profile.hover_icon_scale or 0.7,
    render_layer = "entity-info-icon",
    players = { player }
  })
end

local function refresh_hover_icons_for_entity(entity)
  if not (entity and entity.valid) then return end
  for _, player in pairs(game.connected_players) do
    if player.valid and player.selected == entity then
      draw_hover_icon_for_player(player, entity)
    end
  end
end

-- ===========================================================================
-- HEAT SINK PROXY MANAGEMENT
-- ===========================================================================
local function ensure_sink(state, profile)
  local entity = state.entity
  if not (entity and entity.valid) then return nil end

  local sink_name = profile.heat_sink_name
  if not (sink_name and prototypes.entity[sink_name]) then return nil end

  local pos = get_port_position(entity, profile)

  if state.heat_sink and state.heat_sink.valid then
    local p = state.heat_sink.position
    if math.abs(p.x - pos.x) < 0.1 and math.abs(p.y - pos.y) < 0.1 then
      return state.heat_sink
    end
    -- Entity rotated/flipped: preserve stored temperature and respawn at new edge tile
    local saved_temp = state.heat_sink.temperature
    state.heat_sink.destroy()
    state.heat_sink = nil

    local moved = entity.surface.create_entity({
      name = sink_name,
      position = pos,
      force = entity.force,
      create_build_effect_smoke = false
    })
    if moved and moved.valid then
      moved.destructible = false
      moved.temperature = saved_temp
    end
    state.heat_sink = moved
    return moved
  end

  local existing = entity.surface.find_entity(sink_name, pos)
  if existing and existing.valid then
    existing.destructible = false
    state.heat_sink = existing
    return existing
  end

  local sink = entity.surface.create_entity({
    name = sink_name,
    position = pos,
    force = entity.force,
    create_build_effect_smoke = false
  })
  if sink and sink.valid then
    sink.destructible = false
    sink.temperature = profile.ambient_temp or 15.0
  end
  state.heat_sink = sink
  return sink
end

-- ===========================================================================
-- THERMODYNAMIC STEP
-- ===========================================================================
local function resolve_heat_mw(state, profile)
  if profile.get_heat_mw then
    return profile.get_heat_mw(state.entity, state) or 0
  end
  if state.heat_mw ~= nil then
    return state.heat_mw
  end
  if profile.working_heat_mw then
    local e = state.entity
    if e and e.valid and e.status == defines.entity_status.working then
      return profile.working_heat_mw
    end
  end
  return 0
end

local function step_entity_thermal(s, id, state, profile, tick, dt_sec)
  local entity = state.entity
  if not (entity and entity.valid) or is_ai_faction_entity(entity) then
    destroy_state(s, id)
    return false
  end

  local hsink = ensure_sink(state, profile)
  if not (hsink and hsink.valid) then return true end

  local ambient  = profile.ambient_temp or 15.0
  local max_t    = profile.max_temp or 1000.0
  local spec_mj  = profile.specific_heat_mj or 40.0
  local pass_mw  = profile.passive_cool_mw or 6.0
  local dmg_temp = profile.damage_temp or 850.0

  local temp = hsink.temperature or ambient
  local heat_mw = resolve_heat_mw(state, profile)

  local excess_frac = math.max(0, (temp - ambient) / math.max(1, max_t - ambient))
  local cool_mw = pass_mw * excess_frac

  local delta_t = ((heat_mw - cool_mw) * dt_sec) / math.max(0.01, spec_mj)
  local new_temp = math.max(ambient, math.min(max_t, temp + delta_t))
  hsink.temperature = new_temp
  state.last_temp = new_temp

  -- Periodic structural damage above damage_temp until cooled or destroyed
  if new_temp >= dmg_temp then
    local span = math.max(1, max_t - dmg_temp)
    local severity = math.max(0, math.min(1, (new_temp - dmg_temp) / span))
    local min_dps = profile.damage_min_dps or 25.0
    local max_dps = profile.damage_max_dps or 120.0
    local dmg = (min_dps + (max_dps - min_dps) * severity) * dt_sec

    if tick >= (state.next_warn_text_tick or 0) then
      state.next_warn_text_tick = tick + (profile.warn_text_cd or 180)
      show_overheat_text(entity, profile, new_temp)
    end

    if profile.on_overheat then
      profile.on_overheat(entity, new_temp, dt_sec)
    end

    if entity.valid and dmg > 0 then
      entity.damage(dmg, entity.force, "fire")
    end
    if not entity.valid then
      destroy_state(s, id)
      return false
    end
  end

  return true
end

-- ===========================================================================
-- PUBLIC PROFILE & ENTITY API
-- ===========================================================================
function T.register_profile(entity_name, profile)
  PROFILES[entity_name] = profile
end

function T.get_profile(entity_name)
  return PROFILES[entity_name]
end

function T.is_managed(entity_name)
  return PROFILES[entity_name] ~= nil
end

function T.has_entities()
  local s = storage.thermal_shunts
  return s ~= nil and s.entities ~= nil and next(s.entities) ~= nil
end

function T.attach(entity)
  if not (entity and entity.valid) then return nil end
  if is_ai_faction_entity(entity) then return nil end
  local profile = PROFILES[entity.name]
  if not profile then return nil end

  local s = ensure_storage()
  local id = entity.unit_number
  local state = s.entities[id]
  if state then
    state.entity = entity
    state.name = entity.name
    index_state(s, id, state, profile)
    ensure_sink(state, profile)
    return state
  end

  state = {
    id                  = id,
    name                = entity.name,
    entity              = entity,
    heat_sink           = nil,
    heat_glow           = nil,
    heat_mw             = nil, -- nil falls back to profile.working_heat_mw / get_heat_mw
    last_temp           = profile.ambient_temp or 15.0,
    next_warn_text_tick = 0
  }
  index_state(s, id, state, profile)
  ensure_sink(state, profile)
  return state
end

function T.detach(entity_or_id)
  local s = storage.thermal_shunts
  if not (s and s.entities) then return end
  local id = (type(entity_or_id) == "number")
    and entity_or_id
    or (entity_or_id and entity_or_id.valid and entity_or_id.unit_number)
  if id then
    destroy_state(s, id)
  end
end

function T.set_heat_mw(entity_or_id, heat_mw)
  local s = storage.thermal_shunts
  if not (s and s.entities) then return end
  local id = (type(entity_or_id) == "number")
    and entity_or_id
    or (entity_or_id and entity_or_id.valid and entity_or_id.unit_number)
  local state = id and s.entities[id]
  if state then
    state.heat_mw = heat_mw or 0
  end
end

function T.get_temperature(entity_or_id, fallback_ambient)
  local s = storage.thermal_shunts
  local id = (type(entity_or_id) == "number")
    and entity_or_id
    or (entity_or_id and entity_or_id.valid and entity_or_id.unit_number)
  local state = (s and s.entities and id) and s.entities[id]
  if not state then return fallback_ambient or 15.0 end

  if state.heat_sink and state.heat_sink.valid then
    local t = state.heat_sink.temperature
    if t then
      state.last_temp = t
      return t
    end
  end
  return state.last_temp or fallback_ambient or 15.0
end

function T.get_status(entity_or_id)
  local s = storage.thermal_shunts
  local id = (type(entity_or_id) == "number")
    and entity_or_id
    or (entity_or_id and entity_or_id.valid and entity_or_id.unit_number)
  local state = (s and s.entities and id) and s.entities[id]
  local profile = state and PROFILES[state.name]
  local ambient = (profile and profile.ambient_temp) or 15.0
  local warn_t  = (profile and profile.warn_temp) or 750.0
  local dmg_t   = (profile and profile.damage_temp) or 850.0
  local temp    = T.get_temperature(id, ambient)

  local level = "normal"
  if temp >= dmg_t then
    level = "overheating"
  elseif temp >= warn_t then
    level = "warning"
  end

  return {
    temp        = temp,
    level       = level,
    warn_temp   = warn_t,
    damage_temp = dmg_t
  }
end

-- ===========================================================================
-- LIFECYCLE & EVENT HOOKS (Dispatched from scripts/force-projector.lua)
-- ===========================================================================
function T.on_built(entity)
  if entity and entity.valid and PROFILES[entity.name] and not is_ai_faction_entity(entity) then
    T.attach(entity)
  end
end

function T.on_removed(entity)
  if entity and entity.valid and PROFILES[entity.name] then
    T.detach(entity)
  end
end

function T.on_rotated(entity)
  if not (entity and entity.valid) then return end
  if is_ai_faction_entity(entity) then return end

  local target_name = (entity.name == "entity-ghost") and entity.ghost_name or entity.name
  local profile = PROFILES[target_name]
  if not profile then return end

  if entity.name ~= "entity-ghost" then
    local s = ensure_storage()
    local state = s.entities[entity.unit_number] or T.attach(entity)
    if state then
      ensure_sink(state, profile)
    end
  end

  refresh_hover_icons_for_entity(entity)
end

function T.on_flipped(entity)
  T.on_rotated(entity)
end

function T.scan_all()
  local s = ensure_storage()

  -- Reset secondary indices cleanly before rebuilding
  s.glow_entities = {}
  s.buckets = {}
  s.bucket_last_ticks = {}
  for b = 0, THERMAL_BUCKETS - 1 do
    s.buckets[b] = {}
  end

  -- Prune dead, unregistered, or AI-faction entries and re-index survivors
  for id, state in pairs(s.entities) do
    local profile = PROFILES[state.name]
    if not (profile and state.entity and state.entity.valid) or is_ai_faction_entity(state.entity) then
      destroy_state(s, id)
    else
      index_state(s, id, state, profile)
      ensure_sink(state, profile)
    end
  end

  -- Discover all registered non-AI entities across all surfaces
  local names = {}
  for name in pairs(PROFILES) do
    names[#names + 1] = name
  end
  if #names > 0 then
    for _, surface in pairs(game.surfaces) do
      local found = surface.find_entities_filtered({ name = names })
      for _, entity in pairs(found) do
        if not is_ai_faction_entity(entity) then
          T.attach(entity)
        end
      end
    end
  end

  s.schema_version = SCHEMA_VERSION
end

function T.on_init()
  ensure_storage()
  T.scan_all()
end

function T.on_configuration_changed()
  ensure_storage()
  T.scan_all()
end

function T.on_tick(event)
  -- Self-heal / migrate on live save reload without requiring a mod version bump
  if not (storage.thermal_shunts and storage.thermal_shunts.schema_version == SCHEMA_VERSION) then
    T.scan_all()
  end

  local s = storage.thermal_shunts
  if not s then return end
  local tick = event.tick

  -- 1. Bucketed thermodynamic heat injection & overheat damage (1/5 of entities every 6 ticks -> 2 Hz per entity)
  local bucket_idx = math.floor(tick / THERMAL_TICK_CADENCE) % THERMAL_BUCKETS
  local bucket = s.buckets and s.buckets[bucket_idx]
  if bucket and next(bucket) ~= nil then
    local last = s.bucket_last_ticks[bucket_idx]
    local dt_sec
    if last and last > 0 then
      dt_sec = math.max(0, math.min(2.0, (tick - last) / 60))
      if dt_sec == 0 then dt_sec = DEFAULT_POLL_INTERVAL / 60 end
    else
      dt_sec = DEFAULT_POLL_INTERVAL / 60
    end
    s.bucket_last_ticks[bucket_idx] = tick

    for id, state in pairs(bucket) do
      local profile = PROFILES[state.name]
      if not profile then
        destroy_state(s, id)
      else
        step_entity_thermal(s, id, state, profile, tick, dt_sec)
      end
    end
  else
    s.bucket_last_ticks[bucket_idx] = tick
  end

  -- 2. Heat-glow sprite sync (~5x/sec) — ONLY iterates profiles with heat_glow_sprite
  if tick % DEFAULT_GLOW_INTERVAL == 0 and s.glow_entities and next(s.glow_entities) ~= nil then
    for id, state in pairs(s.glow_entities) do
      local profile = PROFILES[state.name]
      if not (profile and profile.heat_glow_sprite and state.entity and state.entity.valid) then
        destroy_state(s, id)
      else
        local temp = T.get_temperature(id, profile.ambient_temp)
        update_glow(state, profile, temp, tick)
      end
    end
  end
end

function T.on_selected_entity_changed(event)
  local player_index = event.player_index
  local player = game.get_player(player_index)
  if not (player and player.valid) then
    destroy_hover_icon(player_index)
    return
  end
  draw_hover_icon_for_player(player, player.selected)
end

function T.on_player_left_game(event)
  if event and event.player_index then
    destroy_hover_icon(event.player_index)
  end
end

return T