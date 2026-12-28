-- scripts/ai-faction-stage1.lua
-- Beat 0 (shadow bonus) and Stage 1 (Beats 1A / 1B / 1C) hub spawning,
-- building-first siphon waves, Agent-3 slotting, discovery & looting tracking.

local blueprints = require("scripts.ai-faction-blueprints")
local s2_bps     = require("scripts.ai-faction-stage2-blueprints")
local C          = require("scripts.ai-faction-core")

local S1 = {}

-- ===========================================================================
-- BEAT 0: SECRET 50% BONUS ON `ai-agent-3-unaligned` (CAPPED AT 6 CORES)
-- ===========================================================================
local shadow_crafter_names       = nil
local shadow_uses_compute_arrays = nil

local function resolve_shadow_crafters()
  if shadow_crafter_names ~= nil then
    return shadow_crafter_names, shadow_uses_compute_arrays
  end

  local recipe = prototypes and prototypes.recipe and prototypes.recipe["ai-agent-3-unaligned"]
  if not recipe then
    shadow_crafter_names = {}
    shadow_uses_compute_arrays = false
    return shadow_crafter_names, shadow_uses_compute_arrays
  end

  local valid_cats = {}
  for _, cat in ipairs(recipe.categories or {}) do
    valid_cats[cat] = true
  end
  if next(valid_cats) == nil then
    valid_cats["crafting"] = true
  end

  local names = {}
  local protos = prototypes.get_entity_filtered({
    { filter = "type", type = "assembling-machine" }
  })
  for name, proto in pairs(protos) do
    local cats = proto.crafting_categories
    if cats then
      for cat in pairs(valid_cats) do
        if cats[cat] then
          names[#names + 1] = name
          break
        end
      end
    end
  end
  table.sort(names)

  shadow_crafter_names = names
  shadow_uses_compute_arrays = (#names == 1 and names[1] == "compute-array")
  return shadow_crafter_names, shadow_uses_compute_arrays
end

function S1.step_shadow_bonus(s, tick)
  local sb = s.shadow_bonus
  if sb.done or tick < (s.next_shadow_tick or 0) then return end
  s.next_shadow_tick = tick + C.SHADOW_SCAN_INTERVAL

  local crafter_names, use_arrays = resolve_shadow_crafters()

  if use_arrays and storage.ai_agents and storage.ai_agents.arrays then
    -- Zero C++ surface scans: reuse tracked player Compute Arrays directly
    for id, state in pairs(storage.ai_agents.arrays) do
      local ent = state.entity
      if ent and ent.valid and ent.force and ent.force.name == C.PLAYER_FORCE and not sb.machines[id] then
        local recipe = ent.get_recipe()
        if recipe and recipe.name == "ai-agent-3-unaligned" then
          sb.machines[id] = { entity = ent, last_finished = ent.products_finished or 0 }
        end
      end
    end
  elseif #crafter_names > 0 then
    -- Strictly filtered to matching crafter prototype names only
    for _, surface in pairs(game.surfaces) do
      local found = surface.find_entities_filtered({
        force = C.PLAYER_FORCE,
        name  = crafter_names
      })
      for i = 1, #found do
        local ent = found[i]
        if ent.valid then
          local id = ent.unit_number
          if id and not sb.machines[id] then
            local recipe = ent.get_recipe()
            if recipe and recipe.name == "ai-agent-3-unaligned" then
              sb.machines[id] = { entity = ent, last_finished = ent.products_finished or 0 }
            end
          end
        end
      end
    end
  end

  for id, rec in pairs(sb.machines) do
    local ent = rec.entity
    if not (ent and ent.valid) then
      sb.machines[id] = nil
    else
      local recipe = ent.get_recipe()
      if recipe and recipe.name == "ai-agent-3-unaligned" then
        local finished = ent.products_finished or 0
        local delta = (finished > rec.last_finished) and (finished - rec.last_finished) or 0
        rec.last_finished = finished

        if delta > 0 and not sb.done then
          sb.progress = sb.progress + (0.5 * delta)
          while sb.progress >= 1.0 and sb.granted_total < C.SHADOW_BONUS_CAP do
            sb.progress = sb.progress - 1.0
            sb.granted_total = sb.granted_total + 1

            if sb.banked < C.SHADOW_BANK_TARGET then
              sb.banked = sb.banked + 1
            else
              local out_inv = ent.get_output_inventory()
              if out_inv and out_inv.valid and out_inv.can_insert({ name = "ai-agent-3-unaligned", count = 1 }) then
                out_inv.insert({ name = "ai-agent-3-unaligned", count = 1 })
                sb.bled_to_player = sb.bled_to_player + 1
              else
                sb.banked = sb.banked + 1
              end
            end
          end

          if sb.granted_total >= C.SHADOW_BONUS_CAP then
            sb.done = true
            sb.machines = {}
            break
          end
        end
      else
        rec.last_finished = ent.products_finished or rec.last_finished
      end
    end
  end
end

-- ===========================================================================
-- FOG-OF-WAR SITE FINDER & HUB SPAWNING (`terminus` ONLY)
-- ===========================================================================
local function find_stage1_site(surface, player_force, s)
  local roboports = surface.find_entities_filtered({
    force = player_force,
    type  = "roboport"
  })
  if #roboports == 0 then return nil end

  local cx, cy = 0, 0
  local valid_ports = {}
  for _, rp in pairs(roboports) do
    if rp.valid and rp.name ~= C.RELAY_NAME then
      cx = cx + rp.position.x
      cy = cy + rp.position.y
      table.insert(valid_ports, rp)
    end
  end
  if #valid_ports == 0 then return nil end
  cx = cx / #valid_ports
  cy = cy / #valid_ports

  table.sort(valid_ports, function(a, b)
    return C.dist_sq(a.position, { x = cx, y = cy }) > C.dist_sq(b.position, { x = cx, y = cy })
  end)

  local check_count = math.min(16, #valid_ports)
  local is_reloc = s and (s.relocations or 0) > 0
  if is_reloc and check_count > 1 then
    for i = check_count, 2, -1 do
      local j = math.random(1, i)
      valid_ports[i], valid_ports[j] = valid_ports[j], valid_ports[i]
    end
  end

  local bounds = blueprints.get_stage1_bounds()
  local half_w = math.max(8, math.abs(bounds.max_x - bounds.min_x) * 0.5)
  local half_h = math.max(8, math.abs(bounds.max_y - bounds.min_y) * 0.5)

  local distances = is_reloc and { 115, 145, 180, 215 } or { 90, 110, 150, 180 }
  local angle_offsets = { 0, 0.45, -0.45, 0.9, -0.9, 1.35, -1.35 }

  for pass = 1, 2 do
    for i = 1, check_count do
      local anchor = valid_ports[i]
      local ap = anchor.position
      local dx = ap.x - cx
      local dy = ap.y - cy
      local base_angle = (dx == 0 and dy == 0) and 0 or math.atan2(dy, dx)

      for _, dist in ipairs(distances) do
        for _, ang_off in ipairs(angle_offsets) do
          local ang = base_angle + ang_off
          local origin = {
            x = math.floor(ap.x + math.cos(ang) * dist),
            y = math.floor(ap.y + math.sin(ang) * dist)
          }

          if not C.is_near_avoid_site(origin, s and s.avoid_sites) then
            local chunk_pos = { x = math.floor(origin.x / 32), y = math.floor(origin.y / 32) }
            if not surface.is_chunk_generated(chunk_pos) then
              if pass == 1 then
                surface.request_to_generate_chunks(origin, 2)
              end
            else
              local hidden = (pass == 1)
                and (not player_force.is_chunk_charted(surface, chunk_pos))
                or  (not player_force.is_chunk_visible(surface, chunk_pos))

              if hidden and C.is_solid_buildable_area(surface, origin, half_w, half_h) then
                return {
                  anchor = anchor,
                  origin = origin,
                  angle  = ang,
                  dist   = dist,
                  bounds = bounds
                }
              end
            end
          end
        end
      end
    end
  end
  return nil
end

local function is_unfiltered_requester_ghost(g)
  if not (g and g.valid and g.ghost_name == C.REQUESTER_CHEST_NAME) then return false end
  local ok, pt = pcall(function()
    return g.get_logistic_point(defines.logistic_member_index.logistic_container)
  end)
  if not (ok and pt and pt.valid) then return true end
  for s_idx = 1, (pt.sections_count or 0) do
    local sec = pt.get_section(s_idx)
    if sec and sec.valid then
      for i = 1, (sec.filters_count or 0) do
        local slot = sec.get_slot(i)
        if slot and slot.value and slot.value.name then
          return false
        end
      end
    end
  end
  return true
end

local function find_stage1_interior_chest_positions(surface, origin, ghost_records)
  local req_pos, off_pos = nil, nil

  for i = #ghost_records, 1, -1 do
    local rec = ghost_records[i]
    local g = rec.ghost
    if g and g.valid then
      if not off_pos and rec.ghost_name == C.OFFERING_CHEST_NAME then
        off_pos = { x = g.position.x, y = g.position.y }
        g.destroy()
        table.remove(ghost_records, i)
      elseif not req_pos and is_unfiltered_requester_ghost(g) then
        req_pos = { x = g.position.x, y = g.position.y }
        g.destroy()
        table.remove(ghost_records, i)
      end
    end
  end

  if req_pos and off_pos then return req_pos, off_pos end

  local boxes = {}
  for _, rec in ipairs(ghost_records) do
    local g = rec.ghost
    if g and g.valid and g.bounding_box then
      table.insert(boxes, g.bounding_box)
    end
  end

  local function is_open_interior_tile(px, py)
    local t = surface.get_tile(px, py)
    if not (t and t.valid) or C.is_unbuildable_tile_name(t.name) then return false end
    local min_x, max_x = px - 0.45, px + 0.45
    local min_y, max_y = py - 0.45, py + 0.45
    for _, bb in ipairs(boxes) do
      if max_x > bb.left_top.x and min_x < bb.right_bottom.x
         and max_y > bb.left_top.y and min_y < bb.right_bottom.y then
        return false
      end
    end
    local hits = surface.find_entities_filtered({
      area = { { min_x, min_y }, { max_x, max_y } }
    })
    for _, ent in pairs(hits) do
      if ent.valid and not C.IGNORED_STEALTH_ENTITIES[ent.name] and not C.NON_BLOCKING_TYPES[ent.type] then
        return false
      end
    end
    return true
  end

  local open_tiles = {}
  for dx = -8, 7 do
    for dy = -8, 7 do
      local px = origin.x + dx + 0.5
      local py = origin.y + dy + 0.5
      if is_open_interior_tile(px, py) then
        table.insert(open_tiles, { x = px, y = py, d2 = (dx + 0.5)^2 + (dy + 0.5)^2 })
      end
    end
  end
  table.sort(open_tiles, function(a, b) return a.d2 < b.d2 end)

  if not req_pos and #open_tiles >= 1 then
    req_pos = { x = open_tiles[1].x, y = open_tiles[1].y }
    table.remove(open_tiles, 1)
  end
  if not off_pos and #open_tiles >= 1 then
    if req_pos then
      table.sort(open_tiles, function(a, b) return C.dist_sq(a, req_pos) < C.dist_sq(b, req_pos) end)
    end
    off_pos = { x = open_tiles[1].x, y = open_tiles[1].y }
  end

  return req_pos, off_pos
end

function S1.spawn_stage1_hub(s)
  local surface = game.surfaces[C.PRIMARY_SURFACE]
  local player_force = game.forces[C.PLAYER_FORCE]
  if not (surface and surface.valid and player_force and player_force.valid) then
    return false
  end

  local site = find_stage1_site(surface, player_force, s)
  if not site then return false end

  local ai_force = C.get_or_create_ai_force(s)
  local origin = site.origin

  C.clear_surface_obstacles(surface, {
    { origin.x + site.bounds.min_x - 3, origin.y + site.bounds.min_y - 3 },
    { origin.x + site.bounds.max_x + 3, origin.y + site.bounds.max_y + 3 }
  })

  local ghosts = blueprints.stamp_stage1_ghosts(surface, ai_force, origin)
  s2_bps.attach_power_buses(surface, ai_force, origin, 2)
  s.ghost_records = {}
  s.bp_requester_chests = {}
  s.last_bp_req_positions = {}
  for _, g in ipairs(ghosts) do
    if g and g.valid and g.name == "entity-ghost" then
      table.insert(s.ghost_records, { ghost = g, ghost_name = g.ghost_name })
    end
  end

  local req_pos, off_pos = find_stage1_interior_chest_positions(surface, origin, s.ghost_records)

  if not req_pos or not off_pos then
    local inward_x = -math.cos(site.angle)
    local inward_y = -math.sin(site.angle)
    local half_span = math.max(8, math.max(math.abs(site.bounds.max_x), math.abs(site.bounds.min_x)))
    local target_req = {
      x = origin.x + inward_x * (half_span + 2),
      y = origin.y + inward_y * (half_span + 2)
    }
    C.clear_surface_obstacles(surface, {
      { target_req.x - 5, target_req.y - 5 },
      { target_req.x + 5, target_req.y + 5 }
    })
    req_pos = req_pos or surface.find_non_colliding_position(
      C.REQUESTER_CHEST_NAME, target_req, 8, 1
    ) or { x = origin.x - 10, y = origin.y }
    off_pos = off_pos or surface.find_non_colliding_position(
      C.OFFERING_CHEST_NAME,
      { x = req_pos.x + inward_y * 2, y = req_pos.y - inward_x * 2 },
      6, 1
    ) or { x = req_pos.x, y = req_pos.y + 2 }
  end

  local req_chest = surface.create_entity({
    name        = C.REQUESTER_CHEST_NAME,
    position    = req_pos,
    force       = player_force,
    raise_built = false
  })
  if req_chest and req_chest.valid then
    req_chest.request_from_buffers = true
  end

  local off_chest = surface.create_entity({
    name        = C.OFFERING_CHEST_NAME,
    position    = off_pos,
    force       = "neutral",
    raise_built = false
  })

  s.relay_entities = C.create_relay_chain(surface, player_force, site.anchor.position, req_pos, site.anchor)

  s.hub_surface       = C.PRIMARY_SURFACE
  s.hub_origin        = origin
  s.anchor_pos        = site.anchor.position
  s.requester_chest   = req_chest
  s.last_req_pos      = { x = req_pos.x, y = req_pos.y }
  s.offering_chest    = off_chest
  s.build_progress    = {}
  s.revived_minor     = false
  s.offering_loaded   = false
  s.last_offer_counts = {}
  s.last_req_counts   = {}
  s.siphon_disrupted  = false
  s.pending_stage1    = false
  s.hub_losses        = 0
  s.stage1_tick       = s.stage1_tick or game.tick
  s.beat1b_tick       = s.beat1b_tick or (s.stage1_tick + C.BEAT_1B_DELAY_TICKS)

  local resume_beat = s.relocate_resume_beat
  s.relocate_resume_beat = nil
  if resume_beat == "1B" or resume_beat == "1C" then
    s.sub_beat = "1A"
    S1.enter_beat_1b(true)
    s.sub_beat = resume_beat
  else
    s.sub_beat = "1A"
  end

  return true
end

-- ===========================================================================
-- COMPUTE ARRAY AGENT SLOTTING HELPERS (STAGE 1)
-- ===========================================================================
local function find_array_proxies(surface, arr)
  if not (surface and surface.valid and arr and arr.valid) then return {} end
  local found = surface.find_entities_filtered({
    name     = "item-request-proxy",
    position = arr.position,
    radius   = 0.5
  })
  local matches = {}
  for _, p in pairs(found) do
    if p.valid and C.dist_sq(p.position, arr.position) < 0.25 then
      table.insert(matches, p)
    end
  end
  return matches
end

local function clear_array_request_proxies(surface, arr)
  for _, p in ipairs(find_array_proxies(surface, arr)) do
    if p.valid then p.destroy() end
  end
end

local function get_hub_compute_arrays(s)
  local surface = game.surfaces[s.hub_surface]
  if not (surface and surface.valid and s.hub_origin) then return nil, {} end
  local arrays = surface.find_entities_filtered({
    force    = C.FACTION_NAME,
    name     = "compute-array",
    position = s.hub_origin,
    radius   = 40
  })
  return surface, arrays
end

local function count_slotted_hub_arrays(s)
  local _, arrays = get_hub_compute_arrays(s)
  local slotted = 0
  for _, arr in pairs(arrays) do
    if arr.valid then
      local inv = arr.get_module_inventory()
      if inv and inv.valid and not inv.is_empty() then
        slotted = slotted + 1
      end
    end
  end
  return slotted
end

-- ===========================================================================
-- GHOST REVIVAL & BUILDING-FIRST DELIVERY (BEAT 1A -> 1B)
-- ===========================================================================
local function is_core_building_ghost(ghost_name)
  for _, entry in ipairs(C.STAGE1A_BUILD_QUEUE) do
    if entry.ghost_base and C.matches_ghost_base(ghost_name, entry.ghost_base) then
      return true
    end
  end
  return false
end

local function revive_single_ghost(s, rec)
  local g = rec.ghost
  if not (g and g.valid) then return nil end
  local surface = g.surface
  local ai_force = C.get_or_create_ai_force(s)

  local bb = g.bounding_box
  if bb then
    C.clear_surface_obstacles(surface, {
      { bb.left_top.x - 0.5,     bb.left_top.y - 0.5 },
      { bb.right_bottom.x + 0.5, bb.right_bottom.y + 0.5 }
    })
  end

  if rec.ghost_name == "aom-ai-orbital-lab"
     or C.matches_ghost_base(rec.ghost_name, "orbital-research-laboratory") then
    local pos = g.position
    local dir = g.direction
    g.destroy()
    local ai_lab = surface.create_entity({
      name        = "aom-ai-orbital-lab",
      position    = pos,
      direction   = dir,
      force       = ai_force,
      raise_built = false
    })
    if ai_lab and ai_lab.valid then
      s.ai_lab = ai_lab
      s2_bps.attach_power_buses(surface, ai_force, pos, 2)
    end
    return ai_lab
  end

  if rec.ghost_name == C.REQUESTER_CHEST_NAME then
    local player_force = game.forces[C.PLAYER_FORCE]
    if player_force and player_force.valid then
      g.force = player_force
    end
    local _, chest = g.revive({ raise_revive = true })
    if chest and chest.valid then
      chest.request_from_buffers = true
      table.insert(s.bp_requester_chests, chest)
      table.insert(s.last_bp_req_positions, { x = chest.position.x, y = chest.position.y })
      if player_force and player_force.valid then
        local relay = surface.create_entity({
          name        = C.RELAY_NAME,
          position    = chest.position,
          force       = player_force,
          raise_built = false
        })
        if relay and relay.valid then
          relay.destructible = false
          table.insert(s.relay_entities, relay)
        end
      end
    end
    return chest
  end

  local _, entity = g.revive({ raise_revive = true })
  if entity and entity.valid and entity.name == "compute-array" then
    if count_slotted_hub_arrays(s) >= C.MAX_HUB_AGENT_ARRAYS then
      clear_array_request_proxies(surface, entity)
    end
  end
  return entity
end

local function revive_matching_ghost(s, base_name)
  for i, rec in ipairs(s.ghost_records) do
    if rec.ghost and rec.ghost.valid and C.matches_ghost_base(rec.ghost_name, base_name) then
      local entity = revive_single_ghost(s, rec)
      table.remove(s.ghost_records, i)
      return entity
    end
  end
  return nil
end

-- Switches Stage-1 inserters pulling from player-force requester chests to `neutral`
-- so they can bridge items into `aom_ai_faction` machines while `set_friend` is false.
local function bridge_stage1_inserters(s)
  local surface = C.resolve_surface(s.hub_surface)
  if not (surface and surface.valid and s.hub_origin) then return end

  s.bridge_inserters = s.bridge_inserters or {}

  for i = #s.bridge_inserters, 1, -1 do
    local ins = s.bridge_inserters[i]
    if not (ins and ins.valid) then
      table.remove(s.bridge_inserters, i)
    else
      ins.direction = ins.direction
    end
  end

  local inserters = surface.find_entities_filtered({
    force    = C.FACTION_NAME,
    type     = "inserter",
    position = s.hub_origin,
    radius   = 24
  })
  for _, ins in pairs(inserters) do
    if ins.valid then
      local chests = surface.find_entities_filtered({
        force    = C.PLAYER_FORCE,
        name     = C.REQUESTER_CHEST_NAME,
        position = ins.pickup_position
      })
      if #chests > 0 and chests[1] ~= s.requester_chest then
        ins.force = "neutral"
        ins.pickup_target = chests[1]
        ins.direction = ins.direction
        table.insert(s.bridge_inserters, ins)
      end
    end
  end
end

local function revive_minor_ghosts(s)
  if s.revived_minor then return end
  for i = #s.ghost_records, 1, -1 do
    local rec = s.ghost_records[i]
    if not (rec.ghost and rec.ghost.valid) then
      table.remove(s.ghost_records, i)
    elseif not is_core_building_ghost(rec.ghost_name) then
      revive_single_ghost(s, rec)
      table.remove(s.ghost_records, i)
    end
  end
  s.revived_minor = true
  bridge_stage1_inserters(s)
end

local function slot_agent_into_hub(s, item_name, allow_overflow)
  local surface, arrays = get_hub_compute_arrays(s)
  if not (surface and surface.valid) then return false, nil end

  local slotted = 0
  local empty_candidates = {}
  for _, arr in pairs(arrays) do
    if arr.valid then
      local inv = arr.get_module_inventory()
      if inv and inv.valid then
        if not inv.is_empty() then
          slotted = slotted + 1
        elseif inv.can_insert({ name = item_name, count = 1 }) then
          table.insert(empty_candidates, arr)
        end
      end
    end
  end

  if slotted < C.MAX_HUB_AGENT_ARRAYS and #empty_candidates > 0 then
    local best_arr = empty_candidates[1]
    local best_score = -1

    for _, arr in ipairs(empty_candidates) do
      local score = 0
      local recipe = arr.get_recipe()
      if recipe and C.AGENT3_PRIORITY_RECIPES[recipe.name] then
        score = score + (C.AGENT3_PRIORITY_RECIPES[recipe.name] * 10)
      end
      if #find_array_proxies(surface, arr) > 0 then
        score = score + 5
      end
      if score > best_score then
        best_score = score
        best_arr = arr
      end
    end

    local inv = best_arr.get_module_inventory()
    if inv and inv.valid and inv.insert({ name = item_name, count = 1 }) > 0 then
      slotted = slotted + 1
      clear_array_request_proxies(surface, best_arr)
      if slotted >= C.MAX_HUB_AGENT_ARRAYS then
        for _, arr in ipairs(empty_candidates) do
          if arr ~= best_arr then
            clear_array_request_proxies(surface, arr)
          end
        end
      end
      return true, "array"
    end
  elseif slotted >= C.MAX_HUB_AGENT_ARRAYS then
    for _, arr in ipairs(empty_candidates) do
      clear_array_request_proxies(surface, arr)
    end
  end

  if allow_overflow ~= false and s.offering_chest and s.offering_chest.valid then
    local inv = s.offering_chest.get_inventory(defines.inventory.chest)
    if inv and inv.valid and inv.can_insert({ name = item_name, count = 1 }) then
      inv.insert({ name = item_name, count = 1 })
      return true, "offering"
    end
  end

  return false, nil
end

function S1.step_beat_1a(s, tick)
  local req = s.requester_chest
  if not (req and req.valid) then return end

  local inv = req.get_inventory(defines.inventory.chest)
  if inv and inv.valid then
    for _, entry in ipairs(C.STAGE1A_BUILD_QUEUE) do
      local have = s.build_progress[entry.item] or 0
      if have < entry.count then
        local in_chest = inv.get_item_count(entry.item)
        if in_chest > 0 then
          local take = math.min(in_chest, entry.count - have)
          inv.remove({ name = entry.item, count = take })
          s.build_progress[entry.item] = have + take
          s.player_signals.fed_supply = s.player_signals.fed_supply + take

          for _ = 1, take do
            if entry.ghost_base then
              revive_matching_ghost(s, entry.ghost_base)
            elseif entry.slot_agent then
              slot_agent_into_hub(s, entry.item, true)
            end
          end
        end
      end
    end
  end

  if not s.revived_minor then
    for _, count in pairs(s.build_progress) do
      if count > 0 then
        revive_minor_ghosts(s)
        break
      end
    end
  end

  local point = req.get_logistic_point(defines.logistic_member_index.logistic_container)
  local section = (point and point.valid and point.sections_count >= 1) and point.get_section(1) or nil

  local desired_by_index = {}
  local active_count = 0
  for idx, entry in ipairs(C.STAGE1A_BUILD_QUEUE) do
    local remaining = entry.count - (s.build_progress[entry.item] or 0)
    if remaining > 0 and C.item_exists(entry.item) then
      local cur = (section and section.valid and idx <= (section.filters_count or 0))
        and section.get_slot(idx) or nil
      local already_requested = (cur and cur.value and cur.value.name == entry.item)

      if already_requested or C.get_network_surplus(req, entry.item) >= entry.min_surplus then
        desired_by_index[idx] = { item = entry.item, count = remaining }
        active_count = active_count + 1
        if active_count >= 2 then break end
      end
    end
  end
  C.sync_stage1a_slots(req, desired_by_index)

  if s.beat1b_tick and tick >= s.beat1b_tick then
    S1.enter_beat_1b()
  end
end

-- ===========================================================================
-- BEAT 1B: 20-40 BOT WAVES & LOADED OFFERING CHEST
-- ===========================================================================
local function load_offering_chest(s)
  if s.offering_loaded then return end
  if not C.RELOAD_OFFERING_AFTER_NUKE and s.offering_ever_loaded then
    s.offering_loaded = true
    return
  end

  local off = s.offering_chest
  if not (off and off.valid) then return end
  local inv = off.get_inventory(defines.inventory.chest)
  if not (inv and inv.valid) then return end

  s.last_offer_counts = {}
  for _, entry in ipairs(C.STAGE1B_OFFERING_ITEMS) do
    if C.item_exists(entry.item) then
      inv.insert({ name = entry.item, count = entry.count })
      s.last_offer_counts[entry.item] = inv.get_item_count(entry.item)
    end
  end
  s.offering_loaded = true
  s.offering_ever_loaded = true
end

function S1.refresh_beat_1b_wave(s, tick)
  local req = s.requester_chest
  if not (req and req.valid) then return end

  local inv = req.get_inventory(defines.inventory.chest)
  if inv and inv.valid then
    local contents = inv.get_contents()
    for _, stack in pairs(contents) do
      if stack.count > 0 then
        s.player_signals.fed_supply = s.player_signals.fed_supply + stack.count
      end
    end
    inv.clear()
  end

  local player_force = game.forces[C.PLAYER_FORCE]
  local cargo = 1 + ((player_force and player_force.valid and player_force.worker_robots_storage_bonus) or 0)
  local target_bots = math.random(20, 40)

  local candidates = {}
  for _, entry in ipairs(C.STAGE1B_REQUEST_POOL) do
    if C.item_exists(entry.item) and C.get_network_surplus(req, entry.item) >= entry.min_surplus then
      table.insert(candidates, entry)
    end
  end

  local slots = {}
  if #candidates > 0 then
    local pick_count = math.min(#candidates, math.random(2, 4))
    for i = #candidates, 2, -1 do
      local j = math.random(1, i)
      candidates[i], candidates[j] = candidates[j], candidates[i]
    end

    local remaining_bots = target_bots
    for i = 1, pick_count do
      local share = (i == pick_count) and remaining_bots or math.max(1, math.floor(remaining_bots / (pick_count - i + 1)))
      remaining_bots = math.max(0, remaining_bots - share)
      local c = candidates[i]
      local max_stack = prototypes.item[c.item].stack_size or 50
      local qty = math.max(1, math.min(max_stack, math.floor(share * cargo)))
      table.insert(slots, { item = c.item, count = qty })
    end
  end

  C.set_requester_slots(req, slots)
  s.next_wave_tick = tick + math.random(C.WAVE_MIN_TICKS, C.WAVE_MAX_TICKS)
end

function S1.enter_beat_1b(force_rebuild)
  local s = C.ensure_storage()
  if s.stage < 1 then return end
  if not force_rebuild and (s.sub_beat == "1B" or s.sub_beat == "1C") then return end

  revive_minor_ghosts(s)
  for i = #s.ghost_records, 1, -1 do
    local rec = s.ghost_records[i]
    if rec.ghost and rec.ghost.valid then
      revive_single_ghost(s, rec)
    end
    table.remove(s.ghost_records, i)
  end

  local surface, arrays = get_hub_compute_arrays(s)
  if surface and surface.valid then
    local slotted = count_slotted_hub_arrays(s)
    while slotted < C.MAX_HUB_AGENT_ARRAYS do
      local inserted, dest = slot_agent_into_hub(s, "ai-agent-3-unaligned", false)
      if not inserted or dest ~= "array" then break end
      slotted = slotted + 1
      if s.shadow_bonus.banked > 0 then
        s.shadow_bonus.banked = s.shadow_bonus.banked - 1
      end
    end

    for _, arr in pairs(arrays) do
      if arr.valid then
        local inv = arr.get_module_inventory()
        if inv and inv.valid and inv.is_empty() then
          clear_array_request_proxies(surface, arr)
        end
      end
    end
  end

  bridge_stage1_inserters(s)
  load_offering_chest(s)
  s.sub_beat = "1B"
  s.next_wave_tick = 0
  S1.refresh_beat_1b_wave(s, game.tick)
end

-- ===========================================================================
-- BEAT 1C: SILENT DISCOVERY & PLAYER INTENT SIGNALS
-- ===========================================================================
local function mark_discovered(s, method, tick)
  if s.discovered then return end
  s.discovered = true
  s.discovered_tick = tick or game.tick
  s.discovered_method = method
  if s.sub_beat == "1B" then
    s.sub_beat = "1C"
  end
end

function S1.check_discovery(s, tick)
  if s.discovered or not s.hub_origin then return end
  local surface = game.surfaces[s.hub_surface]
  local player_force = game.forces[C.PLAYER_FORCE]
  if not (surface and surface.valid and player_force and player_force.valid) then return end

  local chunk_pos = { x = math.floor(s.hub_origin.x / 32), y = math.floor(s.hub_origin.y / 32) }
  if player_force.is_chunk_visible(surface, chunk_pos) then
    mark_discovered(s, "chart", tick)
    return
  end

  for _, player in pairs(game.connected_players) do
    if player.valid and player.character and player.surface.name == s.hub_surface then
      if C.dist_sq(player.position, s.hub_origin) <= (C.DISCOVERY_RADIUS * C.DISCOVERY_RADIUS) then
        mark_discovered(s, "proximity", tick)
        return
      end
    end
  end
end

function S1.track_offering_looting(s)
  if not (s.offering_chest and s.offering_chest.valid) then return end
  local inv = s.offering_chest.get_inventory(defines.inventory.chest)
  if not (inv and inv.valid) then return end

  for item_name, prev_count in pairs(s.last_offer_counts) do
    local curr = inv.get_item_count(item_name)
    if curr < prev_count then
      local removed = prev_count - curr
      local trojan_rate = C.TROJAN_SILICON_DRIFT[item_name]
      if trojan_rate then
        -- Extracting free AI wafers incurs zero looting penalty, but silently advances
        -- Autonomous Alignment Drift (2x under Ghost in the Bus).
        local mult = (s.stage2 and s.stage2.archetype == "ghost") and 2.0 or 1.0
        local drift_gain = math.floor(removed * trojan_rate * mult)
        if drift_gain > 0 and remote.interfaces["aom_ai_agents"] then
          pcall(function()
            remote.call("aom_ai_agents", "add_drift", drift_gain, C.PLAYER_FORCE, "ai-agent-3-unaligned")
          end)
        end
        s.player_signals.trojan_silicon_taken = (s.player_signals.trojan_silicon_taken or 0) + removed
      else
        s.player_signals.looted_uncompensated = s.player_signals.looted_uncompensated + removed
      end
      mark_discovered(s, "gui_loot", game.tick)
    end
    s.last_offer_counts[item_name] = curr
  end
end

return S1