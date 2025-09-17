{ config, pkgs, lib, ... }:
{
  # Common CLI + developer tooling module (placeholder for M0)
  # Later: integrate language-specific modules dev-go.nix, dev-node.nix, dev-ruby.nix, etc.

  # Example environment defaults
  home.sessionVariables = {
    LANG = "en_US.UTF-8";
    LC_ALL = "en_US.UTF-8";
  };

  # Add any cross-cutting program enables here later.
}
