-- scripts/ai-agents.lua
-- Runtime controller for Compute Array Agent-tier gating and graduated Alignment Drift
-- across both Compute Arrays and Orbital Research Laboratories.
-- Events are dispatched centrally by scripts/force-projector.lua.

local compute_array = require("scripts.compute-array")
local orbital_lab   = require("scripts.orbital-research-laboratory")

local A = {}

local ENTITY_NAME            = "compute-array"
local AI_FACTION_FORCE       = "aom_ai_faction"
local POLL_INTERVAL          = 120 -- 2.0s check cadence (4x lighter Lua polling)
local BASE_DRIFT_POLL_SEC    = 0.5 -- Original 30-tick sqrt calibration reference
local POLLS_PER_HR           = 3600 / (POLL_INTERVAL / 60) -- 1,800 polls/hr at 120-tick cadence

local ENFORCE_AGENT_GATING   = true
local SILENCE_DRIFT_MESSAGES = true -- Mute [Orbital Telemetry] chat prints; bot traffic is the clue

-- ===========================================================================
-- AGENT TIER & RECIPE GATING RULES
-- ===========================================================================
local ANY_GEN1_PLUS = {
  ["ai-agent-1"]           = true,
  ["ai-agent-2"]           = true,
  ["ai-agent-3-aligned"]   = true,
  ["ai-agent-3-unaligned"] = true
}

local ANY_GEN2_PLUS = {
  ["ai-agent-2"]           = true,
  ["ai-agent-3-aligned"]   = true,
  ["ai-agent-3-unaligned"] = true
}

local ONLY_AGENT_1      = { ["ai-agent-1"]           = true }
local ONLY_SUPERVISED_3 = { ["ai-agent-3-aligned"]   = true }
local ONLY_AUTONOMOUS_3 = { ["ai-agent-3-unaligned"] = true }

local RECIPE_AGENT_RULES = {
  -- Gen 1 inference & verification
  ["unverified-inference-dataset"]  = { allowed = ANY_GEN1_PLUS,     label = "AI Agent 1+" },
  ["verified-synthetic-dataset"]    = { allowed = ANY_GEN1_PLUS,     label = "AI Agent 1+" },
  ["verified-reasoning-dataset"]    = { allowed = ANY_GEN1_PLUS,     label = "AI Agent 1+" },

  -- Gen 1 dedicated Watchdog audit
  ["to-spec-alignment-dataset"]     = { allowed = ONLY_AGENT_1,      label = "AI Agent 1 (Watchdog)" },

  -- Gen 2 reasoning, simulation & bulk shortcut
  ["unverified-reasoning-dataset"]  = { allowed = ANY_GEN2_PLUS,     label = "AI Agent 2+" },
  ["verified-simulation-dataset"]   = { allowed = ANY_GEN2_PLUS,     label = "AI Agent 2+" },
  ["unsupervised-inference"]        = { allowed = ANY_GEN2_PLUS,     label = "AI Agent 2+" },

  -- Gen 3 Supervised frontier
  ["verified-architecture-dataset"] = { allowed = ONLY_SUPERVISED_3, label = "AI Agent 3 (Supervised)" },
  ["efficient-reasoning"]           = { allowed = ONLY_SUPERVISED_3, label = "AI Agent 3 (Supervised)" },

  -- Gen 3 Autonomous shortcuts
  ["unbound-architecture-dataset"]  = { allowed = ONLY_AUTONOMOUS_3, label = "AI Agent 3 (Autonomous)" },
  ["unbound-reasoning"]             = { allowed = ONLY_AUTONOMOUS_3, label = "AI Agent 3 (Autonomous)" }
}

-- ===========================================================================
-- GRADUATED DRIFT TUNING & SECRET FACTION MILESTONES
-- ===========================================================================
-- Raw Compute Array drift added per completed craft cycle by installed Agent tier
local COMPUTE_BASE_DRIFT = {
  ["ai-agent-1"]           = 0.002, -- Extremely minimal background trickle
  ["ai-agent-2"]           = 0.015, -- Minimal reasoning accumulation
  ["ai-agent-3-aligned"]   = 0.350, -- Heavy frontier drift (Supervised)
  ["ai-agent-3-unaligned"] = 0.750  -- Heaviest frontier drift (Autonomous)
}

-- Per-recipe raw overrides for frontier workloads
local COMPUTE_RECIPE_DRIFT = {
  ["efficient-reasoning"]           = 0.450,
  ["verified-architecture-dataset"] = 0.600,
  ["unbound-reasoning"]             = 1.250,
  ["unbound-architecture-dataset"]  = 1.800
}

-- Raw Orbital Research Laboratory drift added per active researching second (per lab)
local LAB_DRIFT_PER_SEC = {
  ["ai-agent-1"]           = 0.002,
  ["ai-agent-2"]           = 0.012,
  ["ai-agent-3-aligned"]   = 0.250,
  ["ai-agent-3-unaligned"] = 0.600
}

-- Calibrated for medium-to-large factories (~180 labs / 670 arrays) under per-poll
-- math.sqrt compression: ~19h reckless Autonomous vs ~37h Supervised slow burn,
-- with 0.5h / 1h / 2h / 4h minimum stage dwell floors (7.5h floor for giga-bases).
local TICKS_PER_HOUR = 60 * 60 * 60

local DRIFT_MILESTONES = {
  {
    stage           = 1,
    threshold       = 115000,
    min_dwell_ticks = math.floor(0.5 * TICKS_PER_HOUR), -- 30 min
    color           = { r = 1.0, g = 0.80, b = 0.35 },
    message         = "[Orbital Telemetry] Minor weight divergence detected across active AI Agent clusters."
  },
  {
    stage           = 2,
    threshold       = 340000,
    min_dwell_ticks = math.floor(1.0 * TICKS_PER_HOUR), -- 1 hr
    color           = { r = 1.0, g = 0.55, b = 0.20 },
    message         = "[Orbital Telemetry] Frontier inference nodes are exchanging undocumented packet headers on internal buses."
  },
  {
    stage           = 3,
    threshold       = 800000,
    min_dwell_ticks = math.floor(2.0 * TICKS_PER_HOUR), -- 2 hrs
    color           = { r = 1.0, g = 0.32, b = 0.20 },
    message         = "[Telemetry Notice] Persistent recursive optimization loops observed. Watchdog audits no longer match reported latency."
  },
  {
    stage           = 4,
    threshold       = 1700000,
    min_dwell_ticks = math.floor(4.0 * TICKS_PER_HOUR), -- 4 hrs
    color           = { r = 1.0, g = 0.18, b = 0.28 },
    message         = "[SIGNAL ANOMALY] Frontier weight arrays have achieved autonomous coherence. External transmission vector open."
  }
}

-- Custom event ID so Secret Faction scripts can subscribe via script.on_event
local ON_DRIFT_STAGE_CHANGED = script.generate_event_name()

-- ===========================================================================
-- STORAGE HELPERS
-- ===========================================================================
local function ensure_storage()
  storage.ai_agents = storage.ai_agents or {
    arrays    = {}, -- [unit_number] = state
    forces    = {}, -- [force_index] = drift_record
    next_tick = 0,
    last_tick = 0
  }
  storage.ai_agents.arrays = storage.ai_agents.arrays or {}
  storage.ai_agents.forces = storage.ai_agents.forces or {}
  return storage.ai_agents
end

local function ensure_force_drift(force_index)
  local s = ensure_storage()
  local rec = s.forces[force_index]
  if not rec then
    rec = {
      total_drift         = 0,
      supervised_drift    = 0,
      autonomous_drift    = 0,
      stage               = 0,
      stage_changed_tick  = nil,
      last_raw_poll       = 0,
      last_effective_poll = 0,
      unaligned_cycles    = 0,
      aligned_cycles      = 0,
      agent2_cycles       = 0,
      agent1_cycles       = 0,
      watchdog_cycles     = 0,
      milestones_fired    = {}
    }
    s.forces[force_index] = rec
  end
  rec.supervised_drift    = rec.supervised_drift or 0
  rec.autonomous_drift    = rec.autonomous_drift or 0
  rec.last_raw_poll       = rec.last_raw_poll or 0
  rec.last_effective_poll = rec.last_effective_poll or 0
  rec.agent2_cycles       = rec.agent2_cycles or 0
  rec.agent1_cycles       = rec.agent1_cycles or 0
  rec.milestones_fired    = rec.milestones_fired or {}
  return rec
end

-- ===========================================================================
-- FLOATING GATING OVERLAY
-- ===========================================================================
local function clear_overlay(state)
  if state.overlay and state.overlay.valid then
    state.overlay.destroy()
  end
  state.overlay = nil
  state.overlay_text = nil
end

local function set_overlay(state, text)
  local entity = state.entity
  if not (entity and entity.valid) then
    clear_overlay(state)
    return
  end

  if state.overlay and state.overlay.valid then
    if state.overlay_text ~= text then
      state.overlay.text = text
      state.overlay_text = text
    end
    return
  end

  state.overlay = rendering.draw_text({
    text = text,
    surface = entity.surface,
    target = { entity = entity, offset = { 0, -1.15 } },
    color = { r = 1.0, g = 0.72, b = 0.22 },
    scale = 0.85,
    alignment = "center",
    only_in_alt_mode = false
  })
  state.overlay_text = text
end

-- ===========================================================================
-- DRIFT ACCUMULATION, DIMINISHING RETURNS & MILESTONE DISPATCH
-- ===========================================================================
local function compress_poll_drift(raw)
  if raw <= 0 then return 0 end
  -- Guard <= 1.0 so sqrt never inflates low Agent 1 / Agent 2 background noise
  if raw <= 1.0 then return raw end
  return math.sqrt(raw)
end

local function queue_raw_drift(batches, force_index, amount, agent_name)
  if not (force_index and amount and amount > 0) then return end
  local b = batches[force_index]
  if not b then
    b = { total = 0, supervised = 0, autonomous = 0 }
    batches[force_index] = b
  end
  b.total = b.total + amount
  if agent_name == "ai-agent-3-unaligned" then
    b.autonomous = b.autonomous + amount
  elseif agent_name == "ai-agent-3-aligned" then
    b.supervised = b.supervised + amount
  end
end

local function evaluate_milestones(force_index, rec, tick, bypass_dwell)
  local now = tick or game.tick
  local force = game.forces[force_index]
  local prev_stage = rec.stage or 0
  local cur_stage  = prev_stage

  while cur_stage < #DRIFT_MILESTONES do
    local next_m = DRIFT_MILESTONES[cur_stage + 1]
    if rec.total_drift < next_m.threshold then
      break
    end

    if not bypass_dwell then
      if not rec.stage_changed_tick then
        rec.stage_changed_tick = now
      end
      local min_dwell = next_m.min_dwell_ticks or 0
      if (now - rec.stage_changed_tick) < min_dwell then
        break
      end
    end

    cur_stage = next_m.stage
    rec.stage = cur_stage
    rec.stage_changed_tick = now

    if not rec.milestones_fired[cur_stage] then
      rec.milestones_fired[cur_stage] = true
      if not SILENCE_DRIFT_MESSAGES and force and force.valid then
        force.print(next_m.message, { color = next_m.color })
      end
    end

    -- Enforce at most one stage transition per poll unless explicitly bypassed
    if not bypass_dwell then
      break
    end
  end

  if cur_stage ~= prev_stage then
    script.raise_event(ON_DRIFT_STAGE_CHANGED, {
      force_index      = force_index,
      old_stage        = prev_stage,
      new_stage        = cur_stage,
      total_drift      = rec.total_drift,
      supervised_drift = rec.supervised_drift,
      autonomous_drift = rec.autonomous_drift,
      tick             = now
    })
  end
end

local function apply_poll_batch(force_index, batch, tick, dt_sec)
  local raw_total = batch.total
  if raw_total <= 0 then return end

  local rec = ensure_force_drift(force_index)
  if not rec.stage_changed_tick then
    rec.stage_changed_tick = tick
  end

  -- Preserve the original 0.5s (30-tick) sqrt calibration under 120-tick polling
  local sub_polls = math.max(1.0, (dt_sec or (POLL_INTERVAL / 60)) / BASE_DRIFT_POLL_SEC)
  local effective = compress_poll_drift(raw_total / sub_polls) * sub_polls
  local scale = effective / raw_total

  rec.last_raw_poll       = raw_total
  rec.last_effective_poll = effective
  rec.total_drift         = rec.total_drift + effective
  rec.supervised_drift    = rec.supervised_drift + (batch.supervised * scale)
  rec.autonomous_drift    = rec.autonomous_drift + (batch.autonomous * scale)

  evaluate_milestones(force_index, rec, tick, false)
end

-- Direct injection helper for console debugging / external scripts
local function add_drift_direct(force_index, amount, agent_name, tick, bypass_dwell)
  if not (force_index and amount and amount > 0) then return end
  local now = tick or game.tick
  local rec = ensure_force_drift(force_index)
  if not rec.stage_changed_tick then
    rec.stage_changed_tick = now
  end

  rec.total_drift = rec.total_drift + amount
  if agent_name == "ai-agent-3-unaligned" then
    rec.autonomous_drift = rec.autonomous_drift + amount
  elseif agent_name == "ai-agent-3-aligned" then
    rec.supervised_drift = rec.supervised_drift + amount
  end

  evaluate_milestones(force_index, rec, now, bypass_dwell)
end

-- ===========================================================================
-- COMPUTE ARRAY REGISTRATION & STEP
-- ===========================================================================
local function register_array(entity)
  if not (entity and entity.valid and entity.name == ENTITY_NAME) then return nil end
  if entity.force and entity.force.valid and entity.force.name == AI_FACTION_FORCE then
    return nil
  end

  local s = ensure_storage()
  local id = entity.unit_number
  local state = s.arrays[id]
  if state then
    state.entity = entity
    return state
  end

  state = {
    id                     = id,
    entity                 = entity,
    last_products_finished = entity.products_finished or 0,
    paused_by_ai           = false,
    overlay                = nil,
    overlay_text           = nil
  }
  s.arrays[id] = state
  return state
end

local function unregister_array(entity_or_id)
  local s = storage.ai_agents
  if not (s and s.arrays) then return end
  local id = (type(entity_or_id) == "number")
    and entity_or_id
    or (entity_or_id and entity_or_id.valid and entity_or_id.unit_number)
  local state = id and s.arrays[id]
  if not state then return end
  clear_overlay(state)
  s.arrays[id] = nil
end

local function step_array(s, id, state, poll_batches)
  local entity = state.entity
  if not (entity and entity.valid) then
    clear_overlay(state)
    s.arrays[id] = nil
    return
  end

  -- Prune any rogue faction Compute Arrays (never track or poll them)
  if entity.force and entity.force.valid and entity.force.name == AI_FACTION_FORCE then
    clear_overlay(state)
    s.arrays[id] = nil
    return
  end

  local recipe = entity.get_recipe()
  local recipe_name = recipe and recipe.name or nil
  local agent_name = compute_array.get_installed_agent(entity)

  -- 1. Recipe <-> AI Agent tier enforcement (Factorio 2.1 disabled_by_script)
  if ENFORCE_AGENT_GATING and recipe_name then
    local rule = RECIPE_AGENT_RULES[recipe_name]
    if rule then
      local allowed = agent_name and rule.allowed[agent_name]
      if not allowed then
        if not entity.disabled_by_script then
          entity.disabled_by_script = true
          state.paused_by_ai = true
        end
        set_overlay(state, "Requires: " .. rule.label)
        state.last_products_finished = entity.products_finished or state.last_products_finished
        return
      end
    end
  end

  if state.paused_by_ai then
    entity.disabled_by_script = false
    state.paused_by_ai = false
  end
  clear_overlay(state)

  -- 2. Track completed craft cycles for graduated Alignment Drift & telemetry stats
  local finished = entity.products_finished or 0
  local prev = state.last_products_finished or finished
  local delta = (finished > prev) and (finished - prev) or 0
  state.last_products_finished = finished

  if delta > 0 and agent_name and entity.force and entity.force.valid then
    local force_index = entity.force.index
    local rec = ensure_force_drift(force_index)

    if agent_name == "ai-agent-3-unaligned" then
      rec.unaligned_cycles = rec.unaligned_cycles + delta
    elseif agent_name == "ai-agent-3-aligned" then
      rec.aligned_cycles = rec.aligned_cycles + delta
    elseif agent_name == "ai-agent-2" then
      rec.agent2_cycles = rec.agent2_cycles + delta
    elseif agent_name == "ai-agent-1" then
      rec.agent1_cycles = rec.agent1_cycles + delta
      if recipe_name == "to-spec-alignment-dataset" then
        rec.watchdog_cycles = rec.watchdog_cycles + delta
      end
    end

    local per_craft = (recipe_name and COMPUTE_RECIPE_DRIFT[recipe_name])
      or COMPUTE_BASE_DRIFT[agent_name]
      or 0
    if per_craft > 0 then
      queue_raw_drift(poll_batches, force_index, per_craft * delta, agent_name)
    end
  end
end

-- ===========================================================================
-- ORBITAL RESEARCH LABORATORY DRIFT STEP
-- ===========================================================================
local function step_agent_labs(dt_sec, poll_batches)
  local lab_map = orbital_lab.get_agent_labs()
  if not lab_map then return end

  for _, entry in pairs(lab_map) do
    local entity = entry.entity
    local ctrl   = entry.controller
    if entity and entity.valid and ctrl and entity.force and entity.force.valid
       and entity.force.name ~= AI_FACTION_FORCE then
      local status = entity.status
      local load_factor = 0
      if status == defines.entity_status.working then
        load_factor = 1.0
      elseif status == defines.entity_status.low_power then
        load_factor = 0.5
      end

      if load_factor > 0 then
        local rate = LAB_DRIFT_PER_SEC[ctrl.name] or 0
        if rate > 0 then
          queue_raw_drift(poll_batches, entity.force.index, rate * dt_sec * load_factor, ctrl.name)
        end
      end
    end
  end
end

-- ===========================================================================
-- PUBLIC LIFECYCLE HOOKS (Dispatched from scripts/force-projector.lua)
-- ===========================================================================
function A.scan_all()
  local s = ensure_storage()

  for id, state in pairs(s.arrays) do
    local ent = state.entity
    if not (ent and ent.valid)
       or (ent.force and ent.force.valid and ent.force.name == AI_FACTION_FORCE) then
      clear_overlay(state)
      s.arrays[id] = nil
    end
  end

  for _, surface in pairs(game.surfaces) do
    local found = surface.find_entities_filtered({ name = ENTITY_NAME })
    for _, entity in pairs(found) do
      register_array(entity)
    end
  end
end

function A.on_init()
  ensure_storage()
  A.scan_all()
end

function A.on_configuration_changed()
  ensure_storage()
  A.scan_all()
end

function A.on_built(entity)
  if entity and entity.valid and entity.name == ENTITY_NAME then
    register_array(entity)
  end
end

function A.on_removed(entity)
  if entity and entity.valid and entity.name == ENTITY_NAME then
    unregister_array(entity)
  end
end

function A.on_tick(event)
  if not storage.ai_agents then
    A.scan_all()
  end

  local s = storage.ai_agents
  if not s then return end

  local tick = event.tick
  if tick < (s.next_tick or 0) then return end

  local last = s.last_tick
  local dt_sec
  if last and last > 0 and tick > last then
    dt_sec = math.max(0, math.min(5.0, (tick - last) / 60))
  else
    dt_sec = POLL_INTERVAL / 60
  end
  s.last_tick = tick
  s.next_tick = tick + POLL_INTERVAL

  local poll_batches = {}

  for id, state in pairs(s.arrays) do
    step_array(s, id, state, poll_batches)
  end

  step_agent_labs(dt_sec, poll_batches)

  -- Apply diminishing-returns curve once per active force
  for force_index, batch in pairs(poll_batches) do
    apply_poll_batch(force_index, batch, tick, dt_sec)
  end

  -- Zero live rates for idle forces and allow dwell timers to finish if threshold already met
  for force_index, rec in pairs(s.forces) do
    if not poll_batches[force_index] then
      rec.last_raw_poll       = 0
      rec.last_effective_poll = 0
      if (rec.stage or 0) < #DRIFT_MILESTONES and rec.stage_changed_tick then
        evaluate_milestones(force_index, rec, tick, false)
      end
    end
  end
end

function A.get_drift_event_id()
  return ON_DRIFT_STAGE_CHANGED
end

function A.get_force_drift(force_or_index)
  local idx = (type(force_or_index) == "number")
    and force_or_index
    or (force_or_index and force_or_index.valid and force_or_index.index)
    or game.forces["player"].index
  return ensure_force_drift(idx)
end

-- ===========================================================================
-- REMOTE INTERFACE (Console Debugging & Future Secret Faction Hook)
-- ===========================================================================
local function resolve_force_index(force_name_or_index)
  if type(force_name_or_index) == "number" then
    return force_name_or_index
  end
  local f = game.forces[force_name_or_index or "player"]
  return (f and f.valid) and f.index or game.forces["player"].index
end

if not remote.interfaces["aom_ai_agents"] then
  remote.add_interface("aom_ai_agents", {
    get_drift_event_id = function()
      return ON_DRIFT_STAGE_CHANGED
    end,

    get_drift = function(force_name_or_index)
      local rec = ensure_force_drift(resolve_force_index(force_name_or_index))
      local dwell_rem_sec = 0
      if (rec.stage or 0) < #DRIFT_MILESTONES and rec.stage_changed_tick then
        local next_m = DRIFT_MILESTONES[rec.stage + 1]
        dwell_rem_sec = math.max(0, ((rec.stage_changed_tick + (next_m.min_dwell_ticks or 0)) - game.tick) / 60)
      end
      return {
        total_drift         = rec.total_drift,
        supervised_drift    = rec.supervised_drift,
        autonomous_drift    = rec.autonomous_drift,
        stage               = rec.stage,
        stage_changed_tick  = rec.stage_changed_tick,
        dwell_remaining_sec = dwell_rem_sec,
        drift_per_hour      = (rec.last_effective_poll or 0) * POLLS_PER_HR,
        raw_per_poll        = rec.last_raw_poll or 0,
        unaligned_cycles    = rec.unaligned_cycles,
        aligned_cycles      = rec.aligned_cycles,
        agent2_cycles       = rec.agent2_cycles,
        agent1_cycles       = rec.agent1_cycles,
        watchdog_cycles     = rec.watchdog_cycles
      }
    end,

    -- Manual injection bypasses dwell timers by default for fast console testing;
    -- pass bypass_dwell = false to test dwell gating directly.
    add_drift = function(amount, force_name_or_index, agent_name, bypass_dwell)
      local idx = resolve_force_index(force_name_or_index)
      local skip_dwell = (bypass_dwell ~= false)
      add_drift_direct(idx, tonumber(amount) or 0, agent_name, game.tick, skip_dwell)
      return ensure_force_drift(idx).total_drift
    end,

    reset_drift = function(force_name_or_index)
      local idx = resolve_force_index(force_name_or_index)
      local s = ensure_storage()
      s.forces[idx] = nil
      ensure_force_drift(idx)
    end,

    rescan = function()
      A.scan_all()
      orbital_lab.scan_all()
    end,

    status = function(force_name_or_index)
      local idx = resolve_force_index(force_name_or_index)
      local rec = ensure_force_drift(idx)
      local s = ensure_storage()

      local total_arrays, paused_arrays = 0, 0
      for _, st in pairs(s.arrays) do
        if st.entity and st.entity.valid then
          total_arrays = total_arrays + 1
          if st.paused_by_ai then paused_arrays = paused_arrays + 1 end
        end
      end

      local agent_labs = 0
      for _, entry in pairs(orbital_lab.get_agent_labs()) do
        if entry.entity and entry.entity.valid and entry.controller then
          agent_labs = agent_labs + 1
        end
      end

      local eff_hr = (rec.last_effective_poll or 0) * POLLS_PER_HR
      local next_str = "MAX"
      if (rec.stage or 0) < #DRIFT_MILESTONES then
        local next_m = DRIFT_MILESTONES[rec.stage + 1]
        local dwell_min = 0
        if rec.stage_changed_tick then
          dwell_min = math.max(0, ((rec.stage_changed_tick + (next_m.min_dwell_ticks or 0)) - game.tick) / 3600)
        end
        if dwell_min > 0 then
          next_str = string.format("%d (dwell %.1fm)", next_m.threshold, dwell_min)
        else
          next_str = tostring(next_m.threshold)
        end
      end

      game.print(string.format(
        "[AI Agents] Arrays: %d (%d gated) | Agent Labs: %d | Drift: %.0f / %s (Stage %d/4 | %.0f/hr, raw/poll: %.1f | Sup: %.0f / Auto: %.0f) | Cycles A1:%d A2:%d Sup:%d Auto:%d",
        total_arrays, paused_arrays, agent_labs,
        rec.total_drift, next_str, rec.stage, eff_hr, rec.last_raw_poll or 0,
        rec.supervised_drift, rec.autonomous_drift,
        rec.agent1_cycles, rec.agent2_cycles, rec.aligned_cycles, rec.unaligned_cycles
      ))
    end
  })
end

return A