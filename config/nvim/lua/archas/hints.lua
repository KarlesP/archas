-- Key reminders: a one-line strip at the top, and the full list in a pop-up (Space ?).
local M = {}

-- The strip takes the place of the tab bar, so the tab number is shown at its right end.
-- Every key in it follows the leader key, Space; "Space +" is written once to keep the line short.
local STRIP_HINTS = {
    { "n", "new" },
    { "p f", "open" },
    { "w", "save" },
    { "W", "save as" },
    { "q", "exit" },
    { "?", "keys" },
    { "p v", "browse" },
    { "p s", "search" },
    { "p n", "project" },
}
local PINNED_HINTS = 6

local KEY_SECTIONS = {
    { "Files", {
        { "Space n", "New file" },
        { "Space p f", "Open file (search by name)" },
        { "Space p v", "Browse folders" },
        { "Space w", "Save" },
        { "Space W", "Save as" },
        { "Space q", "Exit (asks if unsaved)" },
    } },
    { "Find", {
        { "Space p s", "Search text in project" },
        { "Space p w s", "Search word under cursor" },
        { "Ctrl p", "Open file tracked by git" },
        { "Space p k", "Search every key map" },
        { "Space v h", "Search help" },
    } },
    { "Marked files (Harpoon)", {
        { "Space a", "Mark this file" },
        { "Ctrl e", "List marked files" },
        { "Ctrl h t n s", "Jump to marked file 1 2 3 4" },
    } },
    { "Editing", {
        { "Space y", "Copy to system clipboard" },
        { "Space p", "Paste over selection, keep copy" },
        { "Space d", "Delete without copying" },
        { "Space s", "Replace word under cursor" },
        { "J  K (visual)", "Move selected lines down, up" },
        { "Space u", "Undo history" },
    } },
    { "Code", {
        { "g d", "Go to definition" },
        { "K", "Show documentation" },
        { "g r n", "Rename" },
        { "g r a", "Code action" },
        { "Space f", "Format file" },
        { "Space v d", "Show problem under cursor" },
    } },
    { "Projects and git", {
        { "Space p n", "New project from template" },
        { "Space g s", "Git status" },
        { "Space x", "Make file executable" },
    } },
}

local function strip_line()
    local parts = { "%#TabLine# Space + " }
    for index, hint in ipairs(STRIP_HINTS) do
        table.insert(parts, "%#TabLineSel# " .. hint[1] .. " %#TabLine# " .. hint[2] .. " ")
        -- "%<": in a narrow window, cut the line here, so the file hints and "?" are the last to go
        if index == PINNED_HINTS then table.insert(parts, "%<") end
    end
    return table.concat(parts) .. "%#TabLineFill#%=%#TabLine# tab %{tabpagenr()}/%{tabpagenr('$')} "
end

local function widest_key()
    local width = 0
    for _, section in ipairs(KEY_SECTIONS) do
        for _, entry in ipairs(section[2]) do
            width = math.max(width, #entry[1])
        end
    end
    return width
end

--- The pop-up's text, one string per line.
function M.key_list_lines()
    local key_width = widest_key()
    local lines = {}
    for _, section in ipairs(KEY_SECTIONS) do
        if #lines > 0 then table.insert(lines, "") end
        table.insert(lines, " " .. section[1])
        for _, entry in ipairs(section[2]) do
            table.insert(lines, ("   %-" .. key_width .. "s   %s "):format(entry[1], entry[2]))
        end
    end
    return lines
end

local function widest_line(lines)
    local width = 0
    for _, line in ipairs(lines) do
        width = math.max(width, vim.fn.strdisplaywidth(line))
    end
    return width
end

--- Opens the key list in a floating window. q or Esc closes it. Returns the window id.
function M.show_keys()
    local lines = M.key_list_lines()
    local buffer = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buffer, 0, -1, false, lines)
    vim.bo[buffer].modifiable = false
    vim.bo[buffer].bufhidden = "wipe"

    -- a list taller than the screen scrolls inside the window
    local height = math.min(#lines, vim.o.lines - 4)
    local width = math.min(widest_line(lines), vim.o.columns - 4)
    local window = vim.api.nvim_open_win(buffer, true, {
        relative = "editor",
        row = math.floor((vim.o.lines - height) / 2) - 1,
        col = math.floor((vim.o.columns - width) / 2),
        width = width,
        height = height,
        style = "minimal",
        border = "rounded",
        title = " Keys (q closes) ",
        title_pos = "center",
    })

    for _, section in ipairs(KEY_SECTIONS) do
        vim.fn.matchadd("Title", "^ " .. vim.fn.escape(section[1], [[\()]]) .. "$", 10, -1, { window = window })
    end
    for _, close_key in ipairs({ "q", "<Esc>" }) do
        vim.keymap.set("n", close_key, "<cmd>close<CR>", { buffer = buffer, nowait = true })
    end
    return window
end

vim.o.showtabline = 2
vim.o.tabline = strip_line()
vim.keymap.set("n", "<leader>?", M.show_keys, { desc = "Show the key list" })

return M
