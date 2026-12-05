-- local PROJECTOR_NAME = "field-projector"

-- -- Tuning + performance parameters
-- local CONFIG = {
  -- radius = 32,                  -- Huge 32-tile dome (64-tile diameter)
  -- impact_offset = 1.5,          -- Tiles past radius to draw the impact flash
  -- update_interval = 4,          -- Active scan interval in ticks (15x/sec, staggered across buckets)
  -- parked_interval = 30,         -- Scan interval when platform speed == 0 (2x/sec)
  -- empty_backoff = 8,            -- Extra ticks to sleep when a moving ship sees 0 asteroids
  -- sound_cooldown = 8,           -- Minimum ticks between impact sounds per projector
  -- arc_cooldown = 4,             -- Minimum ticks between reactive arc spawns per projector
  -- min_active_energy = 25e6,     -- MJ floor before collapse
  -- reboot_energy = 120e6,        -- MJ to come back online
  -- reboot_cooldown = 60 * 3,     -- Ticks * seconds downtime (=ticks)
  -- deflect_push = 3.5,           -- Extra tiles shoved outside the perimeter rim
  -- ablation_damage = 1200,       -- True damage per hit (instantly pops small/medium, melts big/huge)
  -- base_impact_energy = 6e6,     -- MJ base drain per deflection tick
  -- show_idle_dome = true,        -- Set false to hide the idle dome completely
  -- idle_brightness = 0.08,       -- Faint idle dome visibility
  -- arc_brightness = 0.80,        -- Bright reactive pie-slice flare on impact
  -- impact_brightness = 0.95,     -- Bright localized impact spark
  -- warning_ratio = 0.70,         -- Plays once when charge drops into struggling orange
  -- warning_reset_ratio = 0.82    -- Re-arms only after recovering solidly back into cyan
-- }

-- local SPRITE_SIZE_PX = 1024
-- local RIM_PADDING_COMP = 1.08   -- Compensates for ~8% outer glow padding so rim matches physics radius
-- local DOME_SPRITE_SCALE = ((CONFIG.radius * 2 * 32) / SPRITE_SIZE_PX) * RIM_PADDING_COMP
-- local TWO_PI = 2 * math.pi

-- local SIZE_MULTIPLIER = {
  -- small  = 1.0,
  -- medium = 2.0,
  -- big    = 4.0,
  -- huge   = 8.0
-- }
-- local MULTIPLIER_CACHE = {}

-- local function get_asteroid_multiplier(name)
  -- local cached = MULTIPLIER_CACHE[name]
  -- if cached then return cached end

  -- local mult = 1.5
  -- for prefix, value in pairs(SIZE_MULTIPLIER) do
    -- if string.find(name, prefix, 1, true) then
      -- mult = value
      -- break
    -- end
  -- end
  -- MULTIPLIER_CACHE[name] = mult
  -- return mult
-- end

-- local function get_shield_tint(ratio, brightness)
  -- ratio = math.max(0, math.min(1, ratio))
  -- brightness = brightness or 0.85

  -- local r, g, b
  -- if ratio >= 0.80 then
    -- r, g, b = 0.35, 0.92, 1.00
  -- elseif ratio >= 0.70 then
    -- local t = (ratio - 0.70) / 0.10
    -- r = 1.00 * (1 - t) + 0.35 * t
    -- g = 0.68 * (1 - t) + 0.92 * t
    -- b = 0.10 * (1 - t) + 1.00 * t
  -- elseif ratio >= 0.25 then
    -- local t = (ratio - 0.25) / 0.45
    -- r = 1.00
    -- g = 0.38 * (1 - t) + 0.68 * t
    -- b = 0.05 * (1 - t) + 0.10 * t
  -- else
    -- local t = ratio / 0.25
    -- r = 1.00
    -- g = 0.10 * (1 - t) + 0.38 * t
    -- b = 0.05
  -- end

  -- if ratio < 0.70 then
    -- local strain = (0.70 - ratio) / 0.70
    -- brightness = math.min(1.0, brightness * (1 + 0.65 * strain))
  -- end

  -- return {r = r * brightness, g = g * brightness, b = b * brightness, a = 1}
-- end

-- local function init_buckets()
  -- storage.buckets = {}
  -- for i = 0, CONFIG.update_interval - 1 do
    -- storage.buckets[i] = {}
  -- end
-- end

-- local function destroy_visuals(entry)
  -- if entry.dome and entry.dome.valid then
    -- entry.dome.destroy()
  -- end
  -- entry.dome = nil
  -- entry.last_tint_step = -1
  -- entry.last_visible = nil
-- end

-- local function ensure_visuals(entry, ratio)
  -- if not CONFIG.show_idle_dome then return end

  -- local tint_step = math.floor(ratio * 20)

  -- if not (entry.dome and entry.dome.valid) then
    -- entry.dome = rendering.draw_sprite({
      -- sprite = "field-projector-shield-dome",
      -- target = entry.entity,
      -- surface = entry.surface,
      -- x_scale = DOME_SPRITE_SCALE,
      -- y_scale = DOME_SPRITE_SCALE,
      -- tint = get_shield_tint(ratio, CONFIG.idle_brightness),
      -- visible = entry.active,
      -- render_layer = "light-effect"
    -- })
    -- entry.last_tint_step = tint_step
    -- entry.last_visible = entry.active
    -- return
  -- end

  -- if tint_step ~= entry.last_tint_step then
    -- entry.dome.color = get_shield_tint(ratio, CONFIG.idle_brightness)
    -- entry.last_tint_step = tint_step
  -- end

  -- if entry.last_visible ~= entry.active then
    -- entry.dome.visible = entry.active
    -- entry.last_visible = entry.active
  -- end
-- end

-- local function spawn_impact_flash(surface, position, mult, tint)
  -- local impact_scale = 0.45 * math.sqrt(mult)
  -- rendering.draw_sprite({
    -- sprite = "field-projector-shield-impact",
    -- target = position,
    -- surface = surface,
    -- x_scale = impact_scale,
    -- y_scale = impact_scale,
    -- orientation = math.random(),
    -- tint = tint,
    -- time_to_live = 12,
    -- render_layer = "light-effect"
  -- })
-- end

-- local function spawn_active_arc(entry, nx, ny, tint)
  -- local orientation = (math.atan2(ny, nx) / TWO_PI + 0.25) % 1
  -- rendering.draw_sprite({
    -- sprite = "field-projector-shield-arc",
    -- target = entry.entity,
    -- surface = entry.surface,
    -- x_scale = DOME_SPRITE_SCALE,
    -- y_scale = DOME_SPRITE_SCALE,
    -- orientation = orientation,
    -- tint = tint,
    -- time_to_live = 18,
    -- render_layer = "light-effect"
  -- })
-- end

-- local function register_projector(entity)
  -- if not (entity and entity.valid and entity.name == PROJECTOR_NAME) then return end
  -- storage.projectors = storage.projectors or {}
  -- if not storage.buckets then init_buckets() end

  -- local id = entity.unit_number
  -- if storage.projectors[id] then return end

  -- local surface = entity.surface
  -- local buffer = entity.electric_buffer_size
  -- local active = entity.energy >= CONFIG.min_active_energy
  -- local ratio = (buffer > 0) and (entity.energy / buffer) or 0

  -- local entry = {
    -- entity = entity,
    -- surface = surface,
    -- platform = surface.platform,
    -- center = entity.position,
    -- force = entity.force,
    -- buffer = buffer,
    -- active = active,
    -- reboot_tick = 0,
    -- next_scan_tick = 0,
    -- last_sound_tick = 0,
    -- last_arc_tick = 0,
    -- last_tint_step = -1,
    -- last_visible = nil,
    -- dome = nil,
    -- orange_warned = (buffer <= 0) or (ratio < CONFIG.warning_ratio)
  -- }

  -- storage.projectors[id] = entry
  -- storage.buckets[id % CONFIG.update_interval][id] = entry

  -- ensure_visuals(entry, ratio)
-- end

-- local function unregister_projector(entity)
  -- if not (entity and entity.valid and entity.name == PROJECTOR_NAME) then return end
  -- if not storage.projectors then return end

  -- local id = entity.unit_number
  -- local entry = storage.projectors[id]
  -- if entry then
    -- destroy_visuals(entry)
    -- storage.projectors[id] = nil
    -- if storage.buckets then
      -- local bucket = storage.buckets[id % CONFIG.update_interval]
      -- if bucket then bucket[id] = nil end
    -- end
  -- end
-- end

-- local function rebuild_storage()
  -- storage.projectors = storage.projectors or {}
  -- init_buckets()

  -- for id, entry in pairs(storage.projectors) do
    -- local entity = entry.entity
    -- if entity and entity.valid then
      -- local surface = entity.surface
      -- entry.surface = surface
      -- entry.platform = surface.platform
      -- entry.center = entity.position
      -- entry.force = entity.force
      -- entry.buffer = entity.electric_buffer_size
      -- entry.next_scan_tick = entry.next_scan_tick or 0
      -- entry.last_sound_tick = entry.last_sound_tick or 0
      -- entry.last_arc_tick = entry.last_arc_tick or 0
      -- entry.last_tint_step = -1
      -- entry.last_visible = nil
      -- storage.buckets[id % CONFIG.update_interval][id] = entry
    -- else
      -- destroy_visuals(entry)
      -- storage.projectors[id] = nil
    -- end
  -- end

  -- for _, surface in pairs(game.surfaces) do
    -- local found = surface.find_entities_filtered({name = PROJECTOR_NAME})
    -- for _, entity in pairs(found) do
      -- register_projector(entity)
    -- end
  -- end
-- end

-- local function collapse_shield(entry, tick)
  -- entry.orange_warned = true
  -- entry.active = false
  -- entry.reboot_tick = tick + CONFIG.reboot_cooldown
  -- if entry.dome and entry.dome.valid then
    -- entry.dome.visible = false
    -- entry.last_visible = false
  -- end

  -- local surface = entry.surface
  -- surface.play_sound({
    -- path = "field-projector-overload-sound",
    -- position = entry.center
  -- })
  -- rendering.draw_circle({
    -- color = {r = 1.0, g = 0.25, b = 0.15, a = 0.7},
    -- radius = CONFIG.radius,
    -- width = 5,
    -- filled = false,
    -- target = entry.entity,
    -- surface = surface,
    -- time_to_live = 15,
    -- render_layer = "light-effect"
  -- })
-- end

-- local function process_projector(entry, tick)
  -- if tick < entry.next_scan_tick then return end

  -- local entity = entry.entity
  -- local surface = entry.surface
  -- local energy = entity.energy
  -- local buffer = entry.buffer
  -- local ratio = (buffer > 0) and (energy / buffer) or 0

  -- if not entry.active then
    -- if tick >= entry.reboot_tick and energy >= CONFIG.reboot_energy then
      -- entry.active = true
      -- ensure_visuals(entry, ratio)
      -- surface.play_sound({
        -- path = "field-projector-reboot-sound",
        -- position = entry.center
      -- })
    -- end
    -- return
  -- end

  -- if energy < CONFIG.min_active_energy then
    -- collapse_shield(entry, tick)
    -- return
  -- end

  -- ensure_visuals(entry, ratio)

  -- -- One-shot warning hum/alarm when crossing into struggling orange (with cyan hysteresis reset)
  -- if ratio < CONFIG.warning_ratio then
    -- if not entry.orange_warned then
      -- entry.orange_warned = true
      -- surface.play_sound({
        -- path = "field-projector-warning-sound",
        -- position = entry.center,
        -- volume_modifier = 0.9
      -- })
    -- end
  -- elseif ratio >= CONFIG.warning_reset_ratio then
    -- entry.orange_warned = false
  -- end

  -- local center = entry.center
  -- local asteroids = surface.find_entities_filtered({
    -- position = center,
    -- radius = CONFIG.radius,
    -- type = "asteroid"
  -- })

  -- if #asteroids == 0 then
    -- local platform = entry.platform
    -- if platform and platform.valid and platform.speed == 0 then
      -- entry.next_scan_tick = tick + CONFIG.parked_interval
    -- else
      -- entry.next_scan_tick = tick + CONFIG.empty_backoff
    -- end
    -- return
  -- end

  -- entry.next_scan_tick = 0

  -- local impact_tint = get_shield_tint(ratio, CONFIG.impact_brightness)
  -- local arc_tint = get_shield_tint(ratio, CONFIG.arc_brightness)
  -- local force = entry.force
  -- local impact_dist = CONFIG.radius + CONFIG.impact_offset

  -- for i = 1, #asteroids do
    -- local asteroid = asteroids[i]
    -- if asteroid.valid then
      -- local apos = asteroid.position
      -- local dx = apos.x - center.x
      -- local dy = apos.y - center.y
      -- local dist = math.sqrt(dx * dx + dy * dy)

      -- if dist < 0.01 then
        -- dx, dy, dist = 0, -1, 1
      -- end

      -- local nx = dx / dist
      -- local ny = dy / dist

      -- local mult = get_asteroid_multiplier(asteroid.name)
      -- local cost = CONFIG.base_impact_energy * mult

      -- energy = math.max(0, energy - cost)
      -- entity.energy = energy

      -- local impact_pos = {
        -- center.x + nx * impact_dist,
        -- center.y + ny * impact_dist
      -- }
      -- spawn_impact_flash(surface, impact_pos, mult, impact_tint)

      -- if tick - entry.last_arc_tick >= CONFIG.arc_cooldown then
        -- spawn_active_arc(entry, nx, ny, arc_tint)
        -- entry.last_arc_tick = tick
      -- end

      -- if tick - entry.last_sound_tick >= CONFIG.sound_cooldown then
        -- surface.play_sound({
          -- path = "field-projector-impact-sound",
          -- position = impact_pos,
          -- volume_modifier = math.min(1.0, 0.8 + 0.05 * mult)
        -- })
        -- entry.last_sound_tick = tick
      -- end

      -- local target_dist = CONFIG.radius + (CONFIG.deflect_push / math.sqrt(mult))
      -- asteroid.teleport({
        -- center.x + nx * target_dist,
        -- center.y + ny * target_dist
      -- })

      -- if asteroid.valid and CONFIG.ablation_damage > 0 then
        -- local remaining = asteroid.health - CONFIG.ablation_damage
        -- if remaining <= 0 then
          -- asteroid.die(force)
        -- else
          -- asteroid.health = remaining
        -- end
      -- end

      -- if energy < CONFIG.min_active_energy then
        -- collapse_shield(entry, tick)
        -- break
      -- end
    -- end
  -- end
-- end

-- script.on_event(defines.events.on_tick, function(event)
  -- if not storage.buckets then return end

  -- local tick = event.tick
  -- local bucket = storage.buckets[tick % CONFIG.update_interval]
  -- if not bucket then return end

  -- for id, entry in pairs(bucket) do
    -- if not (entry.entity and entry.entity.valid) then
      -- destroy_visuals(entry)
      -- bucket[id] = nil
      -- if storage.projectors then storage.projectors[id] = nil end
    -- else
      -- process_projector(entry, tick)
    -- end
  -- end
-- end)

-- script.on_init(function()
  -- storage.projectors = {}
  -- rebuild_storage()
-- end)

-- script.on_configuration_changed(function()
  -- rebuild_storage()
-- end)

-- local build_events = {
  -- defines.events.on_built_entity,
  -- defines.events.on_robot_built_entity,
  -- defines.events.script_raised_built,
  -- defines.events.script_raised_revive
-- }
-- if defines.events.on_space_platform_built_entity then
  -- table.insert(build_events, defines.events.on_space_platform_built_entity)
-- end

-- for _, ev in pairs(build_events) do
  -- script.on_event(ev, function(event)
    -- register_projector(event.entity or event.created_entity)
  -- end)
-- end

-- local remove_events = {
  -- defines.events.on_player_mined_entity,
  -- defines.events.on_robot_mined_entity,
  -- defines.events.on_entity_died,
  -- defines.events.script_raised_destroy
-- }
-- if defines.events.on_space_platform_mined_entity then
  -- table.insert(remove_events, defines.events.on_space_platform_mined_entity)
-- end

-- for _, ev in pairs(remove_events) do
  -- script.on_event(ev, function(event)
    -- unregister_projector(event.entity)
  -- end)
-- end

require("scripts.force-projector")