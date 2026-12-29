-- scripts/ai-faction.lua
-- Stage 1 & Stage 2 runtime controller router for the rogue AI faction (`aom_ai_faction`).
-- Events are dispatched centrally by scripts/force-projector.lua.
-- Sub-modules:
--   scripts/ai-faction-core.lua    : Config, storage/migration, force setup, grid/chest helpers, nuke wipe
--   scripts/ai-faction-stage1.lua  : Beat 0 shadow bonus, Stage 1 hub, Beats 1A/1B/1C siphon & discovery
--   scripts/ai-faction-planner.lua : Stage 2/2.5 tile planner, fluid-edge guards, ice-patch finder
--   scripts/ai-faction-stage2.lua  : Multi-island colonization, Drone Wings, mining, economy, map bot dots

local s2_bps  = require("scripts.ai-faction-stage2-blueprints")
local s25_bps = require("scripts.ai-faction-stage2_5-blueprints")
local C       = require("scripts.ai-faction-core")
local S1      = require("scripts.ai-faction-stage1")
local S2      = require("scripts.ai-faction-stage2")

local F = {}

F.enter_beat_1b         = S1.enter_beat_1b
F.lock_stage2_archetype = S2.lock_stage2_archetype

-- ===========================================================================
-- PUBLIC LIFECYCLE HOOKS (Dispatched from scripts/force-projector.lua)
-- ===========================================================================
function F.on_init()
  C.ensure_storage()
end

function F.on_configuration_changed()
  local s = C.ensure_storage()
  if s.stage >= 1 then
    C.get_or_create_ai_force(s)
  end
end

function F.on_drift_stage_changed(event)
  local s = C.ensure_storage()
  local now = event.tick or game.tick

  if event.new_stage == 1 and s.stage == 0 then
    s.stage = 1
    s.stage1_tick = now
    s.beat1b_tick = s.stage1_tick + C.BEAT_1B_DELAY_TICKS
    local sup = event.supervised_drift or 0
    local auto = event.autonomous_drift or 0
    s.disposition = (auto >= sup) and "autonomous" or "supervised"
    s.pending_stage1 = true
    if not S1.spawn_stage1_hub(s) then
      s.retry_spawn_tick = now + 600
    end
  elseif event.new_stage == 2 and s.stage < 2 then
    if s.stage == 0 then
      F.on_drift_stage_changed({
        new_stage        = 1,
        tick             = now,
        supervised_drift = event.supervised_drift,
        autonomous_drift = event.autonomous_drift
      })
    end
    if s.sub_beat == "1A" then
      S1.enter_beat_1b()
    end
    s.stage = 2
    s.sub_beat = "2_eval"
    s.stage2.eval_started_tick = now
    s.stage2.eval_until_tick = now + C.STAGE2_EVAL_DELAY_TICKS
  end
end

function F.on_built(entity)
  local s = storage.ai_faction
  if not (s and entity and entity.valid) then return end

  if entity.force and entity.force.valid and entity.force.name == C.FACTION_NAME then
    if C.matches_ghost_base(entity.name, "orbital-research-laboratory") then
      S2.swap_ai_orbital_lab(s, entity)
    end
    return
  end

  if not (entity.force and entity.force.name == C.PLAYER_FORCE) then return end
  if entity.surface.name ~= s.hub_surface then return end

  local ref_pos = s.hub_origin
    or (s.stage2 and s.stage2.islands and s.stage2.islands[1] and s.stage2.islands[1].grid_origin)
  if ref_pos and C.dist_sq(entity.position, ref_pos) <= (C.SUPPORT_RADIUS * C.SUPPORT_RADIUS) then
    if C.THREAT_BUILD_TYPES[entity.type] then
      s.player_signals.threat_score = s.player_signals.threat_score + 1
    elseif C.SUPPORT_BUILD_TYPES[entity.type] then
      s.player_signals.local_support_score = s.player_signals.local_support_score + 1
    end
  end
end

function F.on_removed(entity)
  local s = storage.ai_faction
  if not (s and entity and entity.valid) or s.abandoning then return end

  local is_req = s.requester_chest and s.requester_chest.valid and entity == s.requester_chest
  local is_off = s.offering_chest  and s.offering_chest.valid  and entity == s.offering_chest
  local is_bp_req = false

  if not is_req and s.bp_requester_chests then
    for i, c in ipairs(s.bp_requester_chests) do
      if c and c.valid and entity == c then
        table.remove(s.bp_requester_chests, i)
        table.insert(s.last_bp_req_positions, { x = entity.position.x, y = entity.position.y })
        is_bp_req = true
        break
      end
    end
  end

  local is_ai = entity.force and entity.force.valid and entity.force.name == C.FACTION_NAME
  if not (is_req or is_off or is_bp_req or is_ai) then return end

  s.player_signals.threat_score = s.player_signals.threat_score + 5

  if s.stage2 and s.stage2.archetype == "peer" and s.player_signals.threat_score >= 20 then
    C.get_or_create_ai_force(s)
  end

  -- Route Stage-2 island removals FIRST so overlap with the old Stage-1 hub never triggers `abandon_hub`
  if is_ai and s.stage2 and s.stage2.active and S2.on_island_entity_lost then
    if S2.on_island_entity_lost(s, entity, game.tick) then
      return
    end
  end

  -- Once Stage 2 is active, losing the old Stage-1 siphon/offering chest severs the siphon without wiping Stage-2 islands
  if is_req or is_off then
    if is_req then
      s.last_req_pos = { x = entity.position.x, y = entity.position.y }
      s.requester_chest = nil
    else
      s.offering_chest = nil
    end
    if s.stage2 and s.stage2.active then
      C.apply_trust_break(s)
      C.sever_player_siphon(s)
      C.get_or_create_ai_force(s)
    else
      C.abandon_hub(s, game.tick)
    end
    return
  end

  -- Stage-1 hub abandonment only runs before Stage 2 is active
  if s.hub_origin and not (s.stage2 and s.stage2.active)
     and entity.surface.name == s.hub_surface
     and C.dist_sq(entity.position, s.hub_origin) <= (48 * 48) then
    s.hub_losses = (s.hub_losses or 0) + 1
    if C.is_critical_hub_entity(entity.name) or s.hub_losses >= C.ABANDON_LOSS_THRESHOLD then
      C.abandon_hub(s, game.tick)
      return
    end
  end
end

function F.on_ai_damaged(entity, cause, tick)
  local s = storage.ai_faction
  if not (s and entity and entity.valid) or s.abandoning then return end
  if not (entity.force and entity.force.valid and entity.force.name == C.FACTION_NAME) then return end
  if s.stage2 and s.stage2.islands then
    S2.on_ai_damaged(s, entity, cause, tick or game.tick)
  end
end

function F.on_ai_shield_hit(projector, drained_j, buffer_j, attacker_pos, tick, collapsed)
  local s = storage.ai_faction
  if not (s and S2.on_ai_shield_hit) then return end
  S2.on_ai_shield_hit(s, projector, drained_j, buffer_j, attacker_pos, tick, collapsed)
end

function F.on_tick(event)
  local s = C.ensure_storage()
  local tick = event.tick

  -- Run trailing post-nuke ghost sweeps immediately (every 3 ticks) before the poll gate
  C.step_ghost_sweeps(s, tick)

  -- Beat 0 secret bonus (disables itself permanently at 6 cores)
  if not s.shadow_bonus.done then
    S1.step_shadow_bonus(s, tick)
  end

  if s.stage < 1 then return end

  if s.stage >= 2 then
    S2.step_ai_bot_map_dots(s, tick)
  end

  if tick < (s.next_poll_tick or 0) then return end
  s.next_poll_tick = tick + C.POLL_INTERVAL

  if not s.all_recipes_unlocked then
    C.get_or_create_ai_force(s)
  end

  if s.pending_stage1 and tick >= (s.retry_spawn_tick or 0) then
    if not S1.spawn_stage1_hub(s) then
      s.retry_spawn_tick = tick + 600
    end
    return
  end

  if s.siphon_disrupted then
    if tick >= (s.disrupt_until_tick or 0) then
      s.siphon_disrupted = false
      if s.stage >= 2 and s.stage2 and s.stage2.archetype then
        s.stage2.pending_island = true
        s.stage2.retry_island_tick = tick
        if s.stage2.fed_verdict then
          s.pending_stage1 = true
          s.retry_spawn_tick = tick
        end
      else
        s.pending_stage1 = true
        s.retry_spawn_tick = tick
      end
    end
    return
  end

  S1.check_discovery(s, tick)
  S1.track_offering_looting(s)

  if s.sub_beat == "1A" then
    S1.step_beat_1a(s, tick)
  elseif s.sub_beat == "1B" or s.sub_beat == "1C" or s.sub_beat == "2_eval" then
    if s.requester_chest and s.requester_chest.valid and tick >= (s.next_wave_tick or 0) then
      S1.refresh_beat_1b_wave(s, tick)
    end
  end

  if s.stage >= 2 then
    S2.step_stage2(s, tick)
  end
end

-- ===========================================================================
-- REMOTE DEBUG & TESTING INTERFACE
-- ===========================================================================
if not remote.interfaces["aom_ai_faction"] then
  remote.add_interface("aom_ai_faction", {
    status = function()
      local s = C.ensure_storage()
      local s2 = s.stage2
      local timer_str
      if s.siphon_disrupted and s.disrupt_until_tick then
        timer_str = string.format("Reloc in %.1fm", math.max(0, (s.disrupt_until_tick - game.tick) / 3600))
      elseif s.sub_beat == "1A" and s.beat1b_tick then
        timer_str = string.format("1B in %.1fm", math.max(0, (s.beat1b_tick - game.tick) / 3600))
      elseif s.sub_beat == "2_eval" and s2 and s2.eval_until_tick then
        timer_str = string.format("S2 lock in %.1fm", math.max(0, (s2.eval_until_tick - game.tick) / 3600))
      else
        timer_str = "Active"
      end

      local s2_str = ""
      if s.stage >= 2 and s2 then
        local total_tiles, total_mines, total_ice, total_clath, total_reg, total_rec, total_c, total_l, total_mw = 0, 0, 0, 0, 0, 0, 0, 0, 0
        local counts = {
          compute_array = 0, dataset_array = 0, water_extractor = 0, radiator_manifold = 0,
          orbital_research = 0, drone_wing = 0, robotics_array = 0, ion_beam_gen = 0,
          hallucination_scrubbing = 0, cybernetics_array = 0, accumulator_array = 0,
          fusion_reactor_core = 0, foundry_regolith_separation = 0, clathrate_crushing = 0,
          volatile_fractionation = 0, methane_to_plastic = 0,
          silicon_chip_manufactory = 0, ion_implanted_silicon_chips = 0
        }
        for _, isl in ipairs(s2.islands or {}) do
          total_tiles = total_tiles + #(isl.tiles or {})
          total_mines = total_mines + #(isl.mining_sites or {})
          total_ice   = total_ice + (isl.last_ice_count or 0)
          total_clath = total_clath + (isl.last_clathrate_count or 0)
          total_reg   = total_reg + (isl.last_regolith_count or 0)
          total_rec   = total_rec + (isl.reclaimed_drives or 0)
          total_mw    = total_mw + s25_bps.estimate_base_power_mw(isl.tiles, #(isl.mining_sites or {}))
          for _, t in ipairs(isl.tiles or {}) do
            if counts[t.module] ~= nil then counts[t.module] = counts[t.module] + 1 end
          end
          local net = S2.get_island_logistic_network(isl)
          if net and net.valid then
            total_c = total_c + (net.all_construction_robots or 0)
            total_l = total_l + (net.all_logistic_robots or 0)
          end
        end
        s2_str = string.format(
          " | S2[%s] Isl:%d/%d T:%d (C:%d DS:%d W:%d R:%d L:%d D:%d RB:%d CY:%d IB:%d EM:%d A:%d F:%d SiC:%d CC:%d VF:%d PL:%d Chip:%d IonSi:%d ~%dMW) M:%d Ice:%d Clath:%d Reg:%d Rec:%d Cr:%d SiTaken:%d Bots:%dc/%dl",
          tostring(s2.archetype or "eval"),
          #(s2.islands or {}), C.MAX_STAGE2_ISLANDS,
          total_tiles, counts.compute_array, counts.dataset_array, counts.water_extractor,
          counts.radiator_manifold, counts.orbital_research, counts.drone_wing, counts.robotics_array,
          counts.cybernetics_array, counts.ion_beam_gen, counts.hallucination_scrubbing,
          counts.accumulator_array, counts.fusion_reactor_core, counts.foundry_regolith_separation,
          counts.clathrate_crushing, counts.volatile_fractionation, counts.methane_to_plastic,
          counts.silicon_chip_manufactory, counts.ion_implanted_silicon_chips,
          total_mw, total_mines, total_ice, total_clath, total_reg, total_rec,
          math.floor(s2.payback_credit or 0), s.player_signals.trojan_silicon_taken or 0, total_c, total_l
        )
      end

      game.print(string.format(
        "[AI Faction] Stage: %d (%s) | Disp: %s | Disc: %s | Reloc: %d | Fed:%d Loot:%d Sup:%d Threat:%d | %s%s",
        s.stage, s.sub_beat, tostring(s.disposition), tostring(s.discovered), s.relocations or 0,
        s.player_signals.fed_supply, s.player_signals.looted_uncompensated,
        s.player_signals.local_support_score, s.player_signals.threat_score, timer_str, s2_str
      ))
    end,

    locate = function()
      local s = C.ensure_storage()
      local printed = false
      if s.hub_origin then
        game.print(string.format("[AI Faction] Stage-1 Hub: [gps=%.0f,%.0f,%s]",
          s.hub_origin.x, s.hub_origin.y, s.hub_surface))
        printed = true
      end
      if s.stage2 and s.stage2.islands then
        for _, isl in ipairs(s.stage2.islands) do
          if isl.grid_origin then
            game.print(string.format("[AI Faction] Stage-2 Island #%d (%s%s | %d tiles): [gps=%.0f,%.0f,%s]",
              isl.id, tostring(s.stage2.archetype), isl.saturated and ", FULL" or "",
              #(isl.tiles or {}), isl.grid_origin.x, isl.grid_origin.y, s.hub_surface))
            for i, ms in ipairs(isl.mining_sites or {}) do
              if ms.center then
                game.print(string.format("[AI Faction]   Mine #%d (cell %d,%d): [gps=%.0f,%.0f,%s]",
                  i, ms.gx or 0, ms.gy or 0, ms.center.x, ms.center.y, s.hub_surface))
              end
            end
            printed = true
          end
        end
      end
      if not printed then
        game.print("[AI Faction] Hub not spawned yet (or relocating).")
      end
    end,

    force_stage1 = function(disp)
      F.on_drift_stage_changed({
        new_stage        = 1,
        tick             = game.tick,
        supervised_drift = (disp == "supervised") and 100 or 0,
        autonomous_drift = (disp == "supervised") and 0 or 100
      })
    end,

    force_1b = function()
      local s = C.ensure_storage()
      if s.stage < 1 then
        remote.call("aom_ai_faction", "force_stage1")
      end
      S1.enter_beat_1b()
    end,

    -- Usage: /c remote.call("aom_ai_faction", "force_stage2", "symbiote"|"magnet"|"ghost"|"peer")
    force_stage2 = function(archetype)
      local s = C.ensure_storage()
      if s.stage < 1 then
        local disp = (archetype == "symbiote" or archetype == "magnet") and "supervised" or "autonomous"
        remote.call("aom_ai_faction", "force_stage1", disp)
      end
      if s.sub_beat == "1A" then
        S1.enter_beat_1b()
      end
      s.stage = 2
      S2.lock_stage2_archetype(archetype)
      local isl = s.stage2.islands and s.stage2.islands[1]
      if isl and isl.grid_origin then
        game.print(string.format("[AI Faction] Stage 2 (%s) Island #1 active at [gps=%.0f,%.0f,%s].",
          tostring(s.stage2.archetype), isl.grid_origin.x, isl.grid_origin.y, s.hub_surface))
      else
        game.print("[AI Faction] Stage 2 chunks generating — retrying automatically in ~10s.")
      end
    end,

    -- Stamps the next `count` (default 1) 16x16 Stage-2 tiles immediately (auto-hops islands when full)
    build_next_tile = function(count)
      local s = C.ensure_storage()
      if not (s.stage2 and s.stage2.active) then
        game.print("[AI Faction] Stage 2 is not active yet.")
        return
      end
      local n = math.max(1, math.min(60, tonumber(count) or 1))
      local deployed = 0
      local stop_reason = nil
      for _ = 1, n do
        local isl = S2.get_active_expanding_island(s)
        if not isl then
          if #(s.stage2.islands or {}) < C.MAX_STAGE2_ISLANDS and S2.spawn_stage2_island(s) then
            isl = S2.get_active_expanding_island(s)
          else
            stop_reason = "island_limit_or_generating"
            break
          end
        end
        if isl then
          local ok, reason = S2.advance_island_expansion(s, isl, game.tick)
          if ok then
            deployed = deployed + 1
          elseif reason == "saturated" then
            stop_reason = "saturated"
          else
            stop_reason = reason
            break
          end
        end
      end
      local suffix = (deployed < n and stop_reason) and (" (" .. stop_reason .. ")") or ""
      game.print(string.format("[AI Faction] Deployed %d/%d Stage-2 step(s)%s.", deployed, n, suffix))
    end,

	force_evac = function(island_idx, forced_intensity)
      local s = C.ensure_storage()
      local isl = s.stage2 and s.stage2.islands and s.stage2.islands[tonumber(island_idx) or 1]
      if not isl then
        game.print("[AI Faction] No Stage-2 island found.")
        return
      end
      local p = game.players[1]
      local cause = (p and p.valid and p.character and p.character.valid) and p.character or nil
      if forced_intensity then
        isl.attacked_count = math.max(isl.attacked_count or 0, tonumber(forced_intensity) * 4)
      end
      S2.begin_island_evacuation(s, isl, game.tick, cause)
      if not cause and p and p.valid and isl.evac then
        isl.evac.last_attacker_pos = { x = p.position.x, y = p.position.y }
      end
      local ev = isl.evac
      local scout_str = ev.scout_origin
        and string.format("[gps=%.0f,%.0f,%s]", ev.scout_origin.x, ev.scout_origin.y, s.hub_surface)
        or "scouting..."
      game.print(string.format("[AI Faction] Island #%d entered Evacuation Phase %d (intensity=%.1f) | Fallback: %s",
        isl.id, ev.phase, ev.intensity, scout_str))
    end,
	
    -- Forces colonization of an additional Terminus island right away (for testing)
    force_new_island = function()
      local s = C.ensure_storage()
      if not (s.stage2 and s.stage2.active) then
        game.print("[AI Faction] Stage 2 is not active yet.")
        return
      end
      if S2.spawn_stage2_island(s) then
        local isl = s.stage2.islands[#s.stage2.islands]
        game.print(string.format("[AI Faction] Colonized Island #%d at [gps=%.0f,%.0f,%s].",
          isl.id, isl.grid_origin.x, isl.grid_origin.y, s.hub_surface))
      else
        game.print("[AI Faction] Searching/generating chunks for a new Terminus island — retrying shortly.")
      end
    end,

    force_relocate = function()
      local s = C.ensure_storage()
      if s.stage < 1 then
        game.print("[AI Faction] Not in Stage 1 yet.")
        return
      end
      C.abandon_hub(s, game.tick, false)
      s.siphon_disrupted = false
      s.disrupt_until_tick = 0
      if s.stage >= 2 and s.stage2 and s.stage2.archetype then
        s.stage2.pending_island = true
        s.stage2.retry_island_tick = 0
        if S2.spawn_stage2_island(s) then
          local isl = s.stage2.islands[1]
          game.print(string.format("[AI Faction] Relocated Stage 2 (%s) to Island #%d [gps=%.0f,%.0f,%s].",
            tostring(s.stage2.archetype), isl.id, isl.grid_origin.x, isl.grid_origin.y, s.hub_surface))
        else
          game.print("[AI Faction] Relocating Stage 2 — generating chunks, retrying in ~10s.")
        end
      else
        s.pending_stage1 = true
        s.retry_spawn_tick = 0
        if S1.spawn_stage1_hub(s) then
          game.print(string.format("[AI Faction] Relocated (#%d) to [gps=%.0f,%.0f,%s] (%s).",
            s.relocations, s.hub_origin.x, s.hub_origin.y, s.hub_surface, s.sub_beat))
        else
          game.print("[AI Faction] Chunk generating for new site — retrying automatically in ~10s.")
        end
      end
    end,

    audit_stage25 = function()
      s25_bps.audit_blueprints()
    end,

    test_fusion_cross = function(opts)
      local p = game.players[1]
      s25_bps.stamp_test_cross(p, opts)
    end,

    test_sic_cluster = function(opts)
      local p = game.players[1]
      s25_bps.stamp_test_sic_cluster(p, opts, s2_bps)
    end,

    reset = function()
      C.destroy_hub(C.ensure_storage())
      storage.ai_faction = nil
      C.ensure_storage()
      game.print("[AI Faction] Reset clean.")
    end
  })
end

return F