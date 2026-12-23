-- Self-check for the config. Run: nvim --headless -c "luafile ~/.config/nvim/tests/check.lua" -c "qa!"
local failures = {}

local function check(description, passed)
    if not passed then table.insert(failures, description) end
end

local function has_normal_map(keys)
    return vim.fn.maparg(keys, "n") ~= ""
end

for _, keys in ipairs({ "<leader>pv", "<leader>pf", "<leader>ps", "<leader>a", "<C-e>", "<leader>u", "<leader>gs", "<leader>pn" }) do
    check("key map missing: " .. keys, has_normal_map(keys))
end

check("colour scheme not loaded", vim.g.colors_name == "tokyonight-night")
for _, keys in ipairs({ "<leader>n", "<leader>w", "<leader>W", "<leader>q" }) do
    check("key map missing: " .. keys, has_normal_map(keys))
end
for _, label in ipairs({ "save as", "exit" }) do
    check("reminder line lacks: " .. label, vim.o.tabline:find(label, 1, true) ~= nil)
end

-- save, then save as, write real files
local saved = vim.fn.tempname() .. ".txt"
vim.cmd.edit(saved)
vim.api.nvim_buf_set_lines(0, 0, -1, false, { "kept" })
vim.api.nvim_feedkeys(vim.keycode("<Space>w"), "mx", false) -- m: use key maps, x: run now
check("<leader>w did not write the file", vim.fn.readfile(saved)[1] == "kept")
local copy = vim.fn.tempname() .. "-copy.txt"
vim.cmd.saveas(vim.fn.fnameescape(copy))
check("save as did not write the new file", vim.fn.filereadable(copy) == 1)
check("key reminder line not shown", vim.o.showtabline == 2 and vim.o.tabline:find("Space +", 1, true) ~= nil)
check("file icons not available", pcall(require, "nvim-web-devicons"))

local templates = require("archas.templates")
local filled = templates.fill_placeholders({ "# {{name}}", "{{date}}", "plain" }, "50%_done", "2026-01-02")
check("placeholder {{name}}", filled[1] == "# 50%_done")
check("placeholder {{date}}", filled[2] == "2026-01-02")
check("line without placeholder changed", filled[3] == "plain")

local new_file = vim.fn.tempname() .. "/report.md"
vim.cmd.edit(new_file)
check("new .md file not filled from its template", vim.api.nvim_buf_get_lines(0, 0, 1, false)[1] == "# report")

vim.cmd.edit(vim.fn.tempname() .. "/notes.unknownextension")
check("file without a template is not empty", vim.api.nvim_buf_line_count(0) == 1 and vim.api.nvim_buf_get_lines(0, 0, 1, false)[1] == "")

if #failures > 0 then
    io.stderr:write("FAILED:\n  " .. table.concat(failures, "\n  ") .. "\n")
    vim.cmd.cquit()
end
print("config self-check: all passed\n")
