# System files

`install.sh` installs the files under `etc/` to the same path under `/etc`, and `plymouth/` as the boot splash theme. Every file under `etc/` has an ARCHAS-specific name, so a rerun overwrites only its own files. The files carry no comments; the notes are here.

## `etc/sysctl.d/90-archas-hardening.conf`

Kernel and network hardening. Desktop-safe: nothing in it breaks browsers, Steam, Docker or NVIDIA. Applied by `sysctl --system` and at boot.

| Settings | Effect |
|---|---|
| `kernel.kptr_restrict`, `kernel.dmesg_restrict` | Hide kernel addresses and the kernel log from unprivileged users |
| `kernel.unprivileged_bpf_disabled`, `net.core.bpf_jit_harden` | BPF for root only, with a hardened JIT |
| `kernel.kexec_load_disabled`, `kernel.yama.ptrace_scope` | The running kernel cannot be replaced; a process may only trace its own children |
| `fs.suid_dumpable`, `dev.tty.ldisc_autoload` | No core dumps from setuid programs; TTY line disciplines are not loaded automatically |
| `fs.protected_*` | Block link and FIFO tricks in world-writable directories such as `/tmp` |
| `net.ipv4.*`, `net.ipv6.*` | Ignore redirects and source routing, resist SYN floods |

## `etc/modprobe.d/archas-blacklist.conf`

Rarely used network protocols with a history of kernel bugs. `install <module> /bin/false` stops a module loading even on request.

## `etc/ssh/sshd_config.d/10-archas.conf`

The SSH server is off by default. If it is ever enabled: keys only, no root login.

## `etc/systemd/resolved.conf.d/archas.conf`

DNS is encrypted when the server supports it. The machine stops answering name lookups from the local network, which closes ports 5353 and 5355.

## `plymouth/`

The boot splash: `logo.png` centred on a flat background (`#10160f`, near-black forest green), with the name underneath.

- To rebrand, replace `logo.png` (square, transparent) and the name in `boot-splash.script`.
- The logo is scaled to 40% of the screen height, so it looks the same on any monitor.
- The script also draws the disk-encryption passphrase prompt. Without those callbacks the prompt is invisible and an encrypted system looks frozen at boot.
