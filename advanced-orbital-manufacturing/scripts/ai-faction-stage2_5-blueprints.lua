-- scripts/ai-faction-stage2_5-blueprints.lua
-- Stage 2.5 Fusion Power & Silicon Carbide Processing blueprint registry,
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
  hallucination_scrubbing     = 60,
  cybernetics_array           = 60,
  robotics_array              = 60,
  crushing_array              = 60,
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

-- Tiles carrying water pipes on N/S edges that should not abut plasma or molten N/S edges
B25.NS_WATER_TILE_KEYS = {
  water_extractor          = true,
  compute_array            = true,
  dataset_array            = true,
  silicon_carbide_casting  = true,
  silicon_casting          = true,
  silicon_chip_manufactory = true
}

-- Molten regolith silicon-carbide-pipe tiles that MUST NEVER touch any water tile
B25.MOLTEN_REGOLITH_TILE_KEYS = {
  smelting_array              = true,
  foundry_regolith_separation = true
}

-- Any tile that carries water on any edge (for strict molten-tile exclusion checks)
B25.WATER_CARRYING_TILE_KEYS = {
  water_extractor          = true,
  compute_array            = true,
  dataset_array            = true,
  silicon_chip_manufactory = true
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
  -- SILICON CARBIDE & SILICON CHIP PROCESSING CHAIN
  -- -------------------------------------------------------------------------
  crushing_array = {
    label = "Crushing Array",
    -- Bot-fed wildcard tile (no exterior fluid connections).
    bp = "0eNrdXNtuo0gQ/Zd+xqOupm9Ymi9ZjSLHIQlaGzxcoh1F/vdt7Izj2DDbfYCV4C1jQ9WpQ1Wf7mLK7+xx16SHMstrtn5n2bbIK7b+651V2Uu+2bWf5Zt9ytZsWzbVa1qyY8Sy/Cn9h63p+CNiaV5ndZaebzr949dD3uwf3ZVrim5vjtihqNz1Rd5adjZWNv6mIvbL/WWEcLafsjLdni+QEXN/Z4fWQJm+FLusfl2dLGX5C/v95cPPZuO+cRZYXpR7h/kY3SERgUj4ZEjiMCRkJ0MiA5HoyZCoQCRyMiQ6EMl0GWsCkUyXsTYMCZ8uY5MLksdm9/cqy6u0rLvx0NWq8k19RdQ+tfu1ikPG6da47LJNkG3uB1wgxinxAh5Dtq0fcAkZN17AFWRb+wHXkHHlBdxAtqUfcAsZj72AQ8VJfsUpoOIkr+IUUHGSX3EKqDi5V3EKqDi5X3EKqDi5V3GKz+LcuMve0tWhLN6yp7RcbV/Tqu7ywb+u511WP6uyTH82zo6nvXOWfNzz8Jzt3I1Ve2F1DuK8tf29543Y5Yovn15cnxXO+bxTtIhti/1hU27qwuFl308fNO3Gm7hL8Gx/KEoHoCz27T2b5i2r2PFHu8m+gHPfPTw2z88n/3XZpJ1MmEH88h5+Lcbvh9Isid9kCL8ndew6GHCQX7M0fmMaxK/u4VeA/KrF8RsP4lf28CtBfuPF8TtI36hH32JQ32hx+hYP0jfq0bcY1De+OH2LB+kb79E3CeobX5y+Sf8Th0n+0MdwC+4+K8sW7MlVhycBeaL7I8J/u/oUlcrxt3lJex/utSs+xcNdVZv8KfAJ/+H5dj5DiYQ7zV74/whXIYl03wjySFkNeTJIyhrIlQaCspAnhQSVQIkpZ5qYikPhxnMNF5IOAqRDQdJBiHSoGHLFgaAk4um+HecTlEIS86M7N8PE1FC4Zq7hGv9w7QLC9XkHaOxtR3Wkt8NJiHOyozrXPMi5Gtc5BTkX4zoXIc4vp+CRnAecJsz860sHnCb0AsL1+Q8fRk+znGgd4nzs5cQEOR95ObFBzkdeTpIQ5yMvJybglKDmX18m4JQgBzWYjIA8IacEEyAJcv4NJiORcGfbYDIKSSSkwWQ05AlpMBkDuQIaTMZCnpAGk0mgxJxrg8lyKNy5NpgsJB1Ig8lC0gE1mGwMuQIaTFYinqAGk1VIYs62wWQ1FO5ct3DWBLwtNfHtJm5Bb0utDX4bfc0Hdb+NtgnIL18avwkfwu9pw9lllTB+yS6OXzGIX9PDbwzyqxfHrxzEr+rhV4H8ysXxqwfxG/fwC+obLU7fkkH6Rj36loD6RovTt5M1nGDeI3DEQYXjdnkMD5I4bvoYDji2ifB5PwlZ9xv44woy7jnxxzVi3XPkjxvIuOfMH7eQdb+hP55Axj2n/gImRK+t+439BYyIXhv3nPsLmBG9tu43+EdQmXpO/hFBZUqec7lQmXrO/hFBZeo3/EcElann9B8RVKZ+439EXq8Cee/vQrTZPNabQRI8EAyfEgyFgbn9dYhxwYhAMHpKMHEgGDklGBkIZtIEVoFgJk1gHQaGj5bAbtea1Wm7k/38QZuIvbmN68mw0iJRUiguRKxdDR//BRUqdwU=",
    edges = {},
    power_buses = 1,
    attach_power_pole = true,
    can_flip_horizontal = true,
    can_flip_vertical   = true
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
    -- Connects N/S to water tiles; connects E/W to foundry_regolith_separation or casting tiles.
    bp = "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",
    edges = {
      north = "water",
      south = "water",
      east  = "molten-silicon",
      west  = "molten-silicon"
    },
    power_buses = 2,
    attach_power_pole = true,
    can_flip_horizontal = false,
    can_flip_vertical   = false
  },

  silicon_casting = {
    label = "Silicon Casting",
    -- Connects N/S to water tiles; chains E/W indefinitely off foundry_regolith_separation or casting tiles.
    bp = "0eNrdnOtO60gMgN8lv9uj8dwHaZ9khVApAaLT20latAj13Teh20OBmcaxc1aaiD8Q0s/xxPa49sy8FferQ7mrq82+uHkrquV20xQ3f78VTfW0Way6a5vFuixuisftYfNQvxbHWVFtHsp/ihs43s6KcrOv9lV5+tD7H693m8P6vqzbG2bnDzfVcv5cPT3Pd3XZNIe6nLewsn6qO+h8V+3KYlbstk2L2m46oS1+DkL+MLPitf3VCf3DtJIfqrpcnu7Rx9k3gfJD4H5bL57K+fK5bPZ9bPXOrstfh/bmu8dqtS/rpruzOQk7KXfWelb8vuPT1f8k7w519ViVD/OmWnXD2Qr/dVis2sds/7nZ1ut2VGfFcrveLepF+5Tt1b/eLxy6V9ByqvVuW7ePUW/X3ScWh5eqKY637U9EY/Vb7uNq0Q5rs18sf17X1wb3dSxBRtCagrYotKG8JxtEvu/JjuYK1geMK7grApNC4LO/RbCeiVVxbGBhTxYdwYJgcm2CC0yuSHAlj/tuGjGu4pqfuBKJoy4OekSRCmPx8BFVznNVD1Z8xfouuiy7B7oplotmP48EidMNd99iReyJLOV1in6zdkxuyqz9sBG04fRi1lVddwFyXx/KkUcwjGZF5+mjL4UQ40n8HqmjriIBPR2G8NUPs5wNJSHOXaqemEWk4mCT7iY1D5vwNml42MQcIi3Bms6mmqc1ObzGfhr+43lB6nIYFC5GETK0DylJ11KCh024loKxxicya0THR0mCDWbtdUrhNXaT8DqlSRrLjDX+mKLuD6uf82rTlHX7cD0aA85lLLLAcIlGeqMbjLYBl6wpT0B7HJoSY11vjNWCh03EWA2EgTC4ypMkoHFfS7UioHFTpNYEZ7FBfod//kYVE2UIkcgGyDcSaUvSOOOKoXYUjXPOKDQ3q7UD2wU64IfYTqJdYARJ44xTGPMheNE+60s75dXbl6o1JpTmEJ/8DKWAYT+nMTGs4mBPKUwMq3lYn8AaHjaRrxjLwybyFeN4WJPAeh420WcxgYdNVMisYHjDKVeJUYEQVbJOR6wkaZxzA1ONNTkjG5iWErRMbwPTGqYeprcMbQfkqmYSk6x1JI1zDgDoMoC5UryI2n0YTI7ULqJLAgSB7FFk4PhqMhNwkodNZAJOEcbBoMZBjxVcIvUMHxNoxhOYiGaOEs3OZY0sfds5ksYZRzPnxzMjgbLbwPLs1DoXTyl16v5FT9x2ku7NGfyAhFJPImfwiqRxxl7msSsqL/XFNTy8GYzGNjy8JaBxDQ/vOO6aTBu852ETaYMPhIHANTyCGCvAIPOGAOMJTC3ppES0rPOGoEgaZxzRgh7PjFB5QzAs107lDYG5PLvzgWHLY8OAHFNNovUQPEnjnONBGF5sVb2tBxCUJFf19h5AAIebbD6AkDyuT3EVj5vcM6B53NTiamF4XJPiWh5Xp7iOx1Uprme4RbIHASIQ4kvWsy+AIKksclYZxpqpsavzAQYksnISCx0BFElllbPKmqSyzFnlAas75ZXVnbp3vRoAuoggB7ZLANxgNLJfAuAJaI9DUwqgsj95kYLHTSUvEghDgeqZgJQEtMahFQGN22woNcF5Iqs943BDCEZ55zJDti1NY0s4DNm3JCexwhPYG5dg4BJPkAO+FsA0UhnSpirEZnoFPG5qbhmydwqm4fpKjeUHyNVUoChVDdHbGgVleNxUlUBZDveKETseN2nEnsdNVeVIm4JE/4kQmtly8mH4iRAwnkhckna5kSh5oMEl9o+fCKEJRUvfv0UdtOZxU2atzaAR/B9OhNB2LCtCnggB2o0mEVtz0vhmiZ/GlnbQhEDnff9EYgSHm/Y4AzxuyuMoW0u8759IjCKYVN7fNgy+puensUUdDHNB6OU44La9gsHW9ry7cgRd/EQnR0BbHNqPNVDYIyLABII5ZuSBt+1/92V3+eNMyVnx0j7Lu2bGymC0NEJKZaU4Hv8FjmsiWw==",
    edges = {
      north = "water",
      south = "water",
      east  = "molten-silicon",
      west  = "molten-silicon"
    },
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
-- molten regolith pipes, and N/S water-pipe edges.
function B25.is_cross_placement_safe(center_gx, center_gy, occupied_map, opts, extra_cell_check)
  occupied_map = occupied_map or {}
  local plan = B25.get_cross_plan(center_gx, center_gy, opts)

  local CARDINAL = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
  local NS_ONLY  = { { 0, 1 }, { 0, -1 } }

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
        if type(nb) == "string" and B25.NS_WATER_TILE_KEYS[nb] then
          return false, "water_edge_touch"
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
-- SILICON CARBIDE CLUSTER PLANNER (MOLTEN + WATER-SAFE LAYOUT)
-- ===========================================================================
-- Anchored on `foundry_regolith_separation` at (center_gx, center_gy):
--   (0,  0) = foundry_regolith_separation  (NO water on any cardinal side)
--   (0, +1) = smelting_array               (connects N/S east-biased molten regolith; NO water)
--   (+1, 0) = silicon_carbide_casting      (connects W to foundry, N to water_extractor)
--   (-1, 0) = silicon_casting              (connects E to foundry, N to water_extractor)
--   (+1,-1) = water_extractor (Stage 2)    (feeds silicon_carbide_casting North edge)
--   (-1,-1) = water_extractor (Stage 2)    (feeds silicon_casting North edge)
--   (-1,+1) = crushing_array               (pipe-free wildcard tucked next to smelting)
--   (-1,-2) = silicon_chip_manufactory     (reuses (-1,-1) water_extractor North edge)
-- Note: `ion_implanted_silicon_chips` stacks separately on the North tip of the Ion-Beam spire.
function B25.get_sic_cluster_plan(center_gx, center_gy, opts)
  opts = opts or {}
  local include_water    = (opts.include_water ~= false)
  local include_crushing = (opts.include_crushing ~= false)
  local include_chip_mfg = (opts.include_chip_mfg ~= false)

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

  return plan
end

-- Checks that a Silicon Carbide cluster has clear cells AND that neither `smelting_array`
-- nor `foundry_regolith_separation` touches any water, plasma, or ion-beam tile.
function B25.is_sic_cluster_safe(center_gx, center_gy, occupied_map, opts, extra_cell_check)
  occupied_map = occupied_map or {}
  local plan = B25.get_sic_cluster_plan(center_gx, center_gy, opts)

  local CARDINAL = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
  local NS_ONLY  = { { 0, 1 }, { 0, -1 } }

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
             or B25.ION_BEAM_TILE_KEYS[nb] then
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

-- Stamps a test Silicon Carbide cluster around `player`'s current position.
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