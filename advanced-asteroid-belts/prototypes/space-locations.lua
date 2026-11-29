local function make_belt(name, icon_filename, distance, orientation, options)
    options = options or {}
    local icon_path = "__advanced-asteroid-belts__/graphics/icons/" .. icon_filename

    return {
        type = "space-location",
        name = name,
        icon = icon_path,
        icon_size = 256,
        scale = 0.25,

        starmap_icon = icon_path,
        starmap_icon_size = 256,

        distance = distance,
        orientation = orientation,

        orbit = {
            parent = {
                type = "space-location",
                name = "star"
            },
            distance = distance,
            orientation = orientation
        },

        asteroid_spawn_definitions = options.asteroid_spawn_definitions or {},
        solar_power_in_space = options.solar_power_in_space or 1.0,
        surface_properties = options.surface_properties,
        platform_surface_render_parameters = options.platform_surface_render_parameters,
        localised_description = options.description
    }
end

local function make_connection(from, to, length)
    return {
        type = "space-connection",
        name = from .. "-to-" .. to,
        icon = "__core__/graphics/icons/unknown.png",
        icon_size = 64,
        from = from,
        to = to,
        subgroup = "planet-connections",
        length = length,
        asteroid_spawn_definitions = {}
    }
end

local icarus_base_render =
    (data.raw.planet["vulcanus"] and data.raw.planet["vulcanus"].platform_surface_render_parameters)
    or (data.raw.planet["nauvis"] and data.raw.planet["nauvis"].platform_surface_render_parameters)
    or {}

local icarus_platform_render = table.deepcopy(icarus_base_render)
icarus_platform_render.platform_backdrop = {
    emission_scales_with_shadow = false,
    light_color = {0.15, 0.12, 0.10, 1.0},
    light_intensity_contrast = 1.0,
    light_radius = 100.0,
    light_direction = {0.0, 0.0, -1.0},
    surface_normal_intensity = 0.0,
    specular_intensity = 0.0,
    atmosphere_thickness = 0.0,
    atmosphere_color = {0, 0, 0, 0},
    radius = 1800,
    position = {0, 400},
    rotation_seconds = -1600,
    parallax_strength = {0.15, 0.15},
    planet_surface = {
        filename = "__advanced-asteroid-belts__/graphics/planet/icarus-expanse-backdrop-surface.png",
        width = 2048,
        height = 1024,
    },
    planet_emission = {
        filename = "__advanced-asteroid-belts__/graphics/planet/icarus-expanse-backdrop-emission.png",
        width = 2048,
        height = 1024,
    },
    planet_normal = {
        filename = "__advanced-asteroid-belts__/graphics/planet/icarus-expanse-backdrop-normal.png",
        width = 2048,
        height = 1024,
    },
    planet_reflectivity = {
        filename = "__advanced-asteroid-belts__/graphics/planet/icarus-expanse-backdrop-reflectivity.png",
        width = 2048,
        height = 1024,
    },
}

data:extend({
    -- ==========================================
    -- 1. SPACE LOCATIONS (The Asteroid Belts)
    -- ==========================================

    -- The Icarus Expanse: Between the Star (0) and Vulcanus (11)
    make_belt("icarus-expanse", "icarus-expanse.png", 5, 0.10, {
        solar_power_in_space = 1000.0,
		surface_properties = {
            ["day-night-cycle"] = 0,
            ["pressure"] = 0,
            ["magnetic-field"] = 99,
            ["gravity"] = 0.1
        },
        description = {"space-location-description.icarus-expanse"},

	platform_surface_render_parameters = icarus_platform_render
	}),

    -- The Nauvian Ring: Between Gleba (21) and Fulgora (25)
    make_belt("nauvian-ring", "nauvian-ring.png", 23, 0.23, {
        solar_power_in_space = 33,
        surface_properties = {
            ["gravity"] = 0.1,
			["pressure"] = 0,
            ["magnetic-field"] = 50
        },
        description = {"space-location-description.nauvian-ring"}
    }),

    -- The Achaean Drift: Same distance as Fulgora (25), offset by +60 degrees
    make_belt("achaean-drift", "achaean-drift-icon.png", 35, 0.083333, {
        solar_power_in_space = 5,
        surface_properties = {
            ["gravity"] = 0.1,
			["pressure"] = 0,
            ["magnetic-field"] = 150
        },
        description = {"space-location-description.achaean-drift"}
    }),

    -- The Iliad Cluster: Same distance as Fulgora (25), offset by -60 degrees
    make_belt("iliad-cluster", "illiad-cluster-icon.png", 35, 0.416666, {
        solar_power_in_space = 5,
        surface_properties = {
            ["gravity"] = 0.1,
			["pressure"] = 0,
            ["magnetic-field"] = 150
        },
        description = {"space-location-description.iliad-cluster"}
    }),

    -- -- Terminus: The final exterior belt, far beyond Aquilo
    -- make_belt("terminus", "asteroid-belt.png", 67, 0.25, {
        -- solar_power_in_space = 1,
        -- surface_properties = {
            -- ["gravity"] = 3.5
        -- },
        -- description = {"space-location-description.terminus"}
    -- }),

    -- ==========================================
    -- 2. SPACE CONNECTIONS (The Travel Routes)
    -- ==========================================

    -- Icarus Route
    make_connection("vulcanus", "icarus-expanse", 12500),

    -- Nauvian Ring Transit Hub
    make_connection("nauvis", "nauvian-ring", 22000),
    make_connection("gleba", "nauvian-ring", 22000),

    -- Nauvian Ring to Scoria to Coriolis
    make_connection("coriolis", "scoria", 58000),
    make_connection("scoria", "nauvian-ring", 2000),

    -- The Outer Drifts
    make_connection("coriolis", "achaean-drift", 100000),
    make_connection("coriolis", "iliad-cluster", 100000),

    -- The Edge of the System
    make_connection("aquilo", "terminus", 80000),
    make_connection("terminus", "solar-system-edge", 40000)
})

-- ==========================================
-- 3. STARMAP GRAPHICS INJECTION
-- ==========================================
if data.raw["utility-sprites"] and data.raw["utility-sprites"]["default"] then
    local utility_sprites = data.raw["utility-sprites"]["default"]
    local starmap_star = utility_sprites["starmap_star"]

    if starmap_star then
        local original_star_layer = {
            filename = starmap_star.filename or "__core__/graphics/icons/starmap-star.png",
            size = starmap_star.size or 512,
            scale = starmap_star.scale or 0.5,
            shift = starmap_star.shift or {0, 0},
            draw_as_light = starmap_star.draw_as_light or true,
            flags = starmap_star.flags
        }

        if starmap_star.layers and #starmap_star.layers > 0 then
            original_star_layer = starmap_star.layers[#starmap_star.layers]
        end

        local sprite_dir = "__advanced-asteroid-belts__/graphics/icons/"

        starmap_star.layers = {
            -- Nauvian Belt
            {
                filename = sprite_dir .. "nauvian-belt.png",
                size = 2460,
                scale = 0.78,
                tint = {r=0.8, g=0.8, b=0.8, a=0.85},
                shift = { 0, 0 }
            },
            -- Icarus Expanse
            {
                filename = sprite_dir .. "icarus-expanse-belt.png",
                size = 1600,
                scale = 0.28,
                tint = {r=0.8, g=0.8, b=0.8, a=0.85},
                shift = { 10.5, 0 }
            },
            -- Achaean Drift
            {
                filename = sprite_dir .. "achaean-drift.png",
                size = 1600,
                scale = 0.98,
                tint = {r=0.8, g=0.8, b=0.8, a=0.85},
                shift = { 450, -700 }
            },
            -- Illiad Cluster
            {
                filename = sprite_dir .. "illiad-cluster.png",
                size = 1600,
                scale = 0.98,
                tint = {r=0.8, g=0.8, b=0.8, a=0.85},
                shift = { 450, 900 }
            },
            -- Terminus
            {
                filename = sprite_dir .. "kuiper.png",
                size = 2500,
                scale = 2.4,
                tint = {r=0.8, g=0.8, b=0.8, a=0.85},
                shift = { 0, 0 }
            },
			-- The Sun
            original_star_layer,
        }

        starmap_star.filename = nil
        starmap_star.size = nil
        starmap_star.scale = nil
        starmap_star.shift = nil
        starmap_star.draw_as_light = nil
    end
end