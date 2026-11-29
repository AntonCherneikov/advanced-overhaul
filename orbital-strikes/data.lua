local IMAGE_SIZE = 256 

-- ==========================================
-- HELPER FUNCTIONS
-- ==========================================

local function make_payload(name, icon_path, order)
    return {
        type = "item", name = name .. "-payload", icon = icon_path, icon_size = IMAGE_SIZE, icon_mipmaps = 1, 
        subgroup = "space-related", order = "z-a[" .. name .. "]", stack_size = 1, weight = 100000 
    }
end

local function make_remote(name, icon_path, order)
    return {
        type = "selection-tool", name = name .. "-remote", icon = icon_path, icon_size = IMAGE_SIZE, icon_mipmaps = 1, 
        subgroup = "tool", order = "c[" .. name .. "-remote]", stack_size = 1, flags = {"not-stackable"}, weight = 5000, 
        select = { mode = {"any-entity", "any-tile"}, cursor_box_type = "entity", color = {r=1, g=0, b=0.1, a=1}, border_color = {r=1, g=0, b=0.1, a=1}, cursor_color = {r=1, g=0, b=0.1, a=1} },
        alt_select = { mode = {"any-entity", "any-tile"}, cursor_box_type = "entity", color = {r=1, g=0, b=0.1, a=1}, border_color = {r=1, g=0, b=0.1, a=1}, cursor_color = {r=1, g=0, b=0.1, a=1} }
    }
end

local function make_custom_sound(filename)
    return {
        aggregation = { max_count = 1, remove = true, progress_threshold = 0.8 },
        audible_distance_modifier = 20, 
        variations = { { filename = "__orbital-strikes__/sounds/" .. filename, volume = 4.0 } } 
    }
end

local function apply_tint(node, tint)
    if type(node) == "table" then
        if node.filename or node.stripes then node.tint = tint end
        for _, v in pairs(node) do apply_tint(v, tint) end
    end
end

data:extend({
    {
        type = "sound",
        name = "ash-cloud-explosion-sound",
        category = "explosion",
        variations = {
            {
                -- __space-age__ acts as the root for "data/space-age/"
                filename = "__space-age__/sound/explosions/ash-cloud-explosion.ogg",
                volume = 3.0
            }
        },
        audible_distance_modifier = 3.0 
    }
})

-- ==========================================
-- 1. DEFINE THE ORBITAL WEAPONS BAY (Launch Tube)
-- ==========================================

local weapons_bay = table.deepcopy(data.raw["container"]["steel-chest"])
weapons_bay.name = "orbital-weapons-bay"

-- Strip away any planetary gravity/pressure restrictions!
weapons_bay.surface_conditions = nil 

-- UI & INVENTORY ICON
weapons_bay.icon = "__orbital-strikes__/graphics/entity/orbital-weapons-bay.png"
weapons_bay.icon_size = 256
weapons_bay.icon_mipmaps = 1

weapons_bay.minable = {mining_time = 0.5, result = "orbital-weapons-bay"}
weapons_bay.max_health = 2000
weapons_bay.inventory_size = 6 

-- UPDATED: 4x4 Footprint coordinates
weapons_bay.collision_box = {{-1.9, -1.9}, {1.9, 1.9}} 
weapons_bay.selection_box = {{-2.0, -2.0}, {2.0, 2.0}}

-- THE IN-WORLD GRAPHIC
weapons_bay.picture = {
    layers = {
        {
            filename = "__orbital-strikes__/graphics/entity/orbital-weapons-bay.png",
            priority = "extra-high",
            width = 256,       
            height = 256,      
            shift = {0, 0}, 
            scale = 0.55, -- Exactly 4 tiles wide (128px)      
        }
    }
}
-- Define the Item for the Bay
local weapons_bay_item = table.deepcopy(data.raw["item"]["steel-chest"])
weapons_bay_item.name = "orbital-weapons-bay"
weapons_bay_item.place_result = "orbital-weapons-bay"
weapons_bay_item.icon = "__orbital-strikes__/graphics/entity/orbital-weapons-bay.png"
weapons_bay_item.icon_size = 256 
weapons_bay_item.subgroup = "space-related"
weapons_bay_item.order = "a[items]-a[orbital-weapons-bay]"

-- UPDATED: Restrict stack size and rocket capacity to 10
weapons_bay_item.stack_size = 10
weapons_bay_item.weight = 100000 -- 1,000,000 capacity / 10 items = 100,000 weight

data:extend({weapons_bay, weapons_bay_item})

-- ==========================================
-- 2. GENERATE PAYLOADS & REMOTES
-- ==========================================

data:extend({
    make_payload("nuclear", "__orbital-strikes__/graphics/technology/nuclear-missile.png", "a"),
    make_payload("cluster-munition", "__orbital-strikes__/graphics/technology/cluster-munition.png", "b"),
    make_payload("chemical", "__orbital-strikes__/graphics/technology/chemical-missile.png", "c"),
    make_payload("emp", "__orbital-strikes__/graphics/technology/emp-missile.png", "d"), 
    make_payload("tungsten", "__orbital-strikes__/graphics/technology/tungsten-rod.png", "e"),
    make_payload("mirv", "__orbital-strikes__/graphics/technology/MIRV.png", "f"),
    make_payload("plague", "__orbital-strikes__/graphics/technology/plague-missile.png", "g"),
    make_payload("orbital-laser", "__orbital-strikes__/graphics/technology/orbital-laser-payload.png", "h"), 

    make_remote("nuclear", "__orbital-strikes__/graphics/technology/nuclear-remote.png", "a"),
    make_remote("cluster-munition", "__orbital-strikes__/graphics/technology/cluster-remote.png", "b"),
    make_remote("chemical", "__orbital-strikes__/graphics/technology/chemical-remote.png", "c"),
    make_remote("emp", "__orbital-strikes__/graphics/technology/emp-remote.png", "d"), 
    make_remote("tungsten", "__orbital-strikes__/graphics/technology/tungsten-remote.png", "e"),
    make_remote("mirv", "__orbital-strikes__/graphics/technology/mirv-remote.png", "f"),
    make_remote("plague", "__orbital-strikes__/graphics/technology/plague-remote.png", "g"),
    make_remote("orbital-laser", "__orbital-strikes__/graphics/technology/orbital-laser-remote.png", "h")
})

-- ==========================================
-- 3. PROJECTILES, VISUALS & ION CANNON
-- ==========================================

local mirv_projectile = table.deepcopy(data.raw["projectile"]["atomic-rocket"])
mirv_projectile.name = "mirv-projectile"
if mirv_projectile.action and mirv_projectile.action.action_delivery then
    for _, action in pairs(mirv_projectile.action.action_delivery.target_effects) do
        if action.type == "nested-result" and action.action.radius then action.action.radius = action.action.radius * 0.4 end
    end
end
data:extend({mirv_projectile})

local emp_tint = {r = 0.1, g = 0.9, b = 1.0, a = 1}
if data.raw["explosion"]["nuke-explosion"] then
    local emp_nuke = table.deepcopy(data.raw["explosion"]["nuke-explosion"])
    emp_nuke.name = "emp-nuke-explosion"
    apply_tint(emp_nuke, emp_tint)
    emp_nuke.sound = make_custom_sound("emp-missile-explosion.ogg")
    data:extend({emp_nuke})
end

if data.raw["explosion"]["nuke-shockwave-explosion"] then
    local emp_shock_exp = table.deepcopy(data.raw["explosion"]["nuke-shockwave-explosion"])
    emp_shock_exp.name = "emp-shockwave-explosion"
    apply_tint(emp_shock_exp, emp_tint)
    data:extend({emp_shock_exp})
end

if data.raw["projectile"]["nuke-shockwave"] then
    local emp_shockwave = table.deepcopy(data.raw["projectile"]["nuke-shockwave"])
    emp_shockwave.name = "emp-shockwave"
    emp_shockwave.action = { type = "direct", action_delivery = { type = "instant", target_effects = { { type = "create-entity", entity_name = "emp-shockwave-explosion" } } } }
    data:extend({emp_shockwave})
end

if data.raw["projectile"]["atomic-rocket"] then
    local emp_rocket = table.deepcopy(data.raw["projectile"]["atomic-rocket"])
    emp_rocket.name = "emp-rocket"
    if emp_rocket.action and emp_rocket.action.action_delivery and emp_rocket.action.action_delivery.target_effects then
        for _, effect in pairs(emp_rocket.action.action_delivery.target_effects) do
            if effect.type == "create-entity" and effect.entity_name == "nuke-explosion" then effect.entity_name = "emp-nuke-explosion" end
            if effect.type == "nested-result" and effect.action and effect.action.action_delivery and effect.action.action_delivery.projectile == "nuke-shockwave" then effect.action.action_delivery.projectile = "emp-shockwave" end
        end
    end
    data:extend({emp_rocket})
end

local tungsten_explosion = table.deepcopy(data.raw["explosion"]["uranium-cannon-shell-explosion"])
tungsten_explosion.name = "tungsten-explosion"
apply_tint(tungsten_explosion, {r = 0.5, g = 0.45, b = 0.4, a = 1})
data:extend({tungsten_explosion})

if data.raw["trivial-smoke"]["poison-capsule-smoke"] then
    local plague_smoke = table.deepcopy(data.raw["trivial-smoke"]["poison-capsule-smoke"])
    plague_smoke.name = "plague-smoke"
    plague_smoke.color = {r = 0.8, g = 1.0, b = 0.1, a = 0.7}
    data:extend({plague_smoke})
end

if data.raw["smoke-with-trigger"]["poison-cloud"] then
    local plague_cloud = table.deepcopy(data.raw["smoke-with-trigger"]["poison-cloud"])
    plague_cloud.name = "plague-cloud"
    if plague_cloud.created_smoke then plague_cloud.created_smoke.smoke_name = "plague-smoke" end
    apply_tint(plague_cloud, {r = 0.8, g = 1.0, b = 0.1, a = 0.8}) 
    data:extend({plague_cloud})
    
    local plague_burst = table.deepcopy(data.raw["smoke-with-trigger"]["poison-cloud"])
    plague_burst.name = "plague-burst-cloud"
    if plague_burst.created_smoke then plague_burst.created_smoke.smoke_name = "plague-smoke" end
    apply_tint(plague_burst, {r = 0.8, g = 1.0, b = 0.1, a = 0.8}) 
    data:extend({plague_burst})
end

if data.raw["corpse"]["huge-scorchmark"] then
    local plague_scorch = table.deepcopy(data.raw["corpse"]["huge-scorchmark"])
    plague_scorch.name = "plague-scorchmark"
    apply_tint(plague_scorch, {r = 0.6, g = 0.8, b = 0.1, a = 0.8})
    data:extend({plague_scorch})
end

data:extend({
    {
        type = "explosion",
        name = "custom-ion-explosion",
        flags = {"not-on-map"},
        animations = {{ filename = "__orbital-strikes__/graphics/entity/explosion.png", priority = "extra-high", width = 192, height = 192, frame_count = 25, line_length = 5, animation_speed = 0.5, blend_mode = "additive", scale = 3 }},
        light = {intensity = 2, size = 50, color = {r=0.2, g=0.5, b=1.0}},
        sound = make_custom_sound("mushroom-nuke.ogg") 
    },
    {
        type = "explosion",
        name = "custom-ion-beam-visual",
        flags = {"not-on-map"},
        animations = {{ filename = "__orbital-strikes__/graphics/entity/IonBeam.png", priority = "extra-high", width = 110, height = 1871, frame_count = 1, repeat_count = 60, animation_speed = 1, blend_mode = "additive", scale = 2, shift = {0, -58.5} }},
        light = {intensity = 3, size = 30, color = {r=0.2, g=0.5, b=1.0}}
    }
})

-- ==========================================
-- 4. RECIPES
-- ==========================================

data:extend({
    
    -- ==========================================
    -- ORBITAL WEAPONS BAY RECIPE
    -- ==========================================
    {
        type = "recipe", 
        name = "orbital-weapons-bay", 
        energy_required = 30, 
        enabled = false, 
        ingredients = {
            {type = "item", name = "steel-plate", amount = 250}, 
            {type = "item", name = "concrete", amount = 250},
            {type = "item", name = "pipe", amount = 25},
            {type = "item", name = "processing-unit", amount = 50},
            {type = "item", name = "electric-engine-unit", amount = 50}
        }, 
        results = {
            {type = "item", name = "orbital-weapons-bay", amount = 1}
        }
    },
    
    -- ==========================================
    -- PAYLOAD RECIPES
    -- ==========================================
    {
        type = "recipe", 
        name = "chemical-payload", 
        energy_required = 30, 
        enabled = false, 
        ingredients = {
            {type = "item", name = "poison-capsule", amount = 42}, 
            {type = "item", name = "processing-unit", amount = 20}, 
            {type = "item", name = "low-density-structure", amount = 6}
        }, 
        results = {
            {type = "item", name = "chemical-payload", amount = 1}
        }
    },
    {
        type = "recipe", 
        name = "plague-payload", 
        energy_required = 45, 
        enabled = false, 
        ingredients = {
            {type = "item", name = "biter-egg", amount = 42}, 
            {type = "item", name = "processing-unit", amount = 20}, 
            {type = "item", name = "low-density-structure", amount = 6}
        }, 
        results = {
            {type = "item", name = "plague-payload", amount = 1}
        }
    },
    {
        type = "recipe", 
        name = "cluster-munition-payload", 
        energy_required = 40, 
        enabled = false, 
        ingredients = {
            {type = "item", name = "cluster-grenade", amount = 24}, 
            {type = "item", name = "processing-unit", amount = 20}, 
            {type = "item", name = "low-density-structure", amount = 12}
        }, 
        results = {
            {type = "item", name = "cluster-munition-payload", amount = 1}
        }
    },
    {
        type = "recipe", 
        name = "emp-payload", 
        energy_required = 45, 
        enabled = false, 
        ingredients = {
            {type = "item", name = "atomic-bomb", amount = 1}, 
            {type = "item", name = "supercapacitor", amount = 42}, 
            {type = "item", name = "processing-unit", amount = 20}, 
            {type = "item", name = "low-density-structure", amount = 12}
        }, 
        results = {
            {type = "item", name = "emp-payload", amount = 1}
        }
    },
    {
        type = "recipe", 
        name = "tungsten-payload", 
        energy_required = 20, 
        enabled = false, 
        ingredients = {
            {type = "item", name = "tungsten-plate", amount = 42}, 
            {type = "item", name = "processing-unit", amount = 24}, 
            {type = "item", name = "low-density-structure", amount = 12}
        }, 
        results = {
            {type = "item", name = "tungsten-payload", amount = 1}
        }
    },
    {
        type = "recipe", 
        name = "nuclear-payload", 
        energy_required = 60, 
        enabled = false, 
        ingredients = {
            {type = "item", name = "atomic-bomb", amount = 1}, 
            {type = "item", name = "processing-unit", amount = 32}, 
            {type = "item", name = "low-density-structure", amount = 12}
        }, 
        results = {
            {type = "item", name = "nuclear-payload", amount = 1}
        }
    },
    {
        type = "recipe", 
        name = "mirv-payload", 
        energy_required = 120, 
        enabled = false, 
        ingredients = {
            {type = "item", name = "atomic-bomb", amount = 10}, 
            {type = "item", name = "processing-unit", amount = 60}, 
            {type = "item", name = "low-density-structure", amount = 12}
        }, 
        results = {
            {type = "item", name = "mirv-payload", amount = 1}
        }
    },
    {
        type = "recipe", 
        name = "orbital-laser-payload", 
        energy_required = 60, 
        enabled = false, 
        ingredients = {
            {type = "item", name = "supercapacitor", amount = 100}, 
            {type = "item", name = "quantum-processor", amount = 50}, 
            {type = "item", name = "low-density-structure", amount = 12}, 
            {type = "item", name = "d-t-fuel-cell", amount = 5}
        }, 
        results = {
            {type = "item", name = "orbital-laser-payload", amount = 1}
        }
    },

    -- ==========================================
    -- REMOTE RECIPES
    -- ==========================================
    {
        type = "recipe", 
        name = "nuclear-remote", 
        energy_required = 5, 
        enabled = false, 
        ingredients = {
            {type = "item", name = "processing-unit", amount = 10}, 
            {type = "item", name = "radar", amount = 1}
        }, 
        results = {
            {type = "item", name = "nuclear-remote", amount = 1}
        }
    },
    {
        type = "recipe", 
        name = "cluster-munition-remote", 
        energy_required = 5, 
        enabled = false, 
        ingredients = {
            {type = "item", name = "processing-unit", amount = 10}, 
            {type = "item", name = "radar", amount = 1}
        }, 
        results = {
            {type = "item", name = "cluster-munition-remote", amount = 1}
        }
    },
    {
        type = "recipe", 
        name = "chemical-remote", 
        energy_required = 5, 
        enabled = false, 
        ingredients = {
            {type = "item", name = "processing-unit", amount = 10}, 
            {type = "item", name = "radar", amount = 1}
        }, 
        results = {
            {type = "item", name = "chemical-remote", amount = 1}
        }
    },
    {
        type = "recipe", 
        name = "emp-remote", 
        energy_required = 5, 
        enabled = false, 
        ingredients = {
            {type = "item", name = "processing-unit", amount = 10}, 
            {type = "item", name = "radar", amount = 1}
        }, 
        results = {
            {type = "item", name = "emp-remote", amount = 1}
        }
    },
    {
        type = "recipe", 
        name = "tungsten-remote", 
        energy_required = 5, 
        enabled = false, 
        ingredients = {
            {type = "item", name = "processing-unit", amount = 10}, 
            {type = "item", name = "radar", amount = 1}
        }, 
        results = {
            {type = "item", name = "tungsten-remote", amount = 1}
        }
    },
    {
        type = "recipe", 
        name = "mirv-remote", 
        energy_required = 5, 
        enabled = false, 
        ingredients = {
            {type = "item", name = "processing-unit", amount = 10}, 
            {type = "item", name = "radar", amount = 1}
        }, 
        results = {
            {type = "item", name = "mirv-remote", amount = 1}
        }
    },
    {
        type = "recipe", 
        name = "plague-remote", 
        energy_required = 5, 
        enabled = false, 
        ingredients = {
            {type = "item", name = "processing-unit", amount = 10}, 
            {type = "item", name = "radar", amount = 1}
        }, 
        results = {
            {type = "item", name = "plague-remote", amount = 1}
        }
    },
    {
        type = "recipe", 
        name = "orbital-laser-remote", 
        energy_required = 5, 
        enabled = false, 
        ingredients = {
            {type = "item", name = "quantum-processor", amount = 10}, 
            {type = "item", name = "radar", amount = 1}
        }, 
        results = {
            {type = "item", name = "orbital-laser-remote", amount = 1}
        }
    }
})

-- ==========================================
-- 5. TECHNOLOGY TREE
-- ==========================================

data:extend({
    {
        type = "technology", 
        name = "ballistic-missile-platform", 
        icon = "__orbital-strikes__/graphics/entity/orbital-weapons-bay.png", 
        icon_size = IMAGE_SIZE, 
        icon_mipmaps = 1,
        prerequisites = {"military-3", "rocketry"},
        effects = {
            {type = "unlock-recipe", recipe = "orbital-weapons-bay"}
        },
        unit = {
            count = 500, 
            time = 45, 
            ingredients = {
                {"automation-science-pack", 1}, 
                {"logistic-science-pack", 1}, 
                {"military-science-pack", 1}, 
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1}
            }
        }
    },
    {
        type = "technology", 
        name = "tech-chemical-missile", 
        icon = "__orbital-strikes__/graphics/technology/chemical-missile.png", 
        icon_size = IMAGE_SIZE, 
        icon_mipmaps = 1,
        prerequisites = {"ballistic-missile-platform", "military-3", "rocketry"},
        effects = {
            {type = "unlock-recipe", recipe = "chemical-payload"}, 
            {type = "unlock-recipe", recipe = "chemical-remote"}
        },
        unit = {
            count = 1000, 
            time = 60, 
            ingredients = {
                {"automation-science-pack", 1}, 
                {"logistic-science-pack", 1}, 
                {"military-science-pack", 1}, 
                {"chemical-science-pack", 1},
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1}
            }
        }
    },
    {
        type = "technology", 
        name = "tech-plague-missile", 
        icon = "__orbital-strikes__/graphics/technology/plague-missile.png", 
        icon_size = IMAGE_SIZE, 
        icon_mipmaps = 1,
        prerequisites = {"ballistic-missile-platform", "military-4", "agricultural-science-pack"},
        effects = {
            {type = "unlock-recipe", recipe = "plague-payload"}, 
            {type = "unlock-recipe", recipe = "plague-remote"}
        },
        unit = {
            count = 2500, 
            time = 60, 
            ingredients = {
                {"automation-science-pack", 1}, 
                {"logistic-science-pack", 1}, 
                {"military-science-pack", 1}, 
                {"chemical-science-pack", 1}, 
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1},
                {"agricultural-science-pack", 1}
            }
        }
    },
    {
        type = "technology", 
        name = "tech-cluster-munitions", 
        icon = "__orbital-strikes__/graphics/technology/cluster-munition.png", 
        icon_size = IMAGE_SIZE, 
        icon_mipmaps = 1,
        prerequisites = {"ballistic-missile-platform", "military-4"},
        effects = {
            {type = "unlock-recipe", recipe = "cluster-munition-payload"}, 
            {type = "unlock-recipe", recipe = "cluster-munition-remote"}
        },
        unit = {
            count = 2500, 
            time = 60, 
            ingredients = {
                {"automation-science-pack", 1}, 
                {"logistic-science-pack", 1}, 
                {"military-science-pack", 1}, 
                {"chemical-science-pack", 1}, 
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1}
            }
        }
    },
    {
        type = "technology", 
        name = "tech-emp-missile", 
        icon = "__orbital-strikes__/graphics/technology/emp-missile.png", 
        icon_size = IMAGE_SIZE, 
        icon_mipmaps = 1,
        prerequisites = {"ballistic-missile-platform", "military-4", "electromagnetic-science-pack", "atomic-bomb-tech"},
        effects = {
            {type = "unlock-recipe", recipe = "emp-payload"}, 
            {type = "unlock-recipe", recipe = "emp-remote"}
        },
        unit = {
            count = 5000, 
            time = 60, 
            ingredients = {
                {"automation-science-pack", 1}, 
                {"logistic-science-pack", 1}, 
                {"military-science-pack", 1}, 
                {"chemical-science-pack", 1}, 
                {"production-science-pack", 1},
                {"utility-science-pack", 1},
                {"space-science-pack", 1},
                {"electromagnetic-science-pack", 1}
            }
        }
    },
    {
        type = "technology", 
        name = "tech-nuclear-missile", 
        icon = "__orbital-strikes__/graphics/technology/nuclear-missile.png", 
        icon_size = IMAGE_SIZE, 
        icon_mipmaps = 1,
        prerequisites = {"ballistic-missile-platform", "military-4"},
        effects = {
            {type = "unlock-recipe", recipe = "nuclear-payload"}, 
            {type = "unlock-recipe", recipe = "nuclear-remote"}
        },
        unit = {
            count = 5000, 
            time = 60, 
            ingredients = {
                {"automation-science-pack", 1}, 
                {"logistic-science-pack", 1}, 
                {"military-science-pack", 1}, 
                {"chemical-science-pack", 1}, 
                {"production-science-pack", 1}, 
                {"utility-science-pack", 1},
                {"space-science-pack", 1}
            }
        }
    },
    {
        type = "technology", 
        name = "tech-tungsten-rod", 
        icon = "__orbital-strikes__/graphics/technology/tungsten-rod.png", 
        icon_size = IMAGE_SIZE, 
        icon_mipmaps = 1,
        prerequisites = {"ballistic-missile-platform", "military-4", "tungsten-carbide"},
        effects = {
            {type = "unlock-recipe", recipe = "tungsten-payload"}, 
            {type = "unlock-recipe", recipe = "tungsten-remote"}
        },
        unit = {
            count = 5000, 
            time = 60, 
            ingredients = {
                {"automation-science-pack", 1}, 
                {"logistic-science-pack", 1}, 
                {"military-science-pack", 1}, 
                {"chemical-science-pack", 1}, 
                {"production-science-pack", 1},
                {"utility-science-pack", 1}, 
                {"space-science-pack", 1},
                {"metallurgic-science-pack", 1}
            }
        }
    },
    {
        type = "technology", 
        name = "tech-mirv", 
        icon = "__orbital-strikes__/graphics/technology/MIRV.png", 
        icon_size = IMAGE_SIZE, 
        icon_mipmaps = 1,
        prerequisites = {"ballistic-missile-platform", "military-4", "tech-nuclear-missile"},
        effects = {
            {type = "unlock-recipe", recipe = "mirv-payload"}, 
            {type = "unlock-recipe", recipe = "mirv-remote"}
        },
        unit = {
            count = 7500, 
            time = 60, 
            ingredients = {
                {"automation-science-pack", 1}, 
                {"logistic-science-pack", 1}, 
                {"military-science-pack", 1}, 
                {"chemical-science-pack", 1}, 
                {"production-science-pack", 1}, 
                {"utility-science-pack", 1}, 
                {"space-science-pack", 1}
            }
        }
    },
    {
        type = "technology", 
        name = "tech-orbital-laser", 
        icon = "__orbital-strikes__/graphics/technology/orbital-laser-payload.png", 
        icon_size = IMAGE_SIZE, 
        icon_mipmaps = 1,
        prerequisites = {"tech-emp-missile", "quantum-processor", "fusion-reactor"},
        effects = {
            {type = "unlock-recipe", recipe = "orbital-laser-payload"}, 
            {type = "unlock-recipe", recipe = "orbital-laser-remote"}
        },
        unit = {
            count = 10000, 
            time = 60, 
            ingredients = {
                {"automation-science-pack", 1}, 
                {"logistic-science-pack", 1}, 
                {"military-science-pack", 1}, 
                {"chemical-science-pack", 1}, 
                {"production-science-pack", 1}, 
                {"utility-science-pack", 1}, 
                {"space-science-pack", 1},
                {"metallurgic-science-pack", 1}, 
                {"electromagnetic-science-pack", 1}, 
                {"agricultural-science-pack", 1}, 
                {"cryogenic-science-pack", 1}
            }
        }
    }
})

-- A. The Heavy Launch Smoke
local launch_smoke = table.deepcopy(data.raw["trivial-smoke"]["fire-smoke"])
launch_smoke.name = "orbital-launch-smoke"
launch_smoke.color = {r = 0.9, g = 0.9, b = 0.9, a = 0.8} -- Thick, bright white/grey exhaust
launch_smoke.start_scale = 0.8
launch_smoke.end_scale = 2.0
launch_smoke.duration = 180 -- Lingers in the air for 3 seconds

-- B. The Blast-Off Missile
local blast_missile = table.deepcopy(data.raw["projectile"]["atomic-rocket"])
blast_missile.name = "orbital-blast-off-missile"
blast_missile.acceleration = 0.05 -- This makes it speed up exponentially as it flies!
blast_missile.action = nil -- IMPORTANT: Removes the nuclear explosion when it lands!
blast_missile.final_action = nil 

-- Attach our massive smoke trail to the missile
blast_missile.smoke = {
  {
    name = "orbital-launch-smoke",
    deviation = {0.25, 0.25},
    frequency = 2, -- Spawns a LOT of smoke to simulate heavy thrust
    position = {0, 1}, -- Spawns at the tail of the missile
    starting_frame = 0,
    starting_frame_deviation = 5
  }
}

data:extend({launch_smoke, blast_missile})

-- ==========================================
-- 6. MOD COMPATIBILITY
-- ==========================================

if mods["advanced-agriculture"] then
    local plague_recipe = data.raw.recipe["plague-payload"]
    
    if plague_recipe then
        for i = #plague_recipe.ingredients, 1, -1 do
            local ingredient = plague_recipe.ingredients[i]
            local ingredient_name = ingredient.name or ingredient[1]
            if ingredient_name == "biter-egg" then
                table.remove(plague_recipe.ingredients, i)
            end
        end
        table.insert(plague_recipe.ingredients, {type = "item", name = "biomass-container", amount = 42})
    end
end