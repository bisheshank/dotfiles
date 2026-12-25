{ lib, ... }:
{
  imports = [
    ../../modules/base.nix
    ../../modules/darwin.nix
  ];

  # nixvim-intel's systems input excludes x86_64-darwin for its man-docs flake package
  programs.nixvim.enableMan = false;

  # Suppress default macOS login MOTD/banner so zsh prints /etc/motd once for both OpenSSH and Tailscale SSH
  home.file.".hushlogin".text = "";
  programs.zsh.loginExtra = ''
    if [[ -o interactive && -n ''${SSH_CONNECTION:-}''${SSH_TTY:-}''${SSH_CLIENT:-} && -z ''${TMUX:-} && -r /etc/motd ]]; then
      command cat /etc/motd
    fi
  '';

  # Target this Intel host for nixswitch/nixup
  home.shellAliases = {
    nixswitch = lib.mkForce "sudo darwin-rebuild switch --flake ~/dev/dotfiles#macbook-intel";
    nixup = lib.mkForce "nix flake update --flake ~/dev/dotfiles && sudo darwin-rebuild switch --flake ~/dev/dotfiles#macbook-intel";
  };
}
