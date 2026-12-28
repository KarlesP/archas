local lazy_path = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazy_path) then
    local output = vim.fn.system({
        "git", "clone", "--filter=blob:none", "--branch=stable",
        "https://github.com/folke/lazy.nvim.git", lazy_path,
    })
    if vim.v.shell_error ~= 0 then
        error("could not download lazy.nvim (no network?):\n" .. output)
    end
end
vim.opt.rtp:prepend(lazy_path)

local function setup_telescope()
    local builtin = require("telescope.builtin")
    local map = vim.keymap.set
    map("n", "<leader>pf", builtin.find_files, { desc = "Find files" })
    map("n", "<C-p>", builtin.git_files, { desc = "Find files tracked by git" })
    map("n", "<leader>ps", builtin.live_grep, { desc = "Search text in project" })
    map("n", "<leader>pws", function()
        builtin.grep_string({ search = vim.fn.expand("<cword>") })
    end, { desc = "Search word under cursor" })
    map("n", "<leader>vh", builtin.help_tags, { desc = "Search help" })
    map("n", "<leader>pk", builtin.keymaps, { desc = "Search key maps" })
end

local function setup_harpoon()
    local harpoon = require("harpoon")
    harpoon:setup()

    local map = vim.keymap.set
    map("n", "<leader>a", function() harpoon:list():add() end, { desc = "Harpoon: mark file" })
    map("n", "<C-e>", function() harpoon.ui:toggle_quick_menu(harpoon:list()) end, { desc = "Harpoon: menu" })
    for slot, key in ipairs({ "<C-h>", "<C-t>", "<C-n>", "<C-s>" }) do
        map("n", key, function() harpoon:list():select(slot) end, { desc = "Harpoon: file " .. slot })
    end
end

require("lazy").setup({
    {
        "folke/tokyonight.nvim",
        lazy = false,
        priority = 1000,
        config = function()
            vim.cmd.colorscheme("tokyonight-night")
        end,
    },
    {
        "nvim-telescope/telescope.nvim",
        dependencies = { "nvim-lua/plenary.nvim", "nvim-tree/nvim-web-devicons" },
        config = setup_telescope,
    },
    { "ThePrimeagen/harpoon", branch = "harpoon2", dependencies = { "nvim-lua/plenary.nvim" }, config = setup_harpoon },
    {
        "mbbill/undotree",
        config = function()
            vim.keymap.set("n", "<leader>u", vim.cmd.UndotreeToggle, { desc = "Undo history" })
        end,
    },
    {
        "tpope/vim-fugitive",
        config = function()
            vim.keymap.set("n", "<leader>gs", vim.cmd.Git, { desc = "Git status" })
        end,
    },
    { "ThePrimeagen/vim-be-good", cmd = "VimBeGood" },
}, {
    checker = { enabled = false },
    change_detection = { notify = false },
})
