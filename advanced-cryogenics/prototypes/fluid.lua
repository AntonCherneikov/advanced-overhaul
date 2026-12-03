data:extend({
  -- Row 1: Cryogenic & Chemical Fluids
  {
    type = "item-subgroup",
    name = "cryogenic-fluids",
    group = "fluids",
    order = "f[cryogenic-fluids]"
  },
  -- Row 2: Molten Salts & High-Temp Metallurgy (Optional separate row!)
  {
    type = "item-subgroup",
    name = "molten-salt-fluids",
    group = "fluids",
    order = "g[molten-salt-fluids]"
  }
})

data:extend({
  -- =========================================================================
  -- ROW 1: CRYOGENIC, OSTWALD, HALIDE & HYDROTHERMAL FLUIDS
  -- =========================================================================
  {
    type = "fluid",
    name = "heavy-water",
    icon = "__advanced-cryogenics__/graphics/icons/heavy-water.png",
    icon_size = 256,
    default_temperature = 15,
    base_color = {r = 0.0, g = 0.2, b = 0.6},
    flow_color = {r = 0.0, g = 0.2, b = 0.6},
    subgroup = "cryogenic-fluids",
    order = "a[cryo]-a[heavy-water]",
    auto_barrel = false
  },
  {
    type = "fluid",
    name = "deuterium-gas",
    icon = "__advanced-cryogenics__/graphics/icons/deuterium-gas.png",
    icon_size = 256,
    default_temperature = 25,
    base_color = {r = 0.8, g = 0.2, b = 0.8},
    flow_color = {r = 0.8, g = 0.2, b = 0.8},
    subgroup = "cryogenic-fluids",
    order = "a[cryo]-b[deuterium-gas]",
    auto_barrel = false
  },
  {
    type = "fluid",
    name = "liquid-nitrogen",
    icon = "__advanced-cryogenics__/graphics/icons/liquid-nitrogen.png",
    icon_size = 256,
    default_temperature = -196,
    max_temperature = -196,
    gas_temperature = -196,
    base_color = {r = 0.75, g = 0.85, b = 0.95},
    flow_color = {r = 0.85, g = 0.92, b = 1.0},
    subgroup = "cryogenic-fluids",
    order = "a[cryo]-c[liquid-nitrogen]",
    auto_barrel = false
  },
  {
    type = "fluid",
    name = "nitric-oxide",
    icon = "__advanced-cryogenics__/graphics/icons/nitric-oxide.png",
    icon_size = 256,
    default_temperature = 25,
    gas_temperature = -151,
    max_temperature = 150,
    base_color = {r = 0.60, g = 0.45, b = 0.35},
    flow_color = {r = 0.75, g = 0.55, b = 0.45},
    subgroup = "cryogenic-fluids",
    order = "b[ostwald]-a[nitric-oxide]",
    auto_barrel = false
  },
  {
    type = "fluid",
    name = "nitric-acid",
    icon = "__advanced-cryogenics__/graphics/icons/nitric-acid.png",
    icon_size = 256,
    default_temperature = 15,
    max_temperature = 120,
    base_color = {r = 1.00, g = 0.80, b = 0.20},
    flow_color = {r = 1.00, g = 0.90, b = 0.35},
    subgroup = "cryogenic-fluids",
    order = "b[ostwald]-b[nitric-acid]",
    auto_barrel = false
  },
  {
    type = "fluid",
    name = "alkali-halide-fluid",
    icon = "__advanced-cryogenics__/graphics/icons/alkali-halide-fluid.png",
    icon_size = 256,
    default_temperature = 15,
    max_temperature = 100,
    base_color = {r = 0.50, g = 0.70, b = 0.80},
    flow_color = {r = 0.65, g = 0.85, b = 0.95},
    subgroup = "cryogenic-fluids",
    order = "c[halides]-a[alkali-halide-fluid]",
    auto_barrel = false
  },
  {
    type = "fluid",
    name = "hydrogen-chloride",
    icon = "__advanced-cryogenics__/graphics/icons/hydrogen-chloride.png",
    icon_size = 256,
    default_temperature = 15,
    gas_temperature = -85,
    max_temperature = 100,
    base_color = {r = 0.85, g = 0.90, b = 0.50},
    flow_color = {r = 0.95, g = 1.00, b = 0.65},
    subgroup = "cryogenic-fluids",
    order = "c[halides]-b[hydrogen-chloride]",
    auto_barrel = false
  },
  {
    type = "fluid",
    name = "chlorine-gas",
    icon = "__advanced-cryogenics__/graphics/icons/chlorine.png",
    icon_size = 256,
    default_temperature = 15,
    gas_temperature = -34,
    max_temperature = 100,
    base_color = {r = 0.75, g = 0.85, b = 0.20},
    flow_color = {r = 0.85, g = 0.95, b = 0.30},
    subgroup = "cryogenic-fluids",
    order = "c[halides]-c[chlorine-gas]",
    auto_barrel = false
  },
  {
    type = "fluid",
    name = "hydrothermal-slurry",
    icon = "__advanced-cryogenics__/graphics/icons/hydrothermal-slurry.png",
    icon_size = 256,
    default_temperature = 80,
    max_temperature = 120,
    base_color = {r = 0.15, g = 0.18, b = 0.15},
    flow_color = {r = 0.25, g = 0.30, b = 0.25},
    subgroup = "cryogenic-fluids",
    order = "d[hydrothermal]-a[hydrothermal-slurry]",
    auto_barrel = false
  },
  {
    type = "fluid",
    name = "thorium-nitrate-solution",
    icon = "__advanced-cryogenics__/graphics/icons/thorium-nitrate-solution.png",
    icon_size = 256,
    default_temperature = 25,
    max_temperature = 120,
    base_color = {r = 0.82, g = 0.32, b = 0.10},
    flow_color = {r = 0.95, g = 0.45, b = 0.18},
    subgroup = "cryogenic-fluids",
    order = "d[hydrothermal]-b[thorium-nitrate-solution]",
    auto_barrel = false
  },

  -- =========================================================================
  -- ROW 2: MOLTEN METALS & FLUORIDE SALTS (FLiTh -> FLiNaK -> FLiBe -> Depleted)
  -- (Change subgroup to "cryogenic-fluids" if you want all 15 on a single row)
  -- =========================================================================
  {
    type = "fluid",
    name = "molten-nickel",
    icon = "__advanced-cryogenics__/graphics/icons/molten-nickel.png",
    icon_size = 256,
    default_temperature = 1455,
    max_temperature = 2000,
    base_color = {r = 0.65, g = 0.75, b = 0.60},
    flow_color = {r = 0.80, g = 0.90, b = 0.70},
    subgroup = "molten-salt-fluids",
    order = "a[metals]-a[molten-nickel]",
    auto_barrel = false
  },
  {
    type = "fluid",
    name = "flith-salt",
    icon = "__advanced-cryogenics__/graphics/icons/flith-salt.png",
    icon_size = 256,
    default_temperature = 580,
    max_temperature = 1000,
    fuel_value = "5MJ",
    base_color = {r = 0.35, g = 0.72, b = 0.78},
    flow_color = {r = 0.50, g = 0.88, b = 0.92},
    subgroup = "molten-salt-fluids",
    order = "b[salts]-a[flith-salt]",
    auto_barrel = false
  },
  {
    type = "fluid",
    name = "flinak-salt",
    icon = "__advanced-cryogenics__/graphics/icons/flinak-salt.png",
    icon_size = 256,
    default_temperature = 500,
    max_temperature = 900,
    fuel_value = "10MJ",
    base_color = {r = 0.85, g = 0.65, b = 0.25},
    flow_color = {r = 0.95, g = 0.80, b = 0.40},
    subgroup = "molten-salt-fluids",
    order = "b[salts]-b[flinak-salt]",
    auto_barrel = false
  },
  {
    type = "fluid",
    name = "flibe-salt",
    icon = "__advanced-cryogenics__/graphics/icons/flibe-salt.png",
    icon_size = 256,
    default_temperature = 500,
    max_temperature = 900,
    fuel_value = "20MJ",
    base_color = {r = 0.08, g = 0.55, b = 0.36},
    flow_color = {r = 0.16, g = 0.72, b = 0.48},
    subgroup = "molten-salt-fluids",
    order = "b[salts]-c[flibe-salt]",
    auto_barrel = false
  },
  {
    type = "fluid",
    name = "depleted-molten-salt",
    icon = "__advanced-cryogenics__/graphics/icons/depleted-flinak-salt.png",
    icon_size = 256,
    default_temperature = 500,
    max_temperature = 900,
    base_color = {r = 0.08, g = 0.07, b = 0.08},
    flow_color = {r = 0.18, g = 0.16, b = 0.17},
    subgroup = "molten-salt-fluids",
    order = "b[salts]-d[depleted-molten-salt]",
    auto_barrel = false
  }
})