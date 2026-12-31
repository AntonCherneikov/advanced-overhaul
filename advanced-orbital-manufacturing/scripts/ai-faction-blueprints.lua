-- scripts/ai-faction-blueprints.lua
-- Pre-baked blueprint registry for aom_ai_faction outposts.

local B = {}

-- Updated /editor blueprint string (with 2 radiative-thermal-manifolds).
-- Tiles are stripped automatically on stamp; no power poles needed inside the blueprint.
B.STAGE1_HUB_BP = "0eNrdWm2SozYQvYt+wxYIJMCVnGRqyiWDbCvhwysJZ6emfIAcJBfLSSJhr8E2soxgq1Lzy2NGet3qfv3UEv4Em7KlB85qCVafgOVNLcDq7RMItqtJqZ/VpKJgBTgpGJHsSH25p7wipV+Rmm2bsgAnD7C6oD/AKjx5I1MbvmFSTeBUUMLzvV+STcOJbPjHYC48vXuA1pJJRs8+dF8+1nVbbShX4N4Lvnjg0AgF0dTaAQXrY5R9Qx74AKs4xN+QMshpzg63OHtKpPLvD5p3U3+OWX9vSal8UGPrRhsCeoF3fsHZfsHkV/gVea8kYNSxi1vwNAIbX2FJcSR1Touzlwft+xgavgn/CCJyR0zGEbE7YjqOmDgjQjSOmLojGuKYuSMa4hgGV0jBcn/Pdnv/oFgkWk7NsOgazNgAG86DNUQ0hE9gW6UyfMcb9fmKCUOIw2hqjJGNWWHsDpkZIJEzJAwMkNgdMjRAJu6Q0ACZukNGBsjMHdJAfxi4QxqoD8PFqA/Pm2TB+GXTWaVjBuGsEjYJDozmwRpqDMbzYA11BpELbGyTR9jXWtnUO39PVAILn9WCcqkGPAXtSHeTPrV21dZJ3pTrDd2TI2u4npcznrdMrmlNNiUtwErylnrXx2pKcbWxZVzI9UNjV1HJ1bqFJBum2xG/IJIIKnVXpztJSXRbqaOUN9WBdB2Hmvbv3/+A0+jCJytCbC2MdFaKjJnPXGAjW+ajXhnyPa1Yrpq2Q6mj+BzusWQH3STLqV/RUrJ6N7GBDKemI7KlI4JOC7xvkN2XFM3Km4kOkZO+QCsdRvZx3myaQ8Plc8RuG9eR+d5SVblbVirhEHqgOFPkfMK6HtveR833OqTrt5XUJ5yTD4vpeJipPW05E1IF5ac2TMvXZEWAVgqms3JlpICTIoQ2CsS9IlySSbmvSkdICx6aRAAPXEfcPL2YVvWmzD0k7E7Xf+8etFrzkXKbVZqn6y1vKj2FtEcmgGLa+8At9b/1pt1uO8t6AxqNQe/Ilgj5fCMMzaIYj2HDqQQLbQSLI7eUXUXuK6QsdklZ177ZU4ZmVZqpgGPsAhtYCziZEIngrnwHkQjhGHg6iWrBw0XYV6Ba5hLg7rh3F+D/W5/823iXjIJZRDWdStHkbi+wKSGCTqlJXuI+ity4fxGZL8F9FM+jgkEKkYvCxplNCtFAYSWlpTlbPZbp8ghNbQwHkCa2prNWbQymS2MYp7Zg4ilHxQHcrzkq4mf3T0IVAdlRX8ncnxbvslcaAAynVH6P3nFpscoXTckKremyX2FFlND/mCgIC+oBjl4X3EFcDLepOH79/DdAuzn/Gbe+afSaeqE9cMdQ7Rg71c9iNxE4mSULJrXBTiKWWNWmF7EzCZ/UW3JXb8+aqmv31LdXW1IKOvvuIgkmVEJyUwnWu+8knBVjU+oSlyv1GNtSl0QzXw0MTBhqKYmXM5G8lAE0L1Sml7x4uXWYkpwsZuLxCDMaqnRWqEynhSRbbh2mF+TBcibSV0KVhvNC1aVc7dl/KTNao94g9qCnpBO+e2/qmHr5W41gkuqdvv/tjQeOSuM6XIRhhlRQAggjDIPT6T8hi7Yk"

function B.import_stage1_entities()
  if not B.STAGE1_HUB_BP or B.STAGE1_HUB_BP == "" then return nil end
  local inv = game.create_inventory(1)
  local stack = inv[1]
  local status = stack.import_stack(B.STAGE1_HUB_BP)
  local entities = nil
  if status and status >= 0 and stack.valid_for_read and stack.is_blueprint then
    entities = stack.get_blueprint_entities()
  end
  inv.destroy()
  return entities
end

-- Computes local half-extents of the blueprint so ai-faction.lua can place
-- the siphon requester chest and offering chest cleanly on the player-facing edge.
function B.get_stage1_bounds()
  local entities = B.import_stage1_entities()
  if not entities or #entities == 0 then
    return { min_x = -12, max_x = 12, min_y = -12, max_y = 12 }
  end
  local min_x, max_x = math.huge, -math.huge
  local min_y, max_y = math.huge, -math.huge
  for _, e in ipairs(entities) do
    local p = e.position
    if p then
      if p.x < min_x then min_x = p.x end
      if p.x > max_x then max_x = p.x end
      if p.y < min_y then min_y = p.y end
      if p.y > max_y then max_y = p.y end
    end
  end
  if min_x == math.huge then
    return { min_x = -12, max_x = 12, min_y = -12, max_y = 12 }
  end
  return { min_x = min_x - 4, max_x = max_x + 4, min_y = min_y - 4, max_y = max_y + 4 }
end

-- Stamps the blueprint as aom_ai_faction ghosts without mutating blueprint entities
-- and strips any tiles so the hub sits directly on raw Terminus terrain.
function B.stamp_stage1_ghosts(surface, force, origin)
  if not B.STAGE1_HUB_BP or B.STAGE1_HUB_BP == "" then return {} end

  local inv = game.create_inventory(1)
  local stack = inv[1]
  local status = stack.import_stack(B.STAGE1_HUB_BP)
  if not (status and status >= 0 and stack.valid_for_read and stack.is_blueprint) then
    inv.destroy()
    return {}
  end

  if stack.get_blueprint_tiles() then
    stack.set_blueprint_tiles({})
  end

  local ghosts = stack.build_blueprint({
    surface = surface,
    force = force,
    position = origin,
    build_mode = defines.build_mode.forced,
    raise_built = true
  }) or {}

  inv.destroy()
  return ghosts
end

-- Stamps the hidden 64 MW void power core + invisible pole underneath `target_entity`.
function B.attach_secret_power(surface, force, target_entity)
  if not (target_entity and target_entity.valid) then return nil, nil end
  local pos = target_entity.position
  local bus = surface.create_entity({
    name = "aom-ai-power-bus",
    position = pos,
    force = force,
    raise_built = false
  })
  local pole = surface.create_entity({
    name = "aom-ai-power-pole",
    position = pos,
    force = force,
    raise_built = false
  })
  if bus then bus.destructible = false end
  if pole then pole.destructible = false end
  return bus, pole
end

return B