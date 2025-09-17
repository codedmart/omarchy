#!/usr/bin/env bash
set -euo pipefail

# Omnixy Ubuntu Bootstrap Script
# Goal: minimal host prep + Nix + Home Manager activation for Omarchy -> Omnixy parity.
# Idempotent where practical.

if [[ ${EUID} -ne 0 ]]; then
  echo "[!] Please run as root (sudo) so we can install base packages." >&2
  exit 1
fi

USER_NAME=${SUDO_USER:-$(logname 2>/dev/null || echo "$USER")}
USER_HOME=$(eval echo "~${USER_NAME}")
REPO_DIR=${REPO_DIR:-"$PWD"}

cat <<'HDR'
=== Omnixy Ubuntu Installer ===
This will:
  1. Install minimal Ubuntu packages required for Wayland + Hyprland session.
  2. Install Nix (multi-user) if missing.
  3. Enable Home Manager (via flake) for the target user.
  4. Symlink Omarchy assets and activate the Omnixy config.
  5. Create a Hyprland session file (optional if DM not present).
HDR

read -rp "Proceed? [y/N] " ans
[[ ${ans,,} == y ]] || { echo "Aborted."; exit 1; }

APT_PKGS=(
  curl git jq unzip ca-certificates build-essential pkg-config
  seatd dbus-user-session dbus-x11
  pipewire wireplumber pipewire-audio pipewire-pulse pipewire-alsa
  swaybg xdg-desktop-portal xdg-desktop-portal-wlr
  libnotify-bin
  fonts-firacode
)

echo "[*] Updating apt metadata..."
apt-get update -y

echo "[*] Installing required apt packages (minimal set)..."
apt-get install -y --no-install-recommends "${APT_PKGS[@]}"

# Ensure user in seat/ video groups for DRM/seatd
usermod -aG seat,video "${USER_NAME}" || true

# Install Nix multi-user if not present
if ! command -v nix >/dev/null 2>&1; then
  echo "[*] Installing Nix (multi-user)..."
  sh <(curl -L https://nixos.org/nix/install) --daemon
  systemctl daemon-reload
  systemctl enable --now nix-daemon || true
fi

# Source Nix profile for root so we can use nix as we set up user flake build
if [[ -f /etc/profile.d/nix-daemon.sh ]]; then
  . /etc/profile.d/nix-daemon.sh
fi

# Ensure home-manager in flake (handled by repo's flake inputs)
# Create user module if missing
USER_MODULE="$REPO_DIR/home/users/${USER_NAME}.nix"
if [[ ! -f "$USER_MODULE" ]]; then
  echo "[*] Creating user module $USER_MODULE"
  mkdir -p "$REPO_DIR/home/users"
  cat >"$USER_MODULE" <<EOF
{ config, pkgs, ... }: {
  home.username = "${USER_NAME}";
  home.homeDirectory = "${USER_HOME}";
  home.stateVersion = "24.05";
  # Place for any user-local overrides.
}
EOF
  chown ${USER_NAME}:${USER_NAME} "$USER_MODULE"
fi

# Prepare Hyprland session (if using a Display Manager like GDM / LightDM)
SESSION_DIR="/usr/share/wayland-sessions"
SESSION_FILE="$SESSION_DIR/hyprland-omnixy.desktop"
mkdir -p "$SESSION_DIR"
cat > "$SESSION_FILE" <<'EOF'
[Desktop Entry]
Name=Hyprland (Omnixy)
Comment=Hyprland Compositor Session (Omnixy Parity)
Exec=env XDG_SESSION_TYPE=wayland dbus-run-session hyprland
Type=Application
DesktopNames=Hyprland
EOF
chmod 644 "$SESSION_FILE"

echo "[*] Building Home Manager configuration for ${USER_NAME}..."
# Use sudo -u to build as the target user so store GC roots associate correctly.
sudo -u "${USER_NAME}" nix build "$REPO_DIR#homeConfigurations.${USER_NAME}.activationPackage"

echo "[*] Activating Home Manager configuration..."
sudo -u "${USER_NAME}" ./result/activate

cat <<POST

=== Omnixy Install Complete ===
Next steps:
  1. Log out or reboot to ensure environment (seatd, pipewire, portals) fully active.
  2. At the login screen pick: "Hyprland (Omnixy)" session.
  3. After login, run: omarchy-menu  (or press your configured launcher shortcut) to verify.

If Hyprland fails to start, inspect logs:
  journalctl --user -b -u pipewire -u wireplumber | tail -n 200
  journalctl -b | grep -i hypr

Reboot now? (recommended) [y/N]
POST
read -rp "> " reboot_ans
if [[ ${reboot_ans,,} == y ]]; then
  echo "[*] Rebooting..."
  reboot
else
  echo "[i] Reboot skipped. Reboot manually to finish setup."
fi
