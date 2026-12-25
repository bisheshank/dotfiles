{ pkgs, ... }:
{
  # Hostname & home-server networking
  networking = {
    computerName = "ditto";
    hostName = "ditto";
    localHostName = "ditto";
    wakeOnLan.enable = true;
  };

  # Keep the laptop awake as a home server while letting the display sleep
  power.sleep = {
    computer = "never";
    display = 5;
  };

  # Shiny Ditto MOTD banner
  environment.etc."motd".text = builtins.readFile ./ditto;

  # System-wide CLI + Intel macOS GUI apps (installed into /Applications/Nix Apps)
  environment.systemPackages = with pkgs; [
    aerospace
    ghostty-bin
    git
  ];

  # Lix installer manages /etc/nix/nix.conf and nix-daemon on Intel macOS
  nix.enable = false;

  # Homebrew dropped Intel macOS support
  homebrew.enable = false;
}
