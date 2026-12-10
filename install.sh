#!/usr/bin/env bash
# bash <(curl -fsSL https://raw.githubusercontent.com/deviengeorge/battery-buddy/main/install.sh)
# Set your name at install: BUDDY_NAME="Sara" bash <(curl -fsSL ...)
set -euo pipefail
DIR="$HOME/.local/share/battery-buddy"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}/battery-buddy/config"

command -v quickshell >/dev/null || echo "Needs quickshell (Arch: pacman -S quickshell)"
fc-list | grep -qi cairo || echo "Tip: install the Cairo font for the Arabic text."

if [ -d "$DIR/.git" ]; then git -C "$DIR" pull -q --ff-only
else git clone -q --depth 1 https://github.com/deviengeorge/battery-buddy.git "$DIR"; fi

mkdir -p "$HOME/.local/bin" "$HOME/.config/systemd/user" "$(dirname "$CONF")"
ln -sf "$DIR/battery-buddy" "$HOME/.local/bin/battery-buddy"
ln -sf "$DIR/battery-buddy.service" "$HOME/.config/systemd/user/battery-buddy.service"
if [ ! -f "$CONF" ]; then
  cp "$DIR/config.example" "$CONF"
  sed -i "s|^NAME=.*|NAME=\"${BUDDY_NAME:-}\"|" "$CONF"
fi

systemctl --user daemon-reload
systemctl --user enable --now battery-buddy.service
echo "Installed. Edit $CONF, then: systemctl --user restart battery-buddy"
echo "Preview a popup: battery-buddy --test 10"
