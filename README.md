# Omarchy

Turn a fresh Arch installation into a fully-configured, beautiful, and modern web development system based on Hyprland by running a single command. That's the one-line pitch for Omarchy (like it was for Omakub). No need to write bespoke configs for every essential tool just to get started or to be up on all the latest command-line tools. Omarchy is an opinionated take on what Linux can be at its best.

Read more at [omarchy.org](https://omarchy.org).

## License

Omarchy is released under the [MIT License](https://opensource.org/licenses/MIT).

---

## Omnixy Migration (Strict Parity Notice)

This repository now serves as the upstream source for a **strict migration effort** to re-express Omarchy on non-Arch bases using **Nix + Home Manager** (project codename: Omnixy). During this phase:

- Only existing Omarchy functionality, scripts, themes, and application entries are being migrated.
- No net-new tools, editors, or unrelated feature categories will be introduced until full parity is achieved.
- Proprietary or unavailable packages (e.g. Typora) are recorded as gaps rather than replaced preemptively.

See `omnixy-migration.md` and `MIGRATION_STATUS.md` for current progress and outstanding gaps.

If you encounter additions that don't appear in original Omarchy, they should either be removed or justified as strictly required scaffolding for faithful migration.

