{ ... }:
{
  programs.tmux = {
    enable = true;
    shortcut = "space";
    baseIndex = 1;
    newSession = true;
    escapeTime = 0;
    secureSocket = false;
    mouse = true;
    terminal = "tmux-256color";
    historyLimit = 5000;

    extraConfig = ''
      # Truecolor, undercurl, focus events (for Neovim), and OSC 52 clipboard
      set -as terminal-features ",xterm-ghostty:RGB,xterm-256color:RGB,*:usstyle"
      set -g focus-events on
      set -g set-clipboard on

      # Vi copy-mode bindings
      setw -g mode-keys vi
      bind -T copy-mode-vi v send -X begin-selection
      bind -T copy-mode-vi y send -X copy-selection-and-cancel

      # Activity monitoring
      setw -g monitor-activity on
      set -g visual-activity on

      # Pane numbering
      setw -g pane-base-index 1

      # Renumber windows
      set -g renumber-windows on

      # Reload config
      bind r source-file ~/.config/tmux/tmux.conf \; display "Reloaded!"

      # Split commands
      bind-key "|" split-window -h -c "#{pane_current_path}"
      bind-key "\\" split-window -fh -c "#{pane_current_path}"
      bind-key "-" split-window -v -c "#{pane_current_path}"
      bind-key "_" split-window -fv -c "#{pane_current_path}"

      # Swapping windows
      bind -r "{" swap-window -d -t -1
      bind -r "}" swap-window -d -t +1

      # Keep the current path when creating new windows
      bind c new-window -c "#{pane_current_path}"

      # Toggling windows and session
      bind Space last-window
      bind-key C-Space switch-client -l

      # Moving between panes with vim keys
      bind h select-pane -L
      bind j select-pane -D
      bind k select-pane -U
      bind l select-pane -R

      # Resizing panes with Shift + vim keys
      bind -r H resize-pane -L 10
      bind -r J resize-pane -D 10
      bind -r K resize-pane -U 10
      bind -r L resize-pane -R 10

      # Moving between windows with Ctrl + h/l
      bind -r C-h select-window -t :-
      bind -r C-l select-window -t :+

      # Killing without confirming
      bind-key x kill-pane
      bind-key & kill-window
    '';
  };
}
