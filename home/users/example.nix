{ config, pkgs, lib, ... }:
{
  # Example per-user module. Copy to $USER.nix and adjust values.
  home.username = "example";  # Replace with real user
  home.homeDirectory = "/home/example"; # Adjust for system
  home.stateVersion = "24.05"; # Never change after initial set

  # Extend base packages (which come from flake injection) with user-specific ones:
  home.packages = (config.home.packages or []) ++ (with pkgs; [
    bat
    fd
  ]);

  programs.git.userName = "Example User";
  programs.git.userEmail = "user@example.com";

  # Example: simple extra alias
  programs.zsh.shellAliases.e = "nvim";
}
