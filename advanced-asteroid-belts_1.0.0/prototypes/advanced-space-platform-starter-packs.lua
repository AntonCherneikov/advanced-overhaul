local util = require("util")

local function make_starter_pack(spec)
  local base_pack = data.raw["space-platform-starter-pack"]["space-platform-starter-pack"]
  local pack = util.table.deepcopy(base_pack)

  pack.name = spec.name
  pack.order = (base_pack.order or "d[space-platform-starter-pack]") .. "-" .. (spec.order_suffix or spec.name)

  if spec.icon then
    pack.icons = nil
    pack.icon = spec.icon
    pack.icon_size = spec.icon_size or 64
  elseif spec.tint then
    pack.icons = {
      {
        icon = base_pack.icon or "__space-age__/graphics/icons/space-platform-starter-pack.png",
        icon_size = base_pack.icon_size or 64,
        tint = spec.tint
      }
    }
  end

  local initial_items = {}
  local ingredients = {
    {type = "item", name = "space-platform-starter-pack", amount = 1}
  }

  for item_name, count in pairs(spec.items) do
    table.insert(initial_items, {type = "item", name = item_name, amount = count})
    table.insert(ingredients,   {type = "item", name = item_name, amount = count})
  end

  pack.initial_items = initial_items

  local recipe = {
    type = "recipe",
    name = spec.name,
    enabled = false,
    energy_required = spec.energy_required or 30,
    subgroup = pack.subgroup or "space-platform",
    order = pack.order,
    ingredients = ingredients,
    results = {
      {type = "item", name = spec.name, amount = 1}
    }
  }

  data:extend({pack, recipe})
end

-- ============================================================================
-- STARTER PACK DEFINITIONS
-- ============================================================================

-- 1. Advanced Space Platform Starter Pack
make_starter_pack({
  name = "advanced-space-platform-starter-pack",
  order_suffix = "b[advanced]",
  tint = {r = 0.5, g = 0.85, b = 1.0, a = 1.0},
  energy_required = 30,
  items = {
    ["space-platform-foundation"] = 200,
    ["spaceship-ablative-armor"]  = 44,
    ["solar-panel"]               = 12,
    ["accumulator"]               = 8,
    ["cargo-bay"]                 = 2,
    ["fast-inserter"]             = 8,
    ["gun-turret"]                = 8,
    ["piercing-rounds-magazine"]  = 200
  }
})

-- 2. Asteroid Harvesting Space Platform Starter Pack
make_starter_pack({
  name = "asteroid-harvesting-space-platform-starter-pack",
  order_suffix = "c[asteroid-harvesting]",
  tint = {r = 1.0, g = 0.8, b = 0.3, a = 1.0},
  energy_required = 45,
  items = {
    ["space-platform-foundation"]        = 450,
    ["transport-belt"]                   = 40,
    ["spaceship-ablative-armor"]         = 38,
    ["bulk-inserter"]                    = 21,
    ["solar-panel"]                      = 12,
    ["gun-turret"]                       = 12,
    ["accumulator"]                      = 8,
    ["fast-inserter"]                    = 8,
    ["crusher"]                          = 6,
    ["biomechanical-asteroid-collector"] = 2,
    ["advanced-cargo-bay"]               = 2,
    ["piercing-rounds-magazine"]  		 = 200

  }
})

-- 3. Weapons Platform Space Platform Starter Pack
make_starter_pack({
  name = "weapons-platform-space-platform-starter-pack",
  order_suffix = "d[weapons-platform]",
  tint = {r = 1.0, g = 0.35, b = 0.35, a = 1.0}, -- Crimson/tactical red tint
  energy_required = 45,
  items = {
    ["space-platform-foundation"] = 250,
    ["spaceship-ablative-armor"]  = 42,
    ["solar-panel"]               = 6,
    ["accumulator"]               = 4,
    ["orbital-weapons-bay"]       = 2,
    ["fast-inserter"]             = 6,
    ["gun-turret"]                = 4,
    ["piercing-rounds-magazine"]  = 200
  }
})