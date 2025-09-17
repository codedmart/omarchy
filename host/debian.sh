#!/usr/bin/env bash
set -euo pipefail
# Debian host prerequisites for Omnixy (placeholder)
# Installs minimal services not (easily) managed via Home Manager.
# Run with: sudo ./host/debian.sh

need() { command -v "$1" >/dev/null 2>&1 || { echo "Missing $1"; exit 1; }; }
need apt-get

apt-get update -y
apt-get install -y \
  seatd \
  pipewire pipewire-audio-client-libraries wireplumber \
  dbus-user-session \
  xdg-desktop-portal-wlr xdg-desktop-portal \
  libpam-u2f \
  gammastep \
  fontconfig

# Enable seatd (if using seatd; systemd-logind may suffice otherwise)
if systemctl list-unit-files | grep -q seatd.service; then
  systemctl enable --now seatd.service || true
fi

echo "[INFO] Debian prerequisites installed."
