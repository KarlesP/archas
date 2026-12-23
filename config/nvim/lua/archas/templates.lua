-- File templates: a new file is filled from templates/skeleton.<extension> when one exists.
-- Add a template by dropping a file there; no code change needed.
-- Placeholders: {{name}} is the file name without extension, {{date}} is today.
local M = {}

local TEMPLATE_DIR = vim.fn.stdpath("config") .. "/templates"

--- Replaces the placeholders in template lines.
function M.fill_placeholders(lines, file_stem, date)
    local filled = {}
    for index, line in ipairs(lines) do
        -- function replacements: a "%" in the file name must not be read as a pattern reference
        filled[index] = line
            :gsub("{{name}}", function() return file_stem end)
            :gsub("{{date}}", function() return date end)
    end
    return filled
end

local function template_path_for(file_name)
    local extension = vim.fn.fnamemodify(file_name, ":e")
    if extension == "" then return nil end
    local path = TEMPLATE_DIR .. "/skeleton." .. extension
    if vim.fn.filereadable(path) == 0 then return nil end
    return path
end

local function fill_new_buffer(event)
    local path = template_path_for(event.file)
    if not path then return end
    local file_stem = vim.fn.fnamemodify(event.file, ":t:r")
    local lines = M.fill_placeholders(vim.fn.readfile(path), file_stem, os.date("%Y-%m-%d"))
    vim.api.nvim_buf_set_lines(event.buf, 0, -1, false, lines)
end

vim.api.nvim_create_autocmd("BufNewFile", {
    group = vim.api.nvim_create_augroup("archas_templates", {}),
    callback = fill_new_buffer,
})

return M
