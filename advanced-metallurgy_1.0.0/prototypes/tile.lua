-- ============================================================================
-- TILE DEFINITION: BASALTIC FOUNDATION (LAVA LOGISTICS GRID)
-- ============================================================================

local vulcanus_tint = {r = 0.3, g = 0.3, b = 0.3, a = 1}

-- Helper function to recursively apply tint to complex sprite tables 
-- (Crucial for the complex transition edges!)
local function tint_sprites(sprite_table)
    if type(sprite_table) == "table" then
        if sprite_table.filename then
            sprite_table.tint = vulcanus_tint
        else
            for _, sub_table in pairs(sprite_table) do
                if type(sub_table) == "table" then
                    tint_sprites(sub_table)
                end
            end
        end
    end
end

-- 1. Steal the vanilla concrete graphics (This keeps your smooth center flooring)
local basaltic_variants = table.deepcopy(data.raw.tile["concrete"].variants)

-- 2. Steal the flat ground edges from the Vulcanus Foundation
local foundation_variants = data.raw.tile["foundation"].variants
local edge_keys = {
    "inner_corner", "outer_corner", "side", "u_transition", "o_transition", "transition"
}

-- Graft the foundation edges onto our concrete center
for _, key in pairs(edge_keys) do
    if foundation_variants[key] then
        basaltic_variants[key] = table.deepcopy(foundation_variants[key])
    end
end

-- CRITICAL FIX: Tell the engine to actually draw these ground edges!
basaltic_variants.empty_transitions = false

-- 3. The HR Fix: Loop through EVERY tile category (which now includes our newly grafted Foundation edges) and tint them!
local variant_categories = {
    "main", "inner_corner", "outer_corner", "side", "u_transition", "o_transition"
}

for _, category in pairs(variant_categories) do
    if basaltic_variants[category] then
        for _, variant in pairs(basaltic_variants[category]) do
            -- Tint the Low-Res fallback
            variant.tint = vulcanus_tint
            -- Explicitly tint the High-Res sprites!
            if variant.hr_version then
                variant.hr_version.tint = vulcanus_tint
            end
        end
    end
end

-- 4. Tint the material background (Space Age specific)
if basaltic_variants.material_background then
    basaltic_variants.material_background.tint = vulcanus_tint
    if basaltic_variants.material_background.hr_version then
        basaltic_variants.material_background.hr_version.tint = vulcanus_tint
    end
end

-- 5. Define the actual Tile prototype
local basaltic_foundation_tile = {
  type = "tile",
  name = "basaltic-foundation",
  
  layer = 62, 
  
  order = "b[concrete]-c[basaltic-foundation]",
  needs_correction = false,
  minable = {mining_time = 0.1, result = "basaltic-foundation"},
  mined_sound = {filename = "__base__/sound/deconstruct-bricks.ogg", volume = 0.8},
  
  -- Prevent normal buildings from being placed
  collision_mask = {
    layers = {
      ground_tile = true
    }
  },
  
  -- Allow logistics, players, and trains
  allowed_building_collision_masks = {
    layers = {
      object = true,
      player = true,
      train = true
    }
  },
  
  -- Inject the explicitly tinted Low-Res AND High-Res graphics here:
  variants = basaltic_variants,

  walking_speed_modifier = 1.2, 
  vehicle_friction_modifier = 0.8,
  
  -- Map color synced to your exact tint variables
  map_color = vulcanus_tint, 
  
  scrolling_sound = {
    file = { filename = "__base__/sound/walking/concrete-1.ogg", volume = 0.6 }
  },
  can_be_part_of_blueprint = true,
  subgroup = "vulcanus-tiles",
  
  -- Backup Engine Override: Natively supports tinting the whole tile object
  tint = vulcanus_tint
}

-- ============================================================================
-- 6. THE EDGE FIX: Steal and paint the Vanilla Transitions
-- ============================================================================

-- Grab the standard edges
basaltic_foundation_tile.transitions = table.deepcopy(data.raw.tile["foundation"].transitions)

-- Grab the complex corners (Space Age addition)
if data.raw.tile["foundation"].transitions_between_transitions then
    basaltic_foundation_tile.transitions_between_transitions = table.deepcopy(data.raw.tile["foundation"].transitions_between_transitions)
end

-- Force them into your dark grey Carbide tint
tint_sprites(basaltic_foundation_tile.transitions)

if basaltic_foundation_tile.transitions_between_transitions then
    tint_sprites(basaltic_foundation_tile.transitions_between_transitions)
end

-- ============================================================================
-- 7. Inject the finished tile into the game engine
-- ============================================================================
data:extend({ basaltic_foundation_tile })