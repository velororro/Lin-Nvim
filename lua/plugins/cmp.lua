-- nvim-cmp = el menú de autocompletado.
-- Las "sources" son los sitios de donde saca las sugerencias:
--   nvim_lsp -> gopls (funciones, tipos, campos, imports...)
--   luasnip -> fragmentos de código (snippets)
--   buffer  -> palabras que ya aparecen en el archivo abierto
--   path    -> rutas de archivos/carpetas
return {
  "hrsh7th/nvim-cmp",
  dependencies = {
    "hrsh7th/cmp-nvim-lsp",      -- conecta gopls con nvim-cmp
    "hrsh7th/cmp-buffer",
    "hrsh7th/cmp-path",
    "L3MON4D3/LuaSnip",          -- motor de snippets (nvim-cmp lo necesita)
    "saadparwaiz1/cmp_luasnip",  -- fuente de snippets para nvim-cmp
    "rafamadriz/friendly-snippets", -- snippets listos para usar (también Go)
  },
  config = function()
    local cmp = require("cmp")
    local luasnip = require("luasnip")

    -- Cargar los snippets de friendly-snippets.
    require("luasnip.loaders.from_vscode").lazy_load()

    cmp.setup({
      -- Cómo se inserta un snippet cuando lo eliges.
      snippet = {
        expand = function(args)
          luasnip.lsp_expand(args.body)
        end,
      },

      -- Atajos dentro del menú de sugerencias.
      mapping = cmp.mapping.preset.insert({
        ["<C-Space>"] = cmp.mapping.complete(),          -- forzar el menú
        ["<C-e>"] = cmp.mapping.abort(),                 -- cerrar el menú
        ["<CR>"] = cmp.mapping.confirm({ select = true }), -- aceptar resaltada
        ["<C-d>"] = cmp.mapping.scroll_docs(4),
        ["<C-u>"] = cmp.mapping.scroll_docs(-4),
        -- Tab = siguiente sugerencia; si no hay menú, avanzar en el snippet.
        ["<Tab>"] = cmp.mapping(function(fallback)
          if cmp.visible() then
            cmp.select_next_item()
          elseif luasnip.expand_or_jumpable() then
            luasnip.expand_or_jump()
          else
            fallback()
          end
        end, { "i", "s" }),
        ["<S-Tab>"] = cmp.mapping(function(fallback)
          if cmp.visible() then
            cmp.select_prev_item()
          elseif luasnip.jumpable(-1) then
            luasnip.jump(-1)
          else
            fallback()
          end
        end, { "i", "s" }),
      }),

      -- Prioridades: se muestran todas, pero gopls va primero.
      sources = cmp.config.sources({
        { name = "nvim_lsp", priority = 1000 },
        { name = "luasnip", priority = 750 },
        { name = "buffer", priority = 500 },
        { name = "path", priority = 250 },
      }),
    })
  end,
}
