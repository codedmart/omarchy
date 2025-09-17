{ config, pkgs, lib, ... }:
{
  # Base Home Manager module placeholder (M0). Additional modules will be imported later.
  # Keep minimal to allow fast iteration.

  # Example: place for shared environment variables later
  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
    PAGER = "less";
  };

  # Basic shell aliases (will expand once Omarchy's originals are audited)
  programs.zsh.shellAliases = {
    ll = "ls -alF";
    gs = "git status";
  };

  # Simple starship prompt tweak can also go here eventually
}
