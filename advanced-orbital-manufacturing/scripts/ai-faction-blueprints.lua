-- scripts/ai-faction-blueprints.lua
-- Pre-baked blueprint registry for aom_ai_faction outposts.

local B = {}

-- Updated /editor blueprint string (with 2 radiative-thermal-manifolds).
-- Tiles are stripped automatically on stamp; no power poles needed inside the blueprint.
B.STAGE1_HUB_BP = "0eNrdWm2S2jgQvYt+2yksWbKhdk8yNUUJW4ASfxBZZjM1xQFykFwsJ4lkGGzAQkgmVVvza2Y81utW9+unbsE7WBUt2wleSbB4BzyrqwYsXt5BwzcVLfSzipYMLICgOaeS71kot0yUtAhLWvF1XeTgEABe5ewHWESHYGRpLVZcqgWCNYyKbBsWdFULKmvxNlgLD68BYJXkkrOjD90fb8uqLVdMKPDgAV8CsKsbBVFX2gEFGyKUfMEBeAMLDGdfsDIoWMZ3lzhbRqXy7yvLuqUf7yy/t7RQPqh3q1obAnqDV37ByX6h6G/4hYJHEjDq2Clc5DACG59hab6nVcbyo5c77fsYWnwR/hFE7I8YjSMSf0Q4jpj4I87HEVNvRGSI49wf0RDHaHaGbHgWbvlmG+4Ui5pWMDMs+oCNUgNsNA3WENEI3oFtlcqIjajVzwdMmKgaIdcYIxuzotgfEhkgsT9kbIAk/pDYAJn4QxIDZOoPmRgg5/6QBvrDmT+kgfowehr10fGQzLk4HTqLdMwgnFTCJsGBaBqsocZgPA3WUGcQ+8BCmzzCvtaKutqEW6oSmIe8apiQ6oW7oB3pLtKn9q7aOinqYrliW7rntdDrMi6ylsslq+iqYDlYSNGy4PxYLcnPNtZcNHJ509iVTAq170bSFdftSJhTSRsmdVenO0lJdVupo5TV5Y52HYda9vvnL3AY3bizIkBrYaSTUmTM/NwHNrJlHvXKkG1ZyTPVtO0KHcW7cPC2ZAfdJM9YWLJC8mrj2EBGrumIbOlA0GuD1w2y/5bQpLyZ6IC89GVmpcPIOS7qVb2rhbyP2B3jOjLfW6Yqd80LJRyNfrE5UuQ4YZ3HttdR870O6fptJQupEPTNYjodZmrLWsEbqYLyoQ1u+XJWhJmVgumkXBkp4KMI2sf7FIh7RTglk4lQlU4jLXhzJwIE4PzGxdOTaVVvytxNwq50/d/uQas1Hyu3eal5ulyLutRLaLvnDVBMex24pf63XLXrdWdZH0CjMegdWdNG3j0I+wjcimI8hg0dCTYwYCBYjPxSdha5z5Cy2CdlXftmTxmeVGmmAo6JD2xqLeDEIRLpVfkOIhHBMfDUiWrpzUXYZ6Da3CfA3bh3FeD/W5/8z3iXjF3Hx8GuDZKFI58YngTLRlIM/Uh6UoNPQVKMJomLSbOwT98JE5tmYdf7ox7SyDAyyVNjABIfWGINQOowpvRwf2kOw/day0YRl25YqDTkm8U79MjpStwaTnJxy/e0am3qgudaMGW/w5IqFf3hWMRPrGHiIpLEdlVJ4OPD1QDtYrgynitO9CKud9oDdwzVTmKv+nnamE/wJFkwqQ3xEjFsUxvSi9iRhHfqDV/V272O5dya9L3LmhYNm3wxQFKHSsAXlWC9WCbzSTE2pS7x+SQLxrbUJVPv3QcmDLWUwKeZgNEjGUjQpFAZP0GNn7cPU5Lx80wkD4WKTAuViVXJ8/ZhYlX6NBO3U/toqOaTQnWsa3Vm/6fMaI16gSSAgZJO+Bq8qBnw9Lt6g0umT/r+iy0B2CuN63AxgXMcQzyDEBE4Oxz+AHmOgNM="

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