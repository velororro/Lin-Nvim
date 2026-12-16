-- comandos de usuario

-- listchars
vim.api.nvim_create_user_command("L", "set list!", {
    desc = "Toggle invisible characters"
})

-- rename
vim.api.nvim_create_user_command("Ren", function(opts)
    local old_name = vim.api.nvim_buf_get_name(0)
    local new_name = vim.fn.fnamemodify(old_name, ":h") .. "/" .. opts.args

    if old_name == "" then
        vim.notify("El buffer no tiene un archivo asociado", vim.log.levels.ERROR)
        return
    end

    if vim.fn.filereadable(new_name) == 1 then
        vim.notify("El archivo ya existe", vim.log.levels.ERROR)
        return
    end

    local success, err = vim.uv.fs_rename(old_name, new_name)

    if not success then
        vim.notify("Error al renombrar: " .. err, vim.log.levels.ERROR)
        return
    end

    vim.cmd("file " .. vim.fn.fnameescape(new_name))
    vim.notify("Archivo renombrado correctamente", vim.log.levels.INFO)
end, {
    nargs = 1,
    complete = "file",
    desc = "Renombrar archivo actual",
})

-- Terminal
-- Comando :Te para abrir una terminal compacta en la parte inferior
vim.api.nvim_create_user_command("Te", function()
    vim.cmd("botright 12split | term")
    vim.cmd("startinsert") -- Entra automáticamente en modo insertar para escribir directo
end, { desc = "Abre la terminal abajo con altura reducida" })
