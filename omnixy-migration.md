# Omnixy Migration Plan
*(Fork of [Omarchy](https://github.com/basecamp/omarchy), replacing Arch + Pacman/AUR with Nix package manager on Debian/Ubuntu/Fedora base)*

---

## 1. Background

[Omarchy](https://omarchy.org) is designed to bootstrap a **fresh Arch Linux install** into a complete Hyprland-based workstation, using **Pacman + AUR** plus a set of curated configs, applications, and themes.

**Omnixy** will keep the same philosophy—**“one-command setup of a full dev workstation”**—but:

- Replace **Arch + Pacman/AUR** with **Nix + Home Manager**.  
- Use **Debian, Ubuntu, or Fedora** as the minimal host base.  
- Install everything possible from **Nixpkgs**, not the host.  
- Wrap GPU apps with **nixGL** for compatibility.  
- Keep Omarchy’s configs, themes, and curated app list.

---

## 2. Goals

- ✅ Cross-distro base (Debian/Ubuntu/Fedora).  
- ✅ Declarative system config via **Nix flakes + Home Manager**.  
- ✅ Preserve Omarchy’s themes, bindings, and application set.  
- ✅ Hyprland as the default compositor.  
- ✅ Minimal host dependencies (Pipewire, seatd/logind, DM session).  
- ✅ One-liner installer script (`install-omnixy.sh`).  

---

## 3. Migration Strategy

### 3.1 Replace Arch-specific packaging

- **Remove:** `install.sh`, `boot.sh`, `pacman`/`yay` commands.  
- **Add:** `flake.nix` with inputs:
  - `nixpkgs`  
  - `home-manager`  
  - `hyprland` (flake input or nixpkgs package)  
  - `nixGL` (profile install + wrapper script)  

- Applications listed in `applications/` → moved into `home.packages`.  
## Omnixy Direct Port Notes

Purpose: Perform a line‑for‑line functional port of Omarchy to run on non‑Arch hosts using Nix + Home Manager with the least possible divergence. No feature expansion, categorization, or substitution beyond what is strictly required to reproduce existing behavior.

### Scope Rules
1. Only migrate what exists under original Omarchy directories: `applications/`, `config/`, `themes/`, `bin/`.
2. No new application categories, alternative editors, or replacement tools added pre‑parity.
3. Proprietary/missing software (e.g. Typora) is recorded as a gap—no substitute added.
4. Refactors are allowed only if required by Nix expression (e.g. splitting Hyprland fragments into `xdg.configFile`).
5. Any earlier added modules or packages not tied to original artifacts are candidates for removal before declaring parity.

### Current Port Artifacts
| Area | Status | Notes |
|------|--------|-------|
| flake.nix | present | Provides base HM config; prune unused modules later if not in original scope |
| Hyprland config | partial | Needs fragment-based recreation mirroring original `hyprland.conf` source chain |
| Waybar config | placeholder | Original config not yet migrated (pending source) |
| Walker theme | migrated | CSS substituted; verify matches original styling exactly |
| Applications (mpv, imv, nvim) | partial | Packages present; desktop file handling for `nvim.desktop` TBD |
| Typora | gap | Proprietary; no action until parity complete |
| Scripts (`bin/`) | unclassified | Full classification + migration plan required |
| Theme rotation/background | unknown | Verify original assets and scripts before porting |

### Immediate Required Tasks
1. Replace monolithic Hyprland config in `desktop-hyprland.nix` with original fragment chain (`looknfeel.conf`, `envs.conf`, etc.).
2. Gather and port original Waybar configuration (if present upstream or in source tree subset not yet copied).
3. Classify each script in `bin/` as: port → deprecated (Arch-specific) → gap.
4. Create minimal package list strictly tied to existing desktop entries (`mpv`, `imv`, `neovim`).
5. Mark non-essential additions (extra utilities, language stacks) as provisional or remove until after parity.

### Gaps
- Typora (proprietary)
- Any Hyprland dependent components not yet sourced (hypridle, hyprlock, hyprsunset, swayosd) if they exist upstream and are required for scripts.

### Non-Parity Additions To Review (May Remove)
- Extra developer language toolchains beyond those explicitly provisioned by Omarchy’s original install logic.
- Additional utilities (btop, qutebrowser, helix) unless confirmed in upstream baseline.

### Definition of Done (Initial Port Phase)
Port phase is complete when:
1. Hyprland config identical in semantics (fragment sourcing preserved).
2. All desktop entries in `applications/` launch corresponding binaries installed via Nix.
3. Each script in `bin/` is either migrated, deprecated (documented), or marked gap.
4. No extraneous packages or modules remain that are not traceable to Omarchy.
5. A reproducible activation (`home-manager switch`) yields a workstation matching Omarchy’s default behavior minus acknowledged gaps.

### Next Step After Parity (Deferred)
Only after the above is satisfied consider: replacements for proprietary apps, optional language expansions, theming enhancements, or module layering.

---
hyprland
```

If nixGL wrappers were generated, launching `hyprland` uses the correct GL stack. Recreate wrappers after installing nixGL:
```bash
nix profile install github:guibou/nixGL
./scripts/wrap-nixgl
```

### Remaining for Full M1 Completion

- Migrate original Omarchy Hyprland keybindings / layout / animations.
- Decide on wofi vs walker (or both) and integrate launcher config.
- Add clipboard history integration (cliphist package & bindings) fully.
- Provide display manager session file + docs (host script extension).
- Add more GPU app wrappers per migrated application list.

### Early Considerations for M2

- Begin porting application list (`applications/` audit → `home.packages`).
- Introduce grouping (core, desktop, dev, media) for easier customization.

---

## 12. Progress Update (M1 Complete, M2 Started)

Milestone M1 is now considered complete:

- Hyprland module expanded with launcher selection (walker/fuzzel/wofi), cliphist integration, improved keybindings.
- GPU wrapper script extended to broader app set (terminals, browsers, media, IDE, steam, etc.).
- Display manager session file added (`host/hyprland-session.desktop`).
- Application grouping modules introduced: `apps-core.nix` and `apps-dev.nix` with language selection.
- Flake integration includes app modules for all user configs.

### Transition Into M2 (Application Parity)

Initial actions:
- Core & dev grouping modules scaffolded.
- Language toolchain selection implemented (Go, Node, Python, Ruby, Rust).

Next planned steps for full M2:
1. Audit original `applications/` and map to nixpkgs names (categorize: core, media, dev, creative, comms).
2. Introduce optional modules: `apps-media.nix`, `apps-comms.nix`, `apps-creative.nix` if justified by volume.
3. Begin migrating theme assets and preparing `theme.nix` with font + palette variables consumed by Hyprland & waybar.
4. Add waybar theming parity (battery/audio/network icons/colors similar to Omarchy style).
5. Evaluate inclusion of walker theme assets (CSS / config) via `home.file`.

### Early Risk / Watch Items
- Some Omarchy AUR-specific packages may lack direct nixpkgs equivalents (need fallback or overlay).
- GPU wrapper coverage for Electron apps (ensuring ozone flag passed) may need dedicated script logic.
- Potential need for Cachix to improve first-time build performance (pending build time evaluation).

---

## 13. Application Mapping (Minimal Parity)

Only desktop entries actually present under `applications/` are considered in-scope:

| Desktop Entry | Purpose          | Nixpkgs Package | Status |
|---------------|------------------|-----------------|--------|
| mpv.desktop   | Media player     | mpv             | pending migration into minimal package set |
| imv.desktop   | Image viewer     | imv             | pending migration |
| nvim.desktop  | Editor launcher  | neovim          | neovim already included (desktop file handling TBD) |
| typora.desktop| Markdown editor  | (none)          | gap (proprietary; no replacement added) |

Out-of-scope previously added categories (communications, creative, extended media, alternative editors, etc.) have been removed to comply with strict minimal policy.

Next actions for application parity:
1. Confirm neovim desktop launcher behavior (decide whether to ship a generated `.desktop`).
2. Add `mpv` and `imv` to the minimal package set (either directly in `desktop-hyprland.nix` or `apps-core.nix`).
3. Document Typora gap only (no substitute).

---

## 14. Scope Constraint Clarification (No Net-New Additions)

As of 2025-09-15 a policy decision was made to limit work strictly to **migration of existing Omarchy assets**. This means:

- No introduction of brand-new application categories or tools that are not already present in Omarchy.
- Structural / modular refactors are allowed only insofar as they are necessary to faithfully represent existing behavior in Nix (e.g., splitting modules, palette centralization, launcher-specific theming hooks).
- Experimental or alternative replacements (e.g. adding new markdown editors) are deferred until after full parity is achieved.

### 14.1 Typora Gap

`typora.desktop` exists under `applications/`. Typora is proprietary and not in upstream nixpkgs. For now:

- We do NOT add an alternative (e.g. marktext, ghostwriter) because that would be net-new beyond strict migration.
- An overlay stub (`overlays/default.nix`) is prepared for a future optional Typora packaging attempt (using binary tarball + hash) but left empty to honor scope.
- Documentation will note this as an unresolved parity gap pending policy on proprietary redistribution.

### 14.2 Actionable Next Steps Under This Policy

1. Enumerate each `bin/omarchy-*` script and classify: migrate-as-is, replace-with-Nix-config, or document-host-residual.
2. Port walker + waybar theming exactly as in Omarchy (avoid stylistic divergence).
3. Expand Hyprland config to match original window rules, animations, workspace bindings.
4. Only after all original artifacts are represented: reassess whether optional substitutions (e.g. open-source alternative to Typora) are acceptable.

### 14.3 Tracking Parity

A separate machine-readable manifest (`MIGRATION_STATUS.md`) will be added to map: artifact → status (pending / migrated / deferred / gap). This enables automated validation later.

---

---
