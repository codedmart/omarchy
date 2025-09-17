{ config, pkgs, lib, ... }:
let
  cfg = config.omnixy.apps.media;
  mkEnable = lib.mkEnableOption;
 in {
  options.omnixy.apps.media = {
    enable = mkEnable "Media playback & streaming tools." // { default = true; };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      mpv
      imv
      yt-dlp
      ffmpeg
      imagemagick
      audacity
      obs-studio
    ];
  };
}
