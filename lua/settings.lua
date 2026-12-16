local global = vim.g
local o = vim.opt

-- Editor options
vim.g.mapleader = " "
--
o.nu = true
o.rnu = true
--
o.inccommand = "split"
--
o.ignorecase = true
o.smartcase = true
--
o.cmdheight = 0
o.laststatus = 0
--
vim.g.netrw_banner = 0

--mappings
vim.keymap.set("n", "<leader>a", "ggVG", { noremap = true }) -- select all
vim.keymap.set("n", "<Tab>", vim.cmd.bnext)
