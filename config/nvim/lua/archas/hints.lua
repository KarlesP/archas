-- Always-visible reminder of the keys for starting work, shown as the top line.
-- It takes the place of the tab bar, so the tab number is shown at its right end.
local HINTS = {
    { "Space n", "new file" },
    { "Space p f", "open file" },
    { "Space p v", "browse folder" },
    { "Space p s", "search text" },
    { "Space p n", "new project" },
    { "Space p k", "all keys" },
}

local PINNED_HINTS = 2

local function hint_line()
    local parts = {}
    for index, hint in ipairs(HINTS) do
        table.insert(parts, "%#TabLineSel# " .. hint[1] .. " %#TabLine# " .. hint[2] .. " ")
        -- "%<": in a narrow window, cut the line here, so the first two hints always stay visible
        if index == PINNED_HINTS then table.insert(parts, "%<") end
    end
    return table.concat(parts) .. "%#TabLineFill#%=%#TabLine# tab %{tabpagenr()}/%{tabpagenr('$')} "
end

vim.o.showtabline = 2
vim.o.tabline = hint_line()
