{ pkgs, ... }:
{
  imports = [
    ./alacritty.nix
    ./qutebrowser.nix
  ];

  programs.zsh.profileExtra = ''
    # Homebrew (Apple Silicon)
    if [ -x /opt/homebrew/bin/brew ]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    fi

    # Qt6 CMake prefix path
    if [ -d /opt/homebrew/opt/qt@6/lib/cmake/Qt6 ]; then
      export CMAKE_PREFIX_PATH="/opt/homebrew/opt/qt@6/lib/cmake/Qt6:$CMAKE_PREFIX_PATH"
    fi
  '';

  programs.ssh = {
    includes = [ "~/.colima/ssh_config" ];
    settings."*".UseKeychain = "yes";
  };

  xdg.configFile = {
    # AeroSpace tiling window manager
    "aerospace/aerospace.toml".text = ''
      after-login-command = []
      after-startup-command = []
      start-at-login = false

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
          alt-enter = 'exec-and-forget cd ~ && $HOME/.nix-profile/bin/alacritty'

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

    # skhd hotkey daemon (yabai bindings)
    "skhd/skhdrc".text = ''
      # Change window focus within space
      cmd - h : yabai -m window --focus west
      cmd - l : yabai -m window --focus east
      cmd - j : yabai -m window --focus next || yabai -m window --focus first
      cmd - k : yabai -m window --focus prev || yabai -m window --focus last

      # Change focus between external displays
      alt - j : yabai -m display --focus west
      alt - k : yabai -m display --focus east

      # Rotate layout clockwise
      shift + cmd - r : yabai -m space --rotate 270

      # Flip along axes
      shift + cmd - y : yabai -m space --mirror y-axis
      shift + cmd - x : yabai -m space --mirror x-axis

      # Toggle window float
      shift + cmd - t : yabai -m window --toggle float --grid 4:4:1:1:2:2

      # Swap windows
      shift + alt - j : yabai -m window --swap south
      shift + alt - k : yabai -m window --swap north
      shift + alt - h : yabai -m window --swap west
      shift + alt - l : yabai -m window --swap east

      # Move window to previous and next space
      shift + cmd - p : yabai -m window --space prev
      shift + cmd - n : yabai -m window --space next

      # Move window to specific space
      shift + cmd - 1 : yabai -m window --space 1
      shift + cmd - 2 : yabai -m window --space 2
      shift + cmd - 3 : yabai -m window --space 3
      shift + cmd - 4 : yabai -m window --space 4
      shift + cmd - 5 : yabai -m window --space 5
      shift + cmd - 6 : yabai -m window --space 6
      shift + cmd - 7 : yabai -m window --space 7

      # Focus specific space
      cmd - 1 : yabai -m space --focus 1
      cmd - 2 : yabai -m space --focus 2
      cmd - 3 : yabai -m space --focus 3
      cmd - 4 : yabai -m space --focus 4
      cmd - 5 : yabai -m space --focus 5
      cmd - 6 : yabai -m space --focus 6
      cmd - 7 : yabai -m space --focus 7

      # Focus recent, previous, and next space
      shift + cmd - j : yabai -m space --focus recent
      shift + cmd - h : yabai -m space --focus prev
      shift + cmd - l : yabai -m space --focus next

      # Toggle window zoom
      cmd - f : yabai -m window --toggle zoom-parent
      cmd - d : yabai -m window --toggle zoom-fullscreen

      # Toggle sticky (show on all spaces)
      cmd + shift - s : yabai -m window --toggle sticky

      # Open Alacritty
      cmd - escape : ${pkgs.alacritty}/bin/alacritty

      # Close window
      cmd - w : yabai -m window --close
    '';
  };
}
