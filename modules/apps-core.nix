{ config, pkgs, lib, ... }:
let
  cfg = config.omnixy.apps.core;
  mkEnable = lib.mkEnableOption;
 in {
  options.omnixy.apps.core = {
    enable = mkEnable "Core desktop & utility applications." // { default = true; };
  };

  config = lib.mkIf cfg.enable {
    # Direct-port minimal: include only packages tied to existing desktop entries.
    home.packages = with pkgs; [ mpv imv neovim ];

    # All other utilities (helix, tmux, qutebrowser, system tools, direnv, archive tools) are provisional
    # and intentionally removed until parity is complete.

    # Provide nvim.desktop only if not supplied by the neovim package on this platform.
    # We do a lightweight runtime check: if /usr/share/applications/nvim.desktop (system) or
    # ~/.local/share/applications/nvim.desktop (user) already exists, skip.
    # This keeps parity without duplicating upstream definitions.
    home.activation.nvimDesktop = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [ ! -e "$XDG_DATA_HOME/applications/nvim.desktop" ] && [ ! -e "/usr/share/applications/nvim.desktop" ]; then
        mkdir -p "$XDG_DATA_HOME/applications"
        cat > "$XDG_DATA_HOME/applications/nvim.desktop" <<'EOF'
        [Desktop Entry]
        Type=Application
        Name=Neovim
        GenericName=Text Editor
        Comment=Edit text files
        Exec=nvim %F
        Terminal=true
        MimeType=text/plain;inode/directory;
        Categories=Utility;TextEditor;Development;
        Keywords=Text;Editor;Neovim;Vim;
        StartupNotify=false
        EOF
      fi
    '';
  };
}
