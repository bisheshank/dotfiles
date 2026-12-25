{ ... }:
{
  # Hostname
  networking = {
    computerName = "mudkip";
    hostName = "mudkip";
    localHostName = "mudkip";
  };

  # Egg Mudkip MOTD banner
  environment.etc."motd".text = builtins.readFile ./mudkip;

  # Nix daemon settings
  nix = {
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
    };
    optimise.automatic = true;
  };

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
}
