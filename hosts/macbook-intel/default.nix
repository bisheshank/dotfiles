{ lib, pkgs, ... }:
{
  # Primary macOS user
  system.primaryUser = "home";
  users.users.home = {
    name = "home";
    home = "/Users/home";
  };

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

  # System-wide CLI + Intel macOS GUI apps (installed into /Applications/Nix Apps)
  environment.systemPackages = with pkgs; [
    aerospace
    ghostty-bin
    git
  ];

  # Lix installer manages /etc/nix/nix.conf and nix-daemon on Intel macOS
  nix.enable = false;

  nixpkgs.config.allowUnfree = true;

  # Enable Zsh completion integration at the system level
  programs.zsh.enable = true;

  # Open-source Tailscale daemon (unsandboxed, supports Tailscale SSH server on macOS)
  services.tailscale.enable = true;
  # Let tailscaled manage /etc/resolver/* directly (avoids symlink "path escapes from parent" health warning)
  environment.etc."resolver/ts.net".enable = lib.mkForce false;

  # Don't touch /etc/pam.d/sudo_local (avoids macOS "administer your computer" prompt on activation)
  security.pam.services.sudo_local.enable = false;

  # Homebrew dropped Intel macOS support
  homebrew.enable = false;

  # macOS system defaults
  system.defaults.dock = {
    autohide = true;
    orientation = "right";
  };

  system.stateVersion = 6;
}
