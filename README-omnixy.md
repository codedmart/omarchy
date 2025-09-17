# Omnixy (Work in Progress)

> Nix + Home Manager migration of Omarchy (Hyprland workstation in one command).

## Status

Milestone M1 (Hyprland + nixGL) COMPLETE:
- Dynamic per-user config discovery (`home/users/*.nix`).
- Hyprland module with configurable launcher (walker/fuzzel/wofi) + cliphist integration.
- Installer auto-creates user module and runs nixGL wrapper generation.
- Extended GPU app wrappers: hyprland, waybar, foot, alacritty, kitty, browsers, mpv, imv, obs, code, steam, etc.
- Display manager session file added (`host/hyprland-session.desktop`).
- Application grouping modules (core + dev) introduced.
- Additional modules added: media, comms, creative (optional enable flags).
- Theme system implemented with Catppuccin palette + font provisioning.

Starting Milestone M2 (Application parity + dev stacks):
- Package grouping modules: `modules/apps-core.nix`, `modules/apps-dev.nix`.
- Language toolchain option list (Go, Node, Python, Ruby, Rust) with selective inclusion.
- Next: audit remaining Omarchy apps, themes, and specialized scripts.

## Quick Start (Non-NixOS)

Clone the repository:
```bash
git clone https://github.com/omnixy/omnixy.git
cd omnixy
```

Run the installer (will install Nix + Home Manager if missing, create your user module, apply config):
```bash
./scripts/install-omnixy.sh
```

Your user module will be created at `home/users/$USER.nix` on first run. Edit it, then re-apply:
```bash
home-manager switch --flake .#$USER
```

To disable Hyprland for a user (headless usage), add:
```nix
omnixy.desktop.hyprland.enable = false;
```
to your user module.

## Structure
```
flake.nix
home/
  default.nix
modules/
  common.nix            # Shared environment defaults
  desktop-hyprland.nix  # Hyprland + Wayland environment
  theme.nix             # Theme system (palette, fonts, starship, foot colors)
  apps-core.nix         # Core user-facing utilities/apps
  apps-dev.nix          # Dev toolchains (configurable)
  apps-media.nix        # Media & streaming tools
  apps-comms.nix        # Communications (Slack, Zoom, Element, etc.)
  apps-creative.nix     # Creative / graphics (disabled by default)
home/users/
  example.nix           # Sample user config
scripts/
  install-omnixy.sh
host/
  debian.sh
  ubuntu.sh
  fedora.sh
  hyprland-session.desktop
```

## Development Shell
Enter a dev shell with base tools (includes hyprland for building/testing wrappers):
```bash
nix develop
```

## nixGL Wrappers
If nixGL is installed (e.g.):
```bash
nix profile install github:guibou/nixGL
```
Regenerate wrappers manually anytime:
```bash
./scripts/wrap-nixgl
```
Wrappers are placed in `~/.local/bin` and will proxy GPU apps through the correct GL stack (`nixGLNvidia`, `nixGLRadeon`, etc.). Electron-based apps (Chromium, VS Code, Slack, Element) receive Wayland ozone flags automatically.

## Upcoming (Roadmap)
M2 (in progress):
- Full application parity (audit original Omarchy list → map to nixpkgs).
- Waybar theme + battery/audio/network styling parity.
- Theme system foundation (GTK/icon/cursor/font derivations).
- Additional wrappers for edge GPU apps (e.g. Blender, Inkscape if included).

M3:
- Additional language tooling modules (split dev modules per language).
- Fonts + fallback sets + fontconfig tuning.

M4:
- Polished themes, wallpapers, terminal palettes, and Starship color integration.
- Migration of remaining helper scripts as Nix modules or bin wrappers.

## Contributing
Draft phase—PRs welcome for: more robust GPU detection, Hyprland config migration, waybar improvements, wrapper coverage.

## License
Inherited from original Omarchy (see `LICENSE`).
