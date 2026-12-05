data:extend({
    {
        type = "int-setting",
        name = "orbital-strike-standard-delay",
        setting_type = "runtime-global",
        default_value = 12,
        minimum_value = 1,
        maximum_value = 120,
        order = "a"
    },
    {
        type = "int-setting",
        name = "orbital-strike-kinetic-delay",
        setting_type = "runtime-global",
        default_value = 3,
        minimum_value = 1,
        maximum_value = 120,
        order = "b"
    },
    {
        type = "int-setting",
        name = "orbital-strike-laser-delay",
        setting_type = "runtime-global",
        default_value = 3,
        minimum_value = 1,
        maximum_value = 120,
        order = "c"
    },
    {
        type = "bool-setting",
        name = "orbital-strike-pd-intercept-friendly",
        setting_type = "runtime-global",
        default_value = false,
        order = "d"
    }
})