{ ... }:
{
  imports = [
    ../../modules/base.nix
    ../../modules/darwin.nix
  ];

  dotfiles.host = "macbook-intel";

  # nixvim-intel's systems input excludes x86_64-darwin for its man-docs flake package
  programs.nixvim.enableMan = false;

  # Shortcuts to mudkip over Tailscale
  home.shellAliases = {
    mudkip-files = "open smb://bisheshankc.aryal@mudkip";
    mudkip-screen = "open vnc://mudkip";
  };
}
