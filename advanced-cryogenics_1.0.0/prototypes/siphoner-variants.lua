-- prototypes/siphoner-variants.lua
local sheets = require("__advanced-cryogenics__.graphics.entity.floater.floater-sheets")

local variants = {}

variants.count = 16
variants.size = 1.4
local SPEED_SPREAD = 0.06

function variants.name(k)
  return k == 1 and "siphoner" or "siphoner-" .. k
end

function variants.get(k)
  return
  {
    name = variants.name(k),
    index = k,
    size = variants.size,
    first = math.floor((k - 1) * sheets.frames / variants.count),
    speed = 1 + SPEED_SPREAD * (((k * 7) % variants.count) / (variants.count - 1) * 2 - 1),
  }
end

function variants.animation_speed(variant)
  return sheets.animation_speed * variant.speed / math.sqrt(variant.size)
end

function variants.cruise_frame(variant, tick)
  return (variant.first + math.floor(tick * variants.animation_speed(variant))) % sheets.frames
end

variants.by_name = {}
for k = 1, variants.count do
  local variant = variants.get(k)
  variants.by_name[variant.name] = variant
end

return variants