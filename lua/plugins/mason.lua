-- Mason instala los servidores de lenguaje (gopls ya lo tienes instalado).
-- mason-lspconfig hace de puente: detecta lo que instaló Mason y lo activa
-- usando la configuración que trae nvim-lspconfig.
return {
  {
    "mason-org/mason.nvim",
    opts = {},
  },
  {
    "mason-org/mason-lspconfig.nvim",
    -- Estos plugins se cargan ANTES que este, para que `vim.lsp.config`
    -- encuentre la configuración de gopls y las capacidades de nvim-cmp.
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
      "hrsh7th/cmp-nvim-lsp",
    },
    opts = {
      -- Si algún día no está, se instala solo. (No borra nada.)
      ensure_installed = { "gopls" },
      -- Activa automáticamente los servidores instalados por Mason.
      automatic_enable = true,
    },
    config = function(_, opts)
      -- 1. Decirle al LSP que nvim-cmp puede mostrar más tipos de sugerencias
      --    (snippets, sugerencias de imports, etc.). Sin esto gopls envía
      --    menos información y el autocompletado se queda cojo.
      local capabilities = require("cmp_nvim_lsp").default_capabilities(
        vim.lsp.protocol.make_client_capabilities()
      )
      vim.lsp.config("*", { capabilities = capabilities })

      -- 2. Ajustes propios de gopls. El resto (cómo arrancarlo, en qué
      --    archivos, etc.) ya viene de nvim-lspconfig.
      vim.lsp.config("gopls", {
        settings = {
          gopls = {
            completeUnimported = true, -- sugiere paquetes aún no importados
            usePlaceholders = true,   -- rellena argumentos con placeholders
            staticcheck = true,       -- análisis extra de código
            analyses = {
              unusedparams = true,
            },
          },
        },
      })

      -- 3. Arrancar el puente Mason <-> LSP con las opciones de arriba.
      require("mason-lspconfig").setup(opts)

      -- 4. Atajos que solo existen cuando un LSP está conectado al buffer.
      --    (Neovim 0.12 ya trae por defecto K, gra, grn, grr, etc.)
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("lsp_keymaps", { clear = true }),
        callback = function(event)
          local map = function(mode, keys, action, desc)
            vim.keymap.set(mode, keys, action, {
              buffer = event.buf,
              silent = true,
              desc = "LSP: " .. desc,
            })
          end

          map("n", "gd", vim.lsp.buf.definition, "ir a la definición")
          map("n", "gD", vim.lsp.buf.declaration, "ir a la declaración")
          map("n", "<leader>f", function()
            vim.lsp.buf.format({ async = true })
          end, "formatear con gopls")
        end,
      })
    end,
  },
}
