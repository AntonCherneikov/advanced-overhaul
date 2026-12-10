local manifest = {
  ring_diameter_tiles = 96,
  sprite_scale = 1.500000,
  gateway_size = { width = 2048, height = 2048 },
  gateway_shift = { 0.0000, 1.1250 },
  slices = {
    [1] = { id = "01", kind = "chevron", angle = 0, width = 264, height = 470, offset = {0, -36}, shift = {0.0000, 0.1406} },
    [2] = { id = "02", kind = "coil", angle = 15, width = 290, height = 502, offset = {10, -35}, shift = {-0.1563, -0.1094} },
    [3] = { id = "03", kind = "coil", angle = 30, width = 563, height = 564, offset = {23, -34}, shift = {-0.2891, 0.3438} },
    [4] = { id = "04", kind = "chevron", angle = 45, width = 691, height = 656, offset = {32, -32}, shift = {-0.1953, 0.5000} },
    [5] = { id = "05", kind = "coil", angle = 60, width = 574, height = 508, offset = {35, -22}, shift = {-0.4531, -0.3125} },
    [6] = { id = "06", kind = "coil", angle = 75, width = 476, height = 318, offset = {37, -11}, shift = {-0.1563, 0.0313} },
    [7] = { id = "07", kind = "chevron", angle = 90, width = 411, height = 270, offset = {38, 0}, shift = {0.3672, 0.0469} },
    [8] = { id = "08", kind = "coil", angle = 105, width = 465, height = 323, offset = {37, 11}, shift = {0.1016, 0.2266} },
    [9] = { id = "09", kind = "coil", angle = 120, width = 538, height = 560, offset = {35, 24}, shift = {0.3906, -0.0938} },
    [10] = { id = "10", kind = "chevron", angle = 135, width = 658, height = 673, offset = {33, 33}, shift = {-0.4219, 0.3516} },
    [11] = { id = "11", kind = "coil", angle = 150, width = 593, height = 570, offset = {24, 36}, shift = {0.3047, -0.2344} },
    [12] = { id = "12", kind = "coil", angle = 165, width = 370, height = 512, offset = {12, 37}, shift = {0.1406, 0.1250} },
    [13] = { id = "13", kind = "chevron", angle = 180, width = 293, height = 475, offset = {0, 38}, shift = {0.0234, -0.0078} },
    [14] = { id = "14", kind = "coil", angle = 195, width = 368, height = 519, offset = {-12, 37}, shift = {-0.0469, -0.0391} },
    [15] = { id = "15", kind = "coil", angle = 210, width = 594, height = 574, offset = {-24, 36}, shift = {-0.2344, -0.3281} },
    [16] = { id = "16", kind = "chevron", angle = 225, width = 660, height = 673, offset = {-33, 33}, shift = {0.4688, 0.3516} },
    [17] = { id = "17", kind = "coil", angle = 240, width = 536, height = 544, offset = {-35, 24}, shift = {-0.4375, -0.4219} },
    [18] = { id = "18", kind = "coil", angle = 255, width = 466, height = 301, offset = {-37, 11}, shift = {-0.0781, -0.2891} },
    [19] = { id = "19", kind = "chevron", angle = 270, width = 410, height = 270, offset = {-38, 0}, shift = {-0.3906, 0.0469} },
    [20] = { id = "20", kind = "coil", angle = 285, width = 476, height = 287, offset = {-37, -10}, shift = {0.1563, -0.2422} },
    [21] = { id = "21", kind = "coil", angle = 300, width = 575, height = 571, offset = {-35, -24}, shift = {0.4766, 0.1641} },
    [22] = { id = "22", kind = "chevron", angle = 315, width = 692, height = 657, offset = {-32, -31}, shift = {0.2188, -0.4766} },
    [23] = { id = "23", kind = "coil", angle = 330, width = 512, height = 565, offset = {-21, -34}, shift = {-0.4219, 0.3672} },
    [24] = { id = "24", kind = "coil", angle = 345, width = 309, height = 504, offset = {-10, -35}, shift = {-0.2422, -0.0625} },
  }
}
-- Snap all 24 entity positions (selection boxes & gantry targets) onto a clean circle
-- while compensating sprite shift so every slice + glow PNG stays pixel-locked.
local RING_RADIUS_X = 37.5   -- Tile radius of ring wall centerline (inner lip = 30, outer ~45)
local RING_RADIUS_Y = 37.5   -- Slightly lower (e.g. 36.5) if you want subtle 45-deg ovaling
local RING_CENTER_Y = 0.5    -- Slight south nudge for the thicker 45-deg south rim

for _, s in ipairs(manifest.slices) do
  local vis_x = s.offset[1] + s.shift[1]
  local vis_y = s.offset[2] + s.shift[2]

  local rad = math.rad(s.angle)
  local new_x = math.floor(math.sin(rad) * RING_RADIUS_X + 0.5)
  local new_y = math.floor(-math.cos(rad) * RING_RADIUS_Y + RING_CENTER_Y + 0.5)

  s.offset = {new_x, new_y}
  s.shift  = {vis_x - new_x, vis_y - new_y}
end

return manifest