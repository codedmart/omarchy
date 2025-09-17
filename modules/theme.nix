{ config, pkgs, lib, ... }:
let
  cfg = config.omnixy.theme;
  mkEnable = lib.mkEnableOption;
  catppuccin-mocha = {
    rosewater = "f5e0dc"; flamingo = "f2cdcd"; pink = "f5c2e7"; mauve = "cba6f7";
    red = "f38ba8"; maroon = "eba0ac"; peach = "fab387"; yellow = "f9e2af";
    green = "a6e3a1"; teal = "94e2d5"; sky = "89dceb"; sapphire = "74c7ec";
    blue = "89b4fa"; lavender = "b4befe"; text = "cdd6f4"; subtext1 = "bac2de";
    subtext0 = "a6adc8"; overlay2 = "9399b2"; overlay1 = "7f849c"; overlay0 = "6c7086";
    surface2 = "585b70"; surface1 = "45475a"; surface0 = "313244"; base = "1e1e2e"; mantle = "181825"; crust = "11111b";
  };
in {
  options.omnixy.theme = {
    enable = mkEnable "Enable Omnixy theming (palette, fonts, environment)." // { default = true; };
    palette = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = catppuccin-mocha;
      description = "Color palette used across UI components.";
    };
    font = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { monospace = "JetBrainsMono Nerd Font"; sans = "Inter"; serif = "IBM Plex Serif"; size = "11"; };
      description = "Font family choices for toolkit configs.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      (pkgs.nerdfonts.override { fonts = [ "JetBrainsMono" "FiraCode" ]; })
      inter
      ibm-plex
    ];

    # Export palette to environment (prefixed)
    home.sessionVariables = lib.mapAttrs' (n: v: { name = "OMNIXY_COLOR_${lib.toUpper n}"; value = v; }) cfg.palette // {
      OMNIXY_FONT_MONO = cfg.font.monospace;
      OMNIXY_FONT_SANS = cfg.font.sans;
      OMNIXY_FONT_SERIF = cfg.font.serif;
      OMNIXY_FONT_SIZE = cfg.font.size;
    };

    # Starship palette snippet (simple integration)
    programs.starship.settings.palette = "omnixy";
    programs.starship.settings.palettes.omnixy = cfg.palette;

    # Provide a basic foot terminal config using palette
    xdg.configFile."foot/foot.ini".text = let p = cfg.palette; in ''
      font=${cfg.font.monospace}:size=${cfg.font.size}
      [colors]
      foreground=${p.text}
      background=${p.base}
      regular0=${p.surface0}
      regular1=${p.red}
      regular2=${p.green}
      regular3=${p.yellow}
      regular4=${p.blue}
      regular5=${p.mauve}
      regular6=${p.teal}
      regular7=${p.subtext1}
      bright0=${p.overlay0}
      bright1=${p.red}
      bright2=${p.green}
      bright3=${p.yellow}
      bright4=${p.blue}
      bright5=${p.pink}
      bright6=${p.teal}
      bright7=${p.text}
    '';
  };
}
