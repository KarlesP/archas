local M = {}

local GAP    = 0
local BORDER = 2
local EDGE   = 30
local CORNER = 200
local PORTRAIT_TOP = 1 / 3

local last = {}
local unfilled = {}

local function area(m)
    local w, h = m.width / m.scale, m.height / m.scale
    if m.transform % 2 == 1 then w, h = h, w end
    local r = m.reserved or {}
    local top, bottom = r.top or r[2] or 0, r.bottom or r[4] or 0
    local left, right = r.left or r[1] or 0, r.right or r[3] or 0
    return m.x + left, m.y + top, w - left - right, h - top - bottom
end

local function span(start, length, side, first, second, share)
    start, length = start + GAP, length - 2 * GAP
    local one = (length - GAP) * share
    if side == first then length = one
    elseif side == second then start, length = start + one + GAP, length - one - GAP end
    return math.floor(start + BORDER), math.floor(length - 2 * BORDER)
end

function M.snap(win, mon, col, row)
    if not win or not mon or (win.fullscreen or 0) ~= 0 then return end
    local sel = "address:" .. win.address
    local ax, ay, aw, ah = area(mon)
    local x, w = span(ax, aw, col, "L", "R", 0.5)
    local y, h = span(ay, ah, row, "T", "B", ah > aw and PORTRAIT_TOP or 0.5)
    if not win.floating then hl.dispatch(hl.dsp.window.float({ action = "enable", window = sel })) end
    hl.dispatch(hl.dsp.window.resize({ x = w, y = h, window = sel }))
    hl.dispatch(hl.dsp.window.move({ x = x, y = y, window = sel }))
    last[win.address] = { col, row }
    return x, y
end

local function combine(old, new, other)
    if old ~= "" and old ~= new and other ~= "" then return "" end
    return new
end

function M.arrow(dir, win)
    win = win or hl.get_active_window()
    if not win then return end
    local z = last[win.address] or { "", "" }
    local col, row = z[1], z[2]
    if dir == "L" or dir == "R" then col = combine(col, dir, row)
    else row = combine(row, dir, col) end
    M.snap(win, win.monitor, col, row)
end

function M.fill(win)
    win = win or hl.get_active_window()
    if not win then return end
    local before = { x = win.at.x, y = win.at.y, w = win.size.x, h = win.size.y }
    local x, y = M.snap(win, win.monitor, "", "")
    if x and (before.x ~= x or before.y ~= y) then unfilled[win.address] = { before = before, x = x, y = y } end
end

function M.toggle_fill(win)
    local saved = unfilled[win.address]
    if not saved or win.at.x ~= saved.x or win.at.y ~= saved.y then return M.fill(win) end
    unfilled[win.address], last[win.address] = nil, nil
    local sel = "address:" .. win.address
    hl.dispatch(hl.dsp.window.resize({ x = saved.before.w, y = saved.before.h, window = sel }))
    hl.dispatch(hl.dsp.window.move({ x = saved.before.x, y = saved.before.y, window = sel }))
end

function M.zone_at(mon, px, py)
    local ax, ay, aw, ah = area(mon)
    local l, r, t, b = px - ax, ax + aw - px, py - ay, ay + ah - py
    if math.min(l, r, t, b) > EDGE then return nil end
    local col = (l <= CORNER and "L") or (r <= CORNER and "R") or ""
    if ah > aw then
        if t > CORNER and b > CORNER then col = "" end
        return col, (t < ah * PORTRAIT_TOP) and "T" or "B"
    end
    local row = (t <= CORNER and "T") or (b <= CORNER and "B") or ""
    if col ~= "" and row ~= "" then return col, row end
    if l <= EDGE then return "L", "" end
    if r <= EDGE then return "R", "" end
    if t <= EDGE then return "", "" end
    return "", "B"
end

local pressed
local function drag_start() pressed = hl.get_cursor_pos() end
local function drag_end()
    local from, to = pressed, hl.get_cursor_pos()
    pressed = nil
    if not from or not to then return end
    if math.abs(to.x - from.x) + math.abs(to.y - from.y) < 40 then return end
    local win, mon = hl.get_active_window(), hl.get_monitor_at_cursor()
    if not win or not mon or not win.floating then return end
    last[win.address] = nil
    local col, row = M.zone_at(mon, to.x, to.y)
    if not col then return end
    hl.timer(function() M.snap(win, mon, col, row) end, { timeout = 30, type = "oneshot" })
end

function M.setup(mod)
    for key, dir in pairs({ left = "L", right = "R", up = "T", down = "B" }) do
        hl.bind(mod .. " + CTRL + " .. key, function() M.arrow(dir) end)
    end
    hl.bind(mod .. " + CTRL + Return", function() M.fill() end)
    hl.bind(mod .. " + mouse:272", drag_start, { non_consuming = true })
    hl.bind(mod .. " + mouse:272", drag_end, { release = true, non_consuming = true })
end

return M
