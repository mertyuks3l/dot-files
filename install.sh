#!/usr/bin/env bash
# ╔══════════════════════════════════════════════════════════════════╗
# ║  CachyOS (KDE Plasma) Post-Install Bootstrap Script             ║
# ║  Hyprland (Lua) + Noctalia v5 + Alacritty + KDE Apps + Zsh      ║
# ║                                                                  ║
# ║  Usage:                                                          ║
# ║    chmod +x install.sh && ./install.sh                           ║
# ║    ./install.sh --dry-run    (preview without executing)         ║
# ║                                                                  ║
# ║  Run as a NORMAL USER on CachyOS with KDE Plasma installed.      ║
# ║  The script uses sudo when root privileges are needed.           ║
# ╚══════════════════════════════════════════════════════════════════╝

set -euo pipefail

# ── Flags ──────────────────────────────────────────────────────────
DRY_RUN=false
if [[ "${1:-}" == "--dry-run" ]]; then
    DRY_RUN=true
fi

# ── Colors & helpers ───────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

info()    { echo -e "${BLUE}[INFO]${NC} $*"; }
success() { echo -e "${GREEN}[  OK]${NC} $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $*"; }
error()   { echo -e "${RED}[FAIL]${NC} $*"; }
step()    { echo -e "\n${CYAN}${BOLD}━━━ $* ━━━${NC}\n"; }

run() {
    if $DRY_RUN; then
        echo -e "  ${YELLOW}[DRY-RUN]${NC} $*"
    else
        # shellcheck disable=SC2294
        eval "$@"
    fi
}

# ── Configuration ─────────────────────────────────────────────────
DOTFILES_REPO="https://github.com/mertyuks3l/dot-files.git"
DOTFILES_DIR="$HOME/dot-files"
CONFIG_DIR="$HOME/.config"

# ══════════════════════════════════════════════════════════════════
# 1. PRE-FLIGHT CHECKS
# ══════════════════════════════════════════════════════════════════
step "1/8 · Pre-flight checks"

# Don't run as root
if [[ $EUID -eq 0 ]]; then
    error "Do not run this script as root. Run as a normal user."
    exit 1
fi
success "Running as user: $USER"

# Check internet
has_internet() {
    # Some hosts (e.g. cachyos.org) drop ping/ICMP, so try HTTPS first, then ping fallbacks
    curl -fsS --max-time 5 -o /dev/null https://archlinux.org 2>/dev/null && return 0
    curl -fsS --max-time 5 -o /dev/null https://www.google.com 2>/dev/null && return 0
    ping -c 1 -W 3 1.1.1.1 &>/dev/null && return 0
    ping -c 1 -W 3 8.8.8.8 &>/dev/null && return 0
    return 1
}

if ! has_internet; then
    error "No internet connection. Connect to the internet and try again."
    exit 1
fi
success "Internet connection OK"

if $DRY_RUN; then
    warn "DRY-RUN mode: commands will be printed but not executed."
fi

# ══════════════════════════════════════════════════════════════════
# 2. AUR HELPER (CachyOS ships paru)
# ══════════════════════════════════════════════════════════════════
step "2/8 · Checking AUR helper (paru)"

if command -v paru &>/dev/null; then
    success "paru is already installed."
else
    info "Installing paru from the CachyOS repo..."
    run "sudo pacman -S --needed --noconfirm paru"
    success "paru installed."
fi

# ══════════════════════════════════════════════════════════════════
# 3. INSTALL REPO PACKAGES
#    KDE Plasma is already installed by CachyOS, so Dolphin, Kate,
#    Ark, Gwenview, polkit-kde-agent, kwallet, pipewire,
#    NetworkManager and power-profiles-daemon are already there.
# ══════════════════════════════════════════════════════════════════
step "3/8 · Installing packages"

PACMAN_PACKAGES=(
    # ── Hyprland & Wayland core ──
    hyprland
    xdg-desktop-portal-hyprland      # Screenshots / screen sharing
    xdg-desktop-portal-kde           # KDE file picker
    qt6-wayland
    qt5-wayland

    # ── Shell ──
    noctalia                         # Noctalia v5 desktop shell (bar, panels, lock, screenshots, clipboard)

    # ── Terminal & shell ──
    alacritty
    zsh

    # ── KDE apps / integration (most come with CachyOS KDE) ──
    dolphin                          # File manager
    kate                             # Text editor
    ark                              # Archives
    gwenview                         # Image viewer
    kcalc                            # Calculator
    plasma-systemmonitor             # System monitor
    polkit-kde-agent                 # Authentication agent
    kwallet-pam                      # Unlock KWallet on login
    plasma-integration               # QT_QPA_PLATFORMTHEME=kde
    breeze breeze-gtk breeze-icons breeze-cursors

    # ── Desktop utilities ──
    wl-clipboard                     # CLI clipboard helpers (wl-copy / wl-paste)
    brightnessctl                    # Brightness backend
    libnotify                        # notify-send (used by Hyprland Lua toggles)
    pavucontrol

    # ── Fonts ──
    ttf-cascadia-code-nerd           # CaskaydiaCove Nerd Font
    noto-fonts
    noto-fonts-emoji

    # ── CLI tools ──
    git
    curl
    wget
    bat                              # MANPAGER in zshrc
    fastfetch                        # System info (zshrc startup)
    unzip
)

info "Installing ${#PACMAN_PACKAGES[@]} packages via pacman..."
run "sudo pacman -S --needed --noconfirm ${PACMAN_PACKAGES[*]}"
success "Packages installed."

# ══════════════════════════════════════════════════════════════════
# 4. INSTALL AUR PACKAGES
# ══════════════════════════════════════════════════════════════════
step "4/8 · Installing AUR packages"

AUR_PACKAGES=(
    google-chrome                    # Browser (google-chrome-stable)
)

# A failed AUR build must not stop the rest of the setup
AUR_FAILED=()
for pkg in "${AUR_PACKAGES[@]}"; do
    if pacman -Qi "$pkg" &>/dev/null; then
        success "$pkg is already installed, skipping."
    else
        info "Installing $pkg..."
        if ! run "paru -S --noconfirm --needed $pkg"; then
            warn "Could not install $pkg, continuing without it."
            AUR_FAILED+=("$pkg")
        fi
    fi
done
if (( ${#AUR_FAILED[@]} == 0 )); then
    success "AUR packages installed."
fi

# Services: CachyOS KDE already enables the display manager, NetworkManager,
# bluetooth, pipewire and power-profiles-daemon (used by Noctalia's power
# profile widget). Do NOT install tlp - it conflicts with power-profiles-daemon.

# ══════════════════════════════════════════════════════════════════
# 5. SETUP ZSH + OH-MY-ZSH + PLUGINS + POWERLEVEL10K
# ══════════════════════════════════════════════════════════════════
step "5/8 · Setting up Zsh, Oh-My-Zsh, plugins & Powerlevel10k"

# Oh-My-Zsh
if [[ -d "$HOME/.oh-my-zsh" ]]; then
    success "Oh-My-Zsh is already installed."
else
    info "Installing Oh-My-Zsh..."
    # shellcheck disable=SC2016
    run 'sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended'
    success "Oh-My-Zsh installed."
fi

# Zsh plugins
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

if [[ -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]]; then
    success "zsh-autosuggestions already installed."
else
    info "Installing zsh-autosuggestions..."
    run "git clone https://github.com/zsh-users/zsh-autosuggestions $ZSH_CUSTOM/plugins/zsh-autosuggestions"
fi

if [[ -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]]; then
    success "zsh-syntax-highlighting already installed."
else
    info "Installing zsh-syntax-highlighting..."
    run "git clone https://github.com/zsh-users/zsh-syntax-highlighting $ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
fi

# Powerlevel10k
if [[ -d "$ZSH_CUSTOM/themes/powerlevel10k" ]]; then
    success "Powerlevel10k already installed."
else
    info "Installing Powerlevel10k theme..."
    run "git clone --depth=1 https://github.com/romkatv/powerlevel10k.git $ZSH_CUSTOM/themes/powerlevel10k"
fi

# Change default shell to zsh
if [[ "$(basename "$SHELL")" != "zsh" ]]; then
    info "Changing default shell to zsh..."
    run "chsh -s \$(which zsh)"
    success "Default shell changed to zsh."
else
    success "Default shell is already zsh."
fi

# ══════════════════════════════════════════════════════════════════
# 6. CLONE DOTFILES & CREATE SYMLINKS
# ══════════════════════════════════════════════════════════════════
step "6/8 · Cloning dotfiles & creating symlinks"

# Clone the repo if it doesn't exist
if [[ -d "$DOTFILES_DIR" ]]; then
    info "Dotfiles directory already exists at $DOTFILES_DIR."
    if git -C "$DOTFILES_DIR" diff --quiet && git -C "$DOTFILES_DIR" diff --cached --quiet; then
        info "Pulling latest changes..."
        run "git -C $DOTFILES_DIR pull --ff-only || true"
    else
        warn "Local modifications detected in $DOTFILES_DIR, skipping git pull."
    fi
else
    info "Cloning dotfiles from $DOTFILES_REPO..."
    run "git clone $DOTFILES_REPO $DOTFILES_DIR"
    success "Dotfiles cloned."
fi

# Helper: create a symlink, backing up existing files/non-empty dirs
link() {
    local src="$1"
    local dest="$2"

    local parent
    parent=$(dirname "$dest")
    if [[ ! -d "$parent" ]]; then
        run "mkdir -p $parent"
    fi

    if [[ -e "$dest" || -L "$dest" ]]; then
        if [[ "$(readlink -f "$dest" 2>/dev/null)" == "$(readlink -f "$src" 2>/dev/null)" ]]; then
            success "Already linked: $dest → $src"
            return
        fi
        # Never reuse a backup name: mv would overwrite an old file backup,
        # or move a directory inside the old one
        local base backup n=1
        base="${dest}.bak-$(date +%Y%m%d-%H%M%S)"
        backup="$base"
        while [[ -e "$backup" || -L "$backup" ]]; do
            backup="${base}_$n"
            n=$((n + 1))
        done
        warn "Backing up existing: $dest → $backup"
        run "mv -T $dest $backup"
    fi

    run "ln -sfn $src $dest"
    success "Linked: $dest → $src"
}

info "Creating symlinks..."

# ── Hyprland (Lua config) ──
link "$DOTFILES_DIR/hypr" "$CONFIG_DIR/hypr"

# ── Alacritty ──
run "mkdir -p $CONFIG_DIR/alacritty"
link "$DOTFILES_DIR/alacritty/alacritty.toml" "$CONFIG_DIR/alacritty/alacritty.toml"

# ── Noctalia v5 ──
run "mkdir -p $CONFIG_DIR/noctalia"
link "$DOTFILES_DIR/noctalia/config.toml" "$CONFIG_DIR/noctalia/config.toml"

# ── XDG portals (KDE file picker + Hyprland screencopy) ──
run "mkdir -p $CONFIG_DIR/xdg-desktop-portal"
link "$DOTFILES_DIR/xdg-desktop-portal/hyprland-portals.conf" "$CONFIG_DIR/xdg-desktop-portal/hyprland-portals.conf"

# ── Wallpapers ──
link "$DOTFILES_DIR/Wallpapers" "$HOME/Pictures/Wallpapers"

# ── Zsh ──
link "$DOTFILES_DIR/zsh/zshrc" "$HOME/.zshrc"

# ══════════════════════════════════════════════════════════════════
# 7. CREATE DIRECTORIES
# ══════════════════════════════════════════════════════════════════
step "7/8 · Creating directories"

# Screenshots output directory (used by Noctalia screenshot tool)
run "mkdir -p $HOME/Pictures/Screenshots"
success "Created ~/Pictures/Screenshots"

# User binaries directory (referenced in zshrc PATH)
run "mkdir -p $HOME/programs"
success "Created ~/programs"

# ══════════════════════════════════════════════════════════════════
# 8. DONE
# ══════════════════════════════════════════════════════════════════
step "8/8 · Setup complete!"

echo -e "${GREEN}${BOLD}"
echo "╔══════════════════════════════════════════════════════════════════╗"
echo "║                    Installation Complete! 🎉                    ║"
echo "╠══════════════════════════════════════════════════════════════════╣"
echo "║                                                                 ║"
echo "║  Your Hyprland + Noctalia v5 desktop is ready.                  ║"
echo "║                                                                 ║"
echo "║  Next steps:                                                    ║"
echo "║                                                                 ║"
echo "║  1. Log out and pick 'Hyprland' in the login screen session     ║"
echo "║     list (KDE Plasma stays available as a separate session).    ║"
echo "║                                                                 ║"
echo "║  2. On first Zsh launch, run 'p10k configure' to set up         ║"
echo "║     your Powerlevel10k prompt.                                  ║"
echo "║                                                                 ║"
echo "║  3. Noctalia starts automatically with Hyprland, picks a        ║"
echo "║     wallpaper from ~/Pictures/Wallpapers, and applies dynamic   ║"
echo "║     colors to Hyprland, Alacritty, KDE apps, and GTK.           ║"
echo "║                                                                 ║"
echo "╚══════════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

if (( ${#AUR_FAILED[@]} > 0 )); then
    warn "These AUR packages failed to install: ${AUR_FAILED[*]}"
    warn "Retry with: paru -S ${AUR_FAILED[*]}"
fi

if $DRY_RUN; then
    echo -e "${YELLOW}${BOLD}This was a DRY RUN. No changes were made.${NC}"
fi
