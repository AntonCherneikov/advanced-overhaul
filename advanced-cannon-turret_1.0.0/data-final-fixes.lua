
local function strip_friendly_fire_recursive(node)
    if type(node) ~= "table" then return end
    
    if node.type == "area" then
        node.force = "not-friend"
        node.force_condition = "not-friend"
    end
    
    for k, v in pairs(node) do
        if type(v) == "table" then
            strip_friendly_fire_recursive(v)
        end
    end
end

local function remove_friendly_fire(projectile_name)
    local proj = data.raw["projectile"][projectile_name]
    if not proj then return end

    proj.force_condition = "not-friend"

    if proj.action then
        strip_friendly_fire_recursive(proj.action)
    end
    
    if proj.final_action then
        strip_friendly_fire_recursive(proj.final_action)
    end
end

remove_friendly_fire("cannon-projectile")
remove_friendly_fire("explosive-cannon-projectile")
remove_friendly_fire("uranium-cannon-projectile")
remove_friendly_fire("explosive-uranium-cannon-projectile")

