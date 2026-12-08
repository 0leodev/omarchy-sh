#!/bin/bash
set -euo pipefail

omarchy update -y

# Official repo packages
omarchy pkg add flatpak omarchy-fish wtype voxtype-bin imv

# Integrated installs
omarchy install editor vscode
omarchy install browser brave-origin

# AI agents
omarchy install ai cli agy
omarchy install ai cli kilo
omarchy install ai cli opencode

# Set defaults
omarchy install terminal ghostty # installs and sets the default terminal
omarchy default browser brave-origin
omarchy default agent opencode

# Setup Voxtype (model download + systemd service + Omarchy integration)
voxtype setup --download --no-post-install # downloads default Whisper base.en model
voxtype setup systemd
voxtype setup omarchy  # Links Voxtype into Omarchy's plugin system

# Fish as login shell
if [[ "$(getent passwd "$USER" | cut -d: -f7)" != "/usr/bin/fish" ]]; then
  echo "==> Setting Fish as default"
  sudo chsh -s /usr/bin/fish "$USER"
fi

# Add Flathub remote
if ! flatpak remotes | grep -q flathub; then
  echo "==> Adding Flathub remote"
  sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
fi

# imv for images only, leaving video/audio to Omarchy's Omaview
IMV=/usr/share/applications/imv-dir.desktop
if [[ -f "$IMV" ]]; then
  for mime in $(grep -oP '(?<=^MimeType=).*' "$IMV" | tr ';' '\n' | grep '^image/' || true); do
    xdg-mime default imv-dir.desktop "$mime" || true
  done
fi

echo "Done. Log out and back in for the fish shell."
