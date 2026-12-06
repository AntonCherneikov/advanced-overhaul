local vanilla_shell = data.raw["ammo"]["artillery-shell"]
local shell_weight = (vanilla_shell and vanilla_shell.weight) or (100 * kg)

local function make_artillery_shell(name, flight_speed, order_prefix, stack_size, projectile_name)
  return {
    type = "ammo",
    name = name .. "-artillery-shell",
    icon = "__advanced-artillery__/graphics/icons/" .. name .. "-artillery-shell-icon.png",
    icon_size = 256,
    pictures = {
      {
        filename = "__advanced-artillery__/graphics/icons/" .. name .. "-artillery-shell.png",
        size = 256,
        scale = 0.125
      }
    },
    ammo_category = "artillery-shell",
    ammo_type = {
      target_type = "position",
      action = {
        type = "direct",
        action_delivery = {
          type = "artillery",
          projectile = projectile_name or (name .. "-artillery-projectile"),
          starting_speed = flight_speed or 0.75,
          direction_deviation = 0,
          range_deviation = 0,
          source_effects = {
            {type = "create-explosion", entity_name = "artillery-cannon-muzzle-flash"}
          }
        }
      }
    },
    subgroup = "advanced-artillery-shells",
    order = order_prefix .. "[" .. name .. "]",
    weight = shell_weight,
    stack_size = stack_size or 1
  }
end

data:extend({
  make_artillery_shell("tungsten", 3,    "b", 1),
  make_artillery_shell("cluster",  0.75, "c", 5),
  make_artillery_shell("chemical", 0.75, "d", 5),
  make_artillery_shell("emp",      0.75, "e", 1),
  make_artillery_shell("plague",   0.75, "f", 1),
  make_artillery_shell("napalm",   0.75, "g", 5),
  make_artillery_shell("nuclear",  0.75, "h", 1, "tactical-nuclear-artillery-projectile")
})