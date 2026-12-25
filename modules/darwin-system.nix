{ lib, ... }:
{
  nixpkgs.config.allowUnfree = true;

  # Enable Zsh completion integration at the system level
  programs.zsh.enable = true;

  # Open-source Tailscale daemon (unsandboxed, supports Tailscale SSH server on macOS)
  services.tailscale.enable = true;
  # Let tailscaled manage /etc/resolver/* directly (avoids symlink "path escapes from parent" health warning)
  environment.etc."resolver/ts.net".enable = lib.mkForce false;

  # Don't touch /etc/pam.d/sudo_local (avoids macOS "administer your computer" prompt on activation)
  security.pam.services.sudo_local.enable = false;

  # Shared macOS defaults
  system.defaults.dock = {
    autohide = true;
    orientation = "right";
  };

  system.stateVersion = 6;
}
