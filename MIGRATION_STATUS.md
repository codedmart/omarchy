## Direct Port Migration Status

Status codes:
| Code | Meaning |
|------|---------|
| unported | Exists in Omarchy, not yet migrated |
| ported | Functionality present in Omnixy (verified) |
| gap | Cannot port yet (licensing / unavailable) |
| excluded | Intentionally omitted (Arch-specific / superseded) |

### Applications
| Artifact | Status | Notes |
|----------|--------|-------|
| mpv.desktop | ported | `mpv` present; upstream desktop file supplied by package |
| imv.desktop | ported | `imv` present; upstream desktop file supplied by package |
| nvim.desktop | ported | Generated only if upstream desktop file absent (conditional in `apps-core.nix`) |
| typora.desktop | gap | Proprietary; no replacement added |

### Hyprland / Desktop
| Component | Status | Notes |
|-----------|--------|-------|
| hyprland.conf loader | ported | Fragment sourcing recreated in `desktop-hyprland.nix` |
| looknfeel.conf | ported | Deployed via xdg.dataFile |
| envs.conf | ported | Deployed via xdg.dataFile |
| input.conf | ported | Deployed via xdg.dataFile |
| windows.conf | ported | Deployed via xdg.dataFile |
| autostart.conf | ported | Deployed via xdg.dataFile |
| bindings (media/tiling/utilities) | ported | Deployed via xdg.dataFile |
| walker theme css | ported | Verify substitution matches original tokens |
| waybar config/style | ported | Original config.jsonc + style.css deployed |

### Scripts Strategy
All original Omarchy scripts are now exposed verbatim by symlinking the repository `bin/` directory into `~/.local/share/omarchy/bin` and prepending that path. This achieves maximum fidelity with minimal Nix duplication. Granular per-script migration tracking is no longer required; any non‑functional script becomes an execution/runtime bug rather than a migration gap.

Exceptions / Notes:
- Pacman/AUR dependent scripts (pkg-* / aur / update / refresh pacman mirrorlist) will not function on non-Arch hosts without additional host tooling; they are retained verbatim for parity but effectiveness depends on environment.
- If strict cross‑distro operation is later desired, a separate adaptation layer (not part of direct port) can replace or shim these.

### Provisional / To Review
| Item | Rationale |
|------|-----------|
| apps-core.nix | Minimal now (mpv, imv, neovim); review again after finishing scripts |
| apps-dev.nix | Disabled by default to avoid non-port additions |
| theme.nix | Palette abstraction — keep only if mirrors original colors; else collapse to raw values |

### Next Actions
1. Validate theme & font rotation scripts (omarchy-theme-* / omarchy-font-*) operate with existing assets.
2. Smoke test under Hyprland on Ubuntu:
	- waybar loads (modules visible)
	- omarchy-menu launches launcher
	- screenshot / screenrecord scripts create files / stop works
	- lock (hyprlock) + idle (hypridle) + sunset (hyprsunset) function
	- audio switch + brightness + battery scripts (if applicable) run without error
	- font + theme change scripts update style assets
3. Note Arch-specific scripts (pkg/aur/update) as host-dependent; leave untouched for parity.
4. Optional: Provide README note on limitations outside Arch (deferred).

This file tracks only direct-port elements. Anything not listed here is not to be added until parity is complete. Non-core scripts will migrate only if proven necessary to replicate baseline Omarchy daily workflow.
