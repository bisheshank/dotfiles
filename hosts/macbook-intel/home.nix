{ lib, ... }:
{
  imports = [
    ../../modules/base.nix
    ../../modules/darwin.nix
  ];

  # nixvim-intel's systems input excludes x86_64-darwin for its man-docs flake package
  programs.nixvim.enableMan = false;

  # Target this Intel host for nixswitch/nixup + shortcuts to mudkip over Tailscale
  home.shellAliases = {
    nixswitch = lib.mkForce "sudo darwin-rebuild switch --flake ~/dev/dotfiles#macbook-intel";
    nixup = lib.mkForce "nix flake update --flake ~/dev/dotfiles && sudo darwin-rebuild switch --flake ~/dev/dotfiles#macbook-intel";
    mudkip-files = "open smb://bisheshankc.aryal@mudkip";
    mudkip-screen = "open vnc://mudkip";
  };
}
