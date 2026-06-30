#!/usr/bin/env bash
# crowDotfiles install script
# Creates symlinks from this repo into ~/.config so changes here are live immediately.
# Run from inside the repo: bash install.sh

set -e

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="$HOME/.config"

link() {
    local src="$REPO/.config/$1"
    local dst="$CONFIG/$1"
    if [ -e "$dst" ] && [ ! -L "$dst" ]; then
        echo "  backing up existing $dst → $dst.bak"
        mv "$dst" "$dst.bak"
    fi
    ln -sfn "$src" "$dst"
    echo "  linked $dst"
}

echo "==> Installing dotfiles from $REPO"

# ── Install dependencies ───────────────────────────────────────────────────
echo ""
echo "==> Checking dependencies..."

install_if_missing() {
    if ! command -v "$1" &>/dev/null; then
        echo "  installing $2..."
        sudo apt-get install -y "$2" &>/dev/null && echo "  ✓ $2" || echo "  ✗ $2 (install manually)"
    else
        echo "  ✓ $1"
    fi
}

install_if_missing hyprland       hyprland
install_if_missing quickshell     quickshell
install_if_missing kitty          kitty
install_if_missing pamixer        pamixer
install_if_missing brightnessctl  brightnessctl
install_if_missing nmcli          network-manager
install_if_missing pipewire       pipewire
install_if_missing wireplumber    wireplumber
install_if_missing wpctl          wireplumber
install_if_missing python3        python3

# ── Nerd Font ─────────────────────────────────────────────────────────────
FONT_DIR="$HOME/.local/share/fonts/JetBrainsMono"
FONT_FILE="$FONT_DIR/JetBrainsMonoNerdFont-Regular.ttf"
if [ ! -f "$FONT_FILE" ]; then
    echo ""
    echo "==> Installing JetBrainsMono Nerd Font..."
    mkdir -p "$FONT_DIR"
    curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip" \
        -o /tmp/JetBrainsMono.zip
    unzip -o /tmp/JetBrainsMono.zip "JetBrainsMonoNerdFont-Regular.ttf" -d "$FONT_DIR"
    fc-cache -f
    echo "  ✓ JetBrainsMono Nerd Font installed"
else
    echo "  ✓ JetBrainsMono Nerd Font already present"
fi

# ── Symlink configs ───────────────────────────────────────────────────────
echo ""
echo "==> Linking configs..."
mkdir -p "$CONFIG"
link quickshell
link hypr

# ── Make scripts executable ───────────────────────────────────────────────
chmod +x "$REPO"/.config/hypr/scripts/*.sh 2>/dev/null || true
chmod +x "$REPO"/.config/quickshell/scripts/*.sh 2>/dev/null || true
echo "  ✓ scripts marked executable"

# ── PipeWire user services ────────────────────────────────────────────────
echo ""
echo "==> Enabling PipeWire user services..."
systemctl --user daemon-reload 2>/dev/null || true
systemctl --user enable --now pipewire wireplumber 2>/dev/null && echo "  ✓ pipewire + wireplumber enabled" || echo "  (services already running)"

echo ""
echo "Done. Start Hyprland with: Hyprland"
echo "Or switch to a free TTY and run: Hyprland"
