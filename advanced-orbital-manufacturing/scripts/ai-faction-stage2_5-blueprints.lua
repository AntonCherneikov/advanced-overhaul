-- scripts/ai-faction-stage2_5-blueprints.lua
-- Stage 2.5 Fusion Power, Silicon Carbide & Clathrate Plastics blueprint registry,
-- power-budget estimator, and cluster planners for aom_ai_faction.
-- NOTE: Filename uses an underscore (stage2_5) because Lua's require() treats '.' as a folder separator.

local B25 = {}

B25.TILE_SIZE = 16

-- Nominal capacity represented by one Fusion Cross (1 core @ 400 MW -> 8x 50 MW generators)
B25.CROSS_CAPACITY_MW      = 400
B25.MIN_CROSSES_PER_ISLAND = 1
B25.MAX_CROSSES_PER_ISLAND = 4

-- Approximate Stage-2 / 2.5 tile draw (MW) used to scale Fusion Crosses proportionally
B25.TILE_POWER_MW = {
  compute_array               = 180,
  dataset_array               = 180,
  ion_beam_gen                = 150,
  foundry_regolith_separation = 140,
  orbital_research            = 120,
  smelting_array              = 120,
  silicon_chip_manufactory    = 120,
  silicon_carbide_casting     = 100,
  silicon_casting             = 100,
  ion_implanted_silicon_chips = 80,
  volatile_fractionation      = 80,
  methane_to_plastic          = 80,
  hallucination_scrubbing     = 60,
  cybernetics_array           = 60,
  robotics_array              = 60,
  crushing_array              = 60,
  clathrate_crushing          = 60,
  drone_wing                  = 40,
  mining_array                = 30,
  water_extractor             = 20,
  radiator_manifold           = 20
}

-- Plasma tiles must NEVER touch ion-beam spire tiles on any cardinal edge
B25.PLASMA_TILE_KEYS = {
  fusion_reactor_core    = true,
  fusion_generator_array = true
}

B25.ION_BEAM_TILE_KEYS = {
  ion_beam_gen                = true,
  hallucination_scrubbing     = true,
  ion_implanted_silicon_chips = true
}

-- Tiles carrying water pipes on N/S edges that should not abut plasma, molten, or methane N/S edges
B25.NS_WATER_TILE_KEYS = {
  water_extractor          = true,
  compute_array            = true,
  dataset_array            = true,
  silicon_carbide_casting  = true,
  silicon_casting          = true,
  silicon_chip_manufactory = true
}

-- Molten regolith silicon-carbide-pipe tiles that MUST NEVER touch any water, steam, or methane tile
B25.MOLTEN_REGOLITH_TILE_KEYS = {
  smelting_array              = true,
  foundry_regolith_separation = true
}

-- Any tile that carries water on any edge (for strict molten-tile & ion-beam exclusion checks)
B25.WATER_CARRYING_TILE_KEYS = {
  water_extractor          = true,
  compute_array            = true,
  dataset_array            = true,
  silicon_chip_manufactory = true,
  methane_to_plastic       = true
}

-- Tiles carrying methane on N/S edges (must not abut plasma, molten, ion-beam, or N/S water)
B25.METHANE_TILE_KEYS = {
  volatile_fractionation = true,
  methane_to_plastic     = true
}

-- Tiles carrying steam on E/W edges (must not abut plasma, molten, ion-beam, He3, or E/W water)
B25.EW_STEAM_TILE_KEYS = {
  volatile_fractionation = true
}

-- Tiles carrying water on E/W edges
B25.EW_WATER_TILE_KEYS = {
  water_extractor    = true,
  methane_to_plastic = true
}

-- ===========================================================================
-- BLUEPRINT REGISTRY
-- ===========================================================================
B25.MODULES = {
  -- -------------------------------------------------------------------------
  -- FUSION POWER CLUSTER
  -- -------------------------------------------------------------------------
  fusion_reactor_core = {
    label = "Fusion Reactor Core",
    bp = "0eNq1mdlu2zAQRf+Fz1LAnZJ/pQgCxWZtAtZSLUUDw/9eOmnsFuaU5Mh58iacGV5dcYbjE3k9LnYYXTeTzYm4bd9NZPPtRCa375rj5buuaS3ZkKZvy8aV35fJ9V052mY79yM5F8R1O/uLbNj5uSC2m93s7Afi/cPbS7e0r3b0FxSfqMlty4PbH8phtNO0jLZcPGPcj71/LQc3WFKQoZ88qu8uKXh8WcknVZA3/85w9qR84J0b7fbjEsbPxV1A/rCAtEoKKK4Bh2MztU25W7ZziCxuS+GeHEBJBIqFUQqBomGUzkexOowyCFQVRlUIlAmjagRKh1GMIlgKYDEESwIsjmAJgIVwPAMczxCWZ4DlGcLzDPA8Q5ieAqZnCNdTwPUMYXsK2J4l+55Hdy5O81lQXjzZ9yyeF89ngXkl+57G85L5LDCvm+/D5TpEve6u/1Y4by///lIar7CDFX+A5PPHlx9Lc/Qp+Iu6fmx9xxBKS69IyxfaxyWS+vyZOn7fqnXtxd8h7voZGQpYPyzgfT8TCihovlqQM0Xqk2yqqPLif40dtPgq2icJsQoL7dNC5q8cVDG1rhkTV1EjlmviKppVWFDFKn/loIqp1c7oeJ9OEcvVURUlW4WFVJQ8f+WQijK1BhoVV1EilqviKqpVWFBFnb9yUMXkiiTjKq6tSNknbFk/LGLiEVvRfL0g7RXLbkuM/PpuSfEVaT2yW1LJT3h8nqFkPgu8b8lVMH5aUTqfBeaV/CzHTyuqymeBeSXXu/hpRVMEC9ieNUOwoMkUz2dBoyktECygVmiJYAH3USsEC5hOaY1gAdMpbRAsYDqlKwQLmE5phO+h6ZRB+B6aThmE76HplEH4HppOGYTvoR7JIHwP7V9GresydO5J2+iHBQydtJ8L4mbbevrtv5eC/LTje4n2JYnXSnJFORea0/P5N1LvLmE=",
    edges = {
      north = "fusion-plasma",
      south = "fusion-plasma",
      east  = "helium-3-gas",
      west  = "helium-3-gas"
    },
    power_buses = 1,
    attach_power_pole = true,
    can_flip_horizontal = false,
    can_flip_vertical   = false
  },

  fusion_generator_array = {
    label = "Fusion Generator Array",
    bp = "0eNql2N1uozAQBeB38TVU9ox/IK9SVSuauJW1iYmArFpFvHtpo1W0Wk87DHdJRL4jhpMR5Kqej5d4HlKe1O6q0r7Po9o9XtWYXnN3/Pwsd6eodqrrT3WX6pfLmPpcv8Ych27qBzVXKuVDfFM7Mz9VKuYpTSnekK8377/y5fQch+WA6i/2cuyGWI9Tt/+tKnXux+U7ff5MW5y6wQdXqfflVdD2wS0JhzTE/e0QA3P1nwwCGVgyCmTDku1q2bctS3YCmTdnL5B5cw4CmTfnZr3c8ObcVj/9OAop+t4TZKUYvTFG82LMphjfMs8GNsYwz+b+uz0fu/HU1YfLfirQIfy7a0qWFVhIWE5gAWF5gWUIKwgsTVjNauu22UpWK7CasgVaYAXCMgLLExYILEdYKLCI3oMVWETvwQksovfgBRbRewgCi+g9CHrfEL0Hdu/9j/sLtcAiriMagUVcRwSBRVxHRIFFXEe0qy1yf6ETWMT+Qi+wiP2FQWAR+wsbgUXsL2wFFtF7qwUW0XtrBBbRewsCi+i9RYFF9N4Kek/tL+sEt3kBv7k3tqUUvzFFs1LCppTCnXExpdmYwjuXlvk0FPQ3z+Al2WmBDCzZCGTDkmG1XHgGL8ookHlztgKZN2cnkHlz9uvlpjDnp0qlKZ4W5v6vVaX+xGH8OsB5aJ0FpwHQg57nD/5F9/c=",
    edges = {
      north = "fusion-plasma",
      south = "fusion-plasma"
    },
    power_buses = 0,
    attach_power_pole = true,
    can_flip_horizontal = false,
    can_flip_vertical   = true
  },

  he3_processing_array = {
    label = "Helium-3 Processing Array",
    bp = "0eNrlWdtuozAU/Bc/Q4VvJETaL1lVEUmcxFputaHaquLf95j0QluIjR2pK/UpCTrM2MP4eEye0a7oRKNk1aLNM5L7utJo8/sZaXmq8sJcq/JSoA3aq6f6JCq5j5sih+o+QrI6iL9og/v7CImqla0Ul5uHH0/bqit3QkFB9Aqi4fazPJ3jRgmtOyXiDjDUSdXwGTeyEShCTa0Bqq4MOcDHaXrHI/QE31YE33EgPkgl9pcSTProCyEJJORXCNkEH33jOxY5cOg23/+5Dozhaz8Bxa4M3T5czKZRuQcq+yjCBGoaKPOIIZlmWLkKy6zCroMkmBM2u5kEmHx22nqCDyfR3IK8ip5kAzos71bVxXYnzvmjrJWpVCI/bGV1UuIggQ1WcKs6AcUwEDPqDTqLQnZlTGOghCdQxLrbFbLMB67Xuu1DlxcwVKivalVC75gafmgroEtbASauFqJWC2Hq4SFq9RB+X/NKPHRCt0LF+zN8WvDooMDLPdujLOBGbQr1RZJLM37t0hF6q/hw9YX680MG7i9P1BiobHKVt8Y66NdwoTNbBwdfyrKpFYxD1aW5Je8epUb9vZnxCxsxO8XbeKFuu+uOx2FIg+emxHlvXcdct7GstFAwC4s0ZEbq1NUNxO6GlYcbiN0N68AlQj4aZIoiux2FU9ciiavs2Co7wR6yY6vsJDQzJAszA3EODYldE5/UkNg18YgNPLPGBhKYG8YUM7mBuAaHEdasuOsgFWbFzW6mgtsipEuiwwj9P4kONDA68PXS6EBdo8MIes5E1CM6jGFnTESXRIcx3k+IDtQ9OoylmYkO1DU68JXdDR7RYQw754bA6DCmmIkONLsdhVPXYq7Rgaf2s7VHdBjDzsjOnPuEw/Hfp0/Yz/+MBT42bnUG47ejcHNGaIxgCxMbcw4V9rcRzCdU2F9HsMwDlloTG08CpabWxMaxq7j2czonQSrMvkSjN1PBzeGcLUls9HNiK6VSZrM1++P35zce2h/I0vzGnXds+2Gf++zY9sM+Xy/Jb+Rn5Teeuec3Ys1vaWgPw1e3C5idbIWZ/fsfKhF6hAkOBTwlGWeEJ4TQlCR9/w9h3F2x",
    edges = {
      east = "helium-3-gas",
      west = "helium-3-gas"
    },
    power_buses = 1,
    attach_power_pole = true,
    can_flip_horizontal = true,
    can_flip_vertical   = true
  },

  -- -------------------------------------------------------------------------
  -- SILICON CARBIDE, CLATHRATE & PLASTICS PROCESSING CHAIN
  -- -------------------------------------------------------------------------
  crushing_array = {
    label = "Crushing Array Regolith",
    -- Bot-fed wildcard tile (no exterior fluid connections).
    bp = "0eNrdXNtuo0gQ/Zd+xqOupm9Ymi9ZjSLHIQlaGzxcoh1F/vdt7Izj2DDbfYCV4C1jQ9WpQ1Wf7mLK7+xx16SHMstrtn5n2bbIK7b+651V2Uu+2bWf5Zt9ytZsWzbVa1qyY8Sy/Cn9h63p+CNiaV5ndZaebzr949dD3uwf3ZVrim5vjtihqNz1Rd5adjZWNv6mIvbL/WWEcLafsjLdni+QEXN/Z4fWQJm+FLusfl2dLGX5C/v95cPPZuO+cRZYXpR7h/kY3SERgUj4ZEjiMCRkJ0MiA5HoyZCoQCRyMiQ6EMl0GWsCkUyXsTYMCZ8uY5MLksdm9/cqy6u0rLvx0NWq8k19RdQ+tfu1ikPG6da47LJNkG3uB1wgxinxAh5Dtq0fcAkZN17AFWRb+wHXkHHlBdxAtqUfcAsZj72AQ8VJfsUpoOIkr+IUUHGSX3EKqDi5V3EKqDi5X3EKqDi5V3GKz+LcuMve0tWhLN6yp7RcbV/Tqu7ywb+u511WP6uyTH82zo6nvXOWfNzz8Jzt3I1Ve2F1DuK8tf29543Y5Yovn15cnxXO+bxTtIhti/1hU27qwuFl308fNO3Gm7hL8Gx/KEoHoCz27T2b5i2r2PFHu8m+gHPfPTw2z88n/3XZpJ1MmEH88h5+Lcbvh9Isid9kCL8ndew6GHCQX7M0fmMaxK/u4VeA/KrF8RsP4lf28CtBfuPF8TtI36hH32JQ32hx+hYP0jfq0bcY1De+OH2LB+kb79E3CeobX5y+Sf8Th0n+0MdwC+4+K8sW7MlVhycBeaL7I8J/u/oUlcrxt3lJex/utSs+xcNdVZv8KfAJ/+H5dj5DiYQ7zV74/whXIYl03wjySFkNeTJIyhrIlQaCspAnhQSVQIkpZ5qYikPhxnMNF5IOAqRDQdJBiHSoGHLFgaAk4um+HecTlEIS86M7N8PE1FC4Zq7hGv9w7QLC9XkHaOxtR3Wkt8NJiHOyozrXPMi5Gtc5BTkX4zoXIc4vp+CRnAecJsz860sHnCb0AsL1+Q8fRk+znGgd4nzs5cQEOR95ObFBzkdeTpIQ5yMvJybglKDmX18m4JQgBzWYjIA8IacEEyAJcv4NJiORcGfbYDIKSSSkwWQ05AlpMBkDuQIaTMZCnpAGk0mgxJxrg8lyKNy5NpgsJB1Ig8lC0gE1mGwMuQIaTFYinqAGk1VIYs62wWQ1FO5ct3DWBLwtNfHtJm5Bb0utDX4bfc0Hdb+NtgnIL18avwkfwu9pw9lllTB+yS6OXzGIX9PDbwzyqxfHrxzEr+rhV4H8ysXxqwfxG/fwC+obLU7fkkH6Rj36loD6RovTt5M1nGDeI3DEQYXjdnkMD5I4bvoYDji2ifB5PwlZ9xv44woy7jnxxzVi3XPkjxvIuOfMH7eQdb+hP55Axj2n/gImRK+t+439BYyIXhv3nPsLmBG9tu43+EdQmXpO/hFBZUqec7lQmXrO/hFBZeo3/EcElann9B8RVKZ+439EXq8Cee/vQrTZPNabQRI8EAyfEgyFgbn9dYhxwYhAMHpKMHEgGDklGBkIZtIEVoFgJk1gHQaGj5bAbtea1Wm7k/38QZuIvbmN68mw0iJRUiguRKxdDR//BRUqdwU=",
    edges = {},
    power_buses = 1,
    attach_power_pole = true,
    can_flip_horizontal = true,
    can_flip_vertical   = true
  },

  clathrate_crushing = {
    label = "Crushing Array Clathrate",
    -- Bot-fed wildcard tile (no exterior fluid connections).
    bp = "0eNrlXO1uozoQfRf/JpXH+DPSPsnVqkpT2qKbQBZCtFWVd1+Ttmm3gb32AVYK91dSAnPOTMcz/jjJC7vbNNmuyos9W76wfF0WNVv+88Lq/LFYbdprxWqbsSVbV039lFXsmLC8uM9+siUdvycsK/b5Ps9eHzr98XxbNNs7f+eSkq8PJ2xX1v7+smgtexsLrW5Uwp79OyOEt32fV9n69QaZMP8+350MbFb7p2q1zxYnU3nxyN4/vf3RrDYe1t9VlNXWkz4mF1REJBU+HZU0jgrZ6ajISCp6OioqkoqcjoqOpDJh2ppIKhOmrY2jwidMW3emctds/l3kRZ1V+25C6afqcqMuKG3zqiq9xX3VZB1AxCEk+opE4r+hCILigFMCQSKHOJVCUBZwSkJIBnFKQVAacEpDSApxykBQEnDKQkgp4hRUKAgoFAIqFIQUCgEVCgIKhYAKBUcKhYAKBQcKhYAKBUcKhfgoFFX2o8lqD7NYP/nXLjDxtVO9PXP7kG/8g3V7Y/2K/jrZfp+FJ+x8x29X37v1udk+Pd+3rx78oskmbF1udyv/cesP+3a60LRrAlI+tfPtrqw8k6rcts+smkNes+P3dv5/Zuk/u71rHh5ORE4R6QrJR0VbeVcO2WJXlYf8PjAw7XjpsmrAQPP5BtoOCfSp2XdZdVig3zr6HAOd8kGBNt2BTgkMtJ5voMWgQKueQKdgoOV8Ay0HBTrtCTTYDGm+zTAd1AyppxmmYDOk+TbDdFAz5D3NMAWbIZ9vM5SDmiHvaYYyYsVDf9jvaTfqLo0LyPjFyk122f5oLrWP/Oox6w8DTT4rPZT+bb7JFvk6Nkn+kCKd/zCJ+P22w3TNfiskly63u7oTVUPGTVCiGsi2DiNuIeMqiLiDMk1ee6YpDvmdXr3fUCugsFagoFZAQa1ApZBtHkZcIsYvN+o6iSsk06aa4/zFTNOQ3+bq/TbhfvM5+R10vsl/n/+Nd/rtYtDP22ljHXjzKHQ1MjpFoYuR0UUMOncjo4evEJSb0WjT4SsEZefkd4jMpS1Fk1QZrWPQR68yJgp97Cpjo9DHrjIuBn3sKmPCVwvKzGi0mfDVgtKDhEJGQEjI+b+JaBl6RptKRiJ+X/+mklFIaiEaKqMhJEQaYQwEBWiojIWQEA2VcVCGXv1mlOWQ31e/GWWh9oLIyyzUXiB5mU0hKEBeZiWCBMnLrEIy9Po3sayG/L76iZ+NOQNX6v+gvLPxZ+CfA9MjNrAODPR8xQaODwl0n/LOERboGSvvnBgU6B6xgUvBQM9XeefkoED3KO+cAgM9X+Wd04MC3aO8c2AznLHyzg1qhn3KOwc2wxkr74gP6oZ90jviYDucsfaO+KB+2Ce+Ix6xIJSx6jviErIepLkgriDjPJC6RqyTC6NuIOM2kLqFrJsw6g4yHiYmo4iv5H62HqQmo4gv4X42LgOpC8h6GkYdGqaByigiaJiGSaOIoGEaqI0igoZpmDiKCBqmPHCYEjRMedgwpaAjSdH76xxtNo92QkmCR7Lhk7KhODZff6NjZDYiko2elE0ayUZOykZGspk2i1Ukm2mzWMex4eNlsZ+95vusndF+/LxQwg5+AnuyrLRwSgrFhUi1H8rHXxAQDIA=",
    edges = {},
    power_buses = 1,
    attach_power_pole = true,
    can_flip_horizontal = true,
    can_flip_vertical   = true
  },

  volatile_fractionation = {
    label = "Volatile Fractionation Array",
    -- Connects E/W for steam (from silicon_carbide_casting / silicon_casting E/W undergrounds);
    -- outputs methane ONLY on N/S edges. Includes logistics storage for clathrate-volatile-ice.
    bp = "0eNrlW+1uozgUfRf/hpHxJ1TafYr9N6oiQpzGGr7GQHeqKu++Jpk2zdQOxDezWrLqjzbUnPsRn+vrY3hF63JQrdF1jx5ekS6aukMPX19Rp5/qvByv1Xml0ANqdBkbtdW1Mi9oHyFdb9QP9JDsHyOk6l73Wh3vPHx4WdVDtVbGDojeEDpdxDv9tItbo7puMCoeLIZ5Mo39Hbe6VShCbdNZqKYeLVv4OGVfeIRe7F8y4V+4NbzRRhXHIWwffbJHbmePzbFHL9jz2aDvNgi2NhyoDISaZG5UDkNN3agChirdqBKGKtyoKQyVu1EzGCpzoyYYBks9sAkMlnhgCQw28cDC+JV4+JXACIY9BEs+MKxvTP6k4mKnut6FRs4na4SM+j7YsautLntlunFgd6w8x8L6VnEj9D7i7OpPw0WZ9zuT9yp+buyfulSxLsZ4vg95aZ21Q+rGVLa4R6hoqja3YxvrO/rjcGEYVwKLpqu2MdYZ01TjHfnwrDu0f7Q/rrhFUNx88XGHVCkyzfw0KJ108enM5sed3BF9CA6Ke/H0IdDmMLnQrCXEZZEEZXrxzCKnZfSskXeEjc/byPMGOEKVNmb0pjeDGlNSjF+NM6ityQ+35Yd738auPkXpcve0PK+H8lus604Zm9EJf8Wv/qbn/rosnVbsn1+vMv4pgf/D5BP4wpz44Kn932o9bLcHZw5ZcaVFBKaF3XdaZNC8PJaPqZmYhlAUOyj6u0gZsM2R2eSWjGIYrGdPRk/TaFvmFqrr8+LbBNa8RYSSAGg6DzpguyPT6WQwGKynT6UcBuvZodJT8VnrplLFLq91kZdxO1StE9K7AIy70qKpe9OUq7Xa5c96ZOArKrQpBt2vVJ2vS7V5W87eLttbNu8mttrYAnESxPqX9vjVD3qDTrUqN+umjje6+aE3alTIRi2tz8caRDDGv1SoP9HeGbqcO7XkSUPy7MhpgNjxEdazI6cZrGn7aOJT9UpdWhgGxeETw1hyszh8yhgjMM890hij10+SeeIpYwHIs2RSxgOQ6SxkAUuyhz1M3m56JLOmOYyuPqWL3Y6uPtWLwwiKPezhyfVTBss5qeazF3AxWWV5yIotJqssZwEuziqnnIMc9p4tCOA8E+fldDoOCYvDU1x5CoM9tiCXeo6q2ahVs101rTLHNnw8tOpVdfhszXzuNZ616YfDNufdtXFE/Je7i+AZLAZPFykwDNbTRYoEBuvpIgWBwXr4Lujt5rmH+4LBPPesBIJfX1J8JV8IkIu+ki9kgIuzSr6YL6lLfkfSssiC4l68tCxxUNxs8XEnQXEvXuCW84V9ye6I35IGxb18frOguJfPbx4U9/L5Leaq45JeOMAa9cDfJI/L+WcDkoLOrGR6xeGMpP+XMyuZBablvs+sUhw0L2edWaVJCCuxi5X/yrlyekWXcE/PZ6U0KO7FdwkpA27WyZUyd8qDEr345Tmd/wCgvKcnt1IZFPfyiRWikiaTUmCaBaVz8fTJQpRVPPkWQZaAYH1Sf0ZgsB7xL6MwWI+gnzEYrOexlYzDYH2vEggYrIdYmYTBejT2LIXBejT2LIPB+t4lwDCaeV8mwDCeed8mwMCXmUR24fzf+fxRguntTLqeprLbl7/thbH2fqUiIhFPI/Jor+pejYXy9DpahJ5tjT7cxwXJOCMcE0IFwfv9PwMsGac=",
    edges = {
      north = "methane",
      south = "methane",
      east  = "steam",
      west  = "steam"
    },
    power_buses = 1,
    attach_power_pole = true,
    can_flip_horizontal = false,
    can_flip_vertical   = false
  },

  methane_to_plastic = {
    label = "Methane to Plastic Array",
    -- Connects N/S to methane (volatile_fractionation) and E/W to a water_extractor edge.
    -- Surplus water is vented internally; includes logistics storage for plastic-bar.
    bp = "0eNrdnG1P4zgQx79LXrcrPz8g3Sc5IRRKgOjapuu06DjU734OLNcu62mccVjdIN5ASH72354Z22MnL9Xt+tDsQrvdV1cvVbvqtn119edL1bcP23o9XNvWm6a6qlaPzaZd1evlbl3Hm4+Lqt3eNX9XV/y4SNze77tQPzTL+Fh/frc4Xi+qZrtv923zVtLrH88328PmtgkRt0gjFtWu6+NT3XYoJZKWnPFvelE9x18tk990LCQ03w/x5pv7dr1vQj/c2Ter4aG3st6rvKj+u+Onqz9KjhL7fbta3tYhlvv9UK9jDeP1bRc2UeWiWnWbXR3qWMF49Y/XC4ehBSOi3ey6EGsQus3wRH14avvqeB1/hnb6IFbgxAqSYiVOLCcpVuHEMpJiNUas8Z6kWIMT60iKtTixlqRYhxNrSIr1OLGapFjOcGoVTbUcp5bmHIoLnFqakygucWppzqK4wqmlOY3ip3nU/boOzbLf16u/klrZx5XPXRvepA0OkWIbDFvksS2GzfPYDsNmeWw/nf0+ax1jC4Zhuzw2x7BtHltg2CaPLTFsncdWGLbKY2sMO88vhcGw8/xSWAw7zy/FlMkyox6ZxdlsOZb32D48Lneh6ftDbNVdu2sSsodAcR6jUxkRVoYVAJaXYTmAFWVYBmBlCfYtHqewqgzrAKwuw1oAa8qwBsDaMqwGsK4MqwCsL8MCXqZYGRbwMsXLsICXqfzlzDmNZlxVZzOCWOSy3fZNiPVKiXWjkUSdXL6Oop9iN4Tuqb1rAtyEbjSQKF1EBVxIGYTyxITFpdj5WbtzNlETOsWiD1tUCbX2wtImGs+mDWGozz4cmqElVoMXx27vNsu6XQ5evuvWz5smtP/Urw+933Tzi8BUTU/h7UcjXzIh+0mbAn27Hnb5lqs63EYjntY55kLnnNUw/u/m9nB//1qJoTGTmwYs3wPsqJdqjjGDxKro081AC5RuII5oOT062dGRWCtca/5+p9L5e0/nFSW6zzZh0DAXsiGpQUPbKdHJfNIu3v8nOjlkc+iv2RweYXlgeDH52zHnNJpOazDrBD2aOzCXVuOHqDY8hFjhu5wiRE6AMLJMB7DeMWo+HcC6wEwYIzT54wmmpJvAvIexc3VTYs6VNDdXpgPIiBg/nw5gSmYZytxo7jVbXtZNQHSzYr5uyopuVpbpAKKbVfPpAKKb1YVFqFMAzUovWEyEUaMDmrXz6QBSdtaV1Rzq5PyzNOc0mtMZx+bqpsRWasrcHC/pNHBAc2I+HUBS38mymgNDmFMIc6N6csvp+bopK7o5U9ZpQHRzdj4dQHRzrqzmQHRzHmVuNKObn5CUlJcyLD/nvVIl8SkJBvnV8y1eIJvja+ZbvETY4XuEG7O8CeOHJO/QekImW1w8+TZ/8tqbKUYvvvqOkLf5Ri8+BsQxo3cYO0iemvsEO/Ao4TpHOGds+g6RGE3hcsZxDfpbHIuzCacoBPlzw2zCaPHLy2aj9oM4VcFH92s500VYDWENoilSS4OMhplwzIL+2XSGWV2w0awPZ76MCyyGOGdlXA5xeRmXQVxRwoX9jMsyroO4qoxrIa4u4xqIa8q4UMDhtowLja/clXEhf+O+jAv5m2BlXMjfRP7LbJ78OXOe/fqF8xfeAFJJtESgRR5aIdA8D60RaJaHNpPRiZR1Gm0RaJeHdgi0zUN7BNpkoSVDoHUemiPQKg8tEOg8b5QSgc7zRqkQ6DxvlPknKRz5w+lc5n/qwTnqn6Lh0qLUUn2N2qHUEn2NWnqUWqJ+qxhCLdXzXlxxlFpHVK1AqbVE1UqUWkNUrUKpJfpJGqVRaol+kkYZlFqicyllUWqJzqWUQ6ml+kkaj1JLYS51Hf+7b4bLp6+CLqqnWI1XUdoIr5XQTAhpBDse/wUeFL2u",
    edges = {
      north = "methane",
      south = "methane",
      east  = "water",
      west  = "water"
    },
    power_buses = 1,
    attach_power_pole = true,
    can_flip_horizontal = false,
    can_flip_vertical   = false
  },

  smelting_array = {
    label = "Smelting Array",
    -- Connects molten regolith N/S/E/W via silicon carbide pipes (N/S biased East).
    -- CANNOT connect to water tiles on any edge.
    bp = "0eNrdXF1v2jAU/S9+DtO140+k/ZKpqgJ1aTRImJNUmyr++xy6MqbGNbleH5ynQsDHPvfj4Fzf9IVs9oM9urrpyfqF1Nu26cj62wvp6l1T7cdrTXWwZE0qt109Dq6ptpacClI3D/YnWdPTXUFs09d9bV8Hnt/8um+Gw8Y6/4XiDcDZH4PteutW2yf/lxTk2HZ+XNuMs3isFWXwRRTkl3+pGPsi/DR/Bt0/1ns/shu/2dntOOh1trdlFOTyjX+uXubetfu6f1p1VfPgZ/4xVP6tn4g0rTt4ngXZtodj5aq+9YsmX88XhtEoDMCzPRxb51fh2sM4phqe646c7kbylxX6z+43w+PjeRG9G+zpVLwzB7ssaTPsv6/qprPOLztmDOqNMYFWXtC6ert6qndPq6OzXTc4uzrWRxuBpWIalifC8mlYgeIO+hwID7V79TtZ64IcaudGR53N/H4miQw6UIsMOnVZUuVZPHsnuva5fvjIKNT8m4kTqPp2d16j0fnuNIh4vJoyFOYUEnEDcU4pyjLnQJ+CY0nuO8f0FOyVePj4q3b2Azj9Sbq8qbpq33vjd/tqNy9F6AcJMsmX4/jSXPn+ldvrn+6P2VL9h+12DP/Xkd3B7vvVm5iRt0/v3619ahESk2I6nroqETeUuhpjtClJ+38mNKi4BZ1p3DLA8VW58qUz+Kr8dZgxHN9cdZhhNulXxEMSyHgibkACmUD5J1+9kTi+2eqNmsFXLkBvNI5vtnqDuluSUb0pIRE3oDclRfknW70pGY5vrnpTlnOKMWP0LbsCWPIZ1QERLwEKTFqKeLrLRNxQuisUfUwVsNTIyFtoGbA0iEISj9YBOczwKE8qBHKKCUoeL3izRNxAsPMSZZpQJZDzJAeGKoF8zo6/zH9HyCWOb647Qq5uLmqVn1YJ5BqTYmU8dU0ibuiwCjBG+9RKoKCouM12pywYjm+uO2Ux50SG5a/DguP45qrDArVVZ1EJFDIRNySBCuWffPVG4/hmqzdzTpZo/nojAcc3V72RqLslGtUbyRJxA3ojS5R/stUbyXF8c9Ubifr9g2gBQspE3EBpTapEXAjg6jTcsblnEtck4gbKDgoScQN1B0UTcWUAlyXiBnRPlYm4Ad1TPBG3DOAm5hsN5JtKzDcayDeVmG80kG8qMd8gkG8qMd9CZT6dmG+hOp+e1YsNZuknMXpGMzaY6M+FxsgDxNtUNU/EDciOFij6mJMYLZGRt9CTGI3oyAYd78ie0ZINOukkRmO0D+KNnQYScQPBbijKNCGJNizJgSGFNjPugGABvYCG4/jmekdubu7JvmL7v09iDGb7BvGGRKMScUOpqzFG+9STGGNQcZttpYIC4AirbAnPOGuDBXRJUmA4wtk+HgOo7bq84akynggcejYFBMpFGauOxBHOV3VmnLiBWILqaBzhfFUHdd8Ub9ekqIdZQdzwMCtFuShf1aEMRzgP1bnzn/Z2vPz3Hz8U5Nkv5MxLSGYEZwIYKyWD0+k38zDJow==",
    edges = {
      north = "molten-regolith",
      south = "molten-regolith",
      east  = "molten-regolith",
      west  = "molten-regolith"
    },
    ns_pipe_bias = "east",
    forbid_water_touch = true,
    power_buses = 2,
    attach_power_pole = true,
    can_flip_horizontal = false,
    can_flip_vertical   = false
  },

  foundry_regolith_separation = {
    label = "Foundry Regolith Separation",
    -- Connects molten regolith N/S (east-biased to match smelting_array) and feeds
    -- silicon/silicon-carbide casting E/W via silicon carbide pipes.
    -- CANNOT connect to water tiles on any edge.
    bp = "0eNrtW11z2joQ/S96Nh19W2LaX3InwzhEAU3BprLNvZkM/70yNCEtVm1peVF7Jy+JYh95d88eyQfxih53vTk4W3do+YrsuqlbtPznFbV2U1e7Yayu9gYt0XPT10/uBZ0KZOsn8x9aktNDgUzd2c6ay03nP15Wdb9/NM5fULzd3HaNqzZmsd6atkMFOjStv6upB3yPtCAUfxIFevG/lph/En4SZ771/uLVs911xrXDla1ZDzdd5np7iAK9X/HT6I+ZN7uqbf2M3/pq55/Nj9SN2/vICrRu9ofKVf7R/OiX80A/pMHfbPeHxvm5XbMf7qj6o23R6cH/nIqbMOk1TLtebO1muzg407a9MwufM+M2bsjd4mAPZip2do79ybpLqGjJRyZkv5lwehKpSz/JCCwHwspxWHG39EiN56RHptBOKp0Z7cr5YRKdb3epBFZ+jJeNs1KDYIM9RDAQN9BEhABxcQCXprAov2YhLCJOlW+3EA5U24/B3yxGhI5NeRX4tz3CBO5Fxf1Wo3PNbvVottXRDoG/DmO1n2zVNatds7FtZ9er2nT/Nu4rWnauNwV6H/fXPr3P8Wydr8/NpuWS8ctkbVedM0oxxr8k/DM6nau8HpLiM2fO/zKLfeOrWS+c2TS+YFv0ds3qpoJjeZEpLaumJaYE4oYkRsXVUeobfniEvXVuyOmlWH98jfXd2m1kczPabhSnKFl+ik0j3h5ImfHbA01p53JSJigD4gZkgvKUumTIv+uyVvkHPPqkueZofUv/Jl75Mw/HYK+rwmO/+7qwdWucD3QK7lZrx8CTlgY5zSUFxA1xSackI7iZZRhSsgtFx2BjlEjkq0QMamR8DH6ekZGkUWKSr4wDcQN8ZeJuGZrpZTCZwr381JbFuBk84x5LUlI+aWcwDcINe4IYiBvoJE6AuIElgNMUHuXXLzzGz2D59gsH+xks1s/g8/wM9rf5GTzJz2DTElMCcUMSo+Lq+L+f4XOm79Zuc/0MgVOULD/FFjFvETRfxRZJfgadlAnBgLihjyd5Sl0y5F+Kn0Em/QwR42eQSD9DJC0NZJpLCogb4pJOSUZwMysxpGRBP0Mm7b3xJBUkBeIG3m0kA+LSAC4H4pIArgDihuggQbhSh/hQAnFVAFcBcQPdKzUQN9C9JQbiigAuAeIG+q2kQNxAv5UMiBvot5IDcQP9VgogbqDfSmC/hfS3jPC6cMYnd0oFfJnAOtJPLlOUAU+f6lEYiBtQHEXulqGZfrKiKdzLb7erIvwxnPF5H5WiqVhN7rmUAOGGO0kCcUOdVAJxA2uAUik8yrBfdEScGZ+20BiquGWsn6zJHB/yI+5Fyf8u51GnbGbx9DEYzYC4AcHRPK6q4+7yH19Vcbd2m+sna5miZPkpto55i5AZK3aKi4CnzzRpDcQNHaPFOKUwGR6pxyTensRi0kYkmM53UbGItJQJTloQxIxvfnAgcJBQIiUf4a98YAmp2w9b48GzpTMDTa5fICzQ0RPyfJuQVAtOBaaUSYpPp+8Y2JRd",
    edges = {
      north = "molten-regolith",
      south = "molten-regolith",
      east  = "molten-silicon",
      west  = "molten-silicon"
    },
    ns_pipe_bias = "east",
    forbid_water_touch = true,
    power_buses = 2,
    attach_power_pole = true,
    can_flip_horizontal = false,
    can_flip_vertical   = false
  },

  silicon_carbide_casting = {
    label = "Silicon Carbide Casting",
    -- Connects N/S to water tiles; connects E/W to foundry_regolith_separation (molten-silicon)
    -- and volatile_fractionation (surplus steam undergrounds).
    bp = "0eNrdnOtO40oMgN8lv9vVeO5BOk9yhFApAaLtbZMWHYT67idpYVu2MXHsYaVU/IE0/ZxxfJnxjHnL7he7YlOVq21285aV8/Wqzm7+fcvq8mk1W7TXVrNlkd1kj+vd6qF6zfaTrFw9FP9lN7C/nWTFaltuy+L4pcMfr3er3fK+qJobJh9frsv59Ll8ep5uqqKud1UxbWBF9VS10Omm3BTZJNus6wa1XrVCG/w02h9ukr02vwWtf7hG8ENZFfPjLXY/uZCnT/K262r2VEznz0W97UHDAV0Vv3bNvXeP5WJbVHV7Y32UdRzax5gn2e87Pl39PdBFq8PpfFbdlw/tqH7tZovmIZvPVutq2ah0ks3Xy82smjXP2Fz953Bh1+q/wZTLzbpqnqJaL9tvzHYvZZ3tb5ufjvGaZPoFR9GvTSfPUuQ5zvtUcbTv0yfTrwoU/YYv5GEyzGef7KBGGRW6qbmIerDvDiooGdYiWBBhDybchdUybECw0jiiv4jToLsk2nQSgWLpcAolH3nsSyrEP6mxDSnz9nFusvms3k4vI8Px87uLANH1PJ7xJnW/OQcZFjPnOFB7x3eyLKuqDYnbalek1V6ezHxUJE0sVDqBgeQhGui5D/50vzHmPs2JbdCbNrQRYTFH01aGRRxNOxEWyxvac4zp3VJHaUyBPmB1Fd4ThQFKfZFQuwMUZ0Kmeh3LKBkWcSwDyfRzmTE69WM0xwRH7HPGkAcc8mvwOWNZAx5xueGUne53i5/TclUXVfNsPQNWlBmW8Rw25DRfPKWDx8Ws8fh6O5v/7EET3Twy0LQpoMkZaE9CW0aUPZeCBG8LMiwSvK1mKMLQFGEYaNoa11oGmpZ7LcsRQV3CPy/SukSx/FJd+KXtlxQ44XTE1T4bWQMe7wzBCpftIQ7cD3CKruF4DRnaneS+P35RkYasUg65HWojZthI2xILOtazR2s+u7vfPT4epB9CSZceThlj1jz/S5N9qvVLo36SNg6zii4qo5ZwjkVW587KsEhV1zkZ1iNYL8MiUwcXZFhk6uCiDGsQbC7DIjsnXsmwSA3Mg8gbFELVvFjzPje4mljjDSfJjHmX0iZL47RtSs+JZKF3n9ILt1vPRWCeN2BOG74pG/9d2yAvh8MXK+1OI8gZZNouuGKQPYkMIsPFcmXQMiySK4Nh6MGQ9GCTedrl4jt2CXTpBCKuHTzHtWG8rh1YsSxttv+7A47JjOhyz6DTanORX2PHOyJnVun7j/kIt1TORSA+Ful7KOe08fpYJIdgP7RQHS0DTStUR8dA0wrV0YtsF8ugMciwSAaNkaEIWqE65sm8jZZCc5VOIHakDzjuPeIUmrPi2YhTaG6SGREtheZW5NhYCs2l80k39IRkPmB66a6hdJ2HIeUkd7Wl6zwOL9a53tJ1zplaut7SNSgl42InkhXIuB7jahkXPUZuZFzs4K2yMq7BuE7G1RjXy7iAcYPIKxSGjbygc201bFA5J92MuIgNoJKldOKRboAB8117DSfkADRrxDDiERv6eRn7xRk5wtEcOOuiGSALGGdzAMhLfDuwrg9nrTB0dKChAwPtaWjOxrLtn0hALuNiEwmtGKogFffhrFWFjtY0tGagaQ1hmuWooGhwlmcq2mlW0I4TVcecrAc0sAR7DUflQAfh9MQMPCsHesBxRHMVuZrTwhIIPcWcHpZAaCo2wHlDY/Z7o5N5Ae2oCRjOQl73bpaBsTIutjA2TsTFbdjLuKgNBxEX7Yw3UcZFW+Ol+y4wvDdepRNJmwud9W3g/d1n2G/vjrecMl1/1y5YI+NiVn3e60FS4Hc3yFuXzIZoHfJgfTqJxHrKkI6Rq+jyBcuJcqo/i9hcxEX9zSkZF/M3ByIumkWc5ljUmNcZjn562V9F1y444WFEnw9tlQfnkom8/EddiEifTqQligzJRBJ77MFFjvWOxl9vm0+3RXv59E/6JtlL8yiHgTmvc2e1U1obr9V+/z+yxDcF",
    edges = {
      north = "water",
      south = "water",
      east  = "molten-silicon",
      west  = "molten-silicon"
    },
    ew_steam_export = true,
    power_buses = 2,
    attach_power_pole = true,
    can_flip_horizontal = false,
    can_flip_vertical   = false
  },

  silicon_casting = {
    label = "Silicon Casting",
    -- Connects N/S to water tiles; connects E/W to foundry_regolith_separation (molten-silicon)
    -- and volatile_fractionation (surplus steam undergrounds).
    bp = "0eNrdnNtu2zwMgN/F18kg6uwCe5KhKNLUbY3lNDspVhR5919J1j/pYsYyqV3I6E3rOh9NhSeLkj6Kx8Wu2jT1alvcfRT1fL1qi7sfH0Vbv6xmi8O11WxZFXfF83q3emrei/2kqFdP1e/iDvb3k6JabettXZ0+dPzj/WG1Wz5WTbhh8vnhtp5PX+uX1+mmqdp211TTAKual+YAnW7qTVVMis26Daj16iA04KdefzOT4j385qT8ZoLgp7qp5qdb9H5yJU+e5W3Xzeylms5fq3bbg4Yjuql+7cK9D8/1Yls17eHG9iTrpNqnzpPi/zu+XP0jeLNr6ue6epq29eIwmEH2r91sEZ4y/HO1bpZhTCfFfL3czJpZeMhw9fvxwu7wBQROvdysm/AYzXp5+MRs91a3xf4+/HQorJINMJiYAdbp5OkYeYbyhQqf7xdqkw2wcDED7G7Iw2Sor17ZQfU8KnRTSxb1aOAdVBA8rEawwMIebbgLK3lYh2C5gUTeiNQguyTqdBIhxtLhHEs+M9lNKvi/qf4QU+aHx7kr5rN2O+0IDacbHq4iRNcDWcJXKfvt2fGwmD37gcN3+lKWddMcYuK22VWJh69MZkDCRxUXIp1AF+UjEuLTH/ztgFmmP0kJb9CbOaRiYTFXk5qHRVxNGhYWSx3SUqzpj6nmaU0uXmMxDv/xzBglbmTV7hhFqcpEr2spwcMirqUg2fhcJ43O8VGSYoM5e51S0Rq7chRepzRJY5GxxucU9bhb/JzWq7ZqwsPd1hjKOJc5J6rnxSw4ZrudzX/2oCO90RHQccWa8gS0jUMTYuylFCTGasHDIjFWA2EgVNRAaElAx72PakVAx6VIrUnOIq7hX9+nukQZSiQSZb6RSFuSxhlPEWpH0jjjikIzq1rnB/YRdBk/xH4UjQQjSBpnXMKYs+BZeNa3kPKa9VsdjClG82Mp00UlTGBcYpF3d6N4WGTa12ge1iJYw8Mi9YqxPCxSrxjHwyoE63lYpLViSh4WmSGzguUNAqECJarkXI5YSdI4546lSpac41qWlhK0XG/P0hqmHq53GtoOqFXdKJKsdRSNIecAED0N4G5MXnTafUkgxy0CEASyjSIDy1exSsBJHhapBJwijIOKGgedLLhcz2f4LoHpohlWMjhSNIOMo5kjRbOcyxnnk5nRdb+k025Llmdj61s8ZarT9q9zYraTLkUgXuYHFJR2FDWDVxSNc64ZvI7NO3Zow8MbAjqu4eEtAR3X8PCO5a5Y2eA9D4uUDb4kDERcw6MUyQJMXN1QpotoWN1QkiJaznVDSYpoOdcNpU5mRnF1Q2lYro3VDSVzPbYzQ9fFlgNqTDOK1kPpSRrnHA/K4ZOtprf1AIJS5Jre3gMI4HGxNedC8rgW4yoeF90ooHlcbGW1MDyuwriWx5UY1/G4gHE9yy0Ehi0p8SXn7AsgSCr7nFWGZJk6cnU+wIBCVo9ioSOAIqkMOausSSqLnFUesLpT31jdqXvXqwFETyLoge0SAEdAuzi0J6BtHJoyAar7ixcpeFyseJFAGIqonglISUDLOLQioOO2GUpNch4RBzeUYJR1LTNg25Ibxx5wGLBvyelRrPAE7sYlpwYu8QQ54LVAjaOUoWyqchE76BXwuFhuGbB3yqlxuL5SyfwgbjUVKMqshuxtjYIyPC42S6Asi4sbseNxUSP2LC56EARpU5DsPwlCc1tOMPwoCEgnMq5Iu9xIhJ5mcIH994dBaMqkZf8WddCax8XMWpuBI/jPz4PQNpkVxR0IAdqlkxg556QHNEvGsaUdNCXQif5EYgSLi3qcAR4X8zjS1hLRn0iMophU1m8bJn5Oz45jizoY5oLQy3GI2/YKxiYTeX06HSLSpROpI0X6ZCIjj5QAU1LMNx+PvQ//3VaHy+ezKSfFW3iWo2bGytJoaYSUykqx3/8HT05ARQ==",
    edges = {
      north = "water",
      south = "water",
      east  = "molten-silicon",
      west  = "molten-silicon"
    },
    ew_steam_export = true,
    power_buses = 2,
    attach_power_pole = true,
    can_flip_horizontal = false,
    can_flip_vertical   = false
  },

  silicon_chip_manufactory = {
    label = "Silicon Chip Orbital Manufactory",
    -- Connects N/S to water tiles (default North), or rotate 90 deg (East/West) to connect E/W.
    bp = "0eNrlXO1uqzgQfRd+w8pj/FnpPsnqqiIJaa1NINdAd6+qvPuaNG1pA8EfdLVO1T8pkLGPPXM8PmbynKx2XXnQqmqTu+dEreuqSe7+fE4a9VAVu/5aVezL5C6p9Uq1xS7bF1W3LdZtp0udHNNEVZvyn+QOjj/TpKxa1aryxcLpn9/3VbdfmSfvIH211LS1Lh7KbP1YNm2SJoe6Md+qq74xYykDhP+gafLbfOTYfDSN6PJXZx6+36pdW+qmf7Ip1/2XXtp67USavD3x4epry2rXI8z+LramS2nyqyt2po/mTlXrvYGbJut6fyh0Ybporv44Xej6sTFG1P5Qa9MHXe/7bxTdk2qS40/zd0wv4GI/uBAp3Pyt0XPfS20FGOiSgA+dVltVbrIzcjfMGKErqAedNPfuV912e+pHq7tybETIW69W3e6vTFVNqdvTNFwdD3Iaj73Suu/eyfilberlXEhE6lzMDy6PFC4fNLrOHtXDY3bQZdMYxs060y/9oI3hTXZQh3J0DOAzfW6UfoFs3HKkQeEwvhA/V0mHyITPTDUYSjEbp4CcaBE+08AN0iKAl7NFy12Al4vmM6PNRDPkV1qcbAV95IwxuyTQLkzYfV/NRnPM61bh1THWfQ8up/blxv3FDI91xGWdQV+UwvyXrsn98JJY8YogR4MR/l/E7WRYXJ2ocWwHggLt8gm7EMZoUl5JTwCPtWi/mRoajzU/wbl1gjKAe6ahmYwEv5O4cXv1ZDxB109qcyUvGbZBJlyC+kxQtGs6ZotFwOWSPh4B9lQtxQ2IJ8ILbrQBL92DUnwM/DFJBtnTiPi8ujttc3Lwma5owz/HXnBjlSPy3B4uj597cuIFN1rhljpIFAPAtyvc5syeN7mjcJtzH+eKlymFF9xomVIG5oXMUbglyH58WfxcRcA+MlmQcEuwCyuyb6DbktzH1aJlLkIWC2U71ZZQd7VG0lnRlrAwsxOaLeGuUtrA6IKSLXFYYGj8ii2RXnBjFWwpCvGyr9JrKQSF1JRcS3GY2Qm1luaBREZc1VrqsIEi8ScllNonJcRRraXMXRgis2ot5T4TFO1STsViEWCp1tLQfUDuuA9gDvuAPP6QY+AeFvmsXsqwfSDnQXopy32mK97Xt8hi4WCXSzOfXBrP5tIs9NgHz+bVzIGaB9ZQrJ4hfOCCjBWu9IIba9xz5AU32tc2wQsuixUuXowNRxS6sQbz5RqcyIw58ZrCPNYppF5wYz3Z48wLbqxZMvfKJSDWXIJ75RIo1lyCy8XY8LyxmKFfgYKS6il9SoS+TQiu+pRweH3jBqodhEtploRvcMAv7EuzJDge8Avq41zRbu0FWyx6LbU1EVgdJZFrcZTDuoJugC7sq6MkCjpjly7FURJ9gzN2CT6uFi15SLxYKNvpgtKjMkrIWV1QkjCzE1qgdK6LGhhd8Ixd2m+bhIz/jF1yL7ixnrFLEeJlX3XGLmVQSE2dsQNCYXb5lN3AXYwQrrsYQPbbGHEDNRKA7KuihHA8ZwfkXhYlxKycCIj6zFG8tc6ILRYGltsBQNwhixRfVZ/wv6qwR8I+Ui4qGGYjxb1WSfDZs3cA5NNnn8N3cPgFAnED7+ADYC+8cRzDmehQbdlffv8dqzR5Mh05waIMS0owRRjnDKPj8V+9xfVP",
    edges = {
      north = "water",
      south = "water"
    },
    can_rotate_90 = true,
    power_buses = 2,
    attach_power_pole = true,
    can_flip_horizontal = true,
    can_flip_vertical   = true
  },

  ion_implanted_silicon_chips = {
    label = "Ion-Implanted Silicon Chips",
    -- Stacks North on the Ion-Beam spire (north of ion_beam_gen -> EM scrub -> EM reformat).
    -- Requires ion-beam + silicon chips (bot-supplied).
    bp = "0eNrdmttymzAQht9F15DRGfBMn6ST8WAsp5pycDi4zWR490o4PqRma7zUufBdYtC3yy/965XwO1nlndnWtmzJ4p3YrCobsvj+Thr7Uqa5/6xMC0MWxOQma+uqSF9K09os3OapG9MHxJZr85ssWP8cEFO2trVmjxj+eVuWXbEytbshOKDSrLU7E27ramfXpg6zH6ZpSUC2VeNGV6WP6oghE9GTCsib+zPi9En1fXBB5UdqbV47x5nIY4njBYdBy43N3cjG39m457QHGQ4PF5DjHZ8+/Yjd2NxLF/5KNy6pgLx2ae6ydFfKqi6cjgHJqmKb1mlbuaTJt+GDzovOKXUaFtuqdlk4ff2YtNvZhvTPXtJjhu7actVtNkMSbd2ZMTkEVo74IeWQs9Yci8bXnJpH5eNUjZ069pBTF2HloA8pRzxrzdFkfM0lR+qqy3+GtmxM3Q4PeknTn2txQNa23ivqfDbCZvQI36RNOxX+UZjP4IyP0RmOHk+jc5QwQ8G4LozAwfkkuMTpwqbponB0Oo2uUcLQZJIwp4Iy3sqMBZGHFc8+B3BuLGxde8t7w3ozZ3br2e5y6EzviWYd/l0+9rctL6rIWL7xjHxZ1N8lp2ROTuLLNeR0Rr40uYuG/FS4HK0p0nDdZeOZsFPFBXoGzjEwBsAEBgb15RIBY8DXFFcYWAzANAYGtII8wsA0AIsxMAXAEgxMjsMExcAEAMM4AOqaBcYBDHCAwDiAAQ4QGAdAjZrAOIACDhAYB1DAAWK6A+jVeiZiDAyazQQDA2ZTUgQMqmeSYWDAbEqOgQGzKQUGBtQzKTEwoJ5JhYEB9UxqDAyoZxLjAKieSYwDoHomMQ6A6pnCOACqZwrjAKieKYwDoHqmxO09o//ihvYJ/7+DVHJGhsPO4N59t1JzMhRfoaGekeGwM7i7htH0zTBX/zib8WcZ58mOxYqnb+vPYl0e1cjroRJcqPj2UJqiFLw8xJmgoGa4WBwTi+MkZAgJBS4URYSSKAVpglEQcYLP5dUeUd90hH8GfNCXUTrC6vGYb6N0PGvZQT27TuZhgU40otjZe9AXUgyrx2O+kYr4rGW33xm4qLY1PpPT7xACsnOBh2FK80RJrijnQnPa938AT2ysyw==",
    edges = {
      north = "ion-beam",
      south = "ion-beam"
    },
    power_buses = 1,
    attach_power_pole = true,
    can_flip_horizontal = false,
    can_flip_vertical   = false
  }
}

-- ===========================================================================
-- POWER BUDGET ESTIMATOR (THEATER SCALING)
-- ===========================================================================
-- `tiles` = array of tile descriptors containing `.key` or `.module` (e.g., island.tiles)
function B25.estimate_base_power_mw(tiles, mining_site_count)
  local total_mw = 0
  for _, t in ipairs(tiles or {}) do
    local k = t.key or t.module
    if k and B25.TILE_POWER_MW[k] then
      total_mw = total_mw + B25.TILE_POWER_MW[k]
    end
  end
  if mining_site_count and mining_site_count > 0 then
    total_mw = total_mw + (mining_site_count * (B25.TILE_POWER_MW.mining_array or 30))
  end
  return total_mw
end

function B25.get_target_cross_count(tiles, mining_site_count)
  local mw = B25.estimate_base_power_mw(tiles, mining_site_count)
  local needed = math.ceil(mw / B25.CROSS_CAPACITY_MW)
  if needed < B25.MIN_CROSSES_PER_ISLAND then needed = B25.MIN_CROSSES_PER_ISLAND end
  if needed > B25.MAX_CROSSES_PER_ISLAND then needed = B25.MAX_CROSSES_PER_ISLAND end
  return needed, mw
end

-- ===========================================================================
-- FUSION CROSS PLANNER & ION-BEAM ADJACENCY GUARD
-- ===========================================================================
local function cell_key(gx, gy)
  return tostring(gx) .. ":" .. tostring(gy)
end

-- Returns an ordered list of grid-cell build descriptors for one Fusion Cross
-- centered at grid cell (center_gx, center_gy).
function B25.get_cross_plan(center_gx, center_gy, opts)
  opts = opts or {}
  local arm_depth         = opts.he3_arm_depth or 1
  local mirror_east_arm   = (opts.mirror_east_arm ~= false)
  local flip_he3_ns       = (opts.flip_he3_ns == true)
  local south_gen_flip_v  = (opts.south_gen_flip_v == true)
  local south_gen_rotate  = (opts.south_gen_rotate == true)
  local include_north_gen = (opts.include_north_gen ~= false)
  local include_south_gen = (opts.include_south_gen ~= false)

  local plan = {}

  -- 1. Core first so fluid pipes anchor the center of the cross
  table.insert(plan, {
    key             = "fusion_reactor_core",
    gx              = center_gx,
    gy              = center_gy,
    direction       = defines.direction.north,
    flip_horizontal = false,
    flip_vertical   = false,
    role            = "core"
  })

  -- 2. Helium-3 Processing Arrays on West (-1, -2...) and East (+1, +2...)
  --    Two arrays (1 West + 1 East) = 1.5x reactor core He3 demand.
  for step = 1, arm_depth do
    table.insert(plan, {
      key             = "he3_processing_array",
      gx              = center_gx - step,
      gy              = center_gy,
      direction       = defines.direction.north,
      flip_horizontal = false,
      flip_vertical   = flip_he3_ns,
      role            = "he3_west_" .. step
    })

    table.insert(plan, {
      key             = "he3_processing_array",
      gx              = center_gx + step,
      gy              = center_gy,
      direction       = defines.direction.north,
      flip_horizontal = mirror_east_arm,
      flip_vertical   = flip_he3_ns,
      role            = "he3_east_" .. step
    })
  end

  -- 3. Fusion Generator Arrays on North (0, -1) and South (0, +1)
  if include_north_gen then
    table.insert(plan, {
      key             = "fusion_generator_array",
      gx              = center_gx,
      gy              = center_gy - 1,
      direction       = defines.direction.north,
      flip_horizontal = false,
      flip_vertical   = false,
      role            = "gen_north"
    })
  end

  if include_south_gen then
    table.insert(plan, {
      key             = "fusion_generator_array",
      gx              = center_gx,
      gy              = center_gy + 1,
      direction       = south_gen_rotate and defines.direction.south or defines.direction.north,
      flip_horizontal = false,
      flip_vertical   = south_gen_flip_v,
      role            = "gen_south"
    })
  end

  return plan
end

-- Checks whether a Fusion Cross at (center_gx, center_gy) is free of overlaps AND
-- keeps all plasma tiles (core + generators) strictly separated from ion-beam spires,
-- molten regolith pipes, N/S water-pipe edges, and N/S methane edges.
function B25.is_cross_placement_safe(center_gx, center_gy, occupied_map, opts, extra_cell_check)
  occupied_map = occupied_map or {}
  local plan = B25.get_cross_plan(center_gx, center_gy, opts)

  local CARDINAL = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
  local NS_ONLY  = { { 0, 1 }, { 0, -1 } }
  local EW_ONLY  = { { 1, 0 }, { -1, 0 } }

  for _, step in ipairs(plan) do
    if occupied_map[cell_key(step.gx, step.gy)] ~= nil then
      return false, "occupied"
    end
    if extra_cell_check and not extra_cell_check(step.gx, step.gy) then
      return false, "terrain_or_entity"
    end

    if B25.PLASMA_TILE_KEYS[step.key] then
      for _, off in ipairs(CARDINAL) do
        local nb = occupied_map[cell_key(step.gx + off[1], step.gy + off[2])]
        if type(nb) == "string" then
          if B25.ION_BEAM_TILE_KEYS[nb] then
            return false, "ion_beam_touch"
          end
          if B25.MOLTEN_REGOLITH_TILE_KEYS[nb] then
            return false, "molten_touch"
          end
        end
      end

      for _, off in ipairs(NS_ONLY) do
        local nb = occupied_map[cell_key(step.gx + off[1], step.gy + off[2])]
        if type(nb) == "string" then
          if B25.NS_WATER_TILE_KEYS[nb] then
            return false, "water_edge_touch"
          end
          if B25.METHANE_TILE_KEYS[nb] then
            return false, "methane_edge_touch"
          end
        end
      end
    elseif step.key == "he3_processing_array" then
      for _, off in ipairs(EW_ONLY) do
        local nb = occupied_map[cell_key(step.gx + off[1], step.gy + off[2])]
        if type(nb) == "string" and (B25.EW_STEAM_TILE_KEYS[nb] or B25.EW_WATER_TILE_KEYS[nb]) then
          return false, "he3_ew_conflict"
        end
      end
    end
  end

  return true, nil
end

-- Spiral-searches outward from (0, 0) for the closest valid Fusion Cross center.
function B25.find_cross_center(occupied_map, opts, extra_cell_check, max_radius)
  max_radius = max_radius or 10
  for r = 2, max_radius do
    for gx = -r, r do
      for gy = -r, r do
        if math.max(math.abs(gx), math.abs(gy)) == r then
          if B25.is_cross_placement_safe(gx, gy, occupied_map, opts, extra_cell_check) then
            return gx, gy
          end
        end
      end
    end
  end
  return nil, nil
end

-- ===========================================================================
-- SILICON CARBIDE + CLATHRATE PLASTICS CLUSTER PLANNER (FLUID-SAFE LAYOUT)
-- ===========================================================================
-- Anchored on `foundry_regolith_separation` at (center_gx, center_gy):
--   ( 0,  0) = foundry_regolith_separation  (NO water on any cardinal side)
--   ( 0, +1) = smelting_array               (connects N/S east-biased molten regolith; NO water)
--   (+1,  0) = silicon_carbide_casting      (W=foundry, N=water_extractor, E=steam -> volatile_fractionation)
--   (-1,  0) = silicon_casting              (E=foundry, N=water_extractor, W=optional steam export)
--   (+1, -1) = water_extractor (Stage 2)    (feeds silicon_carbide_casting S + methane_to_plastic E)
--   (-1, -1) = water_extractor (Stage 2)    (feeds silicon_casting S + silicon_chip_manufactory N)
--   (-1, +1) = crushing_array               (pipe-free wildcard tucked next to smelting)
--   (-1, -2) = silicon_chip_manufactory     (reuses (-1,-1) water_extractor North edge)
--   (+2,  0) = volatile_fractionation       (W=steam from sic_casting, N=methane -> methane_to_plastic)
--   (+2, -1) = methane_to_plastic           (S=methane from volatile_fractionation, W=water from (+1,-1))
-- Note: `ion_implanted_silicon_chips` stacks separately on the North tip of the Ion-Beam spire.
function B25.get_sic_cluster_plan(center_gx, center_gy, opts)
  opts = opts or {}
  local include_water    = (opts.include_water ~= false)
  local include_crushing = (opts.include_crushing ~= false)
  local include_chip_mfg = (opts.include_chip_mfg ~= false)
  local include_plastics = (opts.include_plastics ~= false)

  local plan = {
    {
      key             = "foundry_regolith_separation",
      source          = "s25",
      gx              = center_gx,
      gy              = center_gy,
      direction       = defines.direction.north,
      flip_horizontal = false,
      flip_vertical   = false,
      role            = "sic_foundry"
    },
    {
      key             = "smelting_array",
      source          = "s25",
      gx              = center_gx,
      gy              = center_gy + 1,
      direction       = defines.direction.north,
      flip_horizontal = false,
      flip_vertical   = false,
      role            = "sic_smelting"
    },
    {
      key             = "silicon_carbide_casting",
      source          = "s25",
      gx              = center_gx + 1,
      gy              = center_gy,
      direction       = defines.direction.north,
      flip_horizontal = false,
      flip_vertical   = false,
      role            = "sic_carbide_cast"
    },
    {
      key             = "silicon_casting",
      source          = "s25",
      gx              = center_gx - 1,
      gy              = center_gy,
      direction       = defines.direction.north,
      flip_horizontal = false,
      flip_vertical   = false,
      role            = "sic_silicon_cast"
    }
  }

  if include_water then
    table.insert(plan, {
      key             = "water_extractor",
      source          = "s2",
      gx              = center_gx + 1,
      gy              = center_gy - 1,
      direction       = defines.direction.north,
      flip_horizontal = false,
      flip_vertical   = false,
      role            = "sic_water_east"
    })
    table.insert(plan, {
      key             = "water_extractor",
      source          = "s2",
      gx              = center_gx - 1,
      gy              = center_gy - 1,
      direction       = defines.direction.north,
      flip_horizontal = false,
      flip_vertical   = false,
      role            = "sic_water_west"
    })
  end

  if include_crushing then
    table.insert(plan, {
      key             = "crushing_array",
      source          = "s25",
      gx              = center_gx - 1,
      gy              = center_gy + 1,
      direction       = defines.direction.north,
      flip_horizontal = false,
      flip_vertical   = false,
      role            = "sic_crushing"
    })
  end

  if include_chip_mfg then
    table.insert(plan, {
      key             = "silicon_chip_manufactory",
      source          = "s25",
      gx              = center_gx - 1,
      gy              = center_gy - 2,
      direction       = defines.direction.north,
      flip_horizontal = false,
      flip_vertical   = false,
      role            = "sic_chip_mfg"
    })
  end

  if include_plastics then
    table.insert(plan, {
      key             = "volatile_fractionation",
      source          = "s25",
      gx              = center_gx + 2,
      gy              = center_gy,
      direction       = defines.direction.north,
      flip_horizontal = false,
      flip_vertical   = false,
      role            = "sic_volatile_frac"
    })
    table.insert(plan, {
      key             = "methane_to_plastic",
      source          = "s25",
      gx              = center_gx + 2,
      gy              = center_gy - 1,
      direction       = defines.direction.north,
      flip_horizontal = false,
      flip_vertical   = false,
      role            = "sic_methane_plastic"
    })
  end

  return plan
end

-- Checks that a Silicon Carbide + Plastics cluster has clear cells AND that no molten,
-- water, steam, or methane edge collides with incompatible external tiles.
function B25.is_sic_cluster_safe(center_gx, center_gy, occupied_map, opts, extra_cell_check)
  occupied_map = occupied_map or {}
  local plan = B25.get_sic_cluster_plan(center_gx, center_gy, opts)

  local CARDINAL = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
  local NS_ONLY  = { { 0, 1 }, { 0, -1 } }
  local EW_ONLY  = { { 1, 0 }, { -1, 0 } }

  for _, step in ipairs(plan) do
    if occupied_map[cell_key(step.gx, step.gy)] ~= nil then
      return false, "occupied"
    end
    if extra_cell_check and not extra_cell_check(step.gx, step.gy) then
      return false, "terrain_or_entity"
    end

    if B25.MOLTEN_REGOLITH_TILE_KEYS[step.key] then
      for _, off in ipairs(CARDINAL) do
        local nb = occupied_map[cell_key(step.gx + off[1], step.gy + off[2])]
        if type(nb) == "string" then
          if B25.WATER_CARRYING_TILE_KEYS[nb]
             or B25.PLASMA_TILE_KEYS[nb]
             or B25.ION_BEAM_TILE_KEYS[nb]
             or B25.METHANE_TILE_KEYS[nb]
             or B25.EW_STEAM_TILE_KEYS[nb] then
            return false, "molten_edge_conflict"
          end
        end
      end
      -- Also keep casting N/S water edges off molten N/S edges
      for _, off in ipairs(NS_ONLY) do
        local nb = occupied_map[cell_key(step.gx + off[1], step.gy + off[2])]
        if type(nb) == "string" and B25.NS_WATER_TILE_KEYS[nb] then
          return false, "molten_ns_water_conflict"
        end
      end
    end

    if step.key == "water_extractor" or B25.NS_WATER_TILE_KEYS[step.key] then
      for _, off in ipairs(CARDINAL) do
        local nb = occupied_map[cell_key(step.gx + off[1], step.gy + off[2])]
        if type(nb) == "string" and B25.MOLTEN_REGOLITH_TILE_KEYS[nb] then
          if step.key == "water_extractor" or off[2] ~= 0 then
            return false, "water_molten_conflict"
          end
        end
      end
      for _, off in ipairs(NS_ONLY) do
        local nb = occupied_map[cell_key(step.gx + off[1], step.gy + off[2])]
        if type(nb) == "string" and B25.METHANE_TILE_KEYS[nb] then
          return false, "water_methane_ns_conflict"
        end
      end
    end

    if B25.METHANE_TILE_KEYS[step.key] then
      for _, off in ipairs(NS_ONLY) do
        local nb = occupied_map[cell_key(step.gx + off[1], step.gy + off[2])]
        if type(nb) == "string" then
          if B25.NS_WATER_TILE_KEYS[nb]
             or B25.PLASMA_TILE_KEYS[nb]
             or B25.MOLTEN_REGOLITH_TILE_KEYS[nb]
             or B25.ION_BEAM_TILE_KEYS[nb] then
            return false, "methane_ns_conflict"
          end
        end
      end
    end

    if B25.EW_STEAM_TILE_KEYS[step.key] then
      for _, off in ipairs(EW_ONLY) do
        local nb = occupied_map[cell_key(step.gx + off[1], step.gy + off[2])]
        if type(nb) == "string" then
          if B25.WATER_CARRYING_TILE_KEYS[nb]
             or B25.PLASMA_TILE_KEYS[nb]
             or B25.MOLTEN_REGOLITH_TILE_KEYS[nb]
             or B25.ION_BEAM_TILE_KEYS[nb]
             or nb == "he3_processing_array" then
            return false, "steam_ew_conflict"
          end
        end
      end
    end

    if step.key == "methane_to_plastic" then
      for _, off in ipairs(EW_ONLY) do
        local nb = occupied_map[cell_key(step.gx + off[1], step.gy + off[2])]
        if type(nb) == "string" then
          if B25.PLASMA_TILE_KEYS[nb]
             or B25.MOLTEN_REGOLITH_TILE_KEYS[nb]
             or B25.ION_BEAM_TILE_KEYS[nb]
             or B25.EW_STEAM_TILE_KEYS[nb]
             or nb == "he3_processing_array" then
            return false, "plastic_ew_water_conflict"
          end
        end
      end
    end
  end

  return true, nil
end

-- Spiral-searches outward from (0, 0) for the closest valid Silicon Carbide cluster center.
function B25.find_sic_cluster_center(occupied_map, opts, extra_cell_check, max_radius)
  max_radius = max_radius or 10
  for r = 2, max_radius do
    for gx = -r, r do
      for gy = -r, r do
        if math.max(math.abs(gx), math.abs(gy)) == r then
          if B25.is_sic_cluster_safe(gx, gy, occupied_map, opts, extra_cell_check) then
            return gx, gy
          end
        end
      end
    end
  end
  return nil, nil
end

-- ===========================================================================
-- BLUEPRINT IMPORT, STAMPING & DEBUG HELPERS
-- ===========================================================================
function B25.get_tile_world_center(island_origin, gx, gy)
  return {
    x = island_origin.x + (gx * B25.TILE_SIZE),
    y = island_origin.y + (gy * B25.TILE_SIZE)
  }
end

function B25.import_entities(key)
  local mod = B25.MODULES[key]
  if not (mod and mod.bp and mod.bp ~= "") then return nil end

  local inv = game.create_inventory(1)
  local stack = inv[1]
  local status = stack.import_stack(mod.bp)
  local entities = nil
  if status and status >= 0 and stack.valid_for_read and stack.is_blueprint then
    entities = stack.get_blueprint_entities()
  end
  inv.destroy()
  return entities
end

-- Stamps one Stage 2.5 tile as force ghosts at `world_pos`.
function B25.stamp_tile(surface, force, key, world_pos, opts)
  local mod = B25.MODULES[key]
  if not (mod and mod.bp and mod.bp ~= "") then return {} end
  opts = opts or {}

  local inv = game.create_inventory(1)
  local stack = inv[1]
  local status = stack.import_stack(mod.bp)
  if not (status and status >= 0 and stack.valid_for_read and stack.is_blueprint) then
    inv.destroy()
    return {}
  end

  local ghosts = stack.build_blueprint({
    surface         = surface,
    force           = force,
    position        = world_pos,
    direction       = opts.direction or defines.direction.north,
    flip_horizontal = opts.flip_horizontal == true,
    flip_vertical   = opts.flip_vertical == true,
    build_mode      = defines.build_mode.forced,
    raise_built     = true
  }) or {}

  inv.destroy()
  return ghosts
end

-- Attaches invisible hidden bus(es) + invisible pole under each Stage 2.5 tile
function B25.attach_power_grid(surface, force, world_pos, key)
  local mod = B25.MODULES[key]
  if not (mod and surface and surface.valid and world_pos) then return {}, nil end

  local buses = {}
  local bus_count = mod.power_buses or 0
  for _ = 1, bus_count do
    local bus = surface.create_entity({
      name        = "aom-ai-power-bus",
      position    = world_pos,
      force       = force,
      raise_built = false
    })
    if bus then
      bus.destructible = false
      table.insert(buses, bus)
    end
  end

  local pole = nil
  if mod.attach_power_pole then
    pole = surface.create_entity({
      name        = "aom-ai-power-pole",
      position    = world_pos,
      force       = force,
      raise_built = false
    })
    if pole then pole.destructible = false end
  end

  return buses, pole
end

-- Console-friendly audit (called via remote interface; no runtime require() needed)
function B25.audit_blueprints()
  for k, mod in pairs(B25.MODULES) do
    local inv = game.create_inventory(1)
    local st = inv[1]
    local ok = st.import_stack(mod.bp)
    local ents = (ok and ok >= 0 and st.is_blueprint) and (st.get_blueprint_entities() or {}) or nil
    local sg = st.blueprint_snap_to_grid
    game.print(string.format("[Stage 2.5] %s: ok=%s ents=%s snap=%s",
      k, tostring(ok), ents and #ents or "FAIL",
      sg and (sg.x .. "x" .. sg.y) or "NONE"))
    inv.destroy()
  end
end

-- Stamps a test 5-tile Fusion Cross centered around `player`'s current position
function B25.stamp_test_cross(player, opts)
  if not (player and player.valid) then return end
  local origin = {
    x = math.floor(player.position.x / B25.TILE_SIZE) * B25.TILE_SIZE + 8,
    y = math.floor(player.position.y / B25.TILE_SIZE) * B25.TILE_SIZE + 8
  }
  local total_ghosts = 0
  for _, step in ipairs(B25.get_cross_plan(0, 0, opts)) do
    local pos = B25.get_tile_world_center(origin, step.gx, step.gy)
    local ghosts = B25.stamp_tile(player.surface, player.force, step.key, pos, step)
    total_ghosts = total_ghosts + #ghosts
  end
  game.print(string.format("[Stage 2.5] Stamped test Fusion Cross at (%.0f, %.0f): %d ghosts.",
    origin.x, origin.y, total_ghosts))
end

-- Stamps a test Silicon Carbide + Clathrate Plastics cluster around `player`'s current position.
-- Pass `s2_bps` from ai-faction.lua to also stamp the paired Stage-2 water_extractor tiles.
function B25.stamp_test_sic_cluster(player, opts, s2_bps)
  if not (player and player.valid) then return end
  local origin = {
    x = math.floor(player.position.x / B25.TILE_SIZE) * B25.TILE_SIZE + 8,
    y = math.floor(player.position.y / B25.TILE_SIZE) * B25.TILE_SIZE + 8
  }
  local total_ghosts = 0
  for _, step in ipairs(B25.get_sic_cluster_plan(0, 0, opts)) do
    local pos = B25.get_tile_world_center(origin, step.gx, step.gy)
    local ghosts = {}
    if step.source == "s2" and s2_bps and s2_bps.stamp_module then
      ghosts = s2_bps.stamp_module(player.surface, player.force, step.key, pos, step.direction) or {}
    elseif step.source ~= "s2" then
      ghosts = B25.stamp_tile(player.surface, player.force, step.key, pos, step)
    end
    total_ghosts = total_ghosts + #ghosts
  end
  game.print(string.format("[Stage 2.5] Stamped test Silicon Carbide cluster at (%.0f, %.0f): %d ghosts.",
    origin.x, origin.y, total_ghosts))
end

return B25