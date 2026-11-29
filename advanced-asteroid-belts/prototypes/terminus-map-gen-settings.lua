-- terminus-map-gen-settings.lua
local terminus_map_gen = function()
  return {
    width = 32 * 96, 
    height = 32 * 96,
    terrain_segmentation = 1,
    water = "none",
    
    property_expression_names = {
      elevation = "terminus_elevation"
    },
    
autoplace_controls = {
      -- ["regolith"] = { frequency = 2, size = 2, richness = 2 },
      ["terminus-ice"] = { frequency = 2, size = 2, richness = 2 },
      ["unbihexite-ore"] = { frequency = 1, size = 1, richness = 1 }
    },
    
    autoplace_settings = {
      ["tile"] = {
        treat_missing_as_default = false,
        settings = {
          ["terminus-dust-flat"] = {},
          ["terminus-dust-patchy"] = {},
          ["terminus-dust-lumpy"] = {},
          ["terminus-dust-crests"] = {},
          ["terminus-void"] = {}
        } 
      },
      ["decorative"] = {
        treat_missing_as_default = false,
        settings = {
          ["terminus-tiny-rock"] = {},
          ["terminus-small-rock"] = {},
          ["terminus-medium-rock"] = {},
          ["terminus-crater"] = {},
          ["terminus-crater-huge"] = {}
        }
      },
      ["entity"] = {
        treat_missing_as_default = false,
        settings = {
          ["terminus-big-rock"] = {},
          ["terminus-huge-rock"] = {},
          ["terminus-ice"] = {},
		  ["unbihexite-ore"] = {}		  
        }
      }
    }
  }
end

return terminus_map_gen