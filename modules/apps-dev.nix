{ config, pkgs, lib, ... }:
let
  cfg = config.omnixy.apps.dev;
  mkEnable = lib.mkEnableOption;
 in {
  options.omnixy.apps.dev = {
    enable = mkEnable "Developer language/toolchain packages." // { default = true; };
    languages = lib.mkOption {
      type = lib.types.listOf (lib.types.enum [ "go" "node" "python" "ruby" "rust" ]);
      default = [ "go" "node" "python" "rust" ];
      description = "Languages to include toolchains for.";
    };
  };

  config = lib.mkIf cfg.enable (let
    langPkgs = with pkgs; lib.flatten (map (l: {
      go = [ go gopls ];
      node = [ nodejs nodePackages.pnpm nodePackages.typescript-language-server ];
      python = [ python312 python312Packages.pip python312Packages.virtualenv ruff ];
      ruby = [ ruby ];
      rust = [ rustup cargo clippy rust-analyzer ];
    }.${l} or []) cfg.languages);
  in {
    home.packages = langPkgs;

    # Shell environment convenience
    home.sessionVariables = {
      CARGO_HOME = "$HOME/.cargo";
    };
  });
}
