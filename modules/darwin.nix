{ pkgs, ... }:
{
  imports = [
    ./ghostty.nix
    ./qutebrowser.nix
  ];

  # macOS workstation packages & Nerd Font
  home.packages = with pkgs; [
    colima
    docker-client
    ffmpeg
    graphviz
    nerd-fonts.sauce-code-pro
    podman
    wasmtime
  ];

  programs.zsh = {
    profileExtra = ''
      # Homebrew (Apple Silicon)
      if [ -x /opt/homebrew/bin/brew ]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
      fi
    '';

    # Print /etc/motd once on SSH logins, new terminal windows, and the initial
    # pane of a fresh local tmux session (without spamming tmux splits/tabs)
    loginExtra = ''
      if [[ -o interactive && -r /etc/motd && -s /etc/motd ]]; then
        if [[ -z ''${TMUX:-} ]]; then
          command cat /etc/motd
        elif [[ -z ''${SSH_CONNECTION:-}''${SSH_TTY:-}''${SSH_CLIENT:-} && "$(tmux display-message -t "$TMUX_PANE" -p '#{session_windows}:#{window_panes}' 2>/dev/null)" == "1:1" ]]; then
          command cat /etc/motd
        fi
      fi
    '';
  };

  # Suppress default macOS login MOTD so zsh prints /etc/motd cleanly once
  home.file.".hushlogin".text = "";

  programs.ssh = {
    includes = [ "~/.colima/ssh_config" ];
    settings."*".UseKeychain = "yes";
  };

  xdg.configFile = {
    # AeroSpace tiling window manager
    "aerospace/aerospace.toml".text = ''
      after-login-command = []
      after-startup-command = []
      start-at-login = true

      enable-normalization-flatten-containers = true
      enable-normalization-opposite-orientation-for-nested-containers = true
      accordion-padding = 30

      default-root-container-layout = 'tiles'
      default-root-container-orientation = 'auto'

      on-focused-monitor-changed = ['move-mouse monitor-lazy-center']
      automatically-unhide-macos-hidden-apps = false

      [key-mapping]
          preset = 'qwerty'

      [gaps]
          inner.horizontal = 5
          inner.vertical = 5
          outer.left = 5
          outer.bottom = 5
          outer.top = 5
          outer.right = 5

      [mode.main.binding]
          alt-enter = 'exec-and-forget open -na Ghostty'

          alt-slash = 'layout tiles horizontal vertical'
          alt-comma = 'layout accordion horizontal vertical'

          alt-h = 'focus left'
          alt-j = 'focus down'
          alt-k = 'focus up'
          alt-l = 'focus right'

          alt-f = 'fullscreen'
          alt-shift-f = 'macos-native-fullscreen'

          alt-shift-h = 'move left'
          alt-shift-j = 'move down'
          alt-shift-k = 'move up'
          alt-shift-l = 'move right'

          alt-minus = 'resize smart -50'
          alt-equal = 'resize smart +50'

          alt-1 = 'workspace 1'
          alt-2 = 'workspace 2'
          alt-3 = 'workspace 3'
          alt-4 = 'workspace 4'
          alt-5 = 'workspace 5'
          alt-6 = 'workspace 6'
          alt-7 = 'workspace 7'
          alt-8 = 'workspace 8'
          alt-9 = 'workspace 9'

          alt-shift-1 = 'move-node-to-workspace 1'
          alt-shift-2 = 'move-node-to-workspace 2'
          alt-shift-3 = 'move-node-to-workspace 3'
          alt-shift-4 = 'move-node-to-workspace 4'
          alt-shift-5 = 'move-node-to-workspace 5'
          alt-shift-6 = 'move-node-to-workspace 6'
          alt-shift-7 = 'move-node-to-workspace 7'
          alt-shift-8 = 'move-node-to-workspace 8'
          alt-shift-9 = 'move-node-to-workspace 9'

          alt-tab = 'workspace-back-and-forth'
          alt-shift-tab = 'move-workspace-to-monitor --wrap-around next'

          alt-shift-semicolon = 'mode service'

      [mode.service.binding]
          esc = ['reload-config', 'mode main']
          r = ['flatten-workspace-tree', 'mode main']
          f = ['layout floating tiling', 'mode main']
          backspace = ['close-all-windows-but-current', 'mode main']

          alt-shift-h = ['join-with left', 'mode main']
          alt-shift-j = ['join-with down', 'mode main']
          alt-shift-k = ['join-with up', 'mode main']
          alt-shift-l = ['join-with right', 'mode main']

          down = 'volume down'
          up = 'volume up'
          shift-down = ['volume set 0', 'mode main']
    '';

    # Karabiner-Elements (Caps Lock -> Control when held, Escape when tapped)
    "karabiner/karabiner.json".text = builtins.toJSON {
      global = {
        show_in_menu_bar = false;
      };
      profiles = [
        {
          complex_modifications = {
            rules = [
              {
                description = "Change caps_lock to left_control if pressed with other keys, change caps_lock to escape if pressed alone.";
                manipulators = [
                  {
                    from = {
                      key_code = "caps_lock";
                      modifiers = {
                        optional = [ "any" ];
                      };
                    };
                    to = [ { key_code = "left_control"; } ];
                    to_if_alone = [ { key_code = "escape"; } ];
                    type = "basic";
                  }
                ];
              }
            ];
          };
          name = "Default profile";
          selected = true;
          virtual_hid_keyboard = {
            keyboard_type_v2 = "ansi";
          };
        }
      ];
    };
  };
}
