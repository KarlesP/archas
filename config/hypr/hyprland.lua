-- Desktop config. Look-and-feel values, animation curves and the hotkey scheme
-- are adapted from Omarchy (https://github.com/omacom/omarchy, MIT licence).
-- Colours: ARCHAS rustic palette, from the logo (forest green and cream).
require("gpu") -- machine-specific, written by install.sh

local accent     = "rgb(ece3c8)"
local muted      = "rgb(24402a)"
local background = "rgb(10160f)"

hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

pcall(require, "monitors") -- per-monitor layout, written by nwg-displays; absent until it is run

local terminal  = "ghostty"
local menu      = "fuzzel"
local browser   = "zen-browser"
local powerMenu = "~/.config/hypr/power-menu.sh"

hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
    hl.exec_cmd("mako")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
end)

hl.config({
    general = {
        gaps_in     = 5,
        gaps_out    = 10,
        border_size = 2,
        col = {
            active_border   = accent,
            inactive_border = muted,
        },
        resize_on_border = true,
        layout           = "dwindle",
    },
    decoration = {
        rounding = 0,
        shadow   = { enabled = false },
        blur     = { enabled = false },
    },
    animations = {
        enabled = true,
    },
    dwindle = {
        preserve_split = true,
    },
    input = {
        kb_layout    = "us,gr",
        kb_options   = "grp:alt_shift_toggle",
        follow_mouse = 1,
    },
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
        disable_splash_rendering = true, -- no seasonal line on the empty desktop
        background_color        = background,
        -- wake the screen after hypridle turned it off
        key_press_enables_dpms  = true,
        mouse_move_enables_dpms = true,
    },
})

hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("linear",       { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1.0 } } })
hl.curve("quick",        { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

hl.animation({ leaf = "global",     enabled = true, speed = 8,    bezier = "default" })
hl.animation({ leaf = "border",     enabled = true, speed = 4.31, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",    enabled = true, speed = 3.03, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn",  enabled = true, speed = 3.28, bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.19, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",     enabled = true, speed = 1.38, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",    enabled = true, speed = 1.17, bezier = "almostLinear" })
hl.animation({ leaf = "fade",       enabled = true, speed = 2.42, bezier = "quick" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })

-- Windows-style: every window opens floating and can overlap. Super + T tiles one.
hl.window_rule({
    name  = "float-all",
    match = { class = ".*" },
    float = true,
    center = true,
})

-- Keep a new window clear of the bar when the app asks for more than the screen.
-- Done once on open: as a max_size rule it was re-applied on every title change
-- and shrank windows that had been resized or snapped.
hl.on("window.open", function(win)
    local m = win and win.monitor
    if not m or not win.floating or (win.fullscreen or 0) ~= 0 then return end
    local mw, mh = m.width / m.scale, m.height / m.scale
    if m.transform % 2 == 1 then mw, mh = mh, mw end
    local w, h = math.min(win.size.x, math.floor(mw * 0.9)), math.min(win.size.y, math.floor(mh * 0.85))
    if w == win.size.x and h == win.size.y then return end
    local sel = "address:" .. win.address
    hl.dispatch(hl.dsp.window.resize({ x = w, y = h, window = sel }))
    hl.dispatch(hl.dsp.window.move({ x = math.floor(m.x + (mw - w) / 2), y = math.floor(m.y + (mh - h) / 2), window = sel }))
end)

local mainMod = "SUPER"

-- Launchers
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + E",      hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Space",  hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + D",      hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd(browser))

-- System
hl.bind(mainMod .. " + Escape",    hl.dsp.exec_cmd(powerMenu))
hl.bind("CTRL + SHIFT + Escape",   hl.dsp.exec_cmd("missioncenter"))
hl.bind(mainMod .. " + CTRL + L",  hl.dsp.exec_cmd("hyprlock"))
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd("hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd('grim -g "$(slurp)" - | wl-copy'))

-- Windows
hl.bind(mainMod .. " + W", hl.dsp.window.close())
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(mainMod .. " + T", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))
-- Minimize, Windows-style: the window is parked on a hidden special workspace and
-- its taskbar icon stays. Clicking the icon, or Super + Shift + M, brings it back.
local minimizedWorkspace = "special:minimized"

local function minimize(win)
    hl.dispatch(hl.dsp.window.move({ workspace = minimizedWorkspace, follow = false, window = "address:" .. win.address }))
end

local function restore(win)
    local sel = "address:" .. win.address
    hl.dispatch(hl.dsp.window.move({ workspace = hl.get_active_workspace().id, window = sel }))
    hl.dispatch(hl.dsp.focus({ window = sel }))
    hl.dispatch(hl.dsp.window.bring_to_top())
end

hl.bind(mainMod .. " + M", function()
    local win = hl.get_active_window()
    if win then minimize(win) end
end)
hl.bind(mainMod .. " + SHIFT + M", function()
    local parked = hl.get_workspace_windows(minimizedWorkspace)
    if #parked > 0 then restore(parked[#parked]) end
end)
-- Alt + Tab: cycle this workspace's windows plus the minimized ones. A minimized window
-- is shown while passing over it and parked again on the next Tab; releasing Alt keeps
-- the one you stopped on.
local peekedAddress = nil

local function cycleWindows(step)
    local workspace = hl.get_active_workspace()
    local active = hl.get_active_window()
    local candidates = {}
    for _, win in ipairs(hl.get_windows()) do
        local ws = win.mapped and win.workspace
        if ws and (ws.name == minimizedWorkspace or ws.id == workspace.id) then candidates[#candidates + 1] = win end
    end
    if #candidates == 0 then return end
    -- fixed order, so parking and restoring never reshuffles the cycle
    table.sort(candidates, function(a, b) return a.address < b.address end)
    local activeIndex = 0
    for i, win in ipairs(candidates) do
        if active and win.address == active.address then activeIndex = i end
    end
    local target = candidates[(activeIndex - 1 + step) % #candidates + 1]
    if active and target.address == active.address then return end
    local targetWasMinimized = target.workspace.name == minimizedWorkspace
    if active and active.address == peekedAddress then minimize(active) end
    peekedAddress = targetWasMinimized and target.address or nil
    restore(target)
end

hl.bind("ALT + Tab",         function() cycleWindows(1) end)
hl.bind("ALT + SHIFT + Tab", function() cycleWindows(-1) end)
hl.bind("ALT + Alt_L",       function() peekedAddress = nil end, { release = true, non_consuming = true })

-- taskbar click on the focused window asks to minimize it
hl.on("window.minimize", function(win, wantsMinimized)
    if win and wantsMinimized then minimize(win) end
end)
-- taskbar click on a minimized window focuses it: pull it back to the current workspace
hl.on("window.active", function(win)
    if win and win.workspace and win.workspace.name == minimizedWorkspace then restore(win) end
end)

for key, direction in pairs({ left = "l", right = "r", up = "u", down = "d" }) do
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ direction = direction }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.swap({ direction = direction }))
end

-- Workspaces: 1..9, and 0 for workspace 10
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end
hl.bind(mainMod .. " + Tab",         hl.dsp.focus({ workspace = "m+1" }))
hl.bind(mainMod .. " + SHIFT + Tab", hl.dsp.focus({ workspace = "m-1" }))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Snap windows to zones: Super + drag to an edge, or Super + Ctrl + arrows
require("zones").setup(mainMod)
