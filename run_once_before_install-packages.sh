#!/bin/bash

set -e

# 1. Update repositories
sudo apt update

# 2. Install core UI, CLI & typesetting tools (latest repository versions)
sudo apt install -y 
  git curl fzf ripgrep xclip wl-clipboard 
  xmonad libghc-xmonad-contrib-dev xmobar 
  polybar picom kitty rofi hsetroot 
  sioyek zathura brightnessctl xbacklight 
  build-essential cmake pkg-config python3-pip npm fd-find 
  golang-go 
  texlive-full

# 3. Install Kitty 0.33.0 alongside the system version
curl -L https://sw.kovidgoyal.net/kitty/installer.sh | sh /dev/stdin 
  installer=version-0.33.0 
  dest="$HOME/kitty-0.33.0" 
  launch=n

# Dedicated commands for Kitty 0.33.0
mkdir -p "$HOME/.local/bin"

ln -sf "$HOME/kitty-0.33.0/kitty.app/bin/kitty" 
  "$HOME/.local/bin/kitty-033"

ln -sf "$HOME/kitty-0.33.0/kitty.app/bin/kitten" 
  "$HOME/.local/bin/kitten-033"

# 4. Install music stack
sudo apt install -y 
  mopidy 
  mpc 
  ncmpcpp 
  playerctl 
  netcat-openbsd 
  xdotool 
  jq

# Mopidy extensions not provided by the Ubuntu packages.
python3 -m pip install --user 
  Mopidy-MPD 
  mopidy-tidal 
  tidalapi 
  papis

echo "Setup complete, whore"
