vim.g.mapleader = " "

local map = vim.keymap.set

map("n", "<leader>pv", vim.cmd.Ex, { desc = "File explorer" })

local function new_file()
    vim.ui.input({ prompt = "New file: ", completion = "file" }, function(path)
        if not path or path == "" then return end
        vim.cmd.edit(vim.fn.fnameescape(path))
    end)
end
map("n", "<leader>n", new_file, { desc = "New file" })

local function save_as()
    vim.ui.input({ prompt = "Save as: ", default = vim.fn.expand("%"), completion = "file" }, function(path)
        if not path or path == "" then return end
        vim.cmd.saveas(vim.fn.fnameescape(path))
    end)
end
map("n", "<leader>w", vim.cmd.write, { desc = "Save (same as :w)" })
map("n", "<leader>W", save_as, { desc = "Save as (same as :saveas name)" })
map("n", "<leader>q", "<cmd>confirm quit<CR>", { desc = "Exit (same as :q)" })

map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

map("n", "J", "mzJ`z", { desc = "Join lines, cursor stays" })
map("n", "<C-d>", "<C-d>zz", { desc = "Half page down, centred" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half page up, centred" })
map("n", "n", "nzzzv", { desc = "Next match, centred" })
map("n", "N", "Nzzzv", { desc = "Previous match, centred" })

map("x", "<leader>p", [["_dP]], { desc = "Paste over selection, keep what was copied" })
map({ "n", "v" }, "<leader>y", [["+y]], { desc = "Copy to system clipboard" })
map("n", "<leader>Y", [["+Y]], { desc = "Copy line to system clipboard" })
map({ "n", "v" }, "<leader>d", [["_d]], { desc = "Delete without copying" })

map("i", "<C-c>", "<Esc>", { desc = "Leave insert mode" })
map("n", "Q", "<nop>")

map("n", "<C-k>", "<cmd>cnext<CR>zz", { desc = "Next quickfix entry" })
map("n", "<C-j>", "<cmd>cprev<CR>zz", { desc = "Previous quickfix entry" })
map("n", "<leader>k", "<cmd>lnext<CR>zz", { desc = "Next location entry" })
map("n", "<leader>j", "<cmd>lprev<CR>zz", { desc = "Previous location entry" })

map("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "Replace word under cursor" })
map("n", "<leader>x", "<cmd>!chmod +x %<CR>", { silent = true, desc = "Make file executable" })
