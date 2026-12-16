require "nvchad.options"

-- add yours here!

local o = vim.o
o.cursorlineopt = "both" -- to enable cursorline!

-- relativenumber by default
vim.opt.nu = true
vim.opt.relativenumber = true

-- 4 space indent
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true

vim.opt.wrap = false
vim.opt.hlsearch = false
vim.opt.incsearch = true

vim.opt.termguicolors = true

-- stop scrolling 8 line before the end/top
vim.opt.scrolloff = 8
-- comme scrolloff, mais à l'horizontale
vim.opt.sidescrolloff = 8 
vim.opt.colorcolumn = "100" --trait vertical pour voir où la ligne devient trop longue
-- défilement plus doux quand les lignes sont repliées
vim.opt.smoothscroll = true

-- mouse scroll smother
vim.opt.mousescroll = "ver:1,hor:2"

-- rend visibles les tabulations et les espaces en fin de ligne
vim.opt.list = true

-- undo default nvchad setting
vim.g.loaded_python3_provider = 0 -- ex: necessaire pour molten.nvim
vim.g.python3_host_prog = vim.fn.expand "~/.venvs/nvim/bin/python"

-- Auto fold
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevelstart = 99   -- tout est déplié à l'ouverture




