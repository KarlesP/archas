<p align="center">
  <img src="logo.png" alt="ARCHAS logo: pines, a mountain and the North Star in a ring" width="220" height="220">
</p>

# ARCHAS

An Arch Linux flavour for people who have spent years on Windows as power users. One script turns a minimal Arch install into a light, hardened Hyprland desktop that behaves the way those hands expect: floating windows, a taskbar, minimize, Alt + Tab, snap zones and a task manager on Ctrl + Shift + Escape. It comes with a developer toolchain, a security baseline and its own boot splash, in forest green and cream.

## Coming from Windows

| On Windows | Here |
|---|---|
| Windows overlap and float | The same. Every window opens floating; Super + T tiles one |
| Taskbar with open windows | Icons in the top bar. Click focuses or restores, click on the focused window minimizes, middle click closes |
| Minimize | Super + M, or a click on the window's taskbar icon |
| Alt + Tab | Cycles every window on the workspace, minimized ones included |
| Double-click the title bar to maximize | Fills the screen below the bar; again restores the old size |
| Snap, PowerToys FancyZones | Super + drag to an edge or corner, or Super + Ctrl + arrows, for halves and quarters |
| Click a window to focus it | The same. Hovering only scrolls |
| Fullscreen video with another window on top | The other window stays on top until you switch back to the video |
| Ctrl + Shift + Escape | Task manager (Mission Center) |
| Start menu search | Super + Space, type the app's name, Enter |
| Win + L | Super + Ctrl + L |
| "What was that shortcut?" | The keyboard icon in the bar lists every shortcut, searchable |

How each of these is built, and why, is described in [`config/hypr/README.md`](config/hypr/README.md).

## Install

On a fresh minimal Arch system, logged in as your normal user (not root):

```bash
curl -fsSL https://raw.githubusercontent.com/KarlesP/archas/main/boot.sh | bash
```

`boot.sh` installs `git`, clones this repo to `~/.local/share/archas` and runs `install.sh`. To read the scripts before running them:

```bash
sudo pacman -S --needed git
git clone https://github.com/KarlesP/archas.git ~/.local/share/archas
less ~/.local/share/archas/install.sh
bash ~/.local/share/archas/install.sh
```

The script is safe to rerun: each step skips work that is already done. Reboot when it finishes.

### Before you run it

Install Arch with `archinstall` and these choices. Disk encryption can only be chosen here, not afterwards.

| Setting | Choice |
|---|---|
| Profile | Minimal |
| Filesystem | btrfs with subvolumes |
| Disk encryption | LUKS on the root partition |
| Bootloader | systemd-boot with a unified kernel image |
| Network | NetworkManager |
| User | One normal user with sudo |
| Hostname | `archas` |

## What you get

| Area | Contents |
|---|---|
| Desktop | Hyprland, Waybar, Ghostty, fuzzel, mako, hyprlock, hypridle, greetd with tuigreet |
| Drivers | NVIDIA (`nvidia-open-dkms`) on real hardware, `open-vm-tools` and Mesa in a VMware guest, CPU microcode |
| Development | git, GitHub CLI, Rust (rustup), Node.js, Python, uv, Go, Zig, Docker, Terraform, AWS and Azure CLIs, Neovim (configured, see below), nano, opencode, Claude Code |
| Applications | Zen Browser, VS Code, Obsidian, Firefox, Thunderbird, Bitwarden, Steam, VLC, OBS Studio, Proton VPN |
| Built from source | WordCraft, GridCraft and DeckCraft, each with a launcher entry |
| Branding | OS name ARCHAS, Plymouth boot splash with the logo, matching colours across bar, terminal, menu and notifications |

### Security baseline

- Firewall (`ufw`): incoming denied, outgoing allowed.
- AppArmor enabled.
- Kernel and network hardening through `sysctl` and kernel parameters.
- Rarely used network protocols blocked from loading.
- Docker publishes ports on `127.0.0.1` only, so containers do not bypass the firewall.
- DNS over TLS when the server supports it; LLMNR and mDNS off.
- SSH server not enabled. If you enable it: keys only, no root login.
- Root password login locked; administration goes through `sudo`.
- Screen locks after 1 hour idle and before sleep. The machine never sleeps by itself; Sleep is in the system menu.
- btrfs snapshot before and after every package transaction.

Not covered by the script: Secure Boot (enrol keys yourself with `sbctl`), USB device control, and kernel lockdown, which breaks unsigned NVIDIA modules.

## Keys

| Keys | Action |
|---|---|
| Super + Space | App menu |
| Super + Return | Terminal |
| Super + Shift + B | Browser |
| Super + W | Close window |
| Super + F | Fullscreen |
| Super + T | Switch a window between floating and tiled |
| Super + left drag, Super + right drag | Move, resize a window |
| Super + M | Minimize the window; its taskbar icon stays, click it to bring the window back |
| Super + Shift + M | Bring back the last minimized window |
| Alt + Tab | Next window, minimized ones included |
| Super + Ctrl + arrows | Snap the window to a half; two arrows for a quarter |
| Super + Ctrl + Return | Fill the screen, bar stays visible |
| Double-click the title bar | Fill the screen; again restores the old size |
| Super + drag to a screen edge | Snap the window to that zone |
| Super + 1..0 | Workspace; with Shift, move the window there |
| Super + Escape | System menu: lock, sleep, log out, restart, update and restart, shut down |
| Super + Ctrl + L | Lock |
| Ctrl + Shift + Escape | Task manager (Mission Center) |
| Super + Shift + S | Screenshot a region to the clipboard |
| Alt + Shift | Switch keyboard layout (us, gr) |
| Volume keys or knob | Volume in 1% steps, mute; a popup shows the level |

The keyboard icon in the bar shows the full list, including the browser's and the terminal's keys. It reads `config/hypr/shortcuts.txt`.

## Neovim

The config lives in `config/nvim`. Its key maps and plugin choice follow [ThePrimeagen's setup](https://github.com/ThePrimeagen/init.lua): Telescope, Harpoon, undotree, fugitive and vim-be-good, with plugin versions pinned in `lazy-lock.json`. Language servers use Neovim's built-in client: Rust, Lua, Python, TypeScript, Go, Zig and Bash.

Leader is Space. The top line of Neovim always shows two keys: Space q to exit and Space ? for the full key list.

The theme is [Tokyo Night](https://github.com/folke/tokyonight.nvim) in its "night" style, with file icons drawn by the terminal's Nerd Font (JetBrainsMono Nerd Font). For the ARCHAS forest palette instead, run `:colorscheme archas`.

| Keys | Action |
|---|---|
| Space ? | Show the key list in a pop-up (q closes it) |
| Space n | New file |
| Space w | Save (`:w`) |
| Space W | Save as (`:saveas name`) |
| Space q | Exit (`:q`); asks first if there are unsaved changes. `:q!` exits without saving |
| Space p v | File explorer |
| Space p f, Ctrl + P | Find files, find files tracked by git |
| Space p s, Space p w s | Search text in the project, search the word under the cursor |
| Space p k | Search all key maps |
| Space a, Ctrl + E | Harpoon: mark file, open the list |
| Ctrl + H, T, N, S | Harpoon: jump to marked file 1 to 4 |
| Space u | Undo history |
| Space g s | Git status |
| Space y, Space p | Copy to the system clipboard, paste over a selection without losing the copy |
| Space s | Replace the word under the cursor everywhere |
| Space x | Make the file executable |
| J, K (visual) | Move the selected lines down, up |
| g d, K, g r n, g r a | Go to definition, hover, rename, code action |
| Space f | Format the file |
| Space p n | New project from a template |

**File templates.** A new `.sh`, `.py`, `.go`, `.html` or `.md` file starts from `config/nvim/templates/skeleton.<extension>`. Add your own by dropping a file there; `{{name}}` and `{{date}}` are filled in.

**Project templates.** Space p n (or `:NewProject`) lists the [cookiecutter](https://cookiecutter.readthedocs.io) templates in `config/nvim/cookiecutters` and creates a project from the one you pick. Shipped: `rust-cli` and `python-cli`, each with a test and lint settings. Add your own by dropping a cookiecutter folder there.

`:VimBeGood` starts a game for practising motions.

## Commands

```bash
sudo archas-root status   # is root password login locked?
sudo archas-root lock
sudo archas-root unlock   # asks for a new root password
arch-audit                # installed packages with known vulnerabilities
```

## Layout

```
boot.sh            one-line entry point: clone, then run install.sh
install.sh         the installer
bin/               commands installed to /usr/local/bin
config/            copied to ~/.config (never over a file you already have)
default/           system files, described in default/README.md
default/etc/       installed under /etc
default/plymouth/  boot splash theme
docs/              screen mock-up and logo sketches
logo.png           the logo
```

To change the look, edit the files in `config/`. The colours are listed at the top of `config/waybar/style.css`.

The config files carry no comments. Each folder has a README that describes its files and the reasons behind them:

- [`config/hypr/README.md`](config/hypr/README.md): window behaviour, snap zones, idle, system menu, shortcut list
- [`config/waybar/README.md`](config/waybar/README.md): the bar and its colours
- [`config/ghostty/README.md`](config/ghostty/README.md): the terminal
- [`config/nvim/README.md`](config/nvim/README.md): Neovim
- [`default/README.md`](default/README.md): hardening files and the boot splash

## Credits

The flat look, the animation curves, the hotkey scheme and the boot splash idea are borrowed from [Omarchy](https://github.com/omacom/omarchy) (MIT licence). Nothing from Omarchy is installed.
