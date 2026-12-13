# Dot-Files

Personal desktop configuration for **CachyOS**:
- **Compositor:** Hyprland (modular Lua config in `hypr/*.lua`)
- **Desktop Shell:** Noctalia v5 (`noctalia/config.toml` — bar, launcher, notifications, clipboard, screenshots, lock screen, idle management, and dynamic wallpaper theming)
- **Terminal & Shell:** Alacritty + Zsh (Oh-My-Zsh + Powerlevel10k + `fastfetch` + `bat`)
- **Desktop Apps:** KDE Plasma suite (`dolphin`, `kate`, `ark`, `gwenview`, `kcalc`, `systemsettings`, `plasma-systemmonitor`, `polkit-kde-agent`, KWallet, and `xdg-desktop-portal-kde`)

## Installation

On CachyOS with KDE Plasma installed:

```bash
chmod +x install.sh
./install.sh --dry-run   # preview changes
./install.sh             # install packages & create symlinks
```

Log out and select **Hyprland** at the login screen (KDE Plasma remains available as a separate session).

## Layout

| Path | Purpose |
|---|---|
| `hypr/hyprland.lua` | Main Hyprland config (monitors, env, look & feel, animations, input) |
| `hypr/programs.lua` | Default applications & Noctalia IPC command prefix |
| `hypr/keybinds.lua` | Keybindings, Noctalia IPC actions, and toggle keys |
| `hypr/toggles.lua` | Power-save, focus, and touchpad toggle state (survives config reloads) |
| `hypr/rules.lua` | Smart gaps, workspace rules, KDE/Noctalia window rules, and blur layer rules |
| `hypr/autostart.lua` | Autostarts Noctalia, KDE Polkit agent, KWallet PAM unlock, and `kbuildsycoca6` |
| `noctalia/config.toml` | Noctalia v5 configuration (wallpaper colors, templates, idle lock, vertical monitor bar) |
| `alacritty/alacritty.toml` | Alacritty font, padding, opacity, and Noctalia color import |
| `xdg-desktop-portal/hyprland-portals.conf` | Routes file pickers to KDE and screencopy/screenshots to Hyprland |
| `zsh/zshrc` | Zsh, Oh-My-Zsh, Powerlevel10k, `fastfetch`, and `bat` manpager |
| `Wallpapers/` | Wallpaper collection (symlinked to `~/Pictures/Wallpapers`) |

## Screenshots

<img src="screenshots/01.png" alt="Screenshot-01" width="400">

<img src="screenshots/02.png" alt="Screenshot-02" width="400">

<img src="screenshots/03.png" alt="Screenshot-03" width="400">

## Credits

The wallpapers are from [dharmx/walls](https://github.com/dharmx/walls/tree/main).
