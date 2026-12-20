-- Configuración global de diagnósticos (W / E de gopls y otros LSP)
vim.diagnostic.config({
  severity_sort = true,
  signs = true,
  underline = true,
  update_in_insert = false,
  virtual_text = false, -- déjalo en true si también quieres un resumen al final de la línea
  float = {
    --border = "rounded",
    source = "if_many", -- muestra si viene de gopls u otra fuente
    header = "",
    prefix = "",
  },
})

-- Atajos para inspeccionar y navegar errores/warnings
vim.keymap.set("n", "<leader>e", function()
  vim.diagnostic.open_float(nil, { focus = false, scope = "cursor" })
end, { desc = "Ver diagnóstico" })

vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, { desc = "Diagnóstico anterior" })
vim.keymap.set("n", "]d", vim.diagnostic.goto_next, { desc = "Diagnóstico siguiente" })
vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Lista de diagnósticos" })
