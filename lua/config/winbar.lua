local o = vim.opt

-- barra de estado
o.winbar = "  %f%{&modified ? ' •' : ''} %h%w%r %=%(%l - %c%) "
-- en uso
vim.api.nvim_set_hl(0, "WinBar", {
    fg = "#CFCFCF",
    bg = "#2C2C2C",
    bold = true
})
-- no en uso
vim.api.nvim_set_hl(0, "WinBarNC", {
    fg = "#CFCFCF",
    bg = "#18191A"
})

-- Colores según el modo
local mode_colors = {
    v = "DiagnosticWarn",
    V = "DiagnosticWarn",
    ["\22"] = "DiagnosticWarn",
    c = "DiagnosticInfo",
    R = "DiagnosticHint",
}

-- Grupo de autocmds
local mode_group = vim.api.nvim_create_augroup("ModeColorChanger", {
    clear = true,
})

-- Guardar colores originales
local normal_winbar_highlight

local function save_winbar_highlight()
    normal_winbar_highlight = vim.api.nvim_get_hl(0, {
        name = "WinBar",
        link = false,
    })
end

-- Actualizar Winbar
local function update_winbar()
    local mode = vim.fn.mode():sub(1, 1)

    -- Estado real del archivo
    local modified = vim.bo.modified

    -- Cursiva mientras se está insertando
    -- o existen cambios sin guardar
    local italic = mode == "i" or modified

    -- Obtener color según el modo
    local group = mode_colors[mode]
    local fg

    if group then
        local hl = vim.api.nvim_get_hl(0, {
            name = group,
            link = false,
        })

        fg = hl.fg
    end

    -- Construir apariencia
    local highlight = vim.tbl_extend("force",
        normal_winbar_highlight,
        {
            italic = italic,
            bold = group ~= nil,
        }
    )

    if fg then
        highlight.fg = fg
    end

    vim.api.nvim_set_hl(0, "WinBar", highlight)
end

-- Entrar y salir de Insert
vim.api.nvim_create_autocmd({
    "InsertEnter",
    "InsertLeave",
}, {
    group = mode_group,
    callback = update_winbar,
})

-- Cambios en el contenido (incluye undo)
vim.api.nvim_create_autocmd({
    "TextChanged",
    "TextChangedI",
}, {
    group = mode_group,
    callback = update_winbar,
})

-- Guardar archivo
vim.api.nvim_create_autocmd("BufWritePost", {
    group = mode_group,
    callback = update_winbar,
})

-- Cambiar de buffer o ventana
vim.api.nvim_create_autocmd({
    "BufEnter",
    "WinEnter",
}, {
    group = mode_group,
    callback = update_winbar,
})

-- Cambiar colorscheme
vim.api.nvim_create_autocmd("ColorScheme", {
    group = mode_group,
    callback = function()
        save_winbar_highlight()
        update_winbar()
    end,
})

-- Detectar cambios entre modos
vim.api.nvim_create_autocmd("ModeChanged", {
    group = mode_group,
    pattern = "*",
    callback = update_winbar,
})

-- Inicializar
save_winbar_highlight()
update_winbar()
