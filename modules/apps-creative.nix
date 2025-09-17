{ config, pkgs, lib, ... }:
let
  cfg = config.omnixy.apps.creative;
  mkEnable = lib.mkEnableOption;
 in {
  options.omnixy.apps.creative = {
    enable = mkEnable "Creative / graphics / authoring applications." // { default = false; };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      gimp
      inkscape
      blender
      krita
      scribus
    ];
  };
}
