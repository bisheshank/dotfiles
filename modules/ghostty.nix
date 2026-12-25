{ lib, pkgs, ... }:
let
  tmuxLaunch = pkgs.writeShellScript "ghostty-tmux" ''
    exec ${pkgs.zsh}/bin/zsh -l -c 'if [ -n "$(tmux list-clients -t main 2>/dev/null)" ]; then exec tmux new-session; else exec tmux new-session -A -s main; fi'
  '';
in
{
  programs.ghostty = {
    enable = true;
    # On macOS Ghostty is managed via Homebrew cask; on Linux use nixpkgs
    package = if pkgs.stdenv.hostPlatform.isDarwin then null else pkgs.ghostty;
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
  };
}
