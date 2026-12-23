-- ==============================================================================
-- 1. CONFIGURATION & CONSTANTS
-- ==============================================================================

local AGGRESSION_CHECK_INTERVAL = 3600           -- How often to check stats (3600 ticks = 60 seconds)
local DEMOLISHER_AGGRO_REFRESH_RATE = 600        -- Refresh long-range aggro every 10 seconds (600 ticks)

local PEGMATITE_AGGRESSION_THRESHOLD = 5000      -- Threshold in items mined
local STEAM_AGGRESSION_THRESHOLD = 50000         -- Threshold in fluid stored
local STEAM_ATTACK_COOLDOWN = 32000              -- Cooldown in ticks (32000 ticks = ~8.8 minutes)

-- Spawn Distance Settings
local PEGMATITE_SPAWN_MIN_DIST = 100
local PEGMATITE_SPAWN_MAX_DIST = 200
local STEAM_SPAWN_MIN_DIST = 300                 -- Far outside the reactor complex
local STEAM_SPAWN_MAX_DIST = 450
local STEAM_BASE_CLEARANCE_RADIUS = 60           -- Minimum distance from any player structure

-- Pre-Caching & Staggered Wave Settings (Unique tick intervals: avoid 60, 120, 600, 3600)
local SPAWN_SCOUT_INTERVAL = 90                  -- Scout 1 spot every 1.5s while caches are low
local WAVE_DRIP_INTERVAL = 15                    -- Spawn 1 demolisher or 2 worms every 0.25s
local MAX_CACHED_DEMOLISHER_SPOTS = 12           -- Reserve enough perimeter spots for 2+ full waves
local MAX_CACHED_LAVA_SPOTS = 60                 -- Pre-validated lava coordinates near reactors
local WORMS_PER_DRIP = 2                         -- Magma worms created per 15-tick step

local ABLATIVE_REPAIR_PACK = "ablative-armor-repair-pack"
local ABLATIVE_WALL_NAME = "spaceship-ablative-armor"
local REPAIR_BAY_NAME = "spaceship-repair-bay"
local ABLATIVE_HEAL_AMOUNT = 250
local ABLATIVE_REPAIR_PORT_RANGE = 16            -- Range of the spaceship-repair-bay
local ABLATIVE_PERSONAL_TICK_RATE = 60
local ABLATIVE_ORBIT_TICK_RATE = 120
local ABLATIVE_TRANSIT_TICK_RATE = 360

local SAFE_ENTITIES = {
    ["geothermal-reactor"] = true,
    ["sic-high-pressure-pipe"] = true,
    ["sic-high-pressure-underground-pipe"] = true,
    ["sic-high-pressure-storage-tank"] = true,
    ["supercritical-steam-generator"] = true,
    ["foundry"] = true,
    --["flare-stack"] = true,
    ["pump"] = true,
    ["sic-advanced-industrial-storage-tank"] = true,
    ["arc-furnace"] = true
}

local LAVA_TILE_NAMES = {
    ["lava"] = true,
    ["lava-hot"] = true
}

local DEMOLISHER_FILTERS = {
    {filter = "type", type = "segmented-unit"},
    {filter = "type", type = "segment"}
}

local REPAIR_BAY_FILTERS = {
    {filter = "name", name = REPAIR_BAY_NAME}
}

-- ==============================================================================
-- 2. HELPER FUNCTIONS: DEMOLISHER & STEAM LOGIC
-- ==============================================================================

local function spawn_pegmatite_patch(surface, center_pos, base_amount)
    local function place_circle(origin)
        local radius = 4
        local placed = 0
        for x = -radius, radius do
            for y = -radius, radius do
                if (x * x + y * y) <= (radius * radius) then
                    local pos = {x = origin.x + x, y = origin.y + y}
                    if surface.can_place_entity({name = "vitrified-pegmatite", position = pos}) then
                        surface.create_entity({
                            name = "vitrified-pegmatite",
                            position = pos,
                            amount = math.random(math.floor(base_amount * 0.8), math.floor(base_amount * 1.2))
                        })
                        placed = placed + 1
                    end
                end
            end
        end
        return placed
    end

    if place_circle(center_pos) == 0 then
        local fallback = surface.find_non_colliding_position("vitrified-pegmatite", center_pos, 24, 1)
        if fallback then
            place_circle(fallback)
        end
    end
end

-- Registers a spawned demolisher so its retaliation timer never wears off mid-journey
local function register_hunter_aggro(demolisher, target, force)
    demolisher.damage(1, force, "physical", target)

    storage.script_demolishers = storage.script_demolishers or {}
    if demolisher.unit_number then
        storage.script_demolishers[demolisher.unit_number] = true
    end

    -- Factorio 2.1: head LuaEntity and its controlling LuaSegmentedUnit have separate unit_numbers
    local seg_unit
    local ok_seg, su = pcall(function() return demolisher.segmented_unit end)
    if ok_seg and su and su.valid then
        seg_unit = su
        storage.script_demolishers[seg_unit.unit_number] = true
    end

    local hunter_key = (seg_unit and seg_unit.unit_number) or demolisher.unit_number
    storage.active_hunters = storage.active_hunters or {}
    storage.active_hunters[hunter_key] = {
        demolisher = demolisher,
        head_unit_number = demolisher.unit_number,
        target = target,
        force = force
    }
end

-- Periodically refreshes aggro on long-range demolishers until they reach the base
local function refresh_demolisher_aggro()
    if not storage.active_hunters then return end

    for unit_number, data in pairs(storage.active_hunters) do
        local demo = data.demolisher
        if not demo or not demo.valid then
            storage.active_hunters[unit_number] = nil
        else
            local target = data.target
            local force = data.force

            -- If the original target reactor/extractor was destroyed, pick a new one on the same surface
            if (not target or not target.valid) and force and force.valid then
                local fallback_targets = demo.surface.find_entities_filtered({
                    name = {"geothermal-reactor", "arc-furnace", "core-extractor"},
                    force = force,
                    limit = 1
                })
                target = fallback_targets[1]
                data.target = target
            end

            if target and target.valid and force and force.valid then
                demo.damage(1, force, "physical", target)
            else
                storage.active_hunters[unit_number] = nil
            end
        end
    end
end

-- Pegmatite helper: spawns anywhere it can find a spot within 100-200 tiles
local function find_fast_demolisher_spawn(surface, center_pos, demo_name)
    for attempt = 1, 8 do
        local angle = math.random() * 2 * math.pi
        local distance = math.random(PEGMATITE_SPAWN_MIN_DIST, PEGMATITE_SPAWN_MAX_DIST)
        local search_pos = {
            x = center_pos.x + (math.cos(angle) * distance),
            y = center_pos.y + (math.sin(angle) * distance)
        }
        local spawn_pos = surface.find_non_colliding_position(demo_name, search_pos, 24, 8)
        if spawn_pos then
            return spawn_pos
        end
    end
    return nil
end

-- Caches reactor/arc-furnace positions on Vulcanus so the background scout never scans the whole surface
local function refresh_vulcanus_reactors(force)
    local surface = game.surfaces["vulcanus"]
    if not surface then return {} end

    local reactors = surface.find_entities_filtered({
        name = {"geothermal-reactor", "arc-furnace"},
        force = force
    })

    local positions = {}
    for i = 1, #reactors do
        local r = reactors[i]
        if r.valid then
            positions[#positions + 1] = r.position
        end
    end

    storage.cached_reactor_positions = positions
    storage.steam_target_force = force.name

    if #positions == 0 then
        storage.cached_steam_spawns = {}
        storage.cached_lava_spots = {}
    end

    return reactors
end

-- Lightweight single-attempt perimeter check (used by background scout and rare emergency fallback)
local function try_single_perimeter_spot(surface, center_pos, demo_name, player_force, ignore_clearance)
    local min_dist = ignore_clearance and 220 or STEAM_SPAWN_MIN_DIST
    local max_dist = ignore_clearance and 350 or STEAM_SPAWN_MAX_DIST

    local angle = math.random() * 2 * math.pi
    local distance = math.random(min_dist, max_dist)
    local search_pos = {
        x = center_pos.x + (math.cos(angle) * distance),
        y = center_pos.y + (math.sin(angle) * distance)
    }

    local chunk_pos = {x = math.floor(search_pos.x / 32), y = math.floor(search_pos.y / 32)}
    if not surface.is_chunk_generated(chunk_pos) then return nil end

    if not ignore_clearance then
        local clearance_box = {
            {search_pos.x - STEAM_BASE_CLEARANCE_RADIUS, search_pos.y - STEAM_BASE_CLEARANCE_RADIUS},
            {search_pos.x + STEAM_BASE_CLEARANCE_RADIUS, search_pos.y + STEAM_BASE_CLEARANCE_RADIUS}
        }
        if surface.count_entities_filtered({area = clearance_box, force = player_force, limit = 1}) > 0 then
            return nil
        end
    end

    return surface.find_non_colliding_position(demo_name, search_pos, 24, 8)
end

-- BACKGROUND SCOUT: Slowly fills spawn caches during the 8.8-minute downtime, then idles at ~0.00 ms
local function scout_steam_spawn_locations()
    storage.cached_steam_spawns = storage.cached_steam_spawns or {}
    storage.cached_lava_spots = storage.cached_lava_spots or {}

    local need_demos = #storage.cached_steam_spawns < MAX_CACHED_DEMOLISHER_SPOTS
    local need_lava = #storage.cached_lava_spots < MAX_CACHED_LAVA_SPOTS
    if not need_demos and not need_lava then return end

    local surface = game.surfaces["vulcanus"]
    if not surface then return end

    local reactor_positions = storage.cached_reactor_positions
    if not reactor_positions or #reactor_positions == 0 then return end

    local force_name = storage.steam_target_force or "player"
    local player_force = game.forces[force_name] or game.forces["player"]
    local center_pos = reactor_positions[math.random(#reactor_positions)]

    -- 1. Scout ONE perimeter spot per tick (tested with big-demolisher so any size fits)
    if need_demos then
        local misses = storage.scout_consecutive_misses or 0
        local use_fallback = (misses >= 20)
        local spot = try_single_perimeter_spot(surface, center_pos, "big-demolisher", player_force, use_fallback)

        if spot then
            storage.cached_steam_spawns[#storage.cached_steam_spawns + 1] = {
                pos = spot,
                strict = not use_fallback
            }
            storage.scout_consecutive_misses = 0
        else
            storage.scout_consecutive_misses = use_fallback and 0 or (misses + 1)
        end
    end

    -- 2. Scout THREE lava coordinates per tick (pure tile lookups, negligible cost)
    if need_lava then
        for _ = 1, 3 do
            if #storage.cached_lava_spots >= MAX_CACHED_LAVA_SPOTS then break end

            local angle = math.random() * 2 * math.pi
            local dist = math.random(20, 200)
            local pos = {
                x = math.floor(center_pos.x + math.cos(angle) * dist) + 0.5,
                y = math.floor(center_pos.y + math.sin(angle) * dist) + 0.5
            }

            local tile = surface.get_tile(pos.x, pos.y)
            if tile and tile.valid and LAVA_TILE_NAMES[tile.name] then
                storage.cached_lava_spots[#storage.cached_lava_spots + 1] = pos
            end
        end
    end
end

-- Pulls a pre-cached spot and confirms the player hasn't built over it since it was scouted
local function pop_valid_demolisher_spot(surface, target_pos, demo_name, player_force)
    local cache = storage.cached_steam_spawns or {}

    for _ = 1, 3 do
        if #cache == 0 then break end
        local entry = table.remove(cache)
        local pos = entry.pos or entry
        local check_clearance = (entry.strict ~= false)

        local clear = true
        if check_clearance then
            local clearance_box = {
                {pos.x - STEAM_BASE_CLEARANCE_RADIUS, pos.y - STEAM_BASE_CLEARANCE_RADIUS},
                {pos.x + STEAM_BASE_CLEARANCE_RADIUS, pos.y + STEAM_BASE_CLEARANCE_RADIUS}
            }
            clear = (surface.count_entities_filtered({area = clearance_box, force = player_force, limit = 1}) == 0)
        end

        if clear then
            if surface.can_place_entity({name = demo_name, position = pos}) then
                return pos
            end
            local nudged = surface.find_non_colliding_position(demo_name, pos, 8, 2)
            if nudged then return nudged end
        end
    end

    -- Emergency fallback only if the cache was emptied (e.g. spamming /spawn_worm steam)
    for attempt = 1, 4 do
        local spot = try_single_perimeter_spot(surface, target_pos, demo_name, player_force, attempt > 2)
        if spot then return spot end
    end
    return nil
end

-- DRIP SPAWNER: Spawns queued demolishers and magma worms smoothly across multiple ticks
local function process_pending_spawns()
    local queue = storage.pending_spawns
    if not queue or #queue == 0 then return end

    local surface = game.surfaces["vulcanus"]
    if not surface then
        storage.pending_spawns = {}
        return
    end

    local next_job = queue[#queue]

    -- Spawn at most ONE demolisher on this tick
    if next_job.kind == "demolisher" then
        table.remove(queue)
        local force = next_job.force
        if not force or not force.valid then return end

        local target = next_job.target
        if not target or not target.valid then
            local fallback = surface.find_entities_filtered({
                name = {"geothermal-reactor", "arc-furnace"},
                force = force,
                limit = 1
            })
            target = fallback[1]
        end
        if not target or not target.valid then return end

        local spawn_pos = pop_valid_demolisher_spot(surface, target.position, next_job.name, force)
        if spawn_pos then
            local demolisher = surface.create_entity({
                name = next_job.name,
                position = spawn_pos,
                force = "enemy"
            })
            if demolisher then
                register_hunter_aggro(demolisher, target, force)
            end
        end
        return
    end

    -- Otherwise, drip out up to WORMS_PER_DRIP magma worms on this tick
    local worms_handled = 0
    while worms_handled < WORMS_PER_DRIP and #queue > 0 and queue[#queue].kind == "worm" do
        local job = table.remove(queue)
        worms_handled = worms_handled + 1

        local pos = job.pos
        if not pos and job.target_pos then
            for _ = 1, 4 do
                local angle = math.random() * 2 * math.pi
                local dist = math.random(20, 200)
                local candidate = {
                    x = math.floor(job.target_pos.x + math.cos(angle) * dist) + 0.5,
                    y = math.floor(job.target_pos.y + math.sin(angle) * dist) + 0.5
                }
                local tile = surface.get_tile(candidate.x, candidate.y)
                if tile and tile.valid and LAVA_TILE_NAMES[tile.name] then
                    pos = candidate
                    break
                end
            end
        end

        if pos then
            local area = {{pos.x - 2, pos.y - 2}, {pos.x + 2, pos.y + 2}}
            if surface.count_entities_filtered({area = area, name = "magma-worm-turret", limit = 1}) == 0 then
                surface.create_entity({name = "magma-worm-turret", position = pos, force = "enemy"})
            end
        end
    end
end

local function trigger_demolisher_attack(force)
    local surface = game.surfaces["vulcanus"]
    if not surface then return end

    local extractors = surface.find_entities_filtered({name = "core-extractor", force = force})
    local targets = {}
    for i = 1, #extractors do
        local extractor = extractors[i]
        if extractor.status == defines.entity_status.working then
            targets[#targets + 1] = extractor
        end
    end

    if #targets == 0 then return end

    local target = targets[math.random(#targets)]
    local spawn_pos = find_fast_demolisher_spawn(surface, target.position, "medium-demolisher")

    if spawn_pos then
        local demolisher = surface.create_entity({
            name = "medium-demolisher",
            position = spawn_pos,
            force = "enemy"
        })

        if demolisher then
            register_hunter_aggro(demolisher, target, force)
            game.print({"message.demolisher-attack-warning"})
        end
    end
end

-- Queues a steam demolisher wave using pre-cached coordinates (near-zero work on trigger tick)
local function trigger_steam_demolisher_attack(force)
    local surface = game.surfaces["vulcanus"]
    if not surface then return false end

    local reactors = refresh_vulcanus_reactors(force)
    if #reactors == 0 then return false end

    local target = reactors[math.random(#reactors)]
    if not target or not target.valid then return false end
    local target_pos = target.position

    local roll = math.random(1, 100)
    local demo_name, demo_count
    if roll <= 82 then
        demo_name, demo_count = "small-demolisher", math.random(1, 5)
    elseif roll <= 98 then
        demo_name, demo_count = "medium-demolisher", math.random(1, 2)
    else
        demo_name, demo_count = "big-demolisher", 1
    end

    storage.pending_spawns = storage.pending_spawns or {}
    storage.cached_lava_spots = storage.cached_lava_spots or {}

    -- Push magma worms first so demolishers (at the end of the stack) pop and spawn first
    local worm_target_count = math.random(20, 40)
    for _ = 1, worm_target_count do
        local lava_pos = (#storage.cached_lava_spots > 0) and table.remove(storage.cached_lava_spots) or nil
        storage.pending_spawns[#storage.pending_spawns + 1] = {
            kind = "worm",
            pos = lava_pos,
            target_pos = target_pos
        }
    end

    for _ = 1, demo_count do
        storage.pending_spawns[#storage.pending_spawns + 1] = {
            kind = "demolisher",
            name = demo_name,
            target = target,
            force = force
        }
    end

    game.print({"message.steam-demolisher-attack-warning"})
    game.forces["player"].play_sound({path = "steam-demolisher-attack-warning", volume_modifier = 1.0})
    game.forces["player"].play_sound({path = "drone-alarm", volume_modifier = 0.85})
    return true
end

-- ==============================================================================
-- 3. HELPER FUNCTIONS: ABLATIVE ARMOR LOGIC
-- ==============================================================================

local function rebuild_repair_bay_registry()
    local by_surface = {}
    for _, surface in pairs(game.surfaces) do
        if surface.valid and surface.platform then
            local bays = surface.find_entities_filtered({name = REPAIR_BAY_NAME})
            if #bays > 0 then
                local map = {}
                for i = 1, #bays do
                    local bay = bays[i]
                    if bay.valid and bay.unit_number then
                        map[bay.unit_number] = bay
                    end
                end
                if next(map) ~= nil then
                    by_surface[surface.index] = map
                end
            end
        end
    end
    storage.repair_bays_by_surface = by_surface
end

local function register_repair_bay(entity)
    if not entity or not entity.valid or not entity.unit_number then return end
    local surface = entity.surface
    if not surface or not surface.valid or not surface.platform then return end

    if not storage.repair_bays_by_surface then
        rebuild_repair_bay_registry()
    end

    local surface_index = surface.index
    local bays = storage.repair_bays_by_surface[surface_index]
    if not bays then
        bays = {}
        storage.repair_bays_by_surface[surface_index] = bays
    end
    bays[entity.unit_number] = entity
end

local function unregister_repair_bay(entity)
    if not entity then return end
    local unit_number = entity.unit_number
    if not unit_number then return end

    if storage.bay_repair_pools then
        storage.bay_repair_pools[unit_number] = nil
    end

    local by_surface = storage.repair_bays_by_surface
    if not by_surface then return end

    local surface_index = entity.surface_index or (entity.surface and entity.surface.index)
    local bays = surface_index and by_surface[surface_index]
    if bays then
        bays[unit_number] = nil
        if next(bays) == nil then
            by_surface[surface_index] = nil
        end
    end
end

local function clear_surface_repair_bays(event)
    local by_surface = storage.repair_bays_by_surface
    if not by_surface then return end

    local bays = by_surface[event.surface_index]
    if not bays then return end

    if storage.bay_repair_pools then
        for unit_number in pairs(bays) do
            storage.bay_repair_pools[unit_number] = nil
        end
    end
    by_surface[event.surface_index] = nil
end

local function process_personal_ablative_repairs()
    storage.personal_repair_pools = storage.personal_repair_pools or {}

    for _, player in pairs(game.connected_players) do
        local character = player.character
        if character and character.grid then
            local inventory = player.get_main_inventory()
            local packs_available = inventory and inventory.get_item_count(ABLATIVE_REPAIR_PACK) or 0
            local player_juice = storage.personal_repair_pools[player.index] or 0

            if packs_available > 0 or player_juice > 0 then
                for _, equipment in pairs(character.grid.equipment) do
                    if equipment.name == "personal-ablative-armor" and equipment.shield < equipment.max_shield then

                        local missing_shield = equipment.max_shield - equipment.shield
                        local pack_value = ABLATIVE_HEAL_AMOUNT
                        if player.force.technologies["ablative-armor-optimization"] and player.force.technologies["ablative-armor-optimization"].researched then
                            pack_value = pack_value * 2
                        end

                        local target_heal = math.min(missing_shield, pack_value)

                        if player_juice < target_heal and packs_available > 0 then
                            inventory.remove({name = ABLATIVE_REPAIR_PACK, count = 1})
                            packs_available = packs_available - 1
                            player_juice = player_juice + pack_value
                        end

                        if player_juice > 0 then
                            local heal_applied = math.min(target_heal, player_juice)
                            equipment.shield = equipment.shield + heal_applied
                            player_juice = player_juice - heal_applied

                            player.play_sound({path = "ablative-armor-repair-sound", volume = 0.8})
                            player.create_local_flying_text({
                                text = "+" .. math.floor(heal_applied) .. " Ablative Integrity",
                                position = player.position,
                                color = {r = 1, g = 0.8, b = 0}
                            })
                        end
                        break
                    end
                end

                storage.personal_repair_pools[player.index] = player_juice
            end
        end
    end
end

local function process_bay_ablative_repairs(event)
    storage.bay_repair_pools = storage.bay_repair_pools or {}
    if not storage.repair_bays_by_surface then
        rebuild_repair_bay_registry()
    end

    local by_surface = storage.repair_bays_by_surface
    if not next(by_surface) then return end

    for surface_index, bays_on_surface in pairs(by_surface) do
        local surface = game.surfaces[surface_index]
        local platform = surface and surface.valid and surface.platform

        if not platform then
            for unit_number in pairs(bays_on_surface) do
                storage.bay_repair_pools[unit_number] = nil
            end
            by_surface[surface_index] = nil
        else
            local is_parked = (platform.speed == 0)

            if is_parked or (event.tick % ABLATIVE_TRANSIT_TICK_RATE == 0) then
                -- Check tracked bays first; skip scanning ablative walls if no bay has packs or pooled charge
                local active_bays = {}
                for unit_number, bay in pairs(bays_on_surface) do
                    if not bay or not bay.valid then
                        bays_on_surface[unit_number] = nil
                        storage.bay_repair_pools[unit_number] = nil
                    else
                        local inv = bay.get_inventory(defines.inventory.roboport_material)
                        local packs_available = inv and inv.valid and inv.get_item_count(ABLATIVE_REPAIR_PACK) or 0
                        local bay_juice = storage.bay_repair_pools[unit_number] or 0

                        if packs_available > 0 or bay_juice > 0 then
                            active_bays[#active_bays + 1] = {
                                bay = bay,
                                unit_number = unit_number,
                                inv = inv,
                                packs_available = packs_available,
                                bay_juice = bay_juice
                            }
                        end
                    end
                end

                if next(bays_on_surface) == nil then
                    by_surface[surface_index] = nil
                elseif #active_bays > 0 then
                    local damaged_walls = {}
                    local all_walls = surface.find_entities_filtered({name = ABLATIVE_WALL_NAME})
                    for i = 1, #all_walls do
                        local wall = all_walls[i]
                        if wall.health < (wall.max_health or 1450) then
                            damaged_walls[#damaged_walls + 1] = wall
                        end
                    end

                    if #damaged_walls > 0 then
                        for i = 1, #active_bays do
                            local entry = active_bays[i]
                            local bay = entry.bay
                            local inv = entry.inv
                            local packs_available = entry.packs_available
                            local bay_juice = entry.bay_juice

                            local force = bay.force
                            local max_repairs = 1
                            local pack_value = ABLATIVE_HEAL_AMOUNT

                            if force then
                                if force.technologies["ablative-armor-deployment-2"] and force.technologies["ablative-armor-deployment-2"].researched then
                                    max_repairs = 10
                                elseif force.technologies["ablative-armor-deployment-1"] and force.technologies["ablative-armor-deployment-1"].researched then
                                    max_repairs = 4
                                end

                                if force.technologies["ablative-armor-optimization"] and force.technologies["ablative-armor-optimization"].researched then
                                    pack_value = pack_value * 2
                                end
                            end

                            local repairs_this_tick = 0
                            local bay_pos = bay.position

                            for j = 1, #damaged_walls do
                                local wall = damaged_walls[j]
                                if math.abs(wall.position.x - bay_pos.x) <= ABLATIVE_REPAIR_PORT_RANGE and
                                   math.abs(wall.position.y - bay_pos.y) <= ABLATIVE_REPAIR_PORT_RANGE then

                                    local max_hp = wall.max_health or 1450
                                    local missing_hp = max_hp - wall.health

                                    if missing_hp > 0 then
                                        local target_heal = math.min(missing_hp, pack_value)

                                        if bay_juice < target_heal and packs_available > 0 then
                                            inv.remove({name = ABLATIVE_REPAIR_PACK, count = 1})
                                            packs_available = packs_available - 1
                                            bay_juice = bay_juice + pack_value
                                        end

                                        if bay_juice > 0 then
                                            local heal_applied = math.min(target_heal, bay_juice)

                                            wall.health = wall.health + heal_applied
                                            bay_juice = bay_juice - heal_applied

                                            repairs_this_tick = repairs_this_tick + 1

                                            local float_y_offset = -0.5 - (repairs_this_tick * 0.3)

                                            rendering.draw_text({
                                                text = "+" .. math.floor(heal_applied),
                                                surface = surface,
                                                target = wall,
                                                target_offset = {0, float_y_offset},
                                                color = {r = 0.2, g = 1.0, b = 0.2},
                                                time_to_live = 60,
                                                alignment = "center"
                                            })

                                            surface.play_sound({
                                                path = "ablative-armor-repair-sound",
                                                position = wall.position,
                                                volume = 0.8
                                            })
                                        end
                                    end

                                    if repairs_this_tick >= max_repairs then
                                        break
                                    end
                                end
                            end

                            storage.bay_repair_pools[entry.unit_number] = bay_juice
                        end
                    end
                end
            end
        end
    end
end

-- ==============================================================================
-- 4. EVENT HANDLERS (LIFECYCLE / ON TICK / ON DEATH / REMOVAL)
-- ==============================================================================

script.on_init(rebuild_repair_bay_registry)
script.on_configuration_changed(rebuild_repair_bay_registry)

-- Keep long-distance demolishers locked onto their targets until they die
script.on_nth_tick(DEMOLISHER_AGGRO_REFRESH_RATE, refresh_demolisher_aggro)

-- Pre-cache spawn spots during downtime and drip out queued waves smoothly
script.on_nth_tick(SPAWN_SCOUT_INTERVAL, scout_steam_spawn_locations)
script.on_nth_tick(WAVE_DRIP_INTERVAL, process_pending_spawns)

script.on_nth_tick(AGGRESSION_CHECK_INTERVAL, function(event)
    storage.pegmatite_baseline = storage.pegmatite_baseline or {}
    storage.steam_cooldowns = storage.steam_cooldowns or {}
    local vulcanus = game.surfaces["vulcanus"]

    for _, force in pairs(game.forces) do
        if #force.players > 0 and force.name ~= "enemy" and force.name ~= "neutral" then
            local pegmatite_total = 0
            for _, surface in pairs(game.surfaces) do
                local item_stats = force.get_item_production_statistics(surface)
                if item_stats then
                    pegmatite_total = pegmatite_total + item_stats.get_input_count("vitrified-pegmatite")
                end
            end

            if not storage.pegmatite_baseline[force.name] then
                storage.pegmatite_baseline[force.name] = pegmatite_total
            end

            if (pegmatite_total - storage.pegmatite_baseline[force.name]) >= PEGMATITE_AGGRESSION_THRESHOLD then
                storage.pegmatite_baseline[force.name] = pegmatite_total
                trigger_demolisher_attack(force)
            end

            -- Keep reactor center positions updated once per minute for the background scout
            if vulcanus and (force.name == (storage.steam_target_force or "player") or not storage.cached_reactor_positions or #storage.cached_reactor_positions == 0) then
                refresh_vulcanus_reactors(force)
            end

            -- Verify cooldown first before scanning fluid containers on Vulcanus
            local last_attack_tick = storage.steam_cooldowns[force.name] or -STEAM_ATTACK_COOLDOWN
            if vulcanus and event.tick >= (last_attack_tick + STEAM_ATTACK_COOLDOWN) then
                local steam_stored = 0
                local fluid_containers = vulcanus.find_entities_filtered({
                    name = {
                        "sic-high-pressure-storage-tank",
                        "sic-advanced-industrial-storage-tank"
                    },
                    force = force
                })

                for i = 1, #fluid_containers do
                    local amount = fluid_containers[i].get_fluid_count("supercritical-steam")
                    if amount > 0 then
                        steam_stored = steam_stored + amount
                        if steam_stored >= STEAM_AGGRESSION_THRESHOLD then
                            break
                        end
                    end
                end

                if steam_stored >= STEAM_AGGRESSION_THRESHOLD then
                    if trigger_steam_demolisher_attack(force) then
                        storage.steam_cooldowns[force.name] = event.tick
                    end
                end
            end
        end
    end
end)

if process_personal_ablative_repairs then
    script.on_nth_tick(ABLATIVE_PERSONAL_TICK_RATE, process_personal_ablative_repairs)
end

script.on_nth_tick(ABLATIVE_ORBIT_TICK_RATE, process_bay_ablative_repairs)

local function on_repair_bay_removed(event)
    unregister_repair_bay(event.entity)
end

local bay_remove_events = {
    defines.events.on_space_platform_mined_entity,
    defines.events.on_player_mined_entity,
    defines.events.on_robot_mined_entity,
    defines.events.script_raised_destroy
}

for i = 1, #bay_remove_events do
    script.on_event(bay_remove_events[i], on_repair_bay_removed, REPAIR_BAY_FILTERS)
end

script.on_event(defines.events.on_surface_deleted, clear_surface_repair_bays)
script.on_event(defines.events.on_surface_cleared, clear_surface_repair_bays)

local function handle_demolisher_death(surface, position, name, unit_number, killer_force)
    if not surface or not surface.valid or not position then return end

    storage.script_demolishers = storage.script_demolishers or {}
    if unit_number and storage.active_hunters then
        local hunter = storage.active_hunters[unit_number]
        if hunter and hunter.head_unit_number then
            storage.script_demolishers[hunter.head_unit_number] = nil
        end
        storage.active_hunters[unit_number] = nil
    end

    -- Skip pegmatite drops for script-spawned punishment waves
    if unit_number and storage.script_demolishers[unit_number] then
        storage.script_demolishers[unit_number] = nil
        return
    end

    local ore_amount = 1500
    if name:find("medium") then ore_amount = 3000
    elseif name:find("big") then ore_amount = 9000
    elseif name:find("behemoth") then ore_amount = 18000 end

    spawn_pegmatite_patch(surface, position, ore_amount)

    if killer_force and killer_force.valid and killer_force.technologies["advanced-metallurgy-tech"] then
        if not killer_force.technologies["advanced-metallurgy-tech"].enabled then
            killer_force.technologies["advanced-metallurgy-tech"].enabled = true
            game.print({"message.tech-unlocked"})
        end
    else
        for _, f in pairs(game.forces) do
            if f.technologies["advanced-metallurgy-tech"] and not f.technologies["advanced-metallurgy-tech"].enabled then
                f.technologies["advanced-metallurgy-tech"].enabled = true
                game.print({"message.tech-unlocked"})
            end
        end
    end

    game.print({"message.demolisher-crystallized"})
end

if defines.events.on_segmented_unit_died then
    -- Factorio 2.1+: dedicated segmented-unit death event (catches both head and segment kills)
    script.on_event(defines.events.on_segmented_unit_died, function(event)
        local unit = event.segmented_unit
        if not unit or not unit.valid then return end

        local unit_id = unit.unit_number
        local was_script_spawn = false

        -- 1. Check and clean up explicit script-spawn tags (including paired head-entity IDs)
        if storage.active_hunters and storage.active_hunters[unit_id] then
            local head_id = storage.active_hunters[unit_id].head_unit_number
            if head_id and storage.script_demolishers then
                storage.script_demolishers[head_id] = nil
            end
            storage.active_hunters[unit_id] = nil
            was_script_spawn = true
        end

        if storage.script_demolishers and storage.script_demolishers[unit_id] then
            storage.script_demolishers[unit_id] = nil
            was_script_spawn = true
        end

        if was_script_spawn then return end

        -- 2. Native Factorio 2.1 guard: only exploration-based demolishers guard a LuaTerritory.
        --    Steam/pegmatite punishment spawns (including ones alive before this patch) have territory == nil.
        local ok_terr, terr = pcall(function() return unit.territory end)
        if ok_terr and (not terr or not terr.valid) then
            return
        end

        local head_pos
        local ok_nodes, nodes = pcall(function() return unit.get_body_nodes() end)
        if ok_nodes and nodes and nodes[1] then
            head_pos = nodes[1]
        else
            local ok_pos, pos = pcall(function() return unit.position end)
            if ok_pos and pos then head_pos = pos end
        end

        local proto_name = ""
        local ok_proto, pname = pcall(function() return unit.prototype and unit.prototype.name end)
        if ok_proto and pname then
            proto_name = pname
        else
            local ok_name, uname = pcall(function() return unit.name end)
            if ok_name and uname then proto_name = uname end
        end

        handle_demolisher_death(unit.surface, head_pos, proto_name, unit_id, event.force)
    end)

    if defines.events.on_post_segmented_unit_died then
        script.on_event(defines.events.on_post_segmented_unit_died, function(event)
            if not event.segments then return end
            for _, seg in pairs(event.segments) do
                if type(seg) == "table" then
                    if seg.corpses then
                        for _, corpse in pairs(seg.corpses) do
                            if corpse and corpse.valid then corpse.destroy() end
                        end
                    elseif seg.corpse and seg.corpse.valid then
                        seg.corpse.destroy()
                    end
                end
            end
        end)
    end

    -- Track repair bay destruction without colliding with demolisher events
    script.on_event(defines.events.on_entity_died, on_repair_bay_removed, REPAIR_BAY_FILTERS)
else
    -- Factorio 2.0 fallback: combine demolisher death and repair bay destruction on on_entity_died
    local ENTITY_DIED_FILTERS = {
        {filter = "type", type = "segmented-unit"},
        {filter = "type", type = "segment"},
        {filter = "name", name = REPAIR_BAY_NAME}
    }

    script.on_event(defines.events.on_entity_died, function(event)
        local entity = event.entity
        if not entity or not entity.valid then return end

        if entity.name == REPAIR_BAY_NAME then
            unregister_repair_bay(entity)
        elseif entity.type == "segmented-unit" then
            handle_demolisher_death(entity.surface, entity.position, entity.name, entity.unit_number, event.force)
        end
    end, ENTITY_DIED_FILTERS)

    if defines.events.on_post_entity_died then
        script.on_event(defines.events.on_post_entity_died, function(event)
            if event.corpses then
                for _, corpse in pairs(event.corpses) do
                    if corpse and corpse.valid then
                        corpse.destroy()
                    end
                end
            end
        end, DEMOLISHER_FILTERS)
    end
end

-- ==============================================================================
-- Zero-UPS Pipe Meltdown Intercept & Repair Bay Registration (Filtered Events)
-- ==============================================================================
local VANILLA_PIPE_NAMES = {
    "pipe",
    "pipe-to-ground",
    "storage-tank"
    --"pump"
}

local DANGEROUS_SOURCE_NAMES = {
    "geothermal-reactor",
    "sic-high-pressure-pipe",
    "sic-high-pressure-underground-pipe",
    "sic-high-pressure-storage-tank"
}

local VANILLA_PIPES = {}
local DANGEROUS_SOURCES = {}
local BUILD_EVENT_FILTERS = {
    {filter = "name", name = REPAIR_BAY_NAME}
}

for i = 1, #VANILLA_PIPE_NAMES do
    local name = VANILLA_PIPE_NAMES[i]
    VANILLA_PIPES[name] = true
    BUILD_EVENT_FILTERS[#BUILD_EVENT_FILTERS + 1] = {filter = "name", name = name}
end

for i = 1, #DANGEROUS_SOURCE_NAMES do
    local name = DANGEROUS_SOURCE_NAMES[i]
    DANGEROUS_SOURCES[name] = true
    BUILD_EVENT_FILTERS[#BUILD_EVENT_FILTERS + 1] = {filter = "name", name = name}
end

local DANGEROUS_FLUIDS = {
    ["supercritical-steam"] = true,
    ["lava"] = true,
    ["molten-silicon"] = true,
    ["molten-glass"] = true,
    ["molten-tungsten"] = true
}

local function trigger_meltdown(surface, position, offending_entity)
    surface.create_entity{name = "massive-explosion", position = position}

    for i = 1, 40 do
        surface.create_trivial_smoke({
            name = "turbine-smoke",
            position = {
                position.x + (math.random() * 6 - 3),
                position.y + (math.random() * 6 - 3)
            }
        })
    end

    local blast_area = {{position.x - 3, position.y - 3}, {position.x + 3, position.y + 3}}
    local victims = surface.find_entities(blast_area)

    for i = 1, #victims do
        local victim = victims[i]
        if victim.valid and victim.health then
            victim.damage(200, "enemy", "explosion")
        end
    end

    if offending_entity and offending_entity.valid then
        offending_entity.destroy()
    end
end

local function on_entity_built(event)
    local entity = event.entity or event.created_entity or event.destination
    if not entity or not entity.valid then return end

    if entity.name == REPAIR_BAY_NAME then
        register_repair_bay(entity)
        return
    end

    local is_vanilla = VANILLA_PIPES[entity.name]
    local is_dangerous = DANGEROUS_SOURCES[entity.name]

    if not is_vanilla and not is_dangerous then return end

    if is_vanilla and entity.get_fluid_count() > 0 then
        for i = 1, entity.fluids_count do
            local fluid = entity.get_fluid(i)
            if fluid and DANGEROUS_FLUIDS[fluid.name] then
                trigger_meltdown(entity.surface, entity.position, entity)
                return
            end
        end
    end

    local box = entity.bounding_box
    local search_area = {
        {box.left_top.x - 0.5, box.left_top.y - 0.5},
        {box.right_bottom.x + 0.5, box.right_bottom.y + 0.5}
    }

    local target_names = is_vanilla and DANGEROUS_SOURCE_NAMES or VANILLA_PIPE_NAMES
    local neighbors = entity.surface.find_entities_filtered({
        area = search_area,
        name = target_names,
        limit = 1
    })

    local neighbor = neighbors[1]
    if neighbor and neighbor.valid and neighbor.unit_number ~= entity.unit_number then
        if is_vanilla then
            trigger_meltdown(entity.surface, entity.position, entity)
        else
            trigger_meltdown(neighbor.surface, neighbor.position, neighbor)
        end
    end
end

local build_events = {
    defines.events.on_built_entity,
    defines.events.on_robot_built_entity,
    defines.events.on_space_platform_built_entity,
    defines.events.script_raised_built,
    defines.events.script_raised_revive,
    defines.events.on_entity_cloned
}

for i = 1, #build_events do
    script.on_event(build_events[i], on_entity_built, BUILD_EVENT_FILTERS)
end

-- ==============================================================================
-- Trigger Commands
-- ==============================================================================
commands.add_command("spawn_worm", "Manually trigger a demolisher attack. Usage: /spawn_worm [steam/pegmatite]", function(command)
    local player = game.get_player(command.player_index)

    if not player or not player.admin then
        if player then player.print("Only admins can use this command.") end
        return
    end

    local target_type = command.parameter

    if target_type == "steam" then
        if trigger_steam_demolisher_attack then
            trigger_steam_demolisher_attack(player.force)
            player.print("Steam Demolisher wave triggered manually.")
        end
    elseif target_type == "pegmatite" then
        if trigger_demolisher_attack then
            trigger_demolisher_attack(player.force)
            player.print("Pegmatite Demolisher wave triggered manually.")
        end
    else
        player.print("Invalid parameter. Please use: /spawn_worm steam OR /spawn_worm pegmatite")
    end
end)