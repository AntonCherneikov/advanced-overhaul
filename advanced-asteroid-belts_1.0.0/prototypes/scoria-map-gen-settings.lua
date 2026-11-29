-- scoria-map-gen-settings.lua
local scoria_map_gen = function()
  return {
    width = 32 * 96, 
    height = 32 * 96,
    terrain_segmentation = 1,
    water = "none",
    
    property_expression_names = {
      elevation = "scoria_elevation"
    },
    
    autoplace_controls = {
      ["regolith"] = { 
        frequency = 2,
        size = 2,
        richness = 2
      },
      ["scoria-ice"] = { 
        frequency = 2,
        size = 2,
        richness = 2
      }, 
    },
    
    autoplace_settings = {
      ["tile"] = {
        treat_missing_as_default = false,
        settings = {
          ["scoria-dust-flat"] = {},
          ["scoria-dust-patchy"] = {},
          ["scoria-dust-lumpy"] = {},
          ["scoria-dust-crests"] = {},
          ["scoria-void"] = {}
        } 
      },
      ["decorative"] = {
        treat_missing_as_default = false,
        settings = {
          ["scoria-tiny-rock"] = {},
          ["scoria-small-rock"] = {},
          ["scoria-medium-rock"] = {},
          ["scoria-crater"] = {},
          ["scoria-crater-huge"] = {}
        }
      },
      ["entity"] = {
        treat_missing_as_default = false,
        settings = {
          ["scoria-big-rock"] = {},
          ["scoria-huge-rock"] = {},
          ["regolith"] = {},
          ["scoria-ice"] = {} 
        }
      }
    }
  }
end

return scoria_map_gen