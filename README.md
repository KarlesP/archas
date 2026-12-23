<p align="center">
  <img src="logo.png" alt="ARCHAS logo: pines, a mountain and the North Star in a ring" width="220" height="220">
</p>

# ARCHAS

A light, hardened Arch Linux desktop set up by one script. It turns a minimal Arch install into a Hyprland desktop with a developer toolchain, a security baseline and its own boot splash, in forest green and cream.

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
| Development | git, GitHub CLI, Rust (rustup), Node.js, Python, uv, Go, Zig, Docker, Terraform, AWS and Azure CLIs, Neovim, nano, opencode, Claude Code |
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
- Screen locks after 5 minutes idle and before sleep.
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
| Alt + Tab | Next window |
| Super + 1..0 | Workspace; with Shift, move the window there |
| Super + Escape | System menu: lock, log out, restart, update and restart, shut down |
| Super + Ctrl + L | Lock |
| Super + Shift + S | Screenshot a region to the clipboard |
| Alt + Shift | Switch keyboard layout (us, gr) |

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
default/etc/       system files installed under /etc
default/plymouth/  boot splash theme
docs/              screen mock-up and logo sketches
logo.png           the logo
```

To change the look, edit the files in `config/`. The colours are listed at the top of `config/waybar/style.css`.

## Credits

The flat look, the animation curves, the hotkey scheme and the boot splash idea are borrowed from [Omarchy](https://github.com/omacom/omarchy) (MIT licence). Nothing from Omarchy is installed.
