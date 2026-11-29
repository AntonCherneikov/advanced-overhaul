-- ==========================================
--  KESSLER RING SPAWN LOGIC (NON-DESTRUCTIVE)
-- ==========================================

local ASTEROID_SPEED = 0.2 

local scrap_curve_to_fulgora = {
    {distance = 0.0, probability = 0.00, speed = ASTEROID_SPEED, angle = 0},
    {distance = 0.5, probability = 0.01, speed = ASTEROID_SPEED, angle = 0},
    {distance = 0.8, probability = 0.08, speed = ASTEROID_SPEED, angle = 0}, 
    {distance = 0.9, probability = 0.15, speed = ASTEROID_SPEED, angle = 0}, 
    {distance = 1.0, probability = 0.25, speed = ASTEROID_SPEED, angle = 0}  
}

local scrap_curve_from_fulgora = {
    {distance = 0.0, probability = 0.25, speed = ASTEROID_SPEED, angle = 0},
    {distance = 0.1, probability = 0.15, speed = ASTEROID_SPEED, angle = 0},
    {distance = 0.2, probability = 0.08, speed = ASTEROID_SPEED, angle = 0},            
    {distance = 0.5, probability = 0.01, speed = ASTEROID_SPEED, angle = 0},
    {distance = 1.0, probability = 0.00, speed = ASTEROID_SPEED, angle = 0}            
}

local routes = {
    ["fulgora-to-nauvian-ring"]  = scrap_curve_from_fulgora,
    ["fulgora-to-achaean-drift"] = scrap_curve_from_fulgora,
    ["fulgora-to-iliad-cluster"] = scrap_curve_from_fulgora
}

for route_name, scrap_curve in pairs(routes) do
    local connection = data.raw["space-connection"][route_name]
    
    if connection then
        log("SUCCESS: Adding Kessler Ring scrap to " .. route_name)
        
        connection.asteroid_spawn_definitions = connection.asteroid_spawn_definitions or {}
        
        table.insert(connection.asteroid_spawn_definitions, {
            type = "entity", 
            asteroid = "small-scrap-asteroid",
            spawn_points = scrap_curve
        })
    else
        log("WARNING: Kessler script couldn't find space-connection prototype: " .. route_name)
    end
end

local function get_icons(prototype)
	if prototype.icons then
		return table.deepcopy(prototype.icons)
	elseif prototype.icon then
		return {
			{
				icon = prototype.icon,
				icon_size = prototype.icon_size or 64,
				icon_mipmaps = prototype.icon_mipmaps,
			}
		}
	end
	return nil
end

local function incinerateRecipe(item)
	local newicons = get_icons(item)
	if newicons then
		data:extend({
			{
				type = "recipe",
				name = item.name .. "-plasma-incineration",
				localised_name = {"", {"item-name." .. item.name}, " incineration"},
				categories = { "plasma-incineration" },
				enabled = true,
				hidden_in_factoriopedia = true,
				hide_from_player_crafting = true,
				hide_from_signal_gui = true,
				energy_required = 0.5,
				ingredients = {
					{ type = "item", name = item.name, amount = 1 },
				},
				results = {},
				icons = newicons,
				auto_recycle = false,
			},
		})
	end
end

for _, item in pairs(data.raw.item) do
	incinerateRecipe(item)
end

local category_list = {
	"capsule",
	"ammo",
	"gun",
	"module",
	"armor",
	"mining-tool",
	"repair-tool",
	"tool",
	"blueprint-book",
	"blueprint",
	"rail-planner",
	"item-with-entity-data"
}

for _, c in pairs(category_list) do
	if data.raw[c] then
		for _, i in pairs(data.raw[c]) do
			incinerateRecipe(i)
		end
	end
end

local target_machines = {"electromagnetic-plant", "cryogenic-plant"}
local plasma_categories = {"default", "fusion-reactor", "fusion-generator"}

for _, machine_name in ipairs(target_machines) do
    local machine = data.raw["assembling-machine"][machine_name]
    if machine and machine.fluid_boxes then
        for _, fluidbox in ipairs(machine.fluid_boxes) do
            if type(fluidbox) == "table" and fluidbox.pipe_connections then
                for _, connection in ipairs(fluidbox.pipe_connections) do
                    connection.connection_category = plasma_categories
                end
            end
        end
    end
end

local cell_item = data.raw["item"]["fusion-power-cell"]
if cell_item then
    cell_item.auto_recycle = false
    cell_item.hidden = true
    cell_item.hidden_in_factoriopedia = true
    cell_item.fuel_value = nil
    cell_item.fuel_category = nil
    cell_item.burnt_result = nil
end

local base_recipe = data.raw["recipe"]["fusion-power-cell"]
if base_recipe then
    base_recipe.auto_recycle = false
    base_recipe.enabled = false
    base_recipe.hidden = true
    base_recipe.hidden_in_factoriopedia = true
end

local recycle_recipe = data.raw["recipe"]["fusion-power-cell-recycling"]
if recycle_recipe then
    recycle_recipe.enabled = false
    recycle_recipe.hidden = true
    recycle_recipe.hidden_in_factoriopedia = true
    recycle_recipe.hide_from_player_crafting = true
    recycle_recipe.hide_from_signal_gui = true
    recycle_recipe.results = {}
    recycle_recipe.ingredients = {}
end

local cell_item = data.raw["item"]["fusion-power-cell"]
if cell_item then
    cell_item.auto_recycle = false
    cell_item.hidden = true
    cell_item.hidden_in_factoriopedia = true
    cell_item.parameter = true
    cell_item.subgroup = "other"
    cell_item.fuel_value = nil
    cell_item.fuel_category = nil
    cell_item.burnt_result = nil
end

local techs_to_clean = {"fusion-reactor", "recycling"}
local recipes_to_strip = {
    ["fusion-power-cell"] = true,
    ["fusion-power-cell-recycling"] = true
}

for _, tech_name in ipairs(techs_to_clean) do
    local tech = data.raw["technology"][tech_name]
    if tech and tech.effects then
        for i = #tech.effects, 1, -1 do
            local effect = tech.effects[i]
            if effect.type == "unlock-recipe" and recipes_to_strip[effect.recipe] then
                table.remove(tech.effects, i)
            end
        end
    end
end