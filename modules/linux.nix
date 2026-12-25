{ pkgs, ... }:
{
  imports = [
    ./ghostty.nix
    ./qutebrowser.nix
  ];

  fonts.fontconfig.enable = true;

  home.packages = with pkgs; [
    nerd-fonts.sauce-code-pro
  ];

  xdg.configFile = {
    "sway/config".text = ''
      set $mod Mod4
      set $left h
      set $down j
      set $up k
      set $right l
      set $term ghostty
      set $menu dmenu_path | dmenu | xargs swaymsg exec --

      output * bg #77928E solid_color

      exec swayidle -w \
          timeout 5000 'swaylock -f -c 77928E' \
          timeout 5000 'swaymsg "output * power off"' resume 'swaymsg "output * power on"' \
          before-sleep 'swaylock -f -c 77928E'

      # Basics
      bindsym Mod1+l exec swaylock -f -c 77928E
      bindsym $mod+Return exec $term
      bindsym $mod+Shift+q kill
      bindsym $mod+d exec $menu
      floating_modifier $mod normal
      bindsym $mod+Shift+c reload
      bindsym $mod+Shift+e exec swaynag -t warning -m 'You pressed the exit shortcut. Do you really want to exit sway?' -B 'Yes, exit sway' 'swaymsg exit'

      # Focus
      bindsym $mod+$left focus left
      bindsym $mod+$down focus down
      bindsym $mod+$up focus up
      bindsym $mod+$right focus right
      bindsym $mod+Left focus left
      bindsym $mod+Down focus down
      bindsym $mod+Up focus up
      bindsym $mod+Right focus right

      # Move
      bindsym $mod+Shift+$left move left
      bindsym $mod+Shift+$down move down
      bindsym $mod+Shift+$up move up
      bindsym $mod+Shift+$right move right
      bindsym $mod+Shift+Left move left
      bindsym $mod+Shift+Down move down
      bindsym $mod+Shift+Up move up
      bindsym $mod+Shift+Right move right

      # Workspaces
      bindsym $mod+1 workspace number 1
      bindsym $mod+2 workspace number 2
      bindsym $mod+3 workspace number 3
      bindsym $mod+4 workspace number 4
      bindsym $mod+5 workspace number 5
      bindsym $mod+6 workspace number 6
      bindsym $mod+7 workspace number 7
      bindsym $mod+8 workspace number 8
      bindsym $mod+9 workspace number 9
      bindsym $mod+0 workspace number 10

      bindsym $mod+Shift+1 move container to workspace number 1
      bindsym $mod+Shift+2 move container to workspace number 2
      bindsym $mod+Shift+3 move container to workspace number 3
      bindsym $mod+Shift+4 move container to workspace number 4
      bindsym $mod+Shift+5 move container to workspace number 5
      bindsym $mod+Shift+6 move container to workspace number 6
      bindsym $mod+Shift+7 move container to workspace number 7
      bindsym $mod+Shift+8 move container to workspace number 8
      bindsym $mod+Shift+9 move container to workspace number 9
      bindsym $mod+Shift+0 move container to workspace number 10

      # Layout
      bindsym $mod+b splith
      bindsym $mod+v splitv
      bindsym $mod+s layout stacking
      bindsym $mod+w layout tabbed
      bindsym $mod+e layout toggle split
      bindsym $mod+f fullscreen
      bindsym $mod+Shift+space floating toggle
      bindsym $mod+space focus mode_toggle
      bindsym $mod+a focus parent

      # Scratchpad
      bindsym $mod+Shift+minus move scratchpad
      bindsym $mod+minus scratchpad show

      # Resize mode
      mode "resize" {
          bindsym $left resize shrink width 10px
          bindsym $down resize grow height 10px
          bindsym $up resize shrink height 10px
          bindsym $right resize grow width 10px
          bindsym Left resize shrink width 10px
          bindsym Down resize grow height 10px
          bindsym Up resize shrink height 10px
          bindsym Right resize grow width 10px
          bindsym Return mode "default"
          bindsym Escape mode "default"
      }
      bindsym $mod+r mode "resize"

      # Status Bar
      bar {
          position top
          status_command i3status
          colors {
              statusline #ffffff
              background #323232
              inactive_workspace #32323200 #32323200 #5c5c5c
          }
      }

      # Keyboard
      input "type:keyboard" {
          xkb_layout us
          xkb_options caps:swapescape
      }

      # Lid switch
      set $laptop eDP-1
      bindswitch --reload --locked lid:on output $laptop disable
      bindswitch --reload --locked lid:off output $laptop enable

      # Volume
      bindsym XF86AudioRaiseVolume exec pactl set-sink-volume @DEFAULT_SINK@ +5%
      bindsym XF86AudioLowerVolume exec pactl set-sink-volume @DEFAULT_SINK@ -5%
      bindsym XF86AudioMute exec pactl set-sink-mute @DEFAULT_SINK@ toggle
      bindsym XF86AudioMicMute exec pactl set-source-mute @DEFAULT_SOURCE@ toggle

      # Brightness
      bindsym --locked XF86MonBrightnessUp exec --no-startup-id light -A 10
      bindsym --locked XF86MonBrightnessDown exec --no-startup-id light -U 10

      # Screenshots
      bindsym Shift+Alt+p exec grim -g "$(slurp)" - | wl-copy
      bindsym Shift+Alt+s exec ~/.config/sway/screenshot.sh

      include /etc/sway/config.d/*
    '';

    "sway/screenshot.sh" = {
      executable = true;
      text = ''
        #!/bin/sh
        DATE=$(date +'%Y-%m-%d_%H-%M-%S')
        mkdir -p "$HOME/screenshots"
        grim -g "$(slurp)" "$HOME/screenshots/$DATE.png"
      '';
    };

    "sway/status.sh" = {
      executable = true;
      text = ''
        #!/bin/sh
        uptime_formatted=$(uptime | cut -d ',' -f1 | cut -d ' ' -f4,5)
        date_formatted=$(date "+%a %F %H:%M")
        battery_status=$(cat /sys/class/power_supply/BAT0/status 2>/dev/null || echo "N/A")
        echo "$uptime_formatted | $battery_status | $date_formatted"
      '';
    };
  };
}
