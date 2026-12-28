# Hyprland desktop

The desktop is set up to behave the way a long-time Windows user expects: windows float and overlap, there is a taskbar, windows minimize, Alt + Tab reaches every window, and dragging to a screen edge snaps. The config files carry no comments; everything that needs explaining is here.

| File | What it is |
|---|---|
| `hyprland.lua` | The desktop: look, input, window behaviour, key binds |
| `zones.lua` | Snap zones and the maximize toggle |
| `hypridle.conf` | Idle lock and screen-off |
| `power-menu.sh` | The system menu (Super + Escape, and the bar's power icon) |
| `shortcuts.txt` | The shortcut list shown by the bar's keyboard icon |
| `gpu.lua` | Written by `install.sh` for this machine's graphics driver. Not in the repo |
| `monitors.lua` | Written by `nwg-displays` when you arrange monitors. Absent until then; `hyprland.lua` loads it only if it exists |

## Window behaviour, and why it is built this way

**Floating by default.** A rule floats and centres every window. Super + T tiles one.

**New windows stay clear of the bar.** When an app asks for more than the screen, the window is shrunk once, on open, to at most 90% of the width and 85% of the height. A `max_size` rule was tried first: Hyprland re-applied it on every title change and shrank windows that had been resized or snapped.

**Click to focus.** `follow_mouse = 2`: a window gets keyboard focus when clicked, not when the pointer passes over it. Scrolling still goes to the window under the pointer. With hover focus, a window raised over a fullscreen video would drop behind it the moment the pointer left it.

**Minimize.** A minimized window is parked on a hidden special workspace, `special:minimized`. Its taskbar icon stays. Clicking the icon, or Super + Shift + M, brings it back to the current workspace. A taskbar click on the focused window minimizes it.

**Alt + Tab.** Cycles the current workspace's windows plus the minimized ones, in a fixed order, so parking and restoring never reshuffles the cycle. A minimized window is shown while you pass over it and parked again on the next Tab. Releasing Alt keeps the window you stopped on.

**Maximize.** A maximize request, such as a title-bar double-click or a browser leaving video fullscreen, is turned into a fill of the screen below the bar. A second request returns the window to the size and place it had before, as long as it still sits where the fill put it. Hyprland's own maximized state is never left on: mixed with floating windows it breaks stacking, the floating window is drawn in front while clicks land on the maximized one. This is done with an event handler, not a `suppress_event` rule, because that rule only covers windows opened after it is set.

**Fullscreen.** Switching to a fullscreen window puts it in front of everything. Switching away puts the other window on top, with the fullscreen one still fullscreen behind it. Hyprland by itself keeps a window that was raised over a fullscreen one drawn on top until it is sent down again, so the config sends it down whenever the fullscreen window becomes active.

**Screen wake.** Any key or mouse move wakes screens that `hypridle` turned off.

**No splash text.** The seasonal line Hyprland draws on an empty desktop is off.

## Snap zones (`zones.lua`)

Modelled on Windows Snap and PowerToys FancyZones.

| Action | Result |
|---|---|
| Super + drag to a screen edge, then let go | Left or right half; the top edge fills the screen; the bottom edge takes the bottom half |
| Super + drag to a corner | That quarter |
| Super + Ctrl + arrow | Half. A second arrow on the other axis gives a quarter (left, then up). The opposite arrow undoes that side when the other side is set, otherwise flips it |
| Super + Ctrl + Return | Fill the screen below the bar |
| Title-bar double-click | Fill; again to restore the old size |

On a portrait monitor the zones are a small top zone and a large bottom zone, with two columns in the corners.

A drag shorter than 40 pixels counts as a click and snaps nothing. After a drag the snap waits 30 ms, so Hyprland finishes its own drag first.

Values at the top of the file:

| Name | Default | Meaning |
|---|---|---|
| `GAP` | 0 | Space around and between zones, in pixels |
| `BORDER` | 2 | Must match `general.border_size` in `hyprland.lua` |
| `EDGE` | 30 | How close to an edge the pointer must be when you let go |
| `CORNER` | 200 | How close to a corner counts as a quarter |
| `PORTRAIT_TOP` | 1/3 | Height of the top zone on a portrait screen; the bottom zone gets the rest |

A zone is stored as a column and a row: `L`, `R` or empty, and `T`, `B` or empty. Empty means the full length.

## Volume keys

The volume keys, or a keyboard knob, change the level by 1% and toggle mute. Each press shows a `mako` popup with the level. The popups carry a synchronous hint, so each one replaces the previous one instead of stacking.

## Idle and power (`hypridle.conf`, `power-menu.sh`)

After 1 hour idle the session locks and the screens turn off. The session always locks before sleep. Nothing puts the machine to sleep automatically; Sleep is an entry in the system menu.

The system menu offers Lock, Sleep, Log out, Restart, Update and restart, Shut down. "Update and restart" opens a terminal, because the upgrade asks for the sudo password and a yes or no. It restarts only if the upgrade succeeded; on failure the window stays open with the error. Dismissing the menu does nothing.

## Shortcut list (`shortcuts.txt`)

The keyboard icon in the bar opens this file as a searchable list: type to filter, Escape to close. Picking a line does nothing.

The file is static, nothing generates it. One shortcut per line, in three aligned columns: area, keys, what it does. Keep lines at 102 characters or fewer so they fit the popup. When a hotkey is added, changed or removed anywhere (`hyprland.lua`, `zones.lua`, the terminal, the browser), edit the matching line in the same change.

## Credits

Look-and-feel values, animation curves and the hotkey scheme are adapted from [Omarchy](https://github.com/omacom/omarchy) (MIT licence). The colours are the ARCHAS palette, taken from the logo: forest green and cream.
