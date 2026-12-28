local D = {}

local ORBITAL_NAME   = "field-projector"
local PLANETARY_NAME = "planetary-field-projector"

local REL_PLANETARY_NAME = "aom_planetary_deflector_panel"
local REL_ORBITAL_NAME   = "aom_orbital_deflector_rel_panel"
local SCR_FRAME_NAME     = "aom_orbital_deflector_panel"
local BTN_SLOT_NAME      = "aom_deflector_slot_btn"
local BTN_CLOSE_NAME     = "aom_deflector_close_btn"

local CONTROLLER_SPECS = {
  ["deflector-harmonics-controller-1"] = {
    tier = 1, label = "Mk1",
    drain_mult = 0.75,   -- -25% impact / heal energy drain
    reboot_mult = 0.75,  -- -25% reboot lockup time
    output_mult = 1.25,  -- +25% ablation damage / segment heal rate
    idle_mult = 1.30     -- +30% idle power draw
  },
  ["deflector-harmonics-controller-2"] = {
    tier = 2, label = "Mk2",
    drain_mult = 0.60,
    reboot_mult = 0.60,
    output_mult = 1.50,
    idle_mult = 1.55
  },
  ["deflector-harmonics-controller-3"] = {
    tier = 3, label = "Mk3",
    drain_mult = 0.45,
    reboot_mult = 0.45,
    output_mult = 1.80,
    idle_mult = 1.80
  }
}

local DEFAULT_MODS = {
  tier = 0,
  label = "None",
  quality = "normal",
  quality_level = 0,
  drain_mult = 1.0,
  reboot_mult = 1.0,
  output_mult = 1.0,
  idle_mult = 1.0
}

-- ============================================================================
-- OPEN GUI TRACKING HELPERS
-- ============================================================================

local function ensure_open_gui_map()
  storage.deflector_open_guis = storage.deflector_open_guis or {}
  return storage.deflector_open_guis
end

local function has_any_panel_for_player(player)
  if not (player and player.valid) then return false end
  local scr = player.gui.screen[SCR_FRAME_NAME]
  if scr and scr.valid then return true end
  local rel_p = player.gui.relative[REL_PLANETARY_NAME]
  if rel_p and rel_p.valid then return true end
  local rel_o = player.gui.relative[REL_ORBITAL_NAME]
  if rel_o and rel_o.valid then return true end
  return false
end

local function sync_player_open_state(player)
  if not (player and player.valid) then return end
  if has_any_panel_for_player(player) then
    ensure_open_gui_map()[player.index] = true
  elseif storage and storage.deflector_open_guis then
    storage.deflector_open_guis[player.index] = nil
  end
end

-- ============================================================================
-- MODIFIER MATH & ALT-MODE BADGE
-- ============================================================================

local function get_quality_level(quality_name)
  if not quality_name or quality_name == "normal" then return 0 end
  local qp = prototypes.quality and prototypes.quality[quality_name]
  return (qp and qp.level) or 0
end

function D.get_modifiers(entry)
  local ctrl = entry and entry.controller
  if not ctrl then return DEFAULT_MODS end
  local spec = CONTROLLER_SPECS[ctrl.name]
  if not spec then return DEFAULT_MODS end

  local q_name = ctrl.quality or "normal"
  local q_lvl  = get_quality_level(q_name)

  return {
    tier          = spec.tier,
    label         = spec.label,
    quality       = q_name,
    quality_level = q_lvl,
    drain_mult    = math.max(0.25, spec.drain_mult  - (q_lvl * 0.03)),
    reboot_mult   = math.max(0.25, spec.reboot_mult - (q_lvl * 0.04)),
    output_mult   = spec.output_mult + (q_lvl * 0.05),
    idle_mult     = spec.idle_mult
  }
end

function D.sync_alt_badge(entry)
  if not entry then return end
  if entry.ctrl_badge and entry.ctrl_badge.valid then
    entry.ctrl_badge.destroy()
  end
  entry.ctrl_badge = nil

  local entity = entry.entity
  local ctrl   = entry.controller
  if not (entity and entity.valid and ctrl) then return end

  local sprite_path = "item/" .. ctrl.name
  if not helpers.is_valid_sprite_path(sprite_path) then return end

  entry.ctrl_badge = rendering.draw_sprite({
    sprite = sprite_path,
    target = entity,
    surface = entity.surface,
    x_scale = 0.65,
    y_scale = 0.65,
    only_in_alt_mode = true,
    render_layer = "entity-info-icon"
  })
end

function D.apply_orbital_idle_draw(entry)
  local entity = entry and entry.entity
  if not (entity and entity.valid and entity.name == ORBITAL_NAME) then return end

  if not entry.base_power_usage then
    entry.base_power_usage = entity.power_usage
  end
  local mods = D.get_modifiers(entry)
  entity.power_usage = entry.base_power_usage * mods.idle_mult
end

function D.sync_entry(entry)
  if not entry then return end
  D.sync_alt_badge(entry)
  D.apply_orbital_idle_draw(entry)
end

function D.return_on_removed(entry, event)
  if not entry then return end
  if entry.ctrl_badge and entry.ctrl_badge.valid then
    entry.ctrl_badge.destroy()
  end
  entry.ctrl_badge = nil

  local ctrl = entry.controller
  entry.controller = nil
  if not ctrl then return end

  local stack = { name = ctrl.name, count = 1, quality = ctrl.quality or "normal" }
  if event and event.buffer and event.buffer.valid then
    event.buffer.insert(stack)
  elseif event and event.name ~= defines.events.on_entity_died then
    local entity = entry.entity
    if entity and entity.valid then
      entity.surface.spill_item_stack({
        position = entity.position,
        stack = stack,
        enable_looted = true,
        force = entity.force
      })
    end
  end
end

-- ============================================================================
-- INVENTORY & SPACE PLATFORM HUB HELPERS
-- ============================================================================

local function get_entry_by_id(entity_type_tag, id)
  if entity_type_tag == ORBITAL_NAME then
    return storage.projectors and storage.projectors[id] or nil
  elseif entity_type_tag == PLANETARY_NAME then
    return storage.planetary_projectors and storage.planetary_projectors[id] or nil
  end
  return nil
end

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

local function pull_best_controller(invs)
  local best_inv, best_name, best_quality = nil, nil, nil
  local best_tier, best_q = -1, -1

  for _, inv in ipairs(invs) do
    for i = 1, #inv do
      local st = inv[i]
      if st and st.valid_for_read then
        local spec = CONTROLLER_SPECS[st.name]
        if spec then
          local q_name = (st.quality and st.quality.name) or "normal"
          local q_lvl  = (st.quality and st.quality.level) or 0
          if spec.tier > best_tier or (spec.tier == best_tier and q_lvl > best_q) then
            best_inv, best_name, best_quality = inv, st.name, q_name
            best_tier, best_q = spec.tier, q_lvl
          end
        end
      end
    end
  end

  if not best_inv then return nil end
  local removed = best_inv.remove({ name = best_name, count = 1, quality = best_quality })
  if removed > 0 then
    return { name = best_name, quality = best_quality }
  end
  return nil
end

local function store_controller(player, entity, ctrl)
  if not ctrl then return true end
  local stack = { name = ctrl.name, count = 1, quality = ctrl.quality or "normal" }

  if player.controller_type ~= defines.controllers.remote and player.is_cursor_empty() then
    if player.cursor_stack and player.cursor_stack.valid then
      player.cursor_stack.set_stack(stack)
      return true
    end
  end

  local invs = get_source_inventories(player, entity)
  for _, inv in ipairs(invs) do
    if inv.insert(stack) > 0 then
      return true
    end
  end

  return false
end

local function handle_slot_click(player, entry)
  local entity = entry and entry.entity
  if not (player and player.valid and entity and entity.valid) then return end

  -- 1. Player holding a Deflector Harmonics Controller in cursor -> install/swap
  local cursor = player.cursor_stack
  if cursor and cursor.valid_for_read and CONTROLLER_SPECS[cursor.name] then
    local incoming = {
      name = cursor.name,
      quality = (cursor.quality and cursor.quality.name) or "normal"
    }
    local previous = entry.controller

    if previous and previous.name == incoming.name and (previous.quality or "normal") == incoming.quality then
      return
    end

    if previous then
      local invs = get_source_inventories(player, entity)
      local stored = false
      for _, inv in ipairs(invs) do
        if inv.insert({ name = previous.name, count = 1, quality = previous.quality or "normal" }) > 0 then
          stored = true
          break
        end
      end
      if not stored then
        player.print("[Field Projector] No inventory space to swap out existing controller.")
        return
      end
    end

    cursor.count = cursor.count - 1
    entry.controller = incoming
    D.sync_entry(entry)
    return
  end

  -- 2. Empty click while installed -> remove to cursor / inventory / Space Platform Hub
  if entry.controller then
    if store_controller(player, entity, entry.controller) then
      entry.controller = nil
      D.sync_entry(entry)
    else
      player.print("[Field Projector] Inventory / Hub full — cannot remove controller.")
    end
    return
  end

  -- 3. Empty click while slot is empty -> auto-pull best controller from inventory or Hub
  local invs = get_source_inventories(player, entity)
  local pulled = pull_best_controller(invs)
  if pulled then
    entry.controller = pulled
    D.sync_entry(entry)
  else
    player.print("[Field Projector] No Deflector Harmonics Controller found in inventory or Platform Hub.")
  end
end

-- ============================================================================
-- SHARED PANEL CONTENT & GUI LIFECYCLE
-- ============================================================================

local function build_inner_contents(frame)
  local inner = frame.add({
    type = "frame",
    name = "inner",
    style = "inside_shallow_frame_with_padding",
    direction = "vertical"
  })

  local row = inner.add({ type = "flow", name = "slot_row", direction = "horizontal" })
  row.style.vertical_align = "center"
  row.style.horizontal_spacing = 10

  local btn = row.add({
    type = "sprite-button",
    name = BTN_SLOT_NAME,
    style = "slot_button"
  })
  btn.style.size = 44

  local meta = row.add({ type = "flow", name = "meta", direction = "vertical" })
  local lbl_ctrl = meta.add({ type = "label", name = "lbl_ctrl" })
  lbl_ctrl.style.font = "default-semibold"
  local lbl_hint = meta.add({ type = "label", name = "lbl_hint" })
  lbl_hint.style.font_color = { r = 0.72, g = 0.78, b = 0.85 }

  local sep = inner.add({ type = "line", direction = "horizontal" })
  sep.style.top_margin = 6
  sep.style.bottom_margin = 6

  local lbl_charge = inner.add({ type = "label", name = "lbl_charge" })
  lbl_charge.style.bottom_margin = 4

  local lbl_stats = inner.add({ type = "label", name = "lbl_stats" })
  lbl_stats.style.single_line = false
  lbl_stats.style.maximal_width = 250
end

local function populate_panel(frame, entry, entity_kind)
  local inner  = frame.inner
  local entity = entry.entity
  local ctrl   = entry.controller
  local mods   = D.get_modifiers(entry)

  frame.tags = { kind = entity_kind, id = entity.unit_number }

  local btn = inner.slot_row[BTN_SLOT_NAME]
  if ctrl then
    btn.sprite = "item/" .. ctrl.name
    btn.tooltip = "Click to remove controller"
    local q_suffix = (mods.quality_level > 0) and (" (" .. mods.quality .. ")") or ""
    inner.slot_row.meta.lbl_ctrl.caption = "Controller: " .. mods.label .. q_suffix
    inner.slot_row.meta.lbl_ctrl.style.font_color = { r = 0.40, g = 0.95, b = 1.0 }
    inner.slot_row.meta.lbl_hint.caption = "Click slot to remove or swap"
  else
    btn.sprite = ""
    btn.tooltip = "Click with controller (or click empty to pull from inventory/Hub)"
    inner.slot_row.meta.lbl_ctrl.caption = "Controller: Empty Slot"
    inner.slot_row.meta.lbl_ctrl.style.font_color = { r = 1.0, g = 0.72, b = 0.30 }
    inner.slot_row.meta.lbl_hint.caption = "Click to insert from inventory/Hub"
  end

  local buffer = entry.buffer or entity.electric_buffer_size
  local energy = entity.energy
  local cur_mj = math.floor(energy / 1e6 + 0.5)
  local max_mj = math.floor(buffer / 1e6 + 0.5)
  local pct    = (buffer > 0) and math.floor((energy / buffer) * 100 + 0.5) or 0
  local state_str = entry.active and "[color=green]Active[/color]" or "[color=red]Overloaded[/color]"
  inner.lbl_charge.caption = string.format("Shield: %s — %d / %d MJ (%d%%)", state_str, cur_mj, max_mj, pct)

  local drain_pct  = math.floor((1 - mods.drain_mult) * 100 + 0.5)
  local reboot_pct = math.floor((1 - mods.reboot_mult) * 100 + 0.5)
  local out_pct    = math.floor((mods.output_mult - 1) * 100 + 0.5)
  local idle_pct   = math.floor((mods.idle_mult - 1) * 100 + 0.5)
  local out_label  = (entity_kind == ORBITAL_NAME) and "Ablation" or "Regen"

  inner.lbl_stats.caption = string.format(
    "Drain: -%d%%  |  Reboot: -%d%%\n%s: +%d%%  |  Idle Power: +%d%%",
    drain_pct, reboot_pct, out_label, out_pct, idle_pct
  )
end

local function destroy_relative_by_name(player, frame_name)
  local f = player and player.valid and player.gui.relative[frame_name]
  if f and f.valid then f.destroy() end
  sync_player_open_state(player)
end

local function destroy_all_relatives(player)
  destroy_relative_by_name(player, REL_PLANETARY_NAME)
  destroy_relative_by_name(player, REL_ORBITAL_NAME)
end

local function destroy_screen(player)
  local f = player and player.valid and player.gui.screen[SCR_FRAME_NAME]
  if f and f.valid then f.destroy() end
  sync_player_open_state(player)
end

local function open_planetary_relative(player, entity)
  destroy_relative_by_name(player, REL_ORBITAL_NAME)
  destroy_screen(player)

  local entry = storage.planetary_projectors and storage.planetary_projectors[entity.unit_number]
  if not entry then destroy_relative_by_name(player, REL_PLANETARY_NAME); return end

  local frame = player.gui.relative[REL_PLANETARY_NAME]
  if not (frame and frame.valid) then
    frame = player.gui.relative.add({
      type = "frame",
      name = REL_PLANETARY_NAME,
      caption = "Deflector Harmonics",
      direction = "vertical",
      anchor = {
        gui = defines.relative_gui_type.turret_gui,
        position = defines.relative_gui_position.right,
        name = PLANETARY_NAME
      }
    })
    frame.style.minimal_width = 270
    build_inner_contents(frame)
  end

  populate_panel(frame, entry, PLANETARY_NAME)
  sync_player_open_state(player)
end

local function open_orbital_relative(player, entity)
  destroy_relative_by_name(player, REL_PLANETARY_NAME)
  destroy_screen(player)

  local eei_gui = defines.relative_gui_type.electric_energy_interface_gui
  local entry = storage.projectors and storage.projectors[entity.unit_number]
  if not (eei_gui and entry) then
    destroy_relative_by_name(player, REL_ORBITAL_NAME)
    return
  end

  local frame = player.gui.relative[REL_ORBITAL_NAME]
  if not (frame and frame.valid) then
    frame = player.gui.relative.add({
      type = "frame",
      name = REL_ORBITAL_NAME,
      caption = "Deflector Harmonics",
      direction = "vertical",
      anchor = {
        gui = eei_gui,
        position = defines.relative_gui_position.right,
        name = ORBITAL_NAME
      }
    })
    frame.style.minimal_width = 270
    build_inner_contents(frame)
  end

  populate_panel(frame, entry, ORBITAL_NAME)
  sync_player_open_state(player)
end

local function open_orbital_screen(player, entity)
  local entry = storage.projectors and storage.projectors[entity.unit_number]
  if not entry then destroy_screen(player); return end

  destroy_screen(player)
  local frame = player.gui.screen.add({
    type = "frame",
    name = SCR_FRAME_NAME,
    direction = "vertical"
  })
  frame.style.minimal_width = 285

  local titlebar = frame.add({ type = "flow", direction = "horizontal" })
  titlebar.drag_target = frame
  titlebar.style.horizontal_spacing = 8
  local title = titlebar.add({
    type = "label",
    caption = "Orbital Field Projector",
    style = "frame_title"
  })
  title.ignored_by_interaction = true
  local spacer = titlebar.add({ type = "empty-widget", style = "draggable_space_header" })
  spacer.style.horizontally_stretchable = true
  spacer.style.height = 24
  spacer.drag_target = frame
  titlebar.add({
    type = "sprite-button",
    name = BTN_CLOSE_NAME,
    style = "frame_action_button",
    sprite = "utility/close",
    hovered_sprite = "utility/close_black",
    clicked_sprite = "utility/close_black"
  })

  build_inner_contents(frame)
  populate_panel(frame, entry, ORBITAL_NAME)
  frame.auto_center = true
  player.opened = frame
  sync_player_open_state(player)
end

-- ============================================================================
-- EVENT HANDLERS (CALLED FROM scripts/force-projector.lua)
-- ============================================================================

local function has_unlimited_reach(player)
  local ct = player.controller_type
  return ct == defines.controllers.remote
      or ct == defines.controllers.editor
      or ct == defines.controllers.god
end

function D.on_custom_open(event)
  local player = game.get_player(event.player_index)
  if not (player and player.valid) then return end
  if not player.is_cursor_empty() then return end

  local ent = player.selected
  if not (ent and ent.valid and ent.name == ORBITAL_NAME and ent.force == player.force) then return end

  -- If Editor Mode already opened the native EEI slider GUI, the relative panel handles it
  if player.opened == ent then return end

  if not has_unlimited_reach(player) and not player.can_reach_entity(ent) then
    return
  end

  open_orbital_screen(player, ent)
end

function D.on_gui_opened(event)
  local player = game.get_player(event.player_index)
  if not (player and player.valid) then return end

  if event.gui_type == defines.gui_type.entity and event.entity and event.entity.valid then
    if event.entity.name == PLANETARY_NAME then
      open_planetary_relative(player, event.entity)
      return
    elseif event.entity.name == ORBITAL_NAME then
      open_orbital_relative(player, event.entity)
      return
    end
  end

  destroy_all_relatives(player)
end

function D.on_gui_closed(event)
  local player = game.get_player(event.player_index)
  if not (player and player.valid) then return end

  if event.element and event.element.valid and event.element.name == SCR_FRAME_NAME then
    destroy_screen(player)
  elseif event.entity and event.entity.valid then
    if event.entity.name == PLANETARY_NAME then
      destroy_relative_by_name(player, REL_PLANETARY_NAME)
    elseif event.entity.name == ORBITAL_NAME then
      destroy_relative_by_name(player, REL_ORBITAL_NAME)
    end
  elseif storage and storage.deflector_open_guis and storage.deflector_open_guis[event.player_index] then
    sync_player_open_state(player)
  end
end

function D.on_player_left_game(event)
  if storage and storage.deflector_open_guis then
    storage.deflector_open_guis[event.player_index] = nil
  end
end

function D.on_gui_click(event)
  local el = event.element
  if not (el and el.valid) then return end

  local player = game.get_player(event.player_index)
  if not (player and player.valid) then return end

  if el.name == BTN_CLOSE_NAME then
    destroy_screen(player)
    return
  end

  if el.name ~= BTN_SLOT_NAME then return end

  local frame = el.parent and el.parent.parent and el.parent.parent.parent
  if not (frame and frame.valid and frame.tags and frame.tags.id) then return end

  local entry = get_entry_by_id(frame.tags.kind, frame.tags.id)
  if not (entry and entry.entity and entry.entity.valid) then
    frame.destroy()
    sync_player_open_state(player)
    return
  end

  handle_slot_click(player, entry)
  populate_panel(frame, entry, frame.tags.kind)
end

function D.has_open_guis()
  local map = storage and storage.deflector_open_guis
  return map ~= nil and next(map) ~= nil
end

function D.refresh_open_guis()
  local map = storage and storage.deflector_open_guis
  if not (map and next(map) ~= nil) then return end

  for p_idx in pairs(map) do
    local player = game.get_player(p_idx)
    if not (player and player.valid and player.connected) then
      map[p_idx] = nil
    else
      local any_open = false

      local scr = player.gui.screen[SCR_FRAME_NAME]
      if scr and scr.valid and scr.tags and scr.tags.id then
        local entry = get_entry_by_id(ORBITAL_NAME, scr.tags.id)
        if entry and entry.entity and entry.entity.valid then
          populate_panel(scr, entry, ORBITAL_NAME)
          any_open = true
        else
          scr.destroy()
        end
      end

      local rel_p = player.gui.relative[REL_PLANETARY_NAME]
      if rel_p and rel_p.valid and rel_p.tags and rel_p.tags.id then
        local entry = get_entry_by_id(PLANETARY_NAME, rel_p.tags.id)
        if entry and entry.entity and entry.entity.valid then
          populate_panel(rel_p, entry, PLANETARY_NAME)
          any_open = true
        else
          rel_p.destroy()
        end
      end

      local rel_o = player.gui.relative[REL_ORBITAL_NAME]
      if rel_o and rel_o.valid and rel_o.tags and rel_o.tags.id then
        local entry = get_entry_by_id(ORBITAL_NAME, rel_o.tags.id)
        if entry and entry.entity and entry.entity.valid then
          populate_panel(rel_o, entry, ORBITAL_NAME)
          any_open = true
        else
          rel_o.destroy()
        end
      end

      if not any_open then
        map[p_idx] = nil
      end
    end
  end
end

return D