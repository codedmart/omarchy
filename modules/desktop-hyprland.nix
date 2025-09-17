{ config, pkgs, lib, hyprland, ... }:
let
  cfg = config.omnixy.desktop.hyprland;
  hyprPkg = hyprland.packages.${pkgs.system}.hyprland;
  palette = config.omnixy.theme.palette or {};
  # helper to fallback if palette missing
  get = name: lib.attrByPath [ name ] "ffffff" palette;
in {
  options.omnixy.desktop.hyprland = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable Hyprland desktop environment with Wayland tooling.";
    };
    launcher = lib.mkOption {
      type = lib.types.enum [ "walker" "fuzzel" "wofi" ];
      default = "walker";
      description = "Application launcher to bind to $mod+Space (walker preferred for Omarchy parity).";
    };
  };

  config = lib.mkIf cfg.enable {
    # Core Wayland / Hyprland packages
    home.packages = with pkgs; (
      [ hyprPkg waybar wl-clipboard grim slurp swappy foot wlogout kanshi brightnessctl playerctl pavucontrol xdg-utils networkmanagerapplet cliphist
        hyprshot satty wf-recorder wl-screenrec libnotify
        hypridle hyprsunset hyprlock swayosd hyprpicker alacritty
      ]
      ++ (
        if cfg.launcher == "walker" then [ walker ]
        else if cfg.launcher == "wofi" then [ wofi ]
        else [ fuzzel ]
      )
    );

    # Environment variables for Wayland apps
    home.sessionVariables = {
      NIXOS_OZONE_WL = "1";
      MOZ_ENABLE_WAYLAND = "1";
      QT_QPA_PLATFORM = "wayland";
      WLR_NO_HARDWARE_CURSORS = "1"; # helps some GPU drivers
    };

    # Hyprland configuration direct port: reproduce original source chain loader.
    xdg.configFile."hypr/hyprland.conf".text = ''
source = ~/.local/share/omarchy/default/hypr/autostart.conf
source = ~/.local/share/omarchy/default/hypr/bindings/media.conf
source = ~/.local/share/omarchy/default/hypr/bindings/tiling.conf
source = ~/.local/share/omarchy/default/hypr/bindings/utilities.conf
source = ~/.local/share/omarchy/default/hypr/envs.conf
source = ~/.local/share/omarchy/default/hypr/looknfeel.conf
source = ~/.local/share/omarchy/default/hypr/input.conf
source = ~/.local/share/omarchy/default/hypr/windows.conf
source = ~/.config/omarchy/current/theme/hyprland.conf

# User override files (empty by default until user customizes)
source = ~/.config/hypr/monitors.conf
source = ~/.config/hypr/input.conf
source = ~/.config/hypr/bindings.conf
source = ~/.config/hypr/envs.conf
source = ~/.config/hypr/autostart.conf
'';

    # Ship default fragment files under data path to mirror Omarchy layout.
    xdg.dataFile."omarchy/default/hypr/looknfeel.conf".source = ../default/hypr/looknfeel.conf;
    xdg.dataFile."omarchy/default/hypr/envs.conf".source = ../default/hypr/envs.conf;
    xdg.dataFile."omarchy/default/hypr/input.conf".source = ../default/hypr/input.conf;
    xdg.dataFile."omarchy/default/hypr/windows.conf".source = ../default/hypr/windows.conf;
    xdg.dataFile."omarchy/default/hypr/autostart.conf".source = ../default/hypr/autostart.conf;
    xdg.dataFile."omarchy/default/hypr/bindings/media.conf".source = ../default/hypr/bindings/media.conf;
    xdg.dataFile."omarchy/default/hypr/bindings/tiling.conf".source = ../default/hypr/bindings/tiling.conf;
    xdg.dataFile."omarchy/default/hypr/bindings/utilities.conf".source = ../default/hypr/bindings/utilities.conf;
    # apps.conf if present
    xdg.dataFile."omarchy/default/hypr/apps.conf" = lib.mkIf (builtins.pathExists ../default/hypr/apps.conf) { source = ../default/hypr/apps.conf; };

    # Provide empty user override stubs (so Hyprland doesn't warn if missing)
    xdg.configFile."hypr/monitors.conf".text = "";
    xdg.configFile."hypr/input.conf".text = "";
    xdg.configFile."hypr/bindings.conf".text = "";
    xdg.configFile."hypr/envs.conf".text = "";
    xdg.configFile."hypr/autostart.conf".text = "";

    # kanshi sample
    xdg.configFile."kanshi/config".text = ''
      profile single {
        output * enable
      }
    '';

    # Waybar: deploy original Omarchy configuration for parity
    xdg.configFile."waybar/config.jsonc".source = ../config/waybar/config.jsonc;
    xdg.configFile."waybar/style.css".source = ../config/waybar/style.css;
  };
}
