{ config, pkgs, lib, ... }:
let
  cfg = config.omnixy.apps.comms;
  mkEnable = lib.mkEnableOption;
 in {
  options.omnixy.apps.comms = {
    enable = mkEnable "Communication & collaboration applications." // { default = true; };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      slack
      zoom-us
      thunderbird
      element-desktop
    ];
  };
}
