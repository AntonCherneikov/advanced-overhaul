data:extend({
  {
    type = "energy-shield-equipment",
    name = "personal-ablative-armor",
    sprite = {
      filename = "__advanced-metallurgy__/graphics/icons/personal-ablative-armor.png",
      width = 512,
      height = 512,
      priority = "extra-high",
      scale = 0.125
    },
    shape = {
      width = 2,
      height = 2,
      type = "full"
    },
    max_shield_value = 1000, 
    energy_source = {
      type = "electric",
      buffer_capacity = "10J",
      input_flow_limit = "0W",
      usage_priority = "primary-input"
    },
    energy_per_shield = "10J",
    categories = {"armor"}
  }
})