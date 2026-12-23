-- scripts/orbital-research-laboratory.lua
-- Dynamic waste-heat profiles + 1-slot AI Agent relative GUI & in-place fast-replace
-- controller for Orbital Research Laboratories.

local thermal = require("scripts.thermal-shunt")

local L = {}

local BASE_NAME     = "orbital-research-laboratory"
local FRAME_NAME    = "aom_orbital_lab_agent_panel"
local BTN_SLOT_NAME = "aom_orbital_lab_agent_slot_btn"

-- ===========================================================================
-- AGENT SPECS & CLONE MAPPING
-- ===========================================================================
local AGENTS = {
  ["ai-agent-1"] = {
    tier     = 1,
    rank     = 1,
    label    = "AI Agent 1",
    heat_mw  = 16.0,
    stats    = "Research Speed: 2.5x  |  Pack Drain: 70%\nPower: 16 MW  |  Waste Heat: 16 MW"
  },
  ["ai-agent-2"] = {
    tier     = 2,
    rank     = 2,
    label    = "AI Agent 2",
    heat_mw  = 45.0,
    stats    = "Research Speed: 4.0x  |  Pack Drain: 75%\nPower: 44 MW  |  Waste Heat: 45 MW"
  },
  ["ai-agent-3-aligned"] = {
    tier     = 3,
    rank     = 3,
    label    = "AI Agent 3 (Supervised)",
    heat_mw  = 65.0,
    stats    = "Research Speed: 5.5x  |  Pack Drain: 60%\nPower: 56 MW  |  Waste Heat: 65 MW"
  },
  ["ai-agent-3-unaligned"] = {
    tier     = 4,
    rank     = 4,
    label    = "AI Agent 3 (Autonomous)",
    heat_mw  = 80.0,
    stats    = "Research Speed: 8.0x  |  Pack Drain: 50%\nPower: 50 MW  |  Waste Heat: 80 MW"
  }
}

local BASE_HEAT_MW = 20.0

local ENTITY_TO_AGENT = {
  [BASE_NAME]            = nil,
  [BASE_NAME .. "-aom-1"] = "ai-agent-1",
  [BASE_NAME .. "-aom-2"] = "ai-agent-2",
  [BASE_NAME .. "-aom-3"] = "ai-agent-3-aligned",
  [BASE_NAME .. "-aom-4"] = "ai-agent-3-unaligned"
}

local ALL_LAB_NAMES = {
  BASE_NAME,
  BASE_NAME .. "-aom-1",
  BASE_NAME .. "-aom-2",
  BASE_NAME .. "-aom-3",
  BASE_NAME .. "-aom-4"
}

local IS_ORBITAL_LAB = {}
for _, name in ipairs(ALL_LAB_NAMES) do
  IS_ORBITAL_LAB[name] = true
end

local swapping_ids = {}

-- ===========================================================================
-- DYNAMIC WASTE HEAT REGISTRATION (All 5 Lab Variants)
-- ===========================================================================
function L.is_orbital_lab(entity_or_name)
  local name = (type(entity_or_name) == "string")
    and entity_or_name
    or (entity_or_name and entity_or_name.valid and entity_or_name.name)
  return name ~= nil and IS_ORBITAL_LAB[name] == true
end

function L.get_installed_agent(entity)
  if not (entity and entity.valid and IS_ORBITAL_LAB[entity.name]) then
    return nil, nil
  end
  local map = storage.orbital_lab_agents
  local entry = map and map[entity.unit_number]
  if entry and entry.controller then
    return entry.controller.name, entry.controller.quality or "normal"
  end
  local inferred = ENTITY_TO_AGENT[entity.name]
  if inferred then
    return inferred, "normal"
  end
  return nil, nil
end

function L.get_working_heat_mw(entity, state)
  if not (entity and entity.valid) then return 0 end

  local status = entity.status
  local load_factor = 0
  if status == defines.entity_status.working then
    load_factor = 1.0
  elseif status == defines.entity_status.low_power then
    -- Prevents 99%-power brownout cheesing for zero waste heat
    load_factor = 0.5
  else
    return 0
  end

  local agent_name = L.get_installed_agent(entity)
  if state then
    state.active_agent = agent_name
  end

  local spec = agent_name and AGENTS[agent_name]
  local heat_mw = (spec and spec.heat_mw) or BASE_HEAT_MW
  return heat_mw * load_factor
end

local function make_thermal_profile()
  return {
    heat_sink_name   = "orbital-research-laboratory-heat-sink",
    heat_icon_sprite = "utility/heat_exchange_indication",

    -- Centered 6x6 hidden heat-pipe proxy covers all 4 dual-axis corners (±2.5, ±2.5)
    port_offset_x    = 0,
    port_offset_y    = 0,
    rotate_port      = false, -- Labs are non-rotatable
    hover_icon_dy    = 0,
    hover_icon_scale = 0.65,

    -- Dynamic pull mode: reads the active Agent tier every thermal step (0.5s)
    get_heat_mw      = L.get_working_heat_mw,
    specific_heat_mj = 10.0,  -- Matches specific_heat = "10MJ" on heat sink
    ambient_temp     = 15.0,
    max_temp         = 1000.0,
    passive_cool_mw  = 2.0,

    -- Overheat thresholds & fire damage
    warn_temp        = 650.0,
    damage_temp      = 750.0,
    damage_min_dps   = 15.0,
    damage_max_dps   = 80.0,
    warn_text_cd     = 180,
    warn_text_dy     = -2.6
  }
end

for _, lab_name in ipairs(ALL_LAB_NAMES) do
  thermal.register_profile(lab_name, make_thermal_profile())
end

-- ===========================================================================
-- STORAGE & ALT-MODE BADGE
-- ===========================================================================
local function ensure_storage()
  storage.orbital_lab_agents = storage.orbital_lab_agents or {}
  return storage.orbital_lab_agents
end

-- Exposed to scripts/ai-agents.lua so Drift polling tracks active Agent labs directly
function L.get_agent_labs()
  return ensure_storage()
end

local function sync_badge(entry)
  if not entry then return end
  if entry.badge and entry.badge.valid then
    entry.badge.destroy()
  end
  entry.badge = nil

  local entity = entry.entity
  local ctrl   = entry.controller
  if not (entity and entity.valid and ctrl) then return end

  local sprite_path = "item/" .. ctrl.name
  if not helpers.is_valid_sprite_path(sprite_path) then return end

  entry.badge = rendering.draw_sprite({
    sprite = sprite_path,
    target = { entity = entity, offset = { 0, -0.35 } },
    surface = entity.surface,
    x_scale = 0.75,
    y_scale = 0.75,
    only_in_alt_mode = true,
    render_layer = "entity-info-icon"
  })
end

local function get_or_create_entry(entity)
  if not L.is_orbital_lab(entity) then return nil end
  local map = ensure_storage()
  local id = entity.unit_number
  local entry = map[id]
  if not entry then
    local inferred = ENTITY_TO_AGENT[entity.name]
    entry = {
      entity     = entity,
      controller = inferred and { name = inferred, quality = "normal" } or nil,
      badge      = nil
    }
    map[id] = entry
  else
    entry.entity = entity
  end
  return entry
end

-- ===========================================================================
-- IN-PLACE LAB SWAP (Preserves Science Packs, Native Modules, Wires & Heat)
-- ===========================================================================
local function swap_lab_agent(entry, new_ctrl, player)
  local old_ent = entry.entity
  if not (old_ent and old_ent.valid) then return nil end

  local target_name = BASE_NAME
  if new_ctrl then
    local spec = AGENTS[new_ctrl.name]
    if spec then
      local candidate = BASE_NAME .. "-aom-" .. spec.tier
      if prototypes.entity[candidate] then
        target_name = candidate
      end
    end
  end

  -- Same prototype (e.g. swapping quality of the same Agent tier)
  if old_ent.name == target_name then
    entry.controller = new_ctrl
    sync_badge(entry)
    return old_ent
  end

  local old_id       = old_ent.unit_number
  local surface      = old_ent.surface
  local pos          = old_ent.position
  local dir          = old_ent.direction
  local force        = old_ent.force
  local quality      = old_ent.quality
  local health_ratio = (old_ent.max_health > 0) and (old_ent.health / old_ent.max_health) or 1
  local saved_energy = old_ent.energy

  -- Preserve live thermal-shunt temperature cleanly across the swap
  local saved_temp = thermal.get_temperature(old_id, 15.0)
  thermal.detach(old_id)

  if entry.badge and entry.badge.valid then
    entry.badge.destroy()
  end
  entry.badge = nil

  swapping_ids[old_id] = true
  local new_ent = surface.create_entity({
    name = target_name,
    position = pos,
    direction = dir,
    force = force,
    quality = quality,
    fast_replace = true,
    spill = false,
    create_build_effect_smoke = false,
    raise_built = false
  })
  swapping_ids[old_id] = nil

  if not (new_ent and new_ent.valid) then
    -- Restore thermal attachment if swap unexpectedly failed
    if old_ent.valid then
      local restored = thermal.attach(old_ent)
      if restored and restored.heat_sink and restored.heat_sink.valid then
        restored.heat_sink.temperature = saved_temp
        restored.last_temp = saved_temp
      end
    end
    return old_ent
  end

  new_ent.health = math.max(1, new_ent.max_health * health_ratio)
  if saved_energy and new_ent.electric_buffer_size and new_ent.electric_buffer_size > 0 then
    new_ent.energy = math.min(saved_energy, new_ent.electric_buffer_size)
  end

  -- Re-attach hidden 4-corner heat sink with exact previous temperature
  local t_state = thermal.attach(new_ent)
  if t_state and t_state.heat_sink and t_state.heat_sink.valid then
    t_state.heat_sink.temperature = saved_temp
    t_state.last_temp = saved_temp
  end

  local map = ensure_storage()
  map[old_id] = nil

  local new_entry = {
    entity     = new_ent,
    controller = new_ctrl,
    badge      = nil
  }
  map[new_ent.unit_number] = new_entry
  sync_badge(new_entry)

  if player and player.valid then
    player.opened = new_ent
  end

  return new_ent
end

-- ===========================================================================
-- INVENTORY / PLATFORM HUB HELPERS
-- ===========================================================================
local function get_source_inventories(player, entity)
  local invs = {}
  local is_remote = (player.controller_type == defines.controllers.remote)

  if not is_remote and player.surface == entity.surface then
    local p_inv = player.get_main_inventory()
    if p_inv and p_inv.valid then invs[#invs + 1] = p_inv end
  end

  local platform = entity.surface and entity.surface.platform
  if platform and platform.valid and platform.hub and platform.hub.valid then
    local h_inv = platform.hub.get_inventory(defines.inventory.hub_main)
    if h_inv and h_inv.valid then invs[#invs + 1] = h_inv end
  end

  if #invs == 0 and not is_remote then
    local p_inv = player.get_main_inventory()
    if p_inv and p_inv.valid then invs[#invs + 1] = p_inv end
  end

  return invs
end

local function pull_best_agent(invs)
  local best_inv, best_name, best_quality = nil, nil, nil
  local best_rank, best_q = -1, -1

  for _, inv in ipairs(invs) do
    for i = 1, #inv do
      local st = inv[i]
      if st and st.valid_for_read then
        local spec = AGENTS[st.name]
        if spec then
          local q_name = (st.quality and st.quality.name) or "normal"
          local q_lvl  = (st.quality and st.quality.level) or 0
          if spec.rank > best_rank or (spec.rank == best_rank and q_lvl > best_q) then
            best_inv, best_name, best_quality = inv, st.name, q_name
            best_rank, best_q = spec.rank, q_lvl
          end
        end
      end
    end
  end

  if not best_inv then return nil end
  if best_inv.remove({ name = best_name, count = 1, quality = best_quality }) > 0 then
    return { name = best_name, quality = best_quality }
  end
  return nil
end

local function store_agent(player, entity, ctrl)
  if not ctrl then return true end
  local stack = { name = ctrl.name, count = 1, quality = ctrl.quality or "normal" }

  if player.controller_type ~= defines.controllers.remote and player.is_cursor_empty() then
    if player.cursor_stack and player.cursor_stack.valid then
      player.cursor_stack.set_stack(stack)
      return true
    end
  end

  for _, inv in ipairs(get_source_inventories(player, entity)) do
    if inv.insert(stack) > 0 then return true end
  end
  return false
end

-- ===========================================================================
-- RELATIVE GUI (Docked Right of Lab Window)
-- ===========================================================================
local function destroy_panel(player)
  local f = player and player.valid and player.gui.relative[FRAME_NAME]
  if f and f.valid then f.destroy() end
end

local function populate_panel(frame, entry)
  local inner = frame.inner
  local ctrl  = entry.controller
  local spec  = ctrl and AGENTS[ctrl.name] or nil

  frame.tags = { id = entry.entity.unit_number }

  local btn = inner.slot_row[BTN_SLOT_NAME]
  if ctrl and spec then
    btn.sprite = "item/" .. ctrl.name
    btn.tooltip = "Click to remove AI Agent (or click with another Agent to swap)"
    local q_suffix = (ctrl.quality and ctrl.quality ~= "normal") and (" (" .. ctrl.quality .. ")") or ""
    inner.slot_row.meta.lbl_ctrl.caption = spec.label .. q_suffix
    inner.slot_row.meta.lbl_ctrl.style.font_color = { r = 0.40, g = 0.95, b = 1.0 }
    inner.slot_row.meta.lbl_hint.caption = "Click slot to remove or swap"
    inner.lbl_stats.caption = spec.stats
  else
    btn.sprite = ""
    btn.tooltip = "Click with an AI Agent (or click empty to pull from inventory/Hub)"
    inner.slot_row.meta.lbl_ctrl.caption = "AI Agent: Empty Slot"
    inner.slot_row.meta.lbl_ctrl.style.font_color = { r = 1.0, g = 0.72, b = 0.30 }
    inner.slot_row.meta.lbl_hint.caption = "Click to insert from inventory/Hub"
    inner.lbl_stats.caption = "Research Speed: 2.0x  |  Pack Drain: 80%\nPower: 20 MW  |  Waste Heat: 20 MW"
  end
end

local function open_panel(player, entity)
  destroy_panel(player)
  if not L.is_orbital_lab(entity) then return end

  local entry = get_or_create_entry(entity)
  if not entry then return end

  local gui_type = defines.relative_gui_type.lab_gui
  if not gui_type then return end

  local frame = player.gui.relative.add({
    type = "frame",
    name = FRAME_NAME,
    caption = "AI Agent Core",
    direction = "vertical",
    anchor = {
      gui = gui_type,
      position = defines.relative_gui_position.right,
      name = entity.name
    }
  })
  frame.style.minimal_width = 285

  local inner = frame.add({
    type = "frame",
    name = "inner",
    style = "inside_shallow_frame_with_padding",
    direction = "vertical"
  })

  local row = inner.add({ type = "flow", name = "slot_row", direction = "horizontal" })
  row.style.vertical_align = "center"
  row.style.horizontal_spacing = 10

  local btn = row.add({ type = "sprite-button", name = BTN_SLOT_NAME, style = "slot_button" })
  btn.style.size = 44

  local meta = row.add({ type = "flow", name = "meta", direction = "vertical" })
  local lbl_ctrl = meta.add({ type = "label", name = "lbl_ctrl" })
  lbl_ctrl.style.font = "default-semibold"
  local lbl_hint = meta.add({ type = "label", name = "lbl_hint" })
  lbl_hint.style.font_color = { r = 0.72, g = 0.78, b = 0.85 }

  local sep = inner.add({ type = "line", direction = "horizontal" })
  sep.style.top_margin = 6
  sep.style.bottom_margin = 6

  local lbl_stats = inner.add({ type = "label", name = "lbl_stats" })
  lbl_stats.style.single_line = false
  lbl_stats.style.maximal_width = 265

  populate_panel(frame, entry)
end

-- ===========================================================================
-- PUBLIC LIFECYCLE & EVENT HANDLERS (Dispatched from scripts/force-projector.lua)
-- ===========================================================================
function L.scan_all()
  local map = ensure_storage()

  for id, entry in pairs(map) do
    if entry.entity and entry.entity.valid and L.is_orbital_lab(entry.entity) then
      sync_badge(entry)
    else
      if entry.badge and entry.badge.valid then entry.badge.destroy() end
      map[id] = nil
    end
  end

  -- Self-heal any swapped clone entities that exist on surfaces without a table record
  local clone_names = {
    BASE_NAME .. "-aom-1",
    BASE_NAME .. "-aom-2",
    BASE_NAME .. "-aom-3",
    BASE_NAME .. "-aom-4"
  }
  for _, surface in pairs(game.surfaces) do
    local found = surface.find_entities_filtered({ name = clone_names })
    for _, entity in pairs(found) do
      local entry = get_or_create_entry(entity)
      if entry then sync_badge(entry) end
    end
  end
end

function L.on_init()
  ensure_storage()
  L.scan_all()
end

function L.on_configuration_changed()
  ensure_storage()
  L.scan_all()
end

function L.on_removed(entity, event)
  if not (entity and entity.valid and L.is_orbital_lab(entity)) then return end
  local id = entity.unit_number
  if swapping_ids[id] then return end

  local map = ensure_storage()
  local entry = map[id]
  if not entry then return end

  if entry.badge and entry.badge.valid then entry.badge.destroy() end
  local ctrl = entry.controller
  map[id] = nil

  if not ctrl then return end
  local stack = { name = ctrl.name, count = 1, quality = ctrl.quality or "normal" }

  if event and event.buffer and event.buffer.valid then
    event.buffer.insert(stack)
  elseif event and event.name ~= defines.events.on_entity_died then
    entity.surface.spill_item_stack({
      position = entity.position,
      stack = stack,
      enable_looted = true,
      force = entity.force
    })
  end
end

function L.on_gui_opened(event)
  local player = game.get_player(event.player_index)
  if not (player and player.valid) then return end

  if event.gui_type == defines.gui_type.entity and event.entity and event.entity.valid
    and L.is_orbital_lab(event.entity) then
    open_panel(player, event.entity)
  else
    destroy_panel(player)
  end
end

function L.on_gui_closed(event)
  local player = game.get_player(event.player_index)
  if not (player and player.valid) then return end
  if event.entity and event.entity.valid and L.is_orbital_lab(event.entity) then
    destroy_panel(player)
  end
end

function L.on_gui_click(event)
  local el = event.element
  if not (el and el.valid and el.name == BTN_SLOT_NAME) then return end

  local player = game.get_player(event.player_index)
  if not (player and player.valid) then return end

  local frame = el.parent and el.parent.parent and el.parent.parent.parent
  if not (frame and frame.valid and frame.tags and frame.tags.id) then return end

  local map = ensure_storage()
  local entry = map[frame.tags.id]
  if not (entry and entry.entity and entry.entity.valid) then
    destroy_panel(player)
    return
  end

  local entity = entry.entity

  -- 1. Cursor holding an AI Agent -> install or swap
  local cursor = player.cursor_stack
  if cursor and cursor.valid_for_read and AGENTS[cursor.name] then
    local incoming = {
      name = cursor.name,
      quality = (cursor.quality and cursor.quality.name) or "normal"
    }
    local prev = entry.controller
    if prev and prev.name == incoming.name and (prev.quality or "normal") == incoming.quality then
      return
    end

    if prev then
      local stored = false
      for _, inv in ipairs(get_source_inventories(player, entity)) do
        if inv.insert({ name = prev.name, count = 1, quality = prev.quality or "normal" }) > 0 then
          stored = true
          break
        end
      end
      if not stored then
        player.print("[AI Agent Core] No inventory space to swap out existing AI Agent.")
        return
      end
    end

    cursor.count = cursor.count - 1
    local new_ent = swap_lab_agent(entry, incoming, player)
    if new_ent and new_ent.valid then open_panel(player, new_ent) end
    return
  end

  -- 2. Empty click while installed -> remove back to cursor / inventory / Hub
  if entry.controller then
    if store_agent(player, entity, entry.controller) then
      local new_ent = swap_lab_agent(entry, nil, player)
      if new_ent and new_ent.valid then open_panel(player, new_ent) end
    else
      player.print("[AI Agent Core] Inventory / Hub full — cannot remove AI Agent.")
    end
    return
  end

  -- 3. Empty click while empty -> pull highest-tier AI Agent from inventory or Hub
  local pulled = pull_best_agent(get_source_inventories(player, entity))
  if pulled then
    local new_ent = swap_lab_agent(entry, pulled, player)
    if new_ent and new_ent.valid then open_panel(player, new_ent) end
  else
    player.print("[AI Agent Core] No AI Agent found in inventory or Platform Hub.")
  end
end

return L