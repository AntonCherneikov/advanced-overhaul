-- prototypes/sound.lua

data:extend({
  -- ==========================================
  -- SCORIA CUSTOM TRACKS
  -- ==========================================
  {
    type = "ambient-sound",
    name = "scoria-ambient-1",
    track_type = "main-track",
    sound = {
      filename = "__advanced-asteroid-belts__/sound/ambient/scoria-ARC-ambient-1.ogg",
      volume = 0.8
    },
    planets = {"scoria"},
    weight = 100
  },
  {
    type = "ambient-sound",
    name = "scoria-ambient-2",
    track_type = "main-track",
    sound = {
      filename = "__advanced-asteroid-belts__/sound/ambient/scoria-boreal-ambient-2.ogg",
      volume = 0.8
    },
    planets = {"scoria"},
    weight = 100
  },
  {
    type = "ambient-sound",
    name = "scoria-ambient-3",
    track_type = "main-track",
    sound = {
      filename = "__advanced-asteroid-belts__/sound/ambient/scoria-convergence-ambient-3.ogg",
      volume = 0.8
    },
    planets = {"scoria"},
    weight = 100
  },
  {
    type = "ambient-sound",
    name = "scoria-ambient-4",
    track_type = "main-track",
    sound = {
      filename = "__advanced-asteroid-belts__/sound/ambient/scoria-exodus-ambient-4.ogg",
      volume = 0.8
    },
    planets = {"scoria"},
    weight = 100
  },

  -- ==========================================
  -- TERMINUS CUSTOM TRACKS
  -- ==========================================
  {
    type = "ambient-sound",
    name = "terminus-ambient-1",
    track_type = "main-track",
    sound = {
      filename = "__advanced-asteroid-belts__/sound/ambient/terminus-galactic-ambient.ogg",
      volume = 0.8
    },
    planets = {"terminus"},
    weight = 100
  },
  {
    type = "ambient-sound",
    name = "terminus-ambient-2",
    track_type = "main-track",
    sound = {
      filename = "__advanced-asteroid-belts__/sound/ambient/terminus-outpost-theta-ambient.ogg",
      volume = 0.8
    },
    planets = {"terminus"},
    weight = 100
  },
  {
    type = "ambient-sound",
    name = "terminus-ambient-3",
    track_type = "main-track",
    sound = {
      filename = "__advanced-asteroid-belts__/sound/ambient/terminus-voyager-ambient.ogg",
      volume = 0.8
    },
    planets = {"terminus"},
    weight = 100
  },

  -- ==========================================
  -- SHARED VANILLA TRACKS (SCORIA & TERMINUS)
  -- ==========================================
  {
    type = "ambient-sound",
    name = "scoria-world-ambience-1",
    track_type = "main-track",
    sound = {
      filename = "__base__/sound/ambient/world-ambience-1.ogg",
      volume = 0.8
    },
    planets = {"scoria", "terminus"},
    weight = 100
  },
  {
    type = "ambient-sound",
    name = "scoria-world-ambience-2",
    track_type = "main-track",
    sound = {
      filename = "__base__/sound/ambient/world-ambience-2.ogg",
      volume = 0.8
    },
    planets = {"scoria", "terminus"},
    weight = 100
  },
  {
    type = "ambient-sound",
    name = "scoria-interlude-1",
    track_type = "main-track",
    sound = {
      filename = "__space-age__/sound/ambient/space/interlude-1/interlude-1-a-1.ogg",
      volume = 0.8
    },
    planets = {"scoria", "terminus"},
    weight = 100
  }
})

data:extend({
  {
    type = "sound",
    name = "meteor-concrete-impact",
    category = "explosion",
    audible_distance_modifier = 4.0,
    variations = {
      { filename = "__base__/sound/explosions/large-concrete-explosion-1.ogg", volume = 0.9 },
      { filename = "__base__/sound/explosions/large-concrete-explosion-2.ogg", volume = 0.9 },
      { filename = "__base__/sound/explosions/large-concrete-explosion-3.ogg", volume = 0.9 }
    }
  }
})

data:extend({
  {
    type = "sound",
    name = "meteor-storm-warning-voice",
    category = "alert",
    variations = {
      { filename = "__advanced-asteroid-belts__/sound/meteor-storm-warning.ogg", volume = 1.0 }
    }
  },
  {
    type = "sound",
    name = "drone-alarm-siren",
    category = "alert",
    variations = {
      { filename = "__advanced-asteroid-belts__/sound/drone-alarm.ogg", volume = 0.85 }
    }
  }
})