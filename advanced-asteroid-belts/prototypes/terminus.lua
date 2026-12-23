-- terminus.lua
local terminus_map_gen = require("terminus-map-gen-settings")
local planet_catalogue_vulcanus = require("__space-age__.prototypes.planet.procession-catalogue-vulcanus")

local base_render =
    (data.raw.planet["aquilo"] and data.raw.planet["aquilo"].platform_surface_render_parameters)
    or (data.raw.planet["nauvis"] and data.raw.planet["nauvis"].platform_surface_render_parameters)
    or {}

local terminus_platform_render = table.deepcopy(base_render)

terminus_platform_render.platform_backdrop = {
    emission_scales_with_shadow = false,
    atmosphere_color = {0, 0, 0, 0},
    atmosphere_ray_light_color_1 = {0.35, 0.4, 0.45, 0.8},
    atmosphere_ray_light_color_2 = {0.35, 0.4, 0.45, 0.8},
    surface_normal_intensity = 0.2,
    atmosphere_thickness = 0.0,
    radius = 120,
    light_radius = 8.9,
    light_intensity_contrast = 0.7,
    rotation_seconds = -660,
    parallax_strength = {1.05, 1.05},
    light_direction = {-0.42, 0.23, 0.67},
    position = {-480, 401},
    planet_surface = {
        filename = "__advanced-asteroid-belts__/graphics/planet/terminus-sprite.png",
        width = 2048,
        height = 1024
    },
    planet_normal = {
        filename = "__advanced-asteroid-belts__/graphics/planet/terminus-sprite-normal.png",
        width = 2048,
        height = 1024
    },
    planet_reflectivity = {
        filename = "__advanced-asteroid-belts__/graphics/planet/terminus-sprite-reflectivity.png",
        width = 2048,
        height = 1024
    }
}

data:extend({
    {
        type = "planet",
        name = "terminus",
        icon = "__advanced-asteroid-belts__/graphics/planet/terminus-icon.png",
        icon_size = 256,
        starmap_icon = "__advanced-asteroid-belts__/graphics/planet/terminus-icon.png",
        starmap_icon_size = 256,
        magnitude = 0.8,
        subgroup = "planets",

        distance = 67,
        orientation = 0.25,
        asteroid_spawn_influence = 0.1,
        solar_power_in_space = 1,

        surface_properties = {
            ["day-night-cycle"] = 15 * 60 * 60,
            ["magnetic-field"] = 10,
            ["solar-power"] = 1,
            ["gravity"] = 3,
            ["pressure"] = 30,
			["robot-energy-usage"] = 0.5,
        },

        surface_render_parameters = {
            shadow_opacity = 0.55,
            day_night_cycle_color_lookup = {
                {0.0, "__advanced-asteroid-belts__/graphics/lut/lut-terminus-dawn.png"},
                {0.5, "__core__/graphics/color_luts/lut-night.png"},
                {0.75, "__advanced-asteroid-belts__/graphics/lut/lut-terminus-dawn.png"}
            }
        },
        map_gen_settings = terminus_map_gen(),

        platform_procession_set = {
            arrival = {"planet-to-platform-b"},
            departure = {"platform-to-planet-a"}
        },
        planet_procession_set = {
            arrival = {"platform-to-planet-b"},
            departure = {"planet-to-platform-a"}
        },
        procession_graphic_catalogue = planet_catalogue_vulcanus,

        ticks_between_player_effects = 1,

        platform_surface_render_parameters = terminus_platform_render
    },
})