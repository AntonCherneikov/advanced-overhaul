-- scripts/compute-array.lua
-- Registers the Compute Array thermal profile with dynamic waste heat per slotted AI Agent.

local thermal = require("scripts.thermal-shunt")

local M = {}

-- Waste heat (MW) while actively computing, keyed by installed AI Agent module.
local BASE_HEAT_MW = 10.0

local AGENT_HEAT_MW = {
  ["ai-agent-1"]           = 8.0,  -- Cool watchdog / verifier clusters (-20% power)
  ["ai-agent-2"]           = 28.0, -- High-heat reasoning & simulation engine (+120% power)
  ["ai-agent-3-aligned"]   = 45.0, -- Extreme-heat frontier architect
  ["ai-agent-3-unaligned"] = 55.0  -- Unbound thermal spikes (exceeds 1 base manifold)
}

function M.get_installed_agent(entity)
  if not (entity and entity.valid) then return nil, nil end
  local inv = entity.get_module_inventory()
  if not (inv and inv.valid and #inv >= 1) then return nil, nil end

  local stack = inv[1]
  if stack and stack.valid_for_read then
    local quality_name = (stack.quality and stack.quality.name) or "normal"
    return stack.name, quality_name
  end
  return nil, nil
end

function M.get_working_heat_mw(entity, state)
  if not (entity and entity.valid) then return 0 end

  local status = entity.status
  local load_factor = 0
  if status == defines.entity_status.working then
    load_factor = 1.0
  elseif status == defines.entity_status.low_power then
    load_factor = 0.5
  else
    return 0
  end

  local agent_name = M.get_installed_agent(entity)
  if state then
    state.active_agent = agent_name
  end

  local heat_mw = (agent_name and AGENT_HEAT_MW[agent_name]) or BASE_HEAT_MW
  return heat_mw * load_factor
end

thermal.register_profile("compute-array", {
  heat_sink_name   = "compute-array-heat-sink",
  heat_icon_sprite = "utility/heat_exchange_indication",

  -- North-facing South dead-center tile; rotates cleanly across all 4 directions
  port_offset_x    = 0,
  port_offset_y    = 0.5,
  rotate_port      = true,
  hover_icon_dy    = 0,
  hover_icon_scale = 0.55,

  -- Dynamic pull mode: reads the slotted AI Agent every thermal step (0.5s)
  get_heat_mw      = M.get_working_heat_mw,
  specific_heat_mj = 5.0, -- Matches specific_heat = "5MJ" on compute-array-heat-sink
  ambient_temp     = 15.0,
  max_temp         = 1000.0,
  passive_cool_mw  = 1.0,

  -- Overheat thresholds & fire damage
  warn_temp        = 650.0,
  damage_temp      = 750.0,
  damage_min_dps   = 10.0,
  damage_max_dps   = 60.0,
  warn_text_cd     = 180,
  warn_text_dy     = -1.4
})

return M