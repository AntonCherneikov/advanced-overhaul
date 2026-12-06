local function get_base_ingredients(is_light)
  if is_light then
    return {
      {type = "item", name = "steel-plate", amount = 2},
      {type = "item", name = "explosives", amount = 1},
      {type = "item", name = "solid-fuel", amount = 1}
    }
  end
  return {
    {type = "item", name = "steel-plate", amount = 4},
    {type = "item", name = "explosives", amount = 4},
    {type = "item", name = "solid-fuel", amount = 1}
  }
end

local custom_shells = {
  -- Workhorse barrage shells (cheap, fast-crafting, ubiquitous)
  {name = "cluster",  light = true, extra = {type = "item",  name = "cluster-grenade",  amount = 1},  energy = 5},
  {name = "chemical", light = true, extra = {type = "item",  name = "poison-capsule",   amount = 2},  energy = 5},
  {name = "napalm",   light = true, extra = {type = "fluid", name = "light-oil",        amount = 25}, energy = 5, category = "crafting-with-fluid"},

  -- Heavy / strategic warheads
  {name = "tungsten", extra = {type = "item", name = "tungsten-carbide", amount = 10}, energy = 10},
  {name = "emp",      extra = {type = "item", name = "supercapacitor",   amount = 5},  energy = 10},
  {name = "plague",   extra = {type = "item", name = "biter-egg",        amount = 5},  energy = 10},
  {name = "nuclear",  extra = {type = "item", name = "uranium-235",      amount = 15}, energy = 20}
}

local recipe_prototypes = {}

for _, shell in ipairs(custom_shells) do
  local shell_ingredients = get_base_ingredients(shell.light)
  table.insert(shell_ingredients, shell.extra)

  local new_recipe = {
    type = "recipe",
    name = shell.name .. "-artillery-shell",
    energy_required = shell.energy,
    enabled = false,
    ingredients = shell_ingredients,
    results = {{type = "item", name = shell.name .. "-artillery-shell", amount = 1}}
  }

  if shell.category then
    new_recipe.categories = {shell.category}
  end

  table.insert(recipe_prototypes, new_recipe)
end

data:extend(recipe_prototypes)