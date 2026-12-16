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

-- Edition
vim.opt.virtualedit = "block"      -- en Ctrl-v, le curseur peut aller au-delà de la fin de ligne
vim.opt.jumpoptions = "stack,view" -- Ctrl-o/Ctrl-i se comportent comme le back/forward

-- Affichage
vim.opt.winborder = "rounded"
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
vim.opt.list = true -- rend visibles les tabulations et les espaces en fin de ligne
vim.opt.diffopt:append "algorithm:histogram"

-- stop scrolling 8 line before the end/top
vim.opt.scrolloff = 8
-- comme scrolloff, mais à l'horizontale
vim.opt.sidescrolloff = 8 
vim.opt.colorcolumn = "100" --trait vertical pour voir où la ligne devient trop longue
-- défilement plus doux quand les lignes sont repliées
vim.opt.smoothscroll = true

-- mouse scroll smother
vim.opt.mousescroll = "ver:1,hor:2"

-- utilisé par jupynb pour lancer le kernel (le provider python reste désactivé par NvChad)
vim.g.python3_host_prog = vim.fn.expand "~/.venvs/nvim/bin/python"

-- Auto fold
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.require'folds'.expr()" -- treesitter + folds manuels (zf)
vim.opt.foldlevelstart = 99     -- tout est déplié à l'ouverture
vim.opt.foldtext = ""           -- la ligne repliée garde sa coloration au lieu d'un "+-- 12 lines" gris
vim.opt.fillchars:append { fold = " ", foldopen = "\239\132\135", foldclose = "\239\132\133", foldsep = "│" } -- nf-fa-angle_down / angle_right
vim.opt.foldcolumn = "1"   -- colonne à gauche avec des flèches cliquables pour plier/déplier: "1"/"auto:X"

-- limite l'auto-completion
vim.opt.pumheight = 12

