{
  description = "Omnixy: Nix + Home Manager workstation (migration scaffold from Omarchy)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.05"; # track stable for now
    home-manager.url = "github:nix-community/home-manager/release-24.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # Hyprland (can switch to upstream flake later if desired)
    hyprland.url = "github:hyprwm/Hyprland";

    # nixGL for non-NixOS GPU acceleration wrappers
    nixgl.url = "github:guibou/nixGL";

    # (Optional) Add a cachix input later for Hyprland/nixGL caches
  };

  outputs = inputs @ { self, nixpkgs, home-manager, hyprland, nixgl, ... }:
    let
      system = builtins.currentSystem or "x86_64-linux"; # allows `nix build .#...` outside NixOS
      pkgs = import nixpkgs { inherit system; config.allowUnfree = true; };
      lib = nixpkgs.lib;

      # Base CLI toolset (M0) — extended gradually
      basePackages = with pkgs; [
        git gnupg
        curl wget
        jq yq
        ripgrep fd
        neovim
        unzip zip
        htop btop
        starship
        zsh
      ];

      # Discover per-user modules under home/users/*.nix (if directory exists)
      userDir = ./home/users;
      userFiles = if builtins.pathExists userDir then builtins.filter (f: lib.hasSuffix ".nix" (baseNameOf f)) (builtins.attrValues (builtins.readDir userDir)) else [];
      userNames = map (f: lib.removeSuffix ".nix" f) userFiles;

      mkUserConfig = user: home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          ./home/default.nix
          ./modules/common.nix
          ./modules/theme.nix
          ./modules/desktop-hyprland.nix
          ./modules/launcher-walker.nix
          ./modules/scripts-core.nix
          ./modules/apps-core.nix
          ./modules/apps-dev.nix
          (import (userDir + "/" + user + ".nix"))
          {
            # Shared packages baseline; user modules can extend via home.packages = (prev ++ [...]) semantics.
            home.packages = basePackages;
            programs.home-manager.enable = true;
          }
        ];
      };

      # Build attribute set of homeConfigurations from discovered users.
      discoveredHomeConfigurations = lib.listToAttrs (map (u: { name = u; value = mkUserConfig u; }) userNames);
    in {
      # Provide a formatter for `nix fmt`
      formatter.${system} = pkgs.nixfmt;

      # Home Manager configs: `nix run .#homeConfigurations.$USER.activationPackage`
      # If no user modules yet, retain a fallback 'omnixy' config for bootstrap.
      homeConfigurations = if (userNames == []) then {
        omnixy = home-manager.lib.homeManagerConfiguration {
          inherit pkgs; modules = [ ./home/default.nix ./modules/common.nix ./modules/theme.nix ./modules/desktop-hyprland.nix ./modules/apps-core.nix ./modules/apps-dev.nix {
            # Include scripts-core in fallback as well for parity testing
            imports = [ ./modules/scripts-core.nix ];
            home.username = "omnixy"; home.homeDirectory = "/home/omnixy"; home.stateVersion = "24.05";
            programs.home-manager.enable = true;
            home.packages = basePackages;
            programs.zsh = {
              enable = true; enableCompletion = true; autosuggestions.enable = true; syntaxHighlighting.enable = true;
              initExtra = ''eval "$(starship init zsh)"'';
            };
            programs.git.enable = true;
            programs.git.extraConfig = { init.defaultBranch = "main"; pull.rebase = true; };
            programs.starship = { enable = true; settings.add_newline = false; };
          } ];
        };
      } else discoveredHomeConfigurations;

      # Provide dev shells for hacking on Omnixy itself
      devShells.${system}.default = pkgs.mkShell {
        name = "omnixy-dev";
        buildInputs = basePackages ++ [ pkgs.nixfmt hyprland.packages.${system}.hyprland ];
      };
    };
}
