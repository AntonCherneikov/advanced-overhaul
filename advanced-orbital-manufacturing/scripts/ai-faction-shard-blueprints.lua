-- scripts/ai-faction-shard-blueprints.lua
-- Blueprint registry and 7-domain coordinated dataset rotation table for AI Tensor Shards.

local base_bps = require("scripts.ai-faction-blueprints")

local S = {}

-- Ordered 7-domain synthesis cycle (starts on Tensor Stabilization as default).
-- `auto_slot_target` lets the AI install kept Mk3 controllers directly into live buildings.
S.DOMAIN_CYCLE = {
  {
    dataset          = "metric-stability-dataset",
    controller       = "tensor-stabilization-controller-3",
    hidden_recipe    = "aom-ai-synth-tensor-stabilization-controller-3",
    auto_slot_target = nil
  },
  {
    dataset          = "thermal-emissivity-dataset",
    controller       = "blackbody-harmonic-controller-3",
    hidden_recipe    = "aom-ai-synth-blackbody-harmonic-controller-3",
    auto_slot_target = "radiative-thermal-manifold"
  },
  {
    dataset          = "field-topology-dataset",
    controller       = "deflector-harmonics-controller-3",
    hidden_recipe    = "aom-ai-synth-deflector-harmonics-controller-3",
    auto_slot_target = "field-projector"
  },
  {
    dataset          = "plasma-dynamics-dataset",
    controller       = "mhd-plasma-controller-3",
    hidden_recipe    = "aom-ai-synth-mhd-plasma-controller-3",
    auto_slot_target = "fusion-reactor"
  },
  {
    dataset          = "beam-coherence-dataset",
    controller       = "luminosity-optics-controller-3",
    hidden_recipe    = "aom-ai-synth-luminosity-optics-controller-3",
    auto_slot_target = "particle-accelerator"
  },
  {
    dataset          = "decoherence-model-dataset",
    controller       = "quantum-coherence-controller-3",
    hidden_recipe    = "aom-ai-synth-quantum-coherence-controller-3",
    auto_slot_target = "quantum-stabilizer"
  },
  {
    dataset          = "neutron-flux-dataset",
    controller       = "neutron-flux-controller-3",
    hidden_recipe    = "aom-ai-synth-neutron-flux-controller-3",
    auto_slot_target = "advanced-breeder-reactor"
  },
}

-- Internal feeder recipes that must NEVER be overwritten when rotating a shard or the Stage-1 hub.
S.PROTECTED_FEEDER_RECIPES = {
  ["heuristic-dataset"]        = true,
  ["terminus-ice-melting"]     = true,
  ["ice-melting"]              = true,
  ["terminus-ice-sublimation"] = true,
}

-- Tier definitions (Tier 1 = Terminus fog shards; Tier 2/3 stubs ready for off-world spread).
S.TIERS = {
  [1] = {
    name        = "tier1_tensor_shard",
    half_size   = 8,   -- 16x16 footprint (checked with +3 tile solid-rock margin = 22x22)
    power_buses = 2,   -- 2x 64 MW hidden buses (128 MW, matches Stage-1 hub headroom)
    bp          = "0eNrdWm2SozYQvYt+wxYIJMCVnGRqyiWDbCvhwysJZ6emfIAcJBfLSSJhr8E2soxgq1Lzy2NGet3qfv3UEv4Em7KlB85qCVafgOVNLcDq7RMItqtJqZ/VpKJgBTgpGJHsSH25p7wipV+Rmm2bsgAnD7C6oD/AKjx5I1MbvmFSTeBUUMLzvV+STcOJbPjHYC48vXuA1pJJRs8+dF8+1nVbbShX4N4Lvnjg0AgF0dTaAQXrY5R9Qx74AKs4xN+QMshpzg63OHtKpPLvD5p3U3+OWX9vSal8UGPrRhsCeoF3fsHZfsHkV/gVea8kYNSxi1vwNAIbX2FJcSR1Touzlwft+xgavgn/CCJyR0zGEbE7YjqOmDgjQjSOmLojGuKYuSMa4hgGV0jBcn/Pdnv/oFgkWk7NsOgazNgAG86DNUQ0hE9gW6UyfMcb9fmKCUOIw2hqjJGNWWHsDpkZIJEzJAwMkNgdMjRAJu6Q0ACZukNGBsjMHdJAfxi4QxqoD8PFqA/Pm2TB+GXTWaVjBuGsEjYJDozmwRpqDMbzYA11BpELbGyTR9jXWtnUO39PVAILn9WCcqkGPAXtSHeTPrV21dZJ3pTrDd2TI2u4npcznrdMrmlNNiUtwErylnrXx2pKcbWxZVzI9UNjV1HJ1bqFJBum2xG/IJIIKnVXpztJSXRbqaOUN9WBdB2Hmvbv3/+A0+jCJytCbC2MdFaKjJnPXGAjW+ajXhnyPa1Yrpq2Q6mj+BzusWQH3STLqV/RUrJ6N7GBDKemI7KlI4JOC7xvkN2XFM3Km4kOkZO+QCsdRvZx3myaQ8Plc8RuG9eR+d5SVblbVirhEHqgOFPkfMK6HtveR833OqTrt5XUJ5yTD4vpeJipPW05E1IF5ac2TMvXZEWAVgqms3JlpICTIoQ2CsS9IlySSbmvSkdICx6aRAAPXEfcPL2YVvWmzD0k7E7Xf+8etFrzkXKbVZqn6y1vKj2FtEcmgGLa+8At9b/1pt1uO8t6AxqNQe/Ilgj5fCMMzaIYj2HDqQQLbQSLI7eUXUXuK6QsdklZ177ZU4ZmVZqpgGPsAhtYCziZEIngrnwHkQjhGHg6iWrBw0XYV6Ba5hLg7rh3F+D/W5/823iXjIJZRDWdStHkbi+wKSGCTqlJXuI+ity4fxGZL8F9FM+jgkEKkYvCxplNCtFAYSWlpTlbPZbp8ghNbQwHkCa2prNWbQymS2MYp7Zg4ilHxQHcrzkq4mf3T0IVAdlRX8ncnxbvslcaAAynVH6P3nFpscoXTckKremyX2FFlND/mCgIC+oBjl4X3EFcDLepOH79/DdAuzn/Gbe+afSaeqE9cMdQ7Rg71c9iNxE4mSULJrXBTiKWWNWmF7EzCZ/UW3JXb8+aqmv31LdXW1IKOvvuIgkmVEJyUwnWu+8knBVjU+oSlyv1GNtSl0QzXw0MTBhqKYmXM5G8lAE0L1Sml7x4uXWYkpwsZuLxCDMaqnRWqEynhSRbbh2mF+TBcibSV0KVhvNC1aVc7dl/KTNao94g9qCnpBO+e2/qmHr5W41gkuqdvv/tjQeOSuM6XIRhhlRQAggjDIPT6T8hi7Yk"
  },
  [2] = {
    name        = "tier2_offworld_shard",
    half_size   = 10,
    power_buses = 3,
    bp          = ""   -- Reserved for Tier-2 planetary spread
  },
  [3] = {
    name        = "tier3_frontier_shard",
    half_size   = 12,
    power_buses = 4,
    bp          = ""   -- Reserved for Tier-3 frontier shards
  }
}

-- Resolves the active blueprint string for `tier` (Tier 1 falls back to STAGE1_HUB_BP).
function S.get_tier_bp(tier)
  local cfg = S.TIERS[tier]
  if not cfg then return nil end
  if type(cfg.bp) == "string" and cfg.bp ~= "" then
    return cfg.bp
  end
  if tier == 1 and base_bps and type(base_bps.STAGE1_HUB_BP) == "string" and base_bps.STAGE1_HUB_BP ~= "" then
    return base_bps.STAGE1_HUB_BP
  end
  return nil
end

function S.has_tier_bp(tier)
  return S.get_tier_bp(tier) ~= nil
end

-- Stamps a shard blueprint onto `surface` for `ai_force` at `origin` and revives ghosts immediately.
-- Verifies that EVERY blueprint entity placed cleanly (rolling back if terrain clipped any edge),
-- and flips all `requester-chest` ghosts to `player_force` BEFORE reviving so their exact
-- blueprint logistic sections and item requests stay intact.
function S.stamp_shard_entities(surface, ai_force, origin, tier, player_force)
  local bp_str = S.get_tier_bp(tier)
  if not bp_str then return {}, "missing_bp" end

  local inv = game.create_inventory(1)
  local stack = inv[1]
  local status = stack.import_stack(bp_str)
  if not (status and status >= 0 and stack.valid_for_read and stack.is_blueprint) then
    inv.destroy()
    return {}, "invalid_bp"
  end

  local expected_entities = stack.get_blueprint_entity_count() or 0

  local ghosts = stack.build_blueprint({
    surface     = surface,
    force       = ai_force,
    position    = origin,
    build_mode  = defines.build_mode.forced,
    raise_built = false
  }) or {}

  inv.destroy()

  -- Count placed entity-ghosts (excluding tile-ghosts) to catch any void/cliff clipping
  local entity_ghosts = {}
  local tile_ghosts   = {}
  for _, g in ipairs(ghosts) do
    if g and g.valid then
      if g.name == "entity-ghost" then
        table.insert(entity_ghosts, g)
      else
        table.insert(tile_ghosts, g)
      end
    end
  end

  if expected_entities > 0 and #entity_ghosts < expected_entities then
    for _, g in ipairs(ghosts) do
      if g and g.valid then g.destroy() end
    end
    return {}, string.format("incomplete_stamp(%d/%d)", #entity_ghosts, expected_entities)
  end

  -- Revive floor tile ghosts first, then entity ghosts
  for _, tg in ipairs(tile_ghosts) do
    if tg and tg.valid then
      tg.revive({ raise_revive = false })
    end
  end

  local built = {}
  for _, g in ipairs(entity_ghosts) do
    if g and g.valid then
      if g.ghost_name == "requester-chest" and player_force and player_force.valid then
        g.force = player_force
      end
      local _, revived = g.revive({ raise_revive = true })
      if revived and revived.valid then
        if revived.name == "requester-chest" then
          revived.request_from_buffers = true
        end
        table.insert(built, revived)
      end
    end
  end

  return built, nil
end

-- Attaches hidden power buses + invisible power pole centered on `origin`.
function S.attach_shard_power(surface, force, origin, tier)
  local cfg = S.TIERS[tier]
  local count = (cfg and cfg.power_buses) or 2
  local created = {}

  if prototypes.entity["aom-ai-power-bus"] then
    for _ = 1, count do
      local bus = surface.create_entity({
        name        = "aom-ai-power-bus",
        position    = origin,
        force       = force,
        raise_built = false
      })
      if bus then
        bus.destructible = false
        table.insert(created, bus)
      end
    end
  end

  if prototypes.entity["aom-ai-power-pole"] then
    local pole = surface.create_entity({
      name        = "aom-ai-power-pole",
      position    = origin,
      force       = force,
      raise_built = false
    })
    if pole then
      pole.destructible = false
      table.insert(created, pole)
    end
  end

  return created
end

return S