return {
    -- text objects that search ahead: `ci(` works with the cursor before the
    -- parentheses, plus `ia`/`aa` (argument), `if`/`af` (function call), `q` (any quote)
    "nvim-mini/mini.ai",
    version = "*",
    event = "VeryLazy",
    -- "last" moved off il/al: nvim 0.13 uses them (inner line / whole buffer)
    opts = { mappings = { around_last = "aN", inside_last = "iN" } },
}
