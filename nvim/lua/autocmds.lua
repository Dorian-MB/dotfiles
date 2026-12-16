require "nvchad.autocmds"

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
