{ config, lib, options, pkgs, ... }:
let
  tmuxLaunch = pkgs.writeShellScript "ghostty-tmux" ''
    exec ${pkgs.zsh}/bin/zsh -l -c 'if [ -n "$(tmux list-clients -t main 2>/dev/null)" ]; then exec tmux new-session; else exec tmux new-session -A -s main; fi'
  '';
in
{
  programs.ghostty = {
    enable = true;
    # Manage the Ghostty binary via the host OS (Homebrew/nix-darwin on macOS, pacman on Arch
    # to avoid nixGL GPU issues); NixOS hosts can override with `pkgs.ghostty`.
    package = lib.mkDefault null;
    enableZshIntegration = true;

    settings = {
      # Launch tmux on every new window/tab:
      # attach to `main` if no client is attached, otherwise start a fresh session
      command = "direct:${tmuxLaunch}";
      working-directory = "home";
      window-inherit-working-directory = false;

      font-family = "SauceCodePro Nerd Font";
      font-size = 20;

      # Window padding & close behavior
      window-padding-x = 10;
      window-padding-y = 10;
      confirm-close-surface = false;

      # Rose Pine Dawn theme
      theme = "Rose Pine Dawn";
      cursor-color = "#cecacd";
      cursor-text = "#575279";
    }
    // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
      macos-titlebar-style = "hidden";
      macos-option-as-alt = true;
    }
    // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
      window-decoration = false;
    };
  }
  // lib.optionalAttrs (options.programs.ghostty ? systemd) {
    systemd.enable = lib.mkDefault (config.programs.ghostty.package != null);
  };
}
