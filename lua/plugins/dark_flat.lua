return {
    {
        "sekke276/dark_flat.nvim",
        lazy = false,
        priority = 1000,
        config = function()
            -- load colorscheme here
            vim.cmd([[colorscheme dark_flat]])
        end,
    },
}
