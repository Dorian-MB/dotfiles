require "nvchad.mappings"
vim.keymap.del("n", "<leader>h")
vim.keymap.del("n", "<leader>v")

-- add yours here

local map = vim.keymap.set

-- in insert mode <C-^> toggles the keymap language, so leave insert for one command
map("n", "<C-Tab>", "<C-^>", { desc = "Switch to previous file" })
-- `:e #` also work
map("i", "<C-Tab>", "<C-o><C-^>", { desc = "Switch to previous file" })

map("i", "jk", "<ESC>")

map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")

map("n", "<C-u>", "<C-u>zz")
map("n", "<C-d>", "<C-d>zz")

map("v", "J", ":m '>+1<CR>gv=gv", { desc = "move down the selected line" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "move up the selected line" })

-- Ghostty (macos-option-as-alt) sends these as <Esc>b / <Esc>f (the classic
-- readline word-jump convention), not as <M-Left>/<M-Right>.
map("i", "<M-b>", "<C-o>b", { desc = "move cursor to the begening of the word" })
map("i", "<M-f>", "<C-o>e<C-o>l", { desc = "move cursor to the end of the word" })
map("i", "<M-BS>", "<Esc>dbx`[i", { desc = "delete to the begening of the word" })
map("i", "<M-Del>", "<Esc>lde`[i", { desc = "delete to the end of the word" })
map("i", "<C-BS>", "<Esc>d0x`[i", { desc = "delete to the begening of the line" })
map("i", "<C-Del>", "<Esc>lD`[a", { desc = "delete to the end of the line" })

-- Find and replaced
map(
    "n",
    "<leader>R",
    ":%s/\\<<C-r><C-w>\\>/<C-r><C-w>/gc<Left><Left><Left>",
    { desc = "Find and Replace current word curent file" }
)
map(
    "n",
    "<leader>rr",
    ":.,$s/\\<<C-r><C-w>\\>/<C-r><C-w>/gc<Left><Left><Left>",
    { desc = "Find and Replace current word from current position to the end" }
)
map(
    "n",
    "<leader>rf",
    ":.,$s///gc<Left><Left><Left><Left>",
    { desc = "Find and Replace commande from current position to the end" }
)
-- Find and replace (visual mode)
map("v", "<leader>R", [["zy:%s/<C-r>z//gc<Left><Left><Left>]], { desc = "Find and Replace selection (whole file)" })
map(
    "v",
    "<leader>rr",
    [["zy:.,$s/<C-r>z//gc<Left><Left><Left>]],
    { desc = "Find and Replace selection from current position to the end" }
)

map("n", "<leader>G", "<cmd>tabnew<cr>")


-- NvChad maps <C-l> to "window right", which hides the 0.13 multicursor clear (CTRL-L):
-- clear the cursors when there are some, otherwise keep the window move
local mc_ns = vim.api.nvim_create_namespace "nvim.multicursor"
map("n", "<C-l>", function()
    if #vim.api.nvim_buf_get_extmarks(0, mc_ns, 0, -1, { limit = 1 }) > 0 then
        vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
    else
        vim.cmd.wincmd "l"
    end
end, { desc = "Clear multicursors, else switch window right" })
-- tuios swallows ctrl+click (ctrl+drag moves a pane, not configurable): alt+click toggles a cursor
map("n", "<A-LeftMouse>", "<C-LeftMouse>", { desc = "Toggle a multicursor at the click" })

map({ "i", "n", "t" }, "<A-i>", function()
    require("nvchad.term").toggle { pos = "float", id = "floatTerm" }
end, { desc = "terminal toggle floating term" })

map({ "i", "n", "t" }, "<A-o>", function()
    require("nvchad.term").toggle { pos = "sp", id = "htoggleTerm" }
end, { desc = "terminal toggleable horizontal term" })

-- NvChad's default also passes hidden=true, which pulls in .venv & co
map("n", "<leader>fa", "<cmd>Telescope find_files follow=true no_ignore=true<CR>", { desc = "telescope find all files (ignored, not hidden)" })
map("n", "<leader>fA", "<cmd>Telescope find_files follow=true no_ignore=true hidden=true<CR>", { desc = "telescope find all files (ignored + hidden)" })
map("n", "<leader>fg", "<cmd>Telescope live_grep<CR>", { desc = "telescope live grep" })
map("n", "<leader>fw", "<cmd>Telescope grep_string<CR>", { desc = "telescope current word" })
map("n", "<leader>fc", "<cmd>Telescope commands<CR>", { desc = "telescope commands" })
map("n", "<leader>fr", "<cmd>Telescope resume<CR>", { desc = "telescope resume" })
map("n", "<leader>fd", "<cmd>Telescope diagnostics<CR>", { desc = "telescope diagnostics" })
map("n", "<leader>fb", "<cmd>Telescope live_grep grep_open_files=true<CR>", { desc = "telescope live grep (open buffers)" })
map("n", "<leader>fB", "<cmd>Telescope buffers<CR>", { desc = "telescope find buffers" })
map("n", "<leader>gb", "<cmd>Telescope git_branches<CR>", { desc = "git telescope branches" })
map("n", "<leader>ds", "<cmd>Telescope lsp_document_symbols<CR>", { desc = "telescope document symbole" })
map("n", "<leader>ws", "<cmd>Telescope lsp_workspace_symbols<CR>", { desc = "telescope document symbole" })

-- en mode diff, garde le ]c / [c natif ; dans les .ipynb, le mapping local de jupynb prend le dessus
map("n", "]c", function()
    if vim.wo.diff then
        vim.cmd.normal { "]c", bang = true }
    else
        require("gitsigns").nav_hunk "next"
    end
end, { desc = "Next git hunk" })
map("n", "[c", function()
    if vim.wo.diff then
        vim.cmd.normal { "[c", bang = true }
    else
        require("gitsigns").nav_hunk "prev"
    end
end, { desc = "Prev git hunk" })

-- map('n', '<leader>k', vim.lsp.buf.hover, { desc = "Afficher la description (LSP)" })

-- ---- Notebooks (.ipynb) : voir jupynb.nvim/README.md
-- Les raccourcis sont locaux aux buffers notebook (definis par jupynb.nvim) :
--   <C-CR> executer la cellule, <S-CR> executer + cellule suivante,
--   <M-CR> executer + inserer une cellule, ]c / [c cellule suivante / precedente,
--   <leader>j + touche pour tout le reste (:Jupynb <Tab> liste les commandes)

-- folds manuels par-dessus l'auto-fold treesitter (voir lua/folds.lua)
map({ "n", "x" }, "zf", function()
    vim.o.operatorfunc = "v:lua.require'folds'.op"
    return "g@"
end, { expr = true, desc = "Fold manuel" })
map("n", "zF", function() require("folds").zF() end, { desc = "Fold manuel de [count] lignes" })
map("n", "zd", function() require("folds").delete() end, { desc = "Supprimer le fold manuel" })
map("n", "zE", function() require("folds").clear() end, { desc = "Supprimer tous les folds manuels" })
