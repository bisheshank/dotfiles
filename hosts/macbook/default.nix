{ lib, pkgs, ... }:
{
  # Primary macOS user
  system.primaryUser = "bisheshankc.aryal";
  users.users."bisheshankc.aryal" = {
    name = "bisheshankc.aryal";
    home = "/Users/bisheshankc.aryal";
  };

  # Nix daemon settings
  nix = {
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
    };
    optimise.automatic = true;
  };

  nixpkgs.config.allowUnfree = true;

  # Enable Zsh completion integration at the system level
  programs.zsh.enable = true;

  # Open-source Tailscale daemon (unsandboxed, supports Tailscale SSH server on macOS)
  services.tailscale.enable = true;
  # Let tailscaled manage /etc/resolver/* directly (avoids symlink "path escapes from parent" health warning)
  environment.etc."resolver/ts.net".enable = lib.mkForce false;

  # Don't touch /etc/pam.d/sudo_local (avoids macOS "administer your computer" prompt on activation)
  security.pam.services.sudo_local.enable = false;

  # Declarative Homebrew management for macOS GUI casks
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      # Kept as "none" so unmanaged Brew packages/data are never unexpectedly removed.
      # Switch to "uninstall" once you declare any remaining formulae you want to keep.
      cleanup = "none";
    };

    taps = [
      "nikitabobko/tap"
    ];

    casks = [
      # Window management & input
      "aerospace"
      "alfred"
      "karabiner-elements"

      # Terminals & editors
      "ghostty"
      "visual-studio-code"
      "warp"

      # Browsers
      "brave-browser"
      "chromium"
      "firefox"
      "qutebrowser"

      # Communication
      "discord"
      "microsoft-teams"
      "slack"
      "wechat"
      "whatsapp"
      "zoom"

      # Networking & security
      "burp-suite"
      "mullvad-vpn"
      "tunnelblick"
      "zap"

      # Productivity, PDF & media
      "flutter"
      "gimp"
      "meshlab"
      "openemu"
      "sioyek"
      "tex-live-utility"
      "transmission"
    ];
  };

  # Optional macOS defaults (uncomment what you want managed declaratively):
  # system.defaults = {
  #   dock.autohide = true;
  #   finder.AppleShowAllExtensions = true;
  #   NSGlobalDomain.KeyRepeat = 2;
  #   NSGlobalDomain.InitialKeyRepeat = 15;
  # };

  system.stateVersion = 6;
}
