#!/usr/bin/env bash

set -Eeuo pipefail

# ============================================================
# Helpers
# ============================================================

log() {
    printf '\n\033[1;34m==> %s\033[0m\n' "$1"
}

has_apt_package() {
    local candidate
    candidate="$(apt-cache policy "$1" | awk '/Candidate:/ {print $2}')"
    [[ -n "$candidate" && "$candidate" != "(none)" ]]
}

install_snap() {
    local app="$1"

    if ! command -v snap >/dev/null 2>&1; then
        sudo apt-get install -y snapd
        sudo systemctl enable --now snapd.socket || true
    fi

    if [[ ! -e /snap && -d /var/lib/snapd/snap ]]; then
        sudo ln -s /var/lib/snapd/snap /snap
    fi

    if ! sudo snap list "$app" >/dev/null 2>&1; then
        sudo snap install "$app" --classic
    fi
}

export PATH="$HOME/.local/bin:$HOME/go/bin:$PATH"

mkdir -p "$HOME/.local/bin"

# ============================================================
# 1. System packages
# ============================================================

log "Updating repositories"

sudo apt-get update

PACKAGES=(
    git
    curl
    wget
    ca-certificates

    fzf
    ripgrep
    fd-find
    jq

    xclip
    wl-clipboard

    xmonad
    libghc-xmonad-contrib-dev
    xmobar
    polybar
    picom
    rofi
    hsetroot

    zathura
    brightnessctl
    xbacklight

    build-essential
    cmake
    pkg-config

    python3
    python3-pip
    python3-venv
    python3-yaml
    pipx

    nodejs
    npm
    golang-go

    # Neovim / Snacks / Papis dependencies
    sqlite3
    libsqlite3-0
    libsqlite3-dev
    imagemagick
    ghostscript
    poppler-utils
    default-jre-headless

    # LaTeX
    texlive-full

    # Music utilities
    mpc
    ncmpcpp
    playerctl
    netcat-openbsd
    xdotool
)

sudo apt-get install -y "${PACKAGES[@]}"

# Sioyek is not available in every Ubuntu/Debian repository.
if has_apt_package sioyek; then
    sudo apt-get install -y sioyek
else
    echo "Sioyek unavailable through APT; install it separately."
fi

# fd-find is named fdfind on Ubuntu/Debian.
if command -v fdfind >/dev/null 2>&1; then
    ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"
fi

# ============================================================
# 2. Ghostty
# ============================================================

log "Installing Ghostty"

# Ubuntu 26.04+ provides Ghostty in its official repositories.
if has_apt_package ghostty; then
    sudo apt-get install -y ghostty
else
    # Snap fallback for older Ubuntu/Debian releases.
    install_snap ghostty
fi

# ============================================================
# 3. Neovim
# ============================================================

log "Installing Neovim"

sudo apt-get install -y neovim

NVIM_VERSION="$(nvim --version | sed -n '1s/^NVIM v//p')"

# Your configuration uses vim.o.winborder.
# Ensure Neovim 0.11 or newer.
if ! dpkg --compare-versions "$NVIM_VERSION" ge 0.11.0; then
    log "APT Neovim is too old; installing current Snap version"

    install_snap nvim

    ln -sf /snap/bin/nvim "$HOME/.local/bin/nvim"
fi

# ============================================================
# 4. Neovim external dependencies
# ============================================================

log "Installing Neovim command-line tools"

# Prettier is explicitly configured in conform.nvim.
# tree-sitter CLI is required by tree-sitter-manager.nvim.
sudo npm install --global prettier tree-sitter-cli

# LazyGit is used by Snacks.
if has_apt_package lazygit; then
    sudo apt-get install -y lazygit
else
    go install github.com/jesseduffield/lazygit@latest
    ln -sf "$HOME/go/bin/lazygit" "$HOME/.local/bin/lazygit"
fi

# ============================================================
# 5. Python applications
# ============================================================

log "Installing Papis"

if ! pipx list --short | grep -q '^papis '; then
    pipx install papis
fi

log "Installing Mopidy and extensions"

if ! pipx list --short | grep -q '^mopidy '; then
    pipx install mopidy
fi

# Keep Mopidy extensions in the same isolated environment.
for package in Mopidy-MPD mopidy-tidal tidalapi; do
    if ! pipx runpip mopidy show "$package" >/dev/null 2>&1; then
        pipx inject mopidy "$package"
    fi
done

# ============================================================
# 6. Final checks
# ============================================================

log "Checking installations"

for command in \
    git \
    nvim \
    ghostty \
    rg \
    fd \
    fzf \
    lazygit \
    magick \
    tree-sitter \
    prettier \
    papis \
    mopidy \
    latexmk \
    pdflatex \
    gs
do
    if command -v "$command" >/dev/null 2>&1; then
        printf '  [OK] %s\n' "$command"
    else
        printf '  [MISSING] %s\n' "$command"
    fi
done

echo
echo "Setup complete."
echo "Restart your terminal if PATH changes are not visible."
