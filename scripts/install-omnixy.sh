#!/usr/bin/env bash
set -euo pipefail

# Omnixy installer (M1)
# Responsibilities:
#  - Detect distro (Debian/Ubuntu/Fedora)
#  - Ensure minimal host deps for Nix install (curl, xz, sudo)
#  - Install multi-user Nix if absent
#  - Enable experimental features (flakes, nix-command)
#  - Ensure Home Manager installed
#  - Create per-user module under home/users/$USER.nix if missing
#  - Perform home-manager switch for that user
#  - Generate nixGL wrappers (scripts/wrap-nixgl) if nixGL present
#  - (Future) execute host prerequisite script automatically

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

color() { printf "\033[%sm%s\033[0m" "$1" "$2"; }
info() { echo "$(color 36 [INFO]) $*"; }
warn() { echo "$(color 33 [WARN]) $*"; }
err()  { echo "$(color 31 [ERR])  $*" >&2; }

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || { err "Missing required command: $1"; exit 1; }
}

# 1. Detect distro (simple /etc/os-release parse)
detect_distro() {
  if [[ -f /etc/os-release ]]; then
    . /etc/os-release
    echo "$ID" # e.g. debian, ubuntu, fedora
  else
    echo "unknown"
  fi
}

DISTRO=$(detect_distro)
info "Detected distro: $DISTRO"

# 2. Ensure base host packages (best effort)
case "$DISTRO" in
  debian|ubuntu)
    if ! command -v curl >/dev/null 2>&1; then
      sudo apt-get update -y && sudo apt-get install -y curl xz-utils git
    fi
    ;;
  fedora)
    if ! command -v curl >/dev/null 2>&1; then
      sudo dnf install -y curl xz git
    fi
    ;;
  *)
    warn "Unsupported distro for automatic host prep. Continuing anyway..."
    ;;
esac

need_cmd curl
need_cmd git

# 3. Install Nix (multi-user) if missing
if ! command -v nix >/dev/null 2>&1; then
  info "Installing Nix (multi-user)..."
  sh <(curl -L https://nixos.org/nix/install) --daemon
  info "Nix installed. You may need to open a new shell if environment isn't updated."
fi

# Ensure profile is sourced
if [[ -f /etc/profile.d/nix-daemon.sh ]]; then
  # shellcheck disable=SC1091
  . /etc/profile.d/nix-daemon.sh
fi

# 4. Enable experimental features
mkdir -p "$HOME/.config/nix"
if ! grep -q 'experimental-features' "$HOME/.config/nix/nix.conf" 2>/dev/null; then
  echo 'experimental-features = nix-command flakes' >> "$HOME/.config/nix/nix.conf"
  info "Enabled nix-command & flakes."
fi

# 5. Ensure Home Manager installed (standalone via profile)
if ! nix profile list | grep -q home-manager-path; then
  info "Installing Home Manager profile..."
  nix profile install github:nix-community/home-manager/release-24.05
fi

# 6. Ensure per-user module exists (dynamic flake discovery)
USER_MODULE="$REPO_ROOT/home/users/$USER.nix"
if [[ ! -f "$USER_MODULE" ]]; then
  info "Creating user module: $USER_MODULE"
  mkdir -p "$(dirname "$USER_MODULE")"
  cat >"$USER_MODULE" <<EOF
{ config, pkgs, lib, ... }:
{
  home.username = "$USER";
  home.homeDirectory = "$HOME";
  home.stateVersion = "24.05"; # Set once

  # Extend packages (optional example additions)
  home.packages = (config.home.packages or []) ++ (with pkgs; [
    bat
  ]);

  programs.git.userName = "${GIT_AUTHOR_NAME:-$USER}";
  programs.git.userEmail = "${GIT_AUTHOR_EMAIL:-$USER@localhost}";

  # Hyprland enabled by default via module option; override if desired:
  # omnixy.desktop.hyprland.enable = true;
}
EOF
fi

HM_USER="$USER"
info "Running home-manager switch for $HM_USER (may take a while on first build)..."
set -x
home-manager switch --flake "$REPO_ROOT#$HM_USER"
set +x

# 7. Attempt nixGL wrapper generation
if [[ -x "$REPO_ROOT/scripts/wrap-nixgl" ]]; then
  if command -v nixGL >/dev/null 2>&1 || command -v nixGLNvidia >/dev/null 2>&1; then
    info "Generating nixGL wrappers..."
    bash "$REPO_ROOT/scripts/wrap-nixgl" || warn "nixGL wrapper generation failed"
  else
    warn "nixGL not installed yet. Install with: nix profile install github:guibou/nixGL and re-run scripts/wrap-nixgl"
  fi
else
  warn "wrap-nixgl script missing/executable bit not set."
fi

info "Omnixy M1 applied. Launch Hyprland (if not via DM) with: hyprland"
echo "(If wrappers were created, 'hyprland' may now invoke through nixGL automatically.)"
