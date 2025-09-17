{ config, lib, pkgs, ... }:
let
  cfg = config.omnixy.apps.writing;
  mkEnable = lib.mkEnableOption;
  # Candidate editors (can extend). Typora is unfree/proprietary; we'll target open options.
  defaultApps = with pkgs; [ ghostwriter marktext nemo ];
  # Provide simple markdown preview support (glow) + pandoc for conversions.
  extraTools = with pkgs; [ glow pandoc ];
in {
  options.omnixy.apps.writing = {
    enable = mkEnable "Enable writing / markdown authoring tools (Typora alternative set)." // { default = true; };
    minimal = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "If true, only include minimal CLI tooling (glow + pandoc) without GUI editors.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = if cfg.minimal then extraTools else (defaultApps ++ extraTools);
  };
}
