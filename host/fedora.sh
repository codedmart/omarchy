#!/usr/bin/env bash
set -euo pipefail
# Fedora host prerequisites for Omnixy (placeholder)
# Run with: sudo ./host/fedora.sh

need() { command -v "$1" >/dev/null 2>&1 || { echo "Missing $1"; exit 1; }; }
need dnf

# SELinux note: May need permissive mode for Nix daemon initially.
# setenforce Permissive (user can decide) -- not automated here.

dnf install -y \
  seatd \
  pipewire pipewire-alsa pipewire-pulseaudio pipewire-jack wireplumber \
  dbus-daemon \
  xdg-desktop-portal-wlr xdg-desktop-portal \
  pam_u2f \
  gammastep \
  fontconfig

if systemctl list-unit-files | grep -q seatd.service; then
  systemctl enable --now seatd.service || true
fi

echo "[INFO] Fedora prerequisites installed. Consider reviewing SELinux policy for Nix if issues arise."
