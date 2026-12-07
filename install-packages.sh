#!/bin/bash
set -euo pipefail

omarchy update -y

# Official repo packages
omarchy pkg add flatpak omarchy-fish wtype voxtype-bin imv

# Packages
omarchy install flatpak
omarchy install editor vscode
omarchy install dictation voxtype
omarchy install browser brave-origin

# AI agents
omarchy install ai cli agy
omarchy install ai cli kilo
omarchy install ai cli opencode

# Set defaults
omarchy install terminal ghostty # installs and sets the default terminal
omarchy default browser brave-origin
omarchy default agent --select opencode # --select sets opencode as default without launching it (keeps script non-interactive)

# Fish as login shell
if [[ "$(getent passwd "$USER" | cut -d: -f7)" != "/usr/bin/fish" ]]; then
  sudo chsh -s /usr/bin/fish "$USER"
fi

# imv for images only, leaving video/audio to Omarchy's Omaview
IMV=/usr/share/applications/imv-dir.desktop
if [[ -f "$IMV" ]]; then
  for mime in $(grep -oP '(?<=^MimeType=).*' "$IMV" | tr ';' '\n' | grep '^image/' || true); do
    xdg-mime default imv-dir.desktop "$mime" || true
  done
fi

echo "Done. Log out and back in for the fish shell."
