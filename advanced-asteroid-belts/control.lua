local util = require("util")

-- ==============================================================================
-- 1. CONFIGURATION & CONSTANTS
-- ==============================================================================
local REGOLITH_THRESHOLD = 50000
local MIN_WAVE_DELAY = 1200 -- 20 seconds (60 ticks/sec)
local MAX_WAVE_DELAY = 2400 -- 40 seconds
local METEORS_PER_WAVE = {min = 20, max = 60}
local SCATTER_RADIUS = 125

local METEOR_TYPES = {
  "small-metallic-asteroid",
  "small-carbonic-asteroid",
  "small-oxide-asteroid"
}

local METEOR_SOURCE_MAP = {
  ["small-metallic-asteroid"] = true,
  ["small-carbonic-asteroid"] = true,
  ["small-oxide-asteroid"] = true
}

local ASTEROID_BELTS = {
  ["icarus-expanse"] = true,
  ["nauvian-ring"]   = true,
  ["achaean-drift"]  = true,
  ["iliad-cluster"]  = true
}

local POD_FLIGHT_TICKS = 240

local PRESET_STARTER_BLUEPRINTS = {
  ["advanced-space-platform-starter-pack"] = {
    offset = {x = 0.5, y = 1.5},
    string = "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"
  },
  ["asteroid-harvesting-space-platform-starter-pack"] = {
    offset = {x = 0.5, y = -0.5},
    string = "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"
  },
  ["weapons-platform-space-platform-starter-pack"] = {
    offset = {x = 0.5, y = 0.5},
    string = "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"
  }
}

-- Dyson Swarm Tuning Values
local SOLAR_BONUS_PER_LAUNCH    = 0.0005 -- +0.05% solar power per Heliostat Refractor
local SIPHON_BONUS_PER_LAUNCH   = 0.0005 -- +0.05% siphon efficiency per Dyson Siphon Node
local SIPHON_SOURCE_WATTS       = 100000 -- 100 kW raw solar harvest at the star
local SIPHON_1AU_EFFICIENCY     = 0.22   -- 0.10 = 10 kW at 1 AU (Nauvis) after 85% loss
local NAUVIS_DISTANCE           = 15     -- Factorio starmap distance for 1 AU (Nauvis)
local DISTANCE_EXPONENT         = 1.0    -- 1.0 = linear (15/d), 2.0 = inverse-square (15/d)^2
local RESEARCH_BONUS_PER_LAUNCH = 0.0005 -- +0.05% lab speed per Singularity Analysis Matrix
local RECEIVER_ENTITY_NAME      = "dyson-swarm-receiver"
local BUSSARD_CANISTERS_PER_MIN = 0.25   -- 0.25 canisters/min per satellite (1 canister every 4 min)
local PLASMA_CANISTER_ITEM      = "coronal-plasma-magnetic-containment-storage-full"

local DYSON_SILO_BY_ITEM = {
  ["heliostat-refractor"]          = "mass-driver-silo-solar",
  ["dyson-siphon-node"]            = "mass-driver-silo-dyson",
  ["singularity-analysis-matrix"]  = "mass-driver-silo-computer",
  ["solar-bussard-siphon-payload"] = "mass-driver-silo-bussard"
}

-- Terminus Wreck & Tech Discovery Constants
local WRECK_ENTITY_NAME          = "wrecked-particle-accelerator"
local TERMINUS_DISCOVERY_TECHS   = {
  "particle-accelerator",
  "positron-spallation-physics",
  "unbihexium-processing",
  "antihydrogen-synthesis"
}
local TERMINUS_DAYTIME           = 0.67 -- Early-early AM (~0.62 darker pre-dawn, ~0.70 lighter dawn)
local TERMINUS_SCAN_MIN_RADIUS   = 140
local TERMINUS_SCAN_MAX_RADIUS   = 280
local TERMINUS_SCAN_RADIUS_STEP  = 24
local TERMINUS_SCAN_ANGLE_STEPS  = 16
local TERMINUS_MIN_ISLAND_SPAN   = 72
local TERMINUS_CHUNK_CHECK_RAD   = 2    -- 5x5 chunks (~160x160 tiles) requested async per candidate

-- Dynamic Tick Toggle Helpers (safe to call in on_load)
local on_tick_handler
local on_dyson_swap_tick
local on_starter_pack_tick

local function has_on_tick_work()
  if not storage then return false end
  return (storage.pending_meteors ~= nil and #storage.pending_meteors > 0)
      or (storage.falling_meteors ~= nil and #storage.falling_meteors > 0)
      or (storage.pending_pod_deployments ~= nil and #storage.pending_pod_deployments > 0)
end

local function sync_on_tick()
  local has_work = has_on_tick_work()
  script.on_event(defines.events.on_tick, has_work and on_tick_handler or nil)
end

local function sync_dyson_swap_tick()
  local active = storage and storage.swapping_dyson_silos and next(storage.swapping_dyson_silos) ~= nil
  script.on_nth_tick(15, active and on_dyson_swap_tick or nil)
end

local function sync_starter_pack_tick()
  local active = storage and storage.starter_pack_scan_active == true
  script.on_nth_tick(20, active and on_starter_pack_tick or nil)
end

-- ==============================================================================
-- 2. HELPER FUNCTIONS: SCORIA METEOR STORMS
-- ==============================================================================
local function spawn_meteor_wave(storm)
  local surface = storm.surface
  local force = storm.force

  local anchors = surface.find_entities_filtered({
    type = {"cargo-bay", "cargo-landing-pad", "storage-tank"},
    force = force
  })

  if #anchors == 0 then
    anchors = surface.find_entities_filtered({
      type = {"character", "radar"},
      force = force
    })
  end

  if #anchors == 0 then return end

  local meteor_count = math.random(METEORS_PER_WAVE.min, METEORS_PER_WAVE.max)
  storage.pending_meteors = storage.pending_meteors or {}

  for i = 1, meteor_count do
    local anchor = anchors[math.random(#anchors)]
    local angle = math.random() * 2 * math.pi
    local dist = math.random(0, SCATTER_RADIUS)

    local target_pos = {
      x = anchor.position.x + (math.cos(angle) * dist),
      y = anchor.position.y + (math.sin(angle) * dist)
    }

    local random_delay = math.random(0, 3600)

    table.insert(storage.pending_meteors, {
      surface = surface,
      target_pos = target_pos,
      meteor_name = METEOR_TYPES[math.random(#METEOR_TYPES)],
      spawn_tick = game.tick + random_delay
    })
  end

  sync_on_tick()
end

local function trigger_meteor_storm(force, surface)
  storage.active_storms = storage.active_storms or {}
  storage.last_wave_count = storage.last_wave_count or {}

  local force_name = force.name
  local previous_waves = storage.last_wave_count[force_name] or 10

  local wave_count = (previous_waves >= 16) and math.random(10, 12) or math.random(12, 20)
  storage.last_wave_count[force_name] = wave_count

  table.insert(storage.active_storms, {
    force = force,
    surface = surface,
    waves_remaining = wave_count,
    tick_until_next = game.tick + 60
  })

  game.forces["player"].print({"message.meteor-storm-warning"})
  game.forces["player"].play_sound({path = "meteor-storm-warning-voice", volume_modifier = 1.0})
  game.forces["player"].play_sound({path = "drone-alarm-siren", volume_modifier = 1.0})

  return true
end

-- ==============================================================================
-- 3. HELPER FUNCTIONS: ADVANCED CARGO BAY LOGIC
-- ==============================================================================
local function link_advanced_cargo_bay(entity)
  if not (entity and entity.valid and entity.name == "advanced-cargo-bay") then return end
  local surface = entity.surface

  local hub = nil
  local inv_id = nil

  if surface.platform and surface.platform.hub and surface.platform.hub.valid then
    hub = surface.platform.hub
    inv_id = defines.inventory.hub_main
  else
    local pads = surface.find_entities_filtered{type = "cargo-landing-pad", force = entity.force, limit = 1}
    if pads[1] and pads[1].valid then
      hub = pads[1]
      inv_id = defines.inventory.cargo_landing_pad_main
    end
  end

  if not hub then return end

  local proxy = surface.find_entity("advanced-cargo-bay-proxy", entity.position)
  if not proxy then
    proxy = surface.create_entity{
      name = "advanced-cargo-bay-proxy",
      position = entity.position,
      force = entity.force,
      create_build_effect_smoke = false
    }
  end

  if proxy and proxy.valid then
    proxy.destructible = false
    proxy.proxy_target_entity = hub
    proxy.proxy_target_inventory = inv_id
  end
end

local function unlink_advanced_cargo_bay(entity)
  if not (entity and entity.valid) then return end

  if entity.name == "advanced-cargo-bay" then
    local proxies = entity.surface.find_entities_filtered{
      name = "advanced-cargo-bay-proxy",
      position = entity.position,
      radius = 1.0
    }
    for _, proxy in pairs(proxies) do
      if proxy.valid then proxy.destroy() end
    end
  elseif entity.name == "advanced-cargo-bay-proxy" then
    local bays = entity.surface.find_entities_filtered{
      name = "advanced-cargo-bay",
      position = entity.position,
      radius = 1.0
    }
    for _, bay in pairs(bays) do
      if bay.valid then bay.destroy() end
    end
  end
end

-- ==============================================================================
-- 4. HELPER FUNCTIONS: SPACESHIP LAUNCHER & STARTER PACK BLUEPRINTS
-- ==============================================================================
local function ensure_all_storage()
  storage.pending_pod_deployments = storage.pending_pod_deployments or {}
  storage.in_flight_platforms = storage.in_flight_platforms or {}
  storage.initialized_platforms = storage.initialized_platforms or {}
  storage.custom_starter_blueprints = storage.custom_starter_blueprints or {}
  storage.pending_meteors = storage.pending_meteors or {}
  storage.falling_meteors = storage.falling_meteors or {}
  storage.active_storms = storage.active_storms or {}
  storage.last_wave_count = storage.last_wave_count or {}
  storage.regolith_baseline = storage.regolith_baseline or {}
  storage.swapping_dyson_silos = storage.swapping_dyson_silos or {}
  storage.descending_plasma_pods = storage.descending_plasma_pods or {}
  storage.dyson_swarm = storage.dyson_swarm or {
    heliostat = 0,
    siphon = 0,
    matrix = 0,
    bussard = 0
  }

  for belt_name, _ in pairs(ASTEROID_BELTS) do
    local surf = game.surfaces[belt_name]
    if surf and surf.valid then
      game.delete_surface(surf)
    end
  end
end

local function get_matching_starter_pack(hub, target_platform)
  if not (hub and hub.valid and target_platform and target_platform.valid) then return nil end
  local inv = hub.get_inventory(defines.inventory.hub_main)
  if not (inv and inv.valid) then return nil end

  local req = target_platform.starter_pack
  local wanted_name = (req and req.name and (type(req.name) == "string" and req.name or req.name.name)) or "space-platform-starter-pack"
  local wanted_quality = (req and req.quality and (type(req.quality) == "string" and req.quality or req.quality.name)) or "normal"

  local count = inv.get_item_count({
    name = wanted_name,
    quality = wanted_quality
  })

  if count > 0 then
    return { name = wanted_name, quality = wanted_quality }
  end

  return nil
end

local function is_platform_parked(platform)
  if not (platform and platform.valid and platform.space_location) then return false end
  return platform.state ~= defines.space_platform_state.on_the_path
end

local function stamp_starter_pack_blueprint(platform, known_pack_name)
  if not (platform and platform.valid and platform.surface and platform.surface.valid) then return end

  local hub = platform.hub
  if not (hub and hub.valid) then return end

  ensure_all_storage()
  if storage.initialized_platforms[platform.index] then return end

  local pack_name = known_pack_name
  if not pack_name then
    local req = platform.starter_pack
    if req and req.name then
      pack_name = type(req.name) == "string" and req.name or req.name.name
    end
  end
  if not pack_name then return end

  local bp_data = storage.custom_starter_blueprints[pack_name] or PRESET_STARTER_BLUEPRINTS[pack_name]
  if not (bp_data and bp_data.string and bp_data.string ~= "") then return end

  storage.initialized_platforms[platform.index] = true

  local inv = game.create_inventory(2)
  local bp_stack = inv[1]
  local single_bp = inv[2]
  bp_stack.set_stack({name = "blueprint", count = 1})

  local import_res = bp_stack.import_stack(bp_data.string)
  if import_res ~= 0 or not bp_stack.is_blueprint_setup() then
    inv.destroy()
    return
  end

  local surface = platform.surface
  local force = platform.force
  local hub_pos = hub.position

  local bp_entities = bp_stack.get_blueprint_entities() or {}
  local bp_hub_pos = nil
  local filtered_entities = {}

  for _, e in ipairs(bp_entities) do
    if e.name == "space-platform-hub" then
      bp_hub_pos = e.position
    else
      table.insert(filtered_entities, e)
    end
  end

  local offset_x = bp_data.offset and bp_data.offset.x or 0
  local offset_y = bp_data.offset and bp_data.offset.y or 0
  if bp_hub_pos then
    offset_x = hub_pos.x - bp_hub_pos.x
    offset_y = hub_pos.y - bp_hub_pos.y
  end

  local bp_tiles = bp_stack.get_blueprint_tiles() or {}
  for _, t in ipairs(bp_tiles) do
    local target_pos = {
      x = math.floor(t.position.x + offset_x),
      y = math.floor(t.position.y + offset_y)
    }
    if target_pos.x < -4 or target_pos.x >= 4 or target_pos.y < -4 or target_pos.y >= 4 then
      local current_tile = surface.get_tile(target_pos.x, target_pos.y)
      if current_tile and current_tile.valid and current_tile.name ~= t.name then
        if not surface.find_entity("tile-ghost", {target_pos.x + 0.5, target_pos.y + 0.5}) then
          surface.create_entity({
            name = "tile-ghost",
            inner_name = t.name,
            position = {target_pos.x + 0.5, target_pos.y + 0.5},
            force = force,
            raise_built = true
          })
        end
      end
    end
  end

  for _, e in ipairs(filtered_entities) do
    local target_pos = {
      x = e.position.x + offset_x,
      y = e.position.y + offset_y
    }

    local existing = surface.find_entities_filtered({
      position = target_pos,
      radius = 0.2,
      type = "tile-ghost",
      invert = true
    })

    if #existing == 0 then
      single_bp.set_stack({name = "blueprint", count = 1})
      local e_copy = util.table.deepcopy(e)
      e_copy.entity_number = 1
      e_copy.position = {x = 0, y = 0}
      single_bp.set_blueprint_entities({e_copy})

      local sub_built = single_bp.build_blueprint({
        surface = surface,
        force = force,
        position = target_pos,
        build_mode = defines.build_mode.forced,
        skip_fog_of_war = false,
        raise_built = true
      })

      if not sub_built or #sub_built == 0 then
        sub_built = single_bp.build_blueprint({
          surface = surface,
          force = force,
          position = target_pos,
          build_mode = defines.build_mode.superforced,
          skip_fog_of_war = false,
          raise_built = true
        })
      end

      if not sub_built or #sub_built == 0 then
        local ghost = surface.create_entity({
          name = "entity-ghost",
          inner_name = e.name,
          position = target_pos,
          direction = e.direction or defines.direction.north,
          quality = e.quality,
          force = force,
          raise_built = true
        })

        if ghost and ghost.valid then
          local gtype = ghost.ghost_type
          if e.recipe and gtype == "assembling-machine" and prototypes.recipe[e.recipe] then
            ghost.set_recipe(e.recipe, e.recipe_quality)
          end
          if gtype == "inserter" then
            if e.use_filters ~= nil then
              ghost.use_filters = e.use_filters
            end
            if e.filter_mode then
              ghost.inserter_filter_mode = e.filter_mode
            end
          end
          if e.filters and (gtype == "inserter" or gtype == "asteroid-collector") then
            for _, f in ipairs(e.filters) do
              local slot = f.index or 1
              local filter_val = f.name and {name = f.name, quality = f.quality, comparator = f.comparator} or f
              ghost.set_filter(slot, filter_val)
            end
          end
        end
      end
    end
  end

  inv.destroy()
end

-- ==============================================================================
-- 5. HELPER FUNCTIONS: DYSON SWARM, DISTANCE SCALING & BONUSES GUI TRACKER
-- ==============================================================================
local function get_swarm_data()
  storage.dyson_swarm = storage.dyson_swarm or {
    heliostat = 0,
    siphon = 0,
    matrix = 0,
    bussard = 0
  }
  storage.dyson_swarm.bussard = storage.dyson_swarm.bussard or 0
  return storage.dyson_swarm
end

local function get_surface_solar_distance(surface)
  if not (surface and surface.valid) then return NAUVIS_DISTANCE end

  -- 1. Planetary surface
  if surface.planet and surface.planet.prototype and surface.planet.prototype.distance then
    return math.max(surface.planet.prototype.distance, 1)
  end

  -- 2. Space Platform surface (check current parked location)
  if surface.platform then
    local loc = surface.platform.space_location
    if loc and loc.distance then
      return math.max(loc.distance, 1)
    end
    return NAUVIS_DISTANCE * 1.5
  end

  -- 3. Fallback: check space_location prototype matching surface name
  local loc_proto = prototypes.space_location and prototypes.space_location[surface.name]
  if loc_proto and loc_proto.distance then
    return math.max(loc_proto.distance, 1)
  end

  return NAUVIS_DISTANCE
end

local function get_siphon_watts_for_surface(surface)
  local dist = get_surface_solar_distance(surface)
  local distance_factor = (NAUVIS_DISTANCE / dist) ^ DISTANCE_EXPONENT

  -- Clamp transmission efficiency between 1% (deep space) and 85% (near the star)
  local efficiency = math.min(0.85, math.max(0.01, SIPHON_1AU_EFFICIENCY * distance_factor))
  return SIPHON_SOURCE_WATTS * efficiency, efficiency, dist
end

local function update_surface_power_receivers(surface, excluded_unit_number)
  if not (surface and surface.valid) then return end
  if not prototypes.entity[RECEIVER_ENTITY_NAME] then return end

  local all_receivers = surface.find_entities_filtered{ name = RECEIVER_ENTITY_NAME }
  local active_receivers = {}

  for _, r in ipairs(all_receivers) do
    if r.valid and r.unit_number ~= excluded_unit_number then
      table.insert(active_receivers, r)
    end
  end

  local count = #active_receivers
  if count == 0 then return end

  local swarm = get_swarm_data()
  local watts_per_node = get_siphon_watts_for_surface(surface)
  local total_surface_watts = swarm.siphon * watts_per_node

  -- Divide available planetary power evenly among local receivers
  local watts_per_receiver = total_surface_watts / count
  local joules_per_tick = watts_per_receiver / 60

  for _, receiver in ipairs(active_receivers) do
    receiver.power_production = joules_per_tick
    receiver.electric_buffer_size = math.max(joules_per_tick * 60, 10000)
  end
end

local function update_all_power_receivers()
  for _, surface in pairs(game.surfaces) do
    update_surface_power_receivers(surface)
  end
end

local function update_dyson_bonus_gui(player)
  if not (player and player.valid) then return end

  local relative_gui = player.gui.relative
  local frame = relative_gui["dyson_swarm_bonus_frame"]
  if frame and frame.valid then
    frame.destroy()
  end

  local swarm = get_swarm_data()
  local watts_per_node, eff = get_siphon_watts_for_surface(player.surface)
  local local_total_mw = (swarm.siphon * watts_per_node) / 1000000

  local receiver_count = 0
  if prototypes.entity[RECEIVER_ENTITY_NAME] and player.surface and player.surface.valid then
    receiver_count = player.surface.count_entities_filtered{ name = RECEIVER_ENTITY_NAME }
  end

  local siphon_text
  if receiver_count > 0 then
    siphon_text = string.format("%.2f MW at %s (%.2f MW/rx, %.0f%% eff)",
      local_total_mw, player.surface.name, local_total_mw / receiver_count, eff * 100)
  else
    siphon_text = string.format("%.2f MW at %s (%.0f%% eff)",
      local_total_mw, player.surface.name, eff * 100)
  end

  frame = relative_gui.add{
    type = "frame",
    name = "dyson_swarm_bonus_frame",
    caption = "Dyson Swarm Bonuses",
    direction = "vertical",
    anchor = {
      gui = defines.relative_gui_type.bonus_gui,
      position = defines.relative_gui_position.right
    }
  }
  frame.style.minimal_width = 300
  frame.style.padding = 8

  local list = frame.add{
    type = "flow",
    direction = "vertical"
  }
  list.style.vertical_spacing = 8

  local entries = {
    {
      item = "heliostat-refractor",
      title = "Heliostat Refractor",
      count = swarm.heliostat,
      bonus_text = string.format("+%.2f%% Solar Power", swarm.heliostat * SOLAR_BONUS_PER_LAUNCH * 100)
    },
    {
      item = "dyson-siphon-node",
      title = "Dyson Siphon Node",
      count = swarm.siphon,
      bonus_text = siphon_text
    },
    {
      item = "singularity-analysis-matrix",
      title = "Singularity Analysis Matrix",
      count = swarm.matrix,
      bonus_text = string.format("+%.2f%% Research Speed", swarm.matrix * RESEARCH_BONUS_PER_LAUNCH * 100)
    },
    {
      item = "solar-bussard-siphon-payload",
      title = "Solar Bussard Siphon",
      count = swarm.bussard,
      bonus_text = string.format("%.2f canisters/min to Icarus Expanse",
        swarm.bussard * BUSSARD_CANISTERS_PER_MIN)
    }
  }

  for _, entry in ipairs(entries) do
    local card = list.add{
      type = "frame",
      direction = "horizontal"
    }
    card.style.horizontally_stretchable = true
    card.style.padding = 6

    local row = card.add{
      type = "flow",
      direction = "horizontal"
    }
    row.style.horizontal_spacing = 10
    row.style.vertical_align = "center"

    local icon = row.add{
      type = "sprite",
      sprite = "item/" .. entry.item,
      resize_to_sprite = false
    }
    icon.style.width = 40
    icon.style.height = 40
    icon.style.stretch_image_to_widget_size = true

    local text_col = row.add{
      type = "flow",
      direction = "vertical"
    }
    text_col.style.vertical_spacing = 2

    text_col.add{
      type = "label",
      caption = string.format("[font=default-bold]%s[/font]  [color=#b0b0b0](x%d)[/color]", entry.title, entry.count)
    }

    text_col.add{
      type = "label",
      caption = "[color=#80ff80]" .. entry.bonus_text .. "[/color]"
    }
  end
end

local function update_all_dyson_bonus_guis()
  for _, player in pairs(game.players) do
    update_dyson_bonus_gui(player)
  end
end

local function update_all_surfaces_solar()
  local swarm = get_swarm_data()
  local multiplier = 1.0 + (swarm.heliostat * SOLAR_BONUS_PER_LAUNCH)
  for _, surface in pairs(game.surfaces) do
    surface.solar_power_multiplier = multiplier
  end
end

local function apply_dyson_launch_bonus(item_name, force)
  local swarm = get_swarm_data()

  if item_name == "heliostat-refractor" then
    swarm.heliostat = swarm.heliostat + 1
    update_all_surfaces_solar()

  elseif item_name == "dyson-siphon-node" then
    swarm.siphon = swarm.siphon + 1
    update_all_power_receivers()

  elseif item_name == "singularity-analysis-matrix" then
    swarm.matrix = swarm.matrix + 1
    force.laboratory_speed_modifier = force.laboratory_speed_modifier + RESEARCH_BONUS_PER_LAUNCH

  elseif item_name == "solar-bussard-siphon-payload" then
    swarm.bussard = swarm.bussard + 1
  end

  update_all_dyson_bonus_guis()
end

local function get_dyson_payload_info(silo, rocket)
  local inv = silo.get_inventory(defines.inventory.rocket_silo_rocket)
  if (not inv or inv.is_empty()) and rocket and rocket.valid then
    local pod = rocket.attached_cargo_pod or rocket.cargo_pod
    if pod and pod.valid then
      inv = pod.get_inventory(defines.inventory.cargo_unit)
    end
  end

  if inv and not inv.is_empty() then
    for _, item in ipairs(inv.get_contents()) do
      local target_silo = DYSON_SILO_BY_ITEM[item.name]
      if target_silo then
        return target_silo, {
          name = item.name,
          count = item.count,
          quality = item.quality or "normal"
        }
      end
    end
  end

  return "mass-driver-silo", nil
end

-- ==============================================================================
-- 6. HELPER FUNCTIONS: TERMINUS WRECK SPAWNER (ASYNC) & TECH DISCOVERY
-- ==============================================================================
local function center_on_island(surface, start_x, start_y)
  local cx, cy = start_x, start_y
  local width, height = 0, 0

  local function is_land(x, y)
    local t = surface.get_tile(x, y)
    return t and t.valid and t.name ~= "terminus-void"
  end

  for _ = 1, 2 do
    local west, east = cx, cx
    while west > cx - 120 and is_land(west - 2, cy) do west = west - 2 end
    while east < cx + 120 and is_land(east + 2, cy) do east = east + 2 end
    cx = math.floor((west + east) / 2)
    width = east - west

    local north, south = cy, cy
    while north > cy - 120 and is_land(cx, north - 2) do north = north - 2 end
    while south < cy + 120 and is_land(cx, south + 2) do south = south + 2 end
    cy = math.floor((north + south) / 2)
    height = south - north
  end

  return { x = cx, y = cy }, width, height
end

local function apply_terminus_lighting(surface)
  if not (surface and surface.valid and surface.name == "terminus") then return end
  surface.always_day = false
  surface.freeze_daytime = true
  surface.daytime = TERMINUS_DAYTIME
end

local function are_chunks_ready(surface, x, y, chunk_radius)
  local cx = math.floor(x / 32)
  local cy = math.floor(y / 32)
  for dx = -chunk_radius, chunk_radius do
    for dy = -chunk_radius, chunk_radius do
      if not surface.is_chunk_generated({ cx + dx, cy + dy }) then
        return false
      end
    end
  end
  return true
end

local function init_terminus_wreck_scan()
  storage.terminus_wreck_state = {
    phase = "scan",
    done = false,
    checked_existing = false,
    start_angle = math.random() * math.pi * 2,
    radius = TERMINUS_SCAN_MIN_RADIUS,
    step = 0,
    best_pos = nil,
    best_span = 0,
    target_pos = nil
  }
end

local function place_terminus_wreck_at(surface, target_pos)
  local tiles_to_place = {}
  for dx = -34, 34 do
    for dy = -34, 34 do
      local tx = target_pos.x + dx
      local ty = target_pos.y + dy
      local tile = surface.get_tile(tx, ty)
      if tile and tile.valid and tile.name == "terminus-void" then
        table.insert(tiles_to_place, { name = "terminus-dust-flat", position = { tx, ty } })
      end
    end
  end
  if #tiles_to_place > 0 then
    surface.set_tiles(tiles_to_place, true)
  end

  local area = {
    { target_pos.x - 33, target_pos.y - 33 },
    { target_pos.x + 33, target_pos.y + 33 }
  }
  for _, entity in pairs(surface.find_entities_filtered({ area = area, type = { "simple-entity", "resource" } })) do
    if entity.valid then entity.destroy() end
  end
  surface.destroy_decoratives({ area = area })

  return surface.create_entity({
    name = WRECK_ENTITY_NAME,
    position = target_pos,
    force = "neutral",
    create_build_effect_smoke = false
  })
end

-- Runs quietly once per second via on_nth_tick(60); never blocks with force_generate_chunk_requests()
local function step_terminus_wreck_spawner()
  local state = storage.terminus_wreck_state
  if not state or state.done then return end

  local surface = game.surfaces["terminus"]
  if not (surface and surface.valid) then return end
  if not prototypes.entity[WRECK_ENTITY_NAME] then
    state.done = true
    return
  end

  if not state.checked_existing then
    state.checked_existing = true
    if surface.count_entities_filtered({ name = WRECK_ENTITY_NAME, limit = 1 }) > 0 then
      state.done = true
      return
    end
  end

  if state.phase == "scan" then
    local angle = state.start_angle + (state.step / TERMINUS_SCAN_ANGLE_STEPS) * math.pi * 2
    local x = math.floor(math.cos(angle) * state.radius)
    local y = math.floor(math.sin(angle) * state.radius)

    -- Wait for async chunk generation around this single candidate point
    if not are_chunks_ready(surface, x, y, TERMINUS_CHUNK_CHECK_RAD) then
      surface.request_to_generate_chunks({ x, y }, TERMINUS_CHUNK_CHECK_RAD)
      return
    end

    local tile = surface.get_tile(x, y)
    if tile and tile.valid and tile.name ~= "terminus-void" then
      local center, w, h = center_on_island(surface, x, y)
      local min_span = math.min(w, h)
      if min_span > state.best_span then
        state.best_span = min_span
        state.best_pos = center
      end
      if min_span >= TERMINUS_MIN_ISLAND_SPAN then
        state.target_pos = center
        state.phase = "place"
        return
      end
    end

    -- Advance to the next candidate on the next 1-second tick
    state.step = state.step + 1
    if state.step >= TERMINUS_SCAN_ANGLE_STEPS then
      state.step = 0
      state.radius = state.radius + TERMINUS_SCAN_RADIUS_STEP
    end

    if state.radius > TERMINUS_SCAN_MAX_RADIUS then
      state.target_pos = state.best_pos or { x = 180, y = 0 }
      state.phase = "place"
    end

  elseif state.phase == "place" then
    local target_pos = state.target_pos or { x = 180, y = 0 }

    -- Ensure the full footprint chunks are generated before padding & placing
    if not are_chunks_ready(surface, target_pos.x, target_pos.y, TERMINUS_CHUNK_CHECK_RAD) then
      surface.request_to_generate_chunks(target_pos, TERMINUS_CHUNK_CHECK_RAD)
      return
    end

    place_terminus_wreck_at(surface, target_pos)
    state.done = true
  end
end

local function reveal_particle_accelerator_tech(event)
  local entity = event.entity
  if not (entity and entity.valid and entity.name == WRECK_ENTITY_NAME) then return end
  if entity.surface.name ~= "terminus" then return end

  local force = nil
  if event.player_index then
    local player = game.get_player(event.player_index)
    if player and player.valid then
      force = player.force
    end
  elseif event.robot and event.robot.valid then
    force = event.robot.force
  end
  force = force or game.forces["player"]

  if not (force and force.valid) then return end

  local any_revealed = false
  for _, tech_name in ipairs(TERMINUS_DISCOVERY_TECHS) do
    local tech = force.technologies[tech_name]
    if tech and not tech.enabled then
      tech.enabled = true
      any_revealed = true
    end
  end

  if any_revealed then
    storage.terminus_wreck_salvaged = true

    force.print({
      "",
      "[color=cyan][img=technology/particle-accelerator] ",
      {"technology-name.particle-accelerator"},
      " schematics recovered from the Terminus wreckage — now available to research![/color]"
    })
  end
end

-- ==============================================================================
-- 7. UNIFIED EVENT HANDLERS
-- ==============================================================================
script.on_init(function()
  ensure_all_storage()
  storage.starter_pack_scan_active = true
  sync_on_tick()
  sync_dyson_swap_tick()
  sync_starter_pack_tick()
end)

script.on_load(function()
  sync_on_tick()
  sync_dyson_swap_tick()
  sync_starter_pack_tick()
end)

script.on_configuration_changed(function()
  ensure_all_storage()
  for _, surface in pairs(game.surfaces) do
    for _, entity in pairs(surface.find_entities_filtered{name = "advanced-cargo-bay"}) do
      link_advanced_cargo_bay(entity)
    end
  end
  if game.surfaces["terminus"] and not storage.terminus_wreck_state then
    init_terminus_wreck_scan()
  end
  update_all_surfaces_solar()
  update_all_power_receivers()
  storage.starter_pack_scan_active = true
  sync_on_tick()
  sync_dyson_swap_tick()
  sync_starter_pack_tick()
end)

-- A. Check Regolith Mined on Scoria (Every 10 seconds)
script.on_nth_tick(600, function(event)
  local surface = game.surfaces["scoria"]
  if not surface then return end

  storage.regolith_baseline = storage.regolith_baseline or {}

  for _, force in pairs(game.forces) do
    local item_stats = force.get_item_production_statistics(surface)
    if item_stats then
      local regolith_total = item_stats.get_input_count("regolith")

      if not storage.regolith_baseline[force.name] then
        storage.regolith_baseline[force.name] = regolith_total
      end

      local mined = regolith_total - storage.regolith_baseline[force.name]

      if mined >= REGOLITH_THRESHOLD then
        storage.regolith_baseline[force.name] = regolith_total
        trigger_meteor_storm(force, surface)
      end
    end
  end
end)

-- B. Process Active Meteor Storm Waves & Async Terminus Wreck Spawner (Every 1 second)
script.on_nth_tick(60, function(event)
  step_terminus_wreck_spawner()

  if not storage.active_storms then return end

  for i = #storage.active_storms, 1, -1 do
    local storm = storage.active_storms[i]

    if event.tick >= storm.tick_until_next then
      spawn_meteor_wave(storm)
      storm.waves_remaining = storm.waves_remaining - 1

      if storm.waves_remaining > 0 then
        storm.tick_until_next = event.tick + math.random(MIN_WAVE_DELAY, MAX_WAVE_DELAY)
      else
        table.remove(storage.active_storms, i)
      end
    end
  end
end)

-- C. Spaceship Hub Starter Pack Launcher (Every 20 ticks, dynamically gated)
on_starter_pack_tick = function(event)
  ensure_all_storage()

  local any_waiting = false

  for _, force in pairs(game.forces) do
    local waiting_by_location = nil

    for _, platform in pairs(force.platforms) do
      if platform.valid
         and platform.state == defines.space_platform_state.waiting_for_starter_pack
         and not (platform.hub and platform.hub.valid)
         and not storage.in_flight_platforms[platform.index]
         and platform.space_location then
        any_waiting = true
        waiting_by_location = waiting_by_location or {}
        local loc_name = platform.space_location.name
        waiting_by_location[loc_name] = waiting_by_location[loc_name] or {}
        table.insert(waiting_by_location[loc_name], platform)
      end
    end

    if waiting_by_location then
      for _, carrier in pairs(force.platforms) do
        if is_platform_parked(carrier) and carrier.hub and carrier.hub.valid then
          local loc_name = carrier.space_location.name
          local waiting_list = waiting_by_location[loc_name]

          if waiting_list and #waiting_list > 0 then
            for w_idx, target_platform in ipairs(waiting_list) do
              local pack = get_matching_starter_pack(carrier.hub, target_platform)
              if pack then
                table.remove(waiting_list, w_idx)
                local inv = carrier.hub.get_inventory(defines.inventory.hub_main)

                local removed = inv.remove({
                  name = pack.name,
                  quality = pack.quality,
                  count = 1
                })

                if removed > 0 then
                  local pod = carrier.hub.create_cargo_pod()
                  if pod and pod.valid then
                    local pod_inv = pod.get_inventory(defines.inventory.cargo_unit)
                    if pod_inv and pod_inv.valid then
                      pod_inv.insert({
                        name = pack.name,
                        quality = pack.quality,
                        count = 1
                      })
                    end
                    pod.cargo_pod_destination = {
                      type = defines.cargo_destination.orbit
                    }
                  end

                  storage.in_flight_platforms[target_platform.index] = true

                  table.insert(storage.pending_pod_deployments, {
                    arrive_tick = event.tick + POD_FLIGHT_TICKS,
                    target_platform = target_platform,
                    pod = pod,
                    location_name = loc_name,
                    pack_name = pack.name,
                    pack_quality = pack.quality,
                    force = force
                  })
                  sync_on_tick()
                  break
                end
              end
            end
          end
        end
      end
    end
  end

  if not any_waiting then
    storage.starter_pack_scan_active = false
    sync_starter_pack_tick()
  end
end

-- D. Finish Swapping Dyson Silo Doors & Fire (Every 15 ticks, dynamically gated)
on_dyson_swap_tick = function()
  if not storage.swapping_dyson_silos then
    sync_dyson_swap_tick()
    return
  end

  for unit_number, data in pairs(storage.swapping_dyson_silos) do
    local silo = data.silo
    if not (silo and silo.valid) then
      storage.swapping_dyson_silos[unit_number] = nil
    elseif silo.rocket_silo_status == defines.rocket_silo_status.rocket_ready then
      local inv = silo.get_inventory(defines.inventory.rocket_silo_rocket)
      if inv then
        for _, stack in ipairs(data.items) do
          inv.insert(stack)
        end
        if data.is_dyson_payload then
          silo.launch_rocket({type = defines.cargo_destination.orbit})
        end
      end
      storage.swapping_dyson_silos[unit_number] = nil
    end
  end

  sync_dyson_swap_tick()
end

-- D2. Coronal Plasma Cargo Pod Delivery to Icarus Expanse Platforms (Every 60 seconds)
script.on_nth_tick(3600, function()
  local swarm = get_swarm_data()
  if (swarm.bussard or 0) <= 0 then return end
  if not prototypes.item[PLASMA_CANISTER_ITEM] then return end

  storage.bussard_canister_buffer = (storage.bussard_canister_buffer or 0) + (swarm.bussard * BUSSARD_CANISTERS_PER_MIN)
  local canisters_ready = math.floor(storage.bussard_canister_buffer)
  if canisters_ready <= 0 then return end

  local target_hubs = {}
  for _, force in pairs(game.forces) do
    for _, platform in pairs(force.platforms) do
      if is_platform_parked(platform)
         and platform.space_location.name == "icarus-expanse"
         and platform.hub and platform.hub.valid then
        table.insert(target_hubs, platform.hub)
      end
    end
  end

  if #target_hubs == 0 then
    storage.bussard_canister_buffer = math.min(storage.bussard_canister_buffer, 100)
    return
  end

  storage.bussard_canister_buffer = storage.bussard_canister_buffer - canisters_ready

  local per_hub = math.floor(canisters_ready / #target_hubs)
  local remainder = canisters_ready % #target_hubs

  for i, hub in ipairs(target_hubs) do
    local share = per_hub + (i <= remainder and 1 or 0)
    if share > 0 then
      local pod = hub.create_cargo_pod()
      if pod and pod.valid then
        local pod_inv = pod.get_inventory(defines.inventory.cargo_unit)
        if pod_inv and pod_inv.valid then
          pod_inv.insert({ name = PLASMA_CANISTER_ITEM, count = share })
        end

        pod.cargo_pod_destination = {
          type = defines.cargo_destination.station,
          station = hub
        }

        pod.force_finish_ascending()
      else
        local inv = hub.get_inventory(defines.inventory.hub_main)
        if inv and inv.valid then
          inv.insert({ name = PLASMA_CANISTER_ITEM, count = share })
        end
      end
    end
  end
end)

-- E. Per-Tick Updates (Dynamically toggled for Scoria Meteors & Orbital Starter Pack Pods)
on_tick_handler = function(event)
  -- 1. Spawn pending Scoria meteors
  if storage.pending_meteors and #storage.pending_meteors > 0 then
    for i = #storage.pending_meteors, 1, -1 do
      local pending = storage.pending_meteors[i]
      if event.tick >= pending.spawn_tick then
        if pending.surface and pending.surface.valid then
          local spawn_pos = { x = pending.target_pos.x, y = pending.target_pos.y - 40 }
          local meteor = pending.surface.create_entity({
            name = pending.meteor_name,
            position = spawn_pos,
            force = "enemy"
          })

          if meteor and meteor.valid then
            storage.falling_meteors = storage.falling_meteors or {}
            table.insert(storage.falling_meteors, {
              entity = meteor,
              surface = pending.surface,
              target_pos = pending.target_pos,
              target_y = pending.target_pos.y
            })
          end
        end
        table.remove(storage.pending_meteors, i)
      end
    end
  end

  -- 2. Move falling Scoria meteors
  if storage.falling_meteors and #storage.falling_meteors > 0 then
    for i = #storage.falling_meteors, 1, -1 do
      local falling = storage.falling_meteors[i]
      if falling.entity and falling.entity.valid then
        local current_pos = falling.entity.position
        local new_y = current_pos.y + 0.266
        falling.entity.teleport({current_pos.x, new_y})

        if new_y >= falling.target_y then
          falling.surface.play_sound({
            path = "meteor-concrete-impact",
            position = falling.target_pos,
            volume_modifier = 1.0
          })
          falling.surface.create_entity({
            name = "vulcanus-cliff-collapse",
            position = falling.target_pos
          })
          falling.surface.create_entity({
            name = "small-demolisher-fissure",
            position = falling.target_pos
          })
          falling.surface.create_entity({
            name = "small-demolisher-fissure-explosion",
            position = falling.target_pos
          })
          falling.surface.create_decoratives{
            decoratives = {{name = "scoria-crater", position = falling.target_pos, amount = 1}}
          }
          falling.entity.destroy()
          table.remove(storage.falling_meteors, i)
        end
      else
        table.remove(storage.falling_meteors, i)
      end
    end
  end

  -- 3. Process arriving orbital starter pack pods
  if storage.pending_pod_deployments and #storage.pending_pod_deployments > 0 then
    for i = #storage.pending_pod_deployments, 1, -1 do
      local deploy = storage.pending_pod_deployments[i]
      if event.tick >= deploy.arrive_tick then
        local platform = deploy.target_platform
        if deploy.pod and deploy.pod.valid then
          deploy.pod.destroy()
        end

        if platform and platform.valid then
          storage.in_flight_platforms[platform.index] = nil
          local req = platform.starter_pack
          local pack_name = deploy.pack_name or (req and req.name and (type(req.name) == "string" and req.name or req.name.name))

          local target_loc = prototypes.space_location[deploy.location_name]
          if target_loc then
            platform.space_location = target_loc
          end

          platform.apply_starter_pack()

          if deploy.pack_quality and deploy.pack_quality ~= "normal" and platform.hub and platform.hub.valid then
            local old_hub = platform.hub
            local pos = old_hub.position
            local surf = platform.surface
            old_hub.destroy()
            surf.create_entity({
              name = "space-platform-hub",
              position = pos,
              force = deploy.force,
              quality = prototypes.quality[deploy.pack_quality]
            })
          end

          stamp_starter_pack_blueprint(platform, pack_name)
        end
        table.remove(storage.pending_pod_deployments, i)
      end
    end
  end

  if not has_on_tick_work() then
    sync_on_tick()
  end
end

-- F. Unified Build Events (Advanced Cargo Bay & Dyson Energy Receiver)
local build_events = {
  defines.events.on_built_entity,
  defines.events.on_robot_built_entity,
  defines.events.script_raised_built,
  defines.events.script_raised_revive,
  defines.events.on_space_platform_built_entity
}

local build_event_filters = {
  { filter = "name", name = "advanced-cargo-bay" },
  { filter = "name", name = RECEIVER_ENTITY_NAME }
}

local function on_tracked_entity_built(event)
  local entity = event.entity or event.created_entity or event.destination
  if not (entity and entity.valid) then return end

  if entity.name == "advanced-cargo-bay" then
    link_advanced_cargo_bay(entity)
  elseif entity.name == RECEIVER_ENTITY_NAME then
    update_surface_power_receivers(entity.surface)
    update_all_dyson_bonus_guis()
  end
end

for _, event_id in ipairs(build_events) do
  script.on_event(event_id, on_tracked_entity_built, build_event_filters)
end

-- G. Unified Destroy Events (Terminus Wreck, Advanced Cargo Bay, Dyson Receiver & Scoria Meteors)
local destroy_events = {
  defines.events.on_player_mined_entity,
  defines.events.on_robot_mined_entity,
  defines.events.on_entity_died,
  defines.events.script_raised_destroy,
  defines.events.on_space_platform_mined_entity
}

local destroy_event_filters = {
  { filter = "name", name = WRECK_ENTITY_NAME },
  { filter = "name", name = "advanced-cargo-bay" },
  { filter = "name", name = "advanced-cargo-bay-proxy" },
  { filter = "name", name = RECEIVER_ENTITY_NAME },
  { filter = "name", name = "small-metallic-asteroid" },
  { filter = "name", name = "small-carbonic-asteroid" },
  { filter = "name", name = "small-oxide-asteroid" }
}

local function on_tracked_entity_destroyed(event)
  local entity = event.entity
  if not (entity and entity.valid) then return end

  if entity.name == WRECK_ENTITY_NAME
     and (event.name == defines.events.on_player_mined_entity
          or event.name == defines.events.on_robot_mined_entity) then
    reveal_particle_accelerator_tech(event)
  elseif entity.name == "advanced-cargo-bay" or entity.name == "advanced-cargo-bay-proxy" then
    unlink_advanced_cargo_bay(entity)
  elseif entity.name == RECEIVER_ENTITY_NAME then
    update_surface_power_receivers(entity.surface, entity.unit_number)
    update_all_dyson_bonus_guis()
  elseif event.name == defines.events.on_entity_died
         and entity.surface.name == "scoria"
         and METEOR_SOURCE_MAP[entity.name] then
    local surface = entity.surface
    local pos = entity.position
    local killer_force = event.force or game.forces["player"]

    surface.create_entity({
      name = "solar-panel-explosion",
      position = pos
    })

    local chunk_name = string.gsub(entity.name, "small%-", "") .. "-chunk"
    local spilled = surface.spill_item_stack({
      position = pos,
      stack = {name = chunk_name, count = math.random(1, 7)},
      enable_looted = false,
      force = killer_force,
      allow_belts = false
    })

    for _, dropped_item in pairs(spilled) do
      if dropped_item.valid then
        dropped_item.order_deconstruction(killer_force)
      end
    end
  end
end

for _, event_id in ipairs(destroy_events) do
  script.on_event(event_id, on_tracked_entity_destroyed, destroy_event_filters)
end

-- H. Space Platform State Change Event (Arms Starter Pack Scanner, Stamps Blueprint & Updates Receivers)
script.on_event(defines.events.on_space_platform_changed_state, function(event)
  local platform = event.platform
  if not (platform and platform.valid) then return end

  if platform.state == defines.space_platform_state.waiting_for_starter_pack then
    storage.starter_pack_scan_active = true
    sync_starter_pack_tick()
  elseif event.old_state == defines.space_platform_state.waiting_for_starter_pack then
    stamp_starter_pack_blueprint(platform)
  end

  if platform.surface and platform.surface.valid then
    update_surface_power_receivers(platform.surface)
    update_all_dyson_bonus_guis()
  end
end)

-- I. Dyson Swarm Rocket Launch & Silo Swapper
script.on_event(defines.events.on_rocket_launch_ordered, function(event)
  local silo = event.rocket_silo
  local rocket = event.rocket
  if not (silo and silo.valid) then return end

  local desired_silo, payload_stack = get_dyson_payload_info(silo, rocket)

  if not string.find(silo.name, "^mass%-driver%-silo") or silo.name == desired_silo then
    if payload_stack then
      apply_dyson_launch_bonus(payload_stack.name, silo.force)
    end
    return
  end

  local saved_items = {}
  if not payload_stack then
    local inv = silo.get_inventory(defines.inventory.rocket_silo_rocket)
    if inv and not inv.is_empty() then
      for _, item in ipairs(inv.get_contents()) do
        table.insert(saved_items, {
          name = item.name,
          count = item.count,
          quality = item.quality or "normal"
        })
      end
    end
  else
    table.insert(saved_items, payload_stack)
  end

  local surface = silo.surface
  local pos = silo.position
  local force = silo.force
  local energy = silo.energy
  local send_to_orbit = silo.send_to_orbit_automatically

  if rocket and rocket.valid then
    local pod = rocket.attached_cargo_pod or rocket.cargo_pod
    if pod and pod.valid then pod.destroy() end
    rocket.destroy()
  end
  silo.destroy()

  local new_silo = surface.create_entity{
    name = desired_silo,
    position = pos,
    force = force,
    create_build_effect_smoke = false
  }

  if new_silo and new_silo.valid then
    new_silo.energy = math.max(energy, 1000000)
    new_silo.rocket_parts = 4
    new_silo.crafting_progress = 0.9999
    new_silo.send_to_orbit_automatically = send_to_orbit

    storage.swapping_dyson_silos = storage.swapping_dyson_silos or {}
    storage.swapping_dyson_silos[new_silo.unit_number] = {
      silo = new_silo,
      items = saved_items,
      is_dyson_payload = (payload_stack ~= nil)
    }
    sync_dyson_swap_tick()
  end
end)

-- J. Dyson Swarm Bonuses GUI & Surface/Tech Sync
script.on_event(defines.events.on_gui_opened, function(event)
  if event.gui_type == defines.gui_type.bonus then
    local player = game.get_player(event.player_index)
    update_dyson_bonus_gui(player)
  end
end)

script.on_event(defines.events.on_player_changed_surface, function(event)
  local player = game.get_player(event.player_index)
  update_dyson_bonus_gui(player)
end)

script.on_event(defines.events.on_surface_created, function(event)
  local surface = game.surfaces[event.surface_index]
  if not (surface and surface.valid) then return end

  local swarm = get_swarm_data()
  surface.solar_power_multiplier = 1.0 + (swarm.heliostat * SOLAR_BONUS_PER_LAUNCH)

  if surface.platform then
    storage.starter_pack_scan_active = true
    sync_starter_pack_tick()
  end

  if surface.name == "terminus" then
    apply_terminus_lighting(surface)

    surface.dawn    = 0.95  -- Brief twilight peak before dusk starts again
    surface.morning = 0.88  -- Full darkness ends
    surface.dusk    = 0.05  -- Sun starts setting almost immediately after noon
    surface.evening = 0.12  -- Full darkness reached (all lamps ON)
    surface.brightness_visual_weights = { 0.95, 0.95, 1.0 }

    init_terminus_wreck_scan()
  end
end)

script.on_event(defines.events.on_technology_effects_reset, function(event)
  local swarm = get_swarm_data()
  if swarm.matrix > 0 then
    event.force.laboratory_speed_modifier = event.force.laboratory_speed_modifier + (swarm.matrix * RESEARCH_BONUS_PER_LAUNCH)
  end
end)

-- ==============================================================================
-- 8. DEBUG COMMANDS
-- ==============================================================================
commands.add_command("test_meteors", "Manually trigger a staggered meteor storm.", function(command)
  local player = game.get_player(command.player_index)
  if not player then return end

  local force = player.force
  local surface = player.surface

  if surface.name ~= "scoria" then
    player.print("[color=red]ERROR: Meteor storms can only be triggered on Scoria![/color]")
    return
  end

  trigger_meteor_storm(force, surface)
  player.print("[color=green]Manual meteor storm initiated![/color]")
end)