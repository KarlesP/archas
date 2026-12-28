# Top bar (Waybar)

The bar plays the part of the Windows taskbar: open windows on the left, clock in the middle, tray and status on the right. The config files carry no comments; the notes are here.

| Module | Behaviour |
|---|---|
| Logo | Opens the app menu (Super + Space) |
| Workspaces | Five dots, click to switch |
| Taskbar | One icon per open window. Click focuses or restores it, click on the focused one minimizes it, middle click closes it |
| Clock | Day and time; click for the date |
| Tray | App tray icons |
| Language | Keyboard layout (us, gr) |
| Volume | Level; click to mute |
| Monitor | Only its icon shows. A click slides network, CPU and RAM out |
| Battery | Charge, on machines that have one |
| Keyboard icon | A searchable list of `~/.config/hypr/shortcuts.txt`. Picking a line does nothing |
| Power icon | The system menu |

## Style (`style.css`)

The colours are the ARCHAS palette from the logo, forest green and cream. GTK CSS has no `:root` custom properties, so the colours are named with `@define-color` at the top of the file and used by name below. To change the look, change those six values.

The workspace dots have more padding on the right than on the left: the icon glyph is wider than its text cell and spills to the right.
