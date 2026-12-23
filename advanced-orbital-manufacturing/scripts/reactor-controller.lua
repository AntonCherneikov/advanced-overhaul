local R = {}

local FRAME_NAME    = "aom_reactor_controller_panel"
local BTN_SLOT_NAME = "aom_reactor_slot_btn"

local FAMILIES = {
  ["fusion-reactor"] = {
    title = "MHD Plasma Controller",
    base_name = "fusion-reactor",
    controllers = {
      ["mhd-plasma-controller-1"] = { tier = 1, label = "Mk1", stats = "Plasma: +35%  |  Neighbor: +25%\nCell Eff: +20%  |  Grid Draw: +40%" },
      ["mhd-plasma-controller-2"] = { tier = 2, label = "Mk2", stats = "Plasma: +65%  |  Neighbor: +50%\nCell Eff: +40%  |  Grid Draw: +75%" },
      ["mhd-plasma-controller-3"] = { tier = 3, label = "Mk3", stats = "Plasma: +100%  |  Neighbor: +75%\nCell Eff: +65%  |  Grid Draw: +115%" }
    }
  },
  ["advanced-breeder-reactor"] = {
    title = "Neutron Flux Controller",
    base_name = "advanced-breeder-reactor",
    controllers = {
      ["neutron-flux-controller-1"] = { tier = 1, label = "Mk1", stats = "Output: +40% MW  |  Neighbor: +25%\nCell Efficiency: +25%" },
      ["neutron-flux-controller-2"] = { tier = 2, label = "Mk2", stats = "Output: +75% MW  |  Neighbor: +50%\nCell Efficiency: +50%" },
      ["neutron-flux-controller-3"] = { tier = 3, label = "Mk3", stats = "Output: +115% MW  |  Neighbor: +75%\nCell Efficiency: +80%" }
    }
  },
  ["particle-accelerator"] = {
    title = "Luminosity Optics Controller",
    base_name = "particle-accelerator",
    controllers = {
      ["luminosity-optics-controller-1"] = { tier = 1, label = "Mk1", stats = "Speed: +50%  |  Prod: +35%\nPower Draw: +125%" },
      ["luminosity-optics-controller-2"] = { tier = 2, label = "Mk2", stats = "Speed: +90%  |  Prod: +60%\nPower Draw: +200%" },
      ["luminosity-optics-controller-3"] = { tier = 3, label = "Mk3", stats = "Speed: +140%  |  Prod: +90%\nPower Draw: +300%" }
    }
  },
  ["radiative-thermal-manifold"] = {
    title = "Blackbody Harmonic Controller",
    base_name = "radiative-thermal-manifold",
    controllers = {
      ["blackbody-harmonic-controller-1"] = { tier = 1, label = "Mk1", stats = "Vacuum Heat Rejection: +50%" },
      ["blackbody-harmonic-controller-2"] = { tier = 2, label = "Mk2", stats = "Vacuum Heat Rejection: +100%" },
      ["blackbody-harmonic-controller-3"] = { tier = 3, label = "Mk3", stats = "Vacuum Heat Rejection: +160%" }
    }
  },
  ["quantum-stabilizer"] = {
    title = "Quantum-Coherence Controller",
    base_name = "quantum-stabilizer",
    controllers = {
      ["quantum-coherence-controller-1"] = { tier = 1, label = "Mk1", stats = "Speed: +30%  |  Prod: +25%\nPower Draw: -20%" },
      ["quantum-coherence-controller-2"] = { tier = 2, label = "Mk2", stats = "Speed: +55%  |  Prod: +45%\nPower Draw: -35%" },
      ["quantum-coherence-controller-3"] = { tier = 3, label = "Mk3", stats = "Speed: +85%  |  Prod: +70%\nPower Draw: -50%" }
    }
  },
  ["subspace-aperture-gantry-dock"] = {
    title = "Tensor Stabilization Controller",
    base_name = "subspace-aperture-gantry-dock",
    no_swap = true,
    controllers = {
      ["tensor-stabilization-controller-1"] = { tier = 1, label = "Mk1", stats = "Aperture Load: 100% GW  |  Grace: 7s\nPhase-locks Gantry Dock for dialing" },
      ["tensor-stabilization-controller-2"] = { tier = 2, label = "Mk2", stats = "Aperture Load: 78% GW (-22%)  |  Grace: 10s\nPhase-locks Gantry Dock for dialing" },
      ["tensor-stabilization-controller-3"] = { tier = 3, label = "Mk3", stats = "Aperture Load: 65% GW (-35%)  |  Grace: 14s\nPhase-locks Gantry Dock for dialing" }
    }
  }
}

-- Map every base name & hidden tier clone back to its family
local ENTITY_TO_FAMILY = {}
for base_name, fam in pairs(FAMILIES) do
  ENTITY_TO_FAMILY[base_name] = fam
  if not fam.no_swap then
    for t = 1, 3 do
      ENTITY_TO_FAMILY[base_name .. "-aom-" .. t] = fam
    end
  end
end

local swapping_ids = {}

local function ensure_storage()
  storage.reactor_controllers = storage.reactor_controllers or {}
  return storage.reactor_controllers
end

local function get_family(entity)
  if not (entity and entity.valid) then return nil end
  return ENTITY_TO_FAMILY[entity.name]
end

local function get_relative_gui_type(entity)
  if entity.type == "fusion-reactor" then
    return defines.relative_gui_type.fusion_reactor_gui
        or defines.relative_gui_type.entity_with_energy_source_gui
  elseif entity.type == "assembling-machine" then
    return defines.relative_gui_type.assembling_machine_gui
  end
  return defines.relative_gui_type.reactor_gui
end

-- ============================================================================
-- ALT-MODE BADGE & IN-PLACE PROTOTYPE SWAP
-- ============================================================================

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
    target = entity,
    surface = entity.surface,
    x_scale = 0.65,
    y_scale = 0.65,
    only_in_alt_mode = true,
    render_layer = "entity-info-icon"
  })
end

local function get_or_create_entry(entity)
  local fam = get_family(entity)
  if not fam then return nil end
  local map = ensure_storage()
  local id = entity.unit_number
  local entry = map[id]
  if not entry then
    entry = { entity = entity, base_name = fam.base_name, controller = nil, badge = nil }
    map[id] = entry
  else
    entry.entity = entity
    entry.base_name = fam.base_name
  end
  return entry
end

local function swap_entity_tier(entry, new_ctrl, player)
  local old_ent = entry.entity
  if not (old_ent and old_ent.valid) then return nil end

  local fam = FAMILIES[entry.base_name]
  if not fam then return old_ent end

  -- Script-driven entities (e.g. Gantry Dock) keep their unit_number intact
  if fam.no_swap then
    entry.controller = new_ctrl
    sync_badge(entry)
    return old_ent
  end

  local target_name = fam.base_name
  if new_ctrl then
    local spec = fam.controllers[new_ctrl.name]
    if spec then
      local candidate = fam.base_name .. "-aom-" .. spec.tier
      if prototypes.entity[candidate] then
        target_name = candidate
      end
    end
  end

  -- No prototype change needed (e.g. same tier different quality)
  if old_ent.name == target_name then
    entry.controller = new_ctrl
    sync_badge(entry)
    return old_ent
  end

  local old_id       = old_ent.unit_number
  local old_type     = old_ent.type
  local surface      = old_ent.surface
  local pos          = old_ent.position
  local dir          = old_ent.direction
  local force        = old_ent.force
  local quality      = old_ent.quality
  local health_ratio = (old_ent.max_health > 0) and (old_ent.health / old_ent.max_health) or 1

  local saved_temp = nil
  local ok_t, t_val = pcall(function() return old_ent.temperature end)
  if ok_t then saved_temp = t_val end

  local saved_energy = nil
  local ok_e, e_val = pcall(function() return old_ent.energy end)
  if ok_e then saved_energy = e_val end

  local saved_burning, saved_rem_fuel
  if old_ent.burner then
    saved_burning  = old_ent.burner.currently_burning
    saved_rem_fuel = old_ent.burner.remaining_burning_fuel
  end

  local saved_craft_prog, saved_bonus_prog
  if old_type == "assembling-machine" then
    saved_craft_prog = old_ent.crafting_progress
    saved_bonus_prog = old_ent.bonus_progress
  end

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
    return old_ent
  end

  -- Restore runtime thermal / energy / burner / crafting state
  new_ent.health = math.max(1, new_ent.max_health * health_ratio)
  if saved_temp then
    pcall(function() new_ent.temperature = saved_temp end)
  end
  if saved_energy and new_ent.electric_buffer_size and new_ent.electric_buffer_size > 0 then
    new_ent.energy = math.min(saved_energy, new_ent.electric_buffer_size)
  end
  if saved_burning and new_ent.burner and not new_ent.burner.currently_burning then
    pcall(function()
      new_ent.burner.currently_burning = saved_burning
      if saved_rem_fuel then
        new_ent.burner.remaining_burning_fuel = saved_rem_fuel
      end
    end)
  end
  if old_type == "assembling-machine" and new_ent.type == "assembling-machine" then
    if saved_craft_prog and saved_craft_prog > 0 then
      pcall(function() new_ent.crafting_progress = saved_craft_prog end)
    end
    if saved_bonus_prog and saved_bonus_prog > 0 then
      pcall(function() new_ent.bonus_progress = saved_bonus_prog end)
    end
  end

  local map = ensure_storage()
  map[old_id] = nil
  local new_entry = {
    entity     = new_ent,
    base_name  = fam.base_name,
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

-- ============================================================================
-- INVENTORY / PLATFORM HUB HELPERS
-- ============================================================================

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

local function pull_best_controller(invs, fam)
  local best_inv, best_name, best_quality = nil, nil, nil
  local best_tier, best_q = -1, -1

  for _, inv in ipairs(invs) do
    for i = 1, #inv do
      local st = inv[i]
      if st and st.valid_for_read then
        local spec = fam.controllers[st.name]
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
  if best_inv.remove({ name = best_name, count = 1, quality = best_quality }) > 0 then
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

  for _, inv in ipairs(get_source_inventories(player, entity)) do
    if inv.insert(stack) > 0 then return true end
  end
  return false
end

-- ============================================================================
-- RELATIVE GUI
-- ============================================================================

local function destroy_panel(player)
  local f = player and player.valid and player.gui.relative[FRAME_NAME]
  if f and f.valid then f.destroy() end
end

local function populate_panel(frame, entry, fam)
  local inner = frame.inner
  local ctrl  = entry.controller
  local spec  = ctrl and fam.controllers[ctrl.name] or nil

  frame.tags = { id = entry.entity.unit_number, base = fam.base_name }

  local btn = inner.slot_row[BTN_SLOT_NAME]
  if ctrl and spec then
    btn.sprite = "item/" .. ctrl.name
    btn.tooltip = "Click to remove controller"
    local q_suffix = (ctrl.quality and ctrl.quality ~= "normal") and (" (" .. ctrl.quality .. ")") or ""
    inner.slot_row.meta.lbl_ctrl.caption = "Controller: " .. spec.label .. q_suffix
    inner.slot_row.meta.lbl_ctrl.style.font_color = { r = 0.40, g = 0.95, b = 1.0 }
    inner.slot_row.meta.lbl_hint.caption = "Click slot to remove or swap"
    inner.lbl_stats.caption = spec.stats
  else
    btn.sprite = ""
    btn.tooltip = "Click with controller (or click empty to pull from inventory/Hub)"
    inner.slot_row.meta.lbl_ctrl.caption = "Controller: Empty Slot"
    inner.slot_row.meta.lbl_ctrl.style.font_color = { r = 1.0, g = 0.72, b = 0.30 }
    inner.slot_row.meta.lbl_hint.caption = "Click to insert from inventory/Hub"
    inner.lbl_stats.caption = "Baseline output (no controller installed)"
  end
end

local function open_panel(player, entity)
  destroy_panel(player)
  local fam = get_family(entity)
  if not fam then return end

  local entry = get_or_create_entry(entity)
  local gui_type = get_relative_gui_type(entity)
  if not gui_type then return end

  local frame = player.gui.relative.add({
    type = "frame",
    name = FRAME_NAME,
    caption = fam.title,
    direction = "vertical",
    anchor = {
      gui = gui_type,
      position = fam.relative_position or defines.relative_gui_position.right,
      name = entity.name
    }
  })
  frame.style.minimal_width = 270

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
  lbl_stats.style.maximal_width = 250

  populate_panel(frame, entry, fam)
end

-- ============================================================================
-- PUBLIC LIFECYCLE, QUERY & EVENT HANDLERS
-- ============================================================================

function R.get_controller(unit_number)
  local map = storage.reactor_controllers
  local entry = map and map[unit_number]
  if not (entry and entry.controller) then return nil end

  local fam = FAMILIES[entry.base_name]
  local spec = fam and fam.controllers[entry.controller.name]
  local q_name = entry.controller.quality or "normal"
  local q_proto = prototypes.quality and prototypes.quality[q_name]

  return {
    name          = entry.controller.name,
    tier          = spec and spec.tier or 1,
    quality       = q_name,
    quality_level = q_proto and q_proto.level or 0
  }
end

function R.on_init()
  ensure_storage()
end

function R.on_configuration_changed()
  local map = ensure_storage()
  for id, entry in pairs(map) do
    if entry.entity and entry.entity.valid then
      sync_badge(entry)
    else
      if entry.badge and entry.badge.valid then entry.badge.destroy() end
      map[id] = nil
    end
  end
end

function R.on_removed(entity, event)
  if not (entity and entity.valid) then return end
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

function R.on_gui_opened(event)
  local player = game.get_player(event.player_index)
  if not (player and player.valid) then return end

  if event.gui_type == defines.gui_type.entity and event.entity and event.entity.valid
    and get_family(event.entity) then
    open_panel(player, event.entity)
  else
    destroy_panel(player)
  end
end

function R.on_gui_closed(event)
  local player = game.get_player(event.player_index)
  if not (player and player.valid) then return end
  if event.entity and event.entity.valid and get_family(event.entity) then
    destroy_panel(player)
  end
end

function R.on_gui_click(event)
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
  local fam = FAMILIES[entry.base_name]
  if not fam then return end

  -- 1. Cursor holding a matching controller -> install or swap
  local cursor = player.cursor_stack
  if cursor and cursor.valid_for_read and fam.controllers[cursor.name] then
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
        player.print("[" .. fam.title .. "] No inventory space to swap out existing controller.")
        return
      end
    end

    cursor.count = cursor.count - 1
    local new_ent = swap_entity_tier(entry, incoming, player)
    if new_ent and new_ent.valid then open_panel(player, new_ent) end
    return
  end

  -- 2. Empty click while installed -> remove back to cursor / inventory / Hub
  if entry.controller then
    if store_controller(player, entity, entry.controller) then
      local new_ent = swap_entity_tier(entry, nil, player)
      if new_ent and new_ent.valid then open_panel(player, new_ent) end
    else
      player.print("[" .. fam.title .. "] Inventory / Hub full — cannot remove controller.")
    end
    return
  end

  -- 3. Empty click while empty -> pull best matching controller from inventory or Hub
  local pulled = pull_best_controller(get_source_inventories(player, entity), fam)
  if pulled then
    local new_ent = swap_entity_tier(entry, pulled, player)
    if new_ent and new_ent.valid then open_panel(player, new_ent) end
  else
    player.print("[" .. fam.title .. "] No matching controller found in inventory or Platform Hub.")
  end
end

return R