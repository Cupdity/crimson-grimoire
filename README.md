# Crimson Grimoire

A Black Clover–inspired bspwm desktop for Arch Linux and X11. The theme pairs a five-leaf grimoire crest with obsidian backgrounds, crimson borders and restrained antique-gold accents. The included wallpapers are original generated artwork formatted at 3840 × 2160.

## Install on Arch Linux or BlackArch

Clone the repository into a directory you plan to keep.

```sh
git clone https://github.com/Cupdity/crimson-grimoire.git
cd crimson-grimoire
```

You can also download `crimson-grimoire.zip` from the [latest release](https://github.com/Cupdity/crimson-grimoire/releases/latest). Extract it to a directory you plan to keep, such as `~/crimson-grimoire`. The asset includes the installer, configurations, scripts, and both wallpapers.

Try it in an Arch or BlackArch VM first. From the extracted directory, run these commands as your desktop user.

```sh
./install.sh --dry-run
./install.sh
```

Select **bspwm** in your X11 login manager. For a minimal install without a login manager, back up any existing `~/.xinitrc`, then link the session script and launch it from your local TTY.

```sh
ln -s "$HOME/crimson-grimoire/bin/start-session" "$HOME/.xinitrc"
startx
```

The installer prints the path to the config backup. Keep the repo directory in place because the installed configs are symlinks. Use `./install.sh --no-packages` for a config-only install or `./install.sh --restore BACKUP` to restore the previous configs. A restore applies to config links and backups only.

## Controls

Press **Super + K** to show the shortcut cheat sheet. Type any part of a key or action to filter the list, and press **Esc** to close it.

If you already installed from a clone, run `git pull --ff-only` in that directory and log out and back in to load the updated bindings.

| Input | Action |
| --- | --- |
| Left-click ✿ or Super + Space | Open the application launcher |
| Right-click ✿, click PWR, or press Super + Escape | Open the power menu |
| Super + Enter | Open Kitty with the grimoire briefing and two-line Zsh prompt |
| Super + 1–5 | Switch to workspace I–V on the focused monitor |
| Super + Shift + 1–5 | Move the focused window to that workspace |
| Super + K | Open the shortcut cheat sheet |
| Super + H/J/L or Super + Up | Focus left/down/right or up |
| Super + Shift + H/J/K/L | Swap windows by direction |
| Super + F or Super + T | Toggle fullscreen or floating |
| Click VPN or press Super + V | Toggle the configured VPN |
| Super + C | Open the audio visualizer |
| Super + Z | Toggle anti-magic focus mode, which disables window glow and fades by stopping Picom |
| Super + W | Cycle between Fifth Leaf and Anti-Magic wallpapers |
| Print or Super + Shift + Print | Save and copy a full screenshot or a selected area |
| Super + Alt + L | Lock the session |
| Super + Shift + R | Reload bspwm and the bars |

Five workspaces are initialized per connected display at session start. Smaller displays get a compact bar. Wide bars show updates, CPU, RAM, CPU temperature, network transfer rate, volume, uptime, date and a clock. Add or rearrange your displays with XRandR, then reload bspwm with Super + Shift + R.

### VPN, locking and audio

- **VPN.** With NetworkManager already running, import your VPN or WireGuard profile. A single profile is discovered automatically. For multiple profiles, copy `config/crimson-grimoire/settings.example` to `${XDG_CONFIG_HOME:-$HOME/.config}/crimson-grimoire/settings`, then set `VPN_UUID` using `nmcli -f NAME,UUID,TYPE connection show`.
- **Lock.** xss-lock uses i3lock and a pixelated crimson overlay. For custom **DENIED** text, install the optional [i3lock-color](https://aur.archlinux.org/packages/i3lock-color) variant. The stock i3lock package shows its standard failed-password indicator.
- **Audio.** The volume module uses WirePlumber. Cava listens to a PulseAudio-compatible server such as PipeWire with `pipewire-pulse`. Open the visualizer and play audio to see the bars.
- **Network and sensors.** A dash indicates an unavailable source. Network speed is measured on the system’s default IPv4 or IPv6 interface. The CPU temperature display depends on the kernel driver and hardware.

### Optional BlackArch repository

`./install.sh --blackarch` also downloads the official BlackArch repository bootstrap. Compare the printed hash against the [current BlackArch download page](https://blackarch.org/downloads.html), enter the published value and confirm before the installer runs the script. The desktop has no dependency on BlackArch. Skip this flag if BlackArch is already configured.

## Credits

Black Clover belongs to its respective creators and rights holders. Crimson Grimoire is an unofficial fan theme.
