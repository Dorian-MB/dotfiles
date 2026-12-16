require "nvchad.autocmds"

local au = vim.api.nvim_create_autocmd

-- recharge le fichier s'il a changé ailleurs (après lazygit, git checkout dans un autre terminal…)
au({ "FocusGained", "TermClose", "TermLeave" }, { command = "checktime" })

-- `q` ferme les fenêtres d'aide, la quickfix, checkhealth…
au("FileType", {
    pattern = { "help", "qf", "checkhealth", "man", "lspinfo" },
    callback = function(a)
        vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = a.buf, silent = true })
    end,
})

-- garde les folds et le curseur d'une ouverture à l'autre (pas pour les notebooks : le buffer est régénéré)
vim.opt.viewoptions = "folds,cursor"
local function view(cmd)
    return function(args)
        if vim.bo[args.buf].buftype == "" and not args.file:match "%.ipynb$" then
            vim.cmd("silent! " .. cmd)
        end
    end
end
vim.api.nvim_create_autocmd("BufWinLeave", { pattern = "?*", callback = view "mkview" })
vim.api.nvim_create_autocmd("BufWinEnter", { pattern = "?*", callback = view "loadview" })
-- le ftplugin lua de nvim 0.12 et les anciennes vues (loadview) remettent le foldexpr treesitter en local : on repasse par le nôtre
au({ "FileType", "BufWinEnter" }, {
    callback = function()
        vim.schedule(function()
            if vim.wo.foldexpr == "v:lua.vim.treesitter.foldexpr()" then
                vim.opt_local.foldexpr = "v:lua.require'folds'.expr()"
            end
        end)
    end,
})


-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.hl.hl_op()` (replaces vim.hl.on_yank(), deprecated in 0.13)
vim.api.nvim_create_autocmd("TextYankPost", {
    desc = "Highlight when yanking (copying) text",
    group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
    callback = function()
        vim.hl.hl_op()
    end,
})

