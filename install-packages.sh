#!/bin/bash
set -euo pipefail

omarchy update -y

# Official repo packages
omarchy pkg add flatpak omarchy-fish wtype voxtype-bin imv

# Curated apps: installs the package plus Omarchy theme/defaults/services
omarchy install editor vscode
omarchy install dictation voxtype
omarchy install terminal ghostty # installs and sets the default terminal

# AI agents
omarchy install ai cli kilo
omarchy install ai cli agy
omarchy install ai cli opencode
omarchy default agent --select opencode # opencode as default

# Flathub remote, system-wide
if ! flatpak remotes --system | grep -q flathub; then
  sudo flatpak remote-add --if-not-exists --system flathub https://dl.flathub.org/repo/flathub.flatpakrepo
fi

# Fish as login shell
if [[ "$(getent passwd "$USER" | cut -d: -f7)" != "/usr/bin/fish" ]]; then
  sudo chsh -s /usr/bin/fish "$USER"
fi

# Brave Origin as default browser
omarchy install browser brave-origin
omarchy default browser brave-origin

# imv for images only, leaving video/audio to Omarchy's Omaview
omarchy pkg add imv
IMV=/usr/share/applications/imv-dir.desktop
if [[ -f "$IMV" ]]; then
  for mime in $(grep -oP '(?<=^MimeType=).*' "$IMV" | tr ';' '\n' | grep '^image/' || true); do
    xdg-mime default imv-dir.desktop "$mime" || true
  done
fi

echo "Done. Log out and back in for the fish shell."
