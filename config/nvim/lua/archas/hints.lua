-- Always-visible reminder of the keys for starting work, shown as the top line.
-- It takes the place of the tab bar, so the tab number is shown at its right end.
-- Every key here follows the leader key, Space; "Space +" is written once to keep the line short.
local HINTS = {
    { "n", "new" },
    { "p f", "open" },
    { "w", "save" },
    { "W", "save as" },
    { "q", "exit" },
    { "p v", "browse" },
    { "p s", "search" },
    { "p n", "project" },
    { "p k", "all keys" },
}
local PINNED_HINTS = 5

local function hint_line()
    local parts = { "%#TabLine# Space + " }
    for index, hint in ipairs(HINTS) do
        table.insert(parts, "%#TabLineSel# " .. hint[1] .. " %#TabLine# " .. hint[2] .. " ")
        -- "%<": in a narrow window, cut the line here, so the file hints (new, open, save, save as, exit) are the last to go
        if index == PINNED_HINTS then table.insert(parts, "%<") end
    end
    return table.concat(parts) .. "%#TabLineFill#%=%#TabLine# tab %{tabpagenr()}/%{tabpagenr('$')} "
end

vim.o.showtabline = 2
vim.o.tabline = hint_line()
