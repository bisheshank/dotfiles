{ config, lib, options, pkgs, ... }:
let
  rotomFn = ''
    # Toggle rotom Tailscale exit node (`rotom` to enable, `rotom stop|off` to disable)
    rotom() {
      case "''${1:-}" in
        ""|on|start)
          sudo tailscale set --exit-node=rotom --exit-node-allow-lan-access=true
          ;;
        off|stop)
          sudo tailscale set --exit-node=
          ;;
        status)
          tailscale exit-node list
          ;;
        *)
          echo "usage: rotom [start|on|stop|off|status]" >&2
          return 1
          ;;
      esac
    }
  '';
in
{
  options.dotfiles.host = lib.mkOption {
    type = lib.types.str;
    default = if pkgs.stdenv.hostPlatform.isDarwin then "macbook" else "arch";
    description = "Flake output name targeted by nixswitch and nixup.";
  };

  config = {
    home.sessionPath = [
      "$HOME/.local/bin"
      "$HOME/.npm-global/bin"
      "$HOME/.docker/bin"
    ];

    home.shellAliases = {
      # List commands
      ll = "ls -al";

      # Git aliases
      g = "git";
      ga = "git add";
      gc = "git commit";
      gcm = "git commit -m";
      gpull = "git pull";
      gpush = "git push";
      gs = "git status";
      glt = "git log --all --decorate --oneline --graph";
      gpushsub = "git push --recurse-submodules=on-demand";

      # Directory navigation
      up = "cd ..";
      ".." = "cd ..";
      "..." = "cd ../..";
      "...." = "cd ../../..";
      "....." = "cd ../../../..";

      # Python
      py = "python3";

      # Better tools
      cat = "bat --paging=never -pp --theme=TwoDark";
      search = "nvim $(fzf -m --preview=\"cat {}\")";

      # Nix dotfiles rebuild & update
      nixswitch =
        if pkgs.stdenv.hostPlatform.isDarwin
        then "sudo darwin-rebuild switch --flake ~/dev/dotfiles#${config.dotfiles.host}"
        else "home-manager switch --flake ~/dev/dotfiles#${config.dotfiles.host}";
      nixup =
        if pkgs.stdenv.hostPlatform.isDarwin
        then "nix flake update --flake ~/dev/dotfiles && sudo darwin-rebuild switch --flake ~/dev/dotfiles#${config.dotfiles.host}"
        else "nix flake update --flake ~/dev/dotfiles && home-manager switch --flake ~/dev/dotfiles#${config.dotfiles.host}";

      # Tailscale
      ts = "tailscale status";
      tsnodes = "tailscale exit-node list";
      tsexit = "sudo tailscale set --exit-node=rotom --exit-node-allow-lan-access=true";
      tsexitoff = "sudo tailscale set --exit-node=";
    };

    programs.bat = {
      enable = true;
      config.theme = "TwoDark";
    };

    home.sessionVariables = lib.optionalAttrs (!(options.programs.fzf ? historyWidget)) {
      # Let Atuin own Ctrl+R while fzf keeps Ctrl+T and Alt+C (Home Manager 26.05)
      FZF_CTRL_R_COMMAND = "";
    };

    programs.fzf = {
      enable = true;
      enableZshIntegration = true;
      enableBashIntegration = true;
    }
    // lib.optionalAttrs (options.programs.fzf ? historyWidget) {
      # Let Atuin own Ctrl+R while fzf keeps Ctrl+T and Alt+C
      historyWidget.command = "";
    };

    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
      enableZshIntegration = true;
      enableBashIntegration = true;
    };

    programs.zoxide = {
      enable = true;
      enableZshIntegration = true;
      enableBashIntegration = true;
    };

    programs.atuin = {
      enable = true;
      enableZshIntegration = true;
      enableBashIntegration = true;
      # Keep Up/Down arrow bound to zsh-history-substring-search; Ctrl+R opens Atuin
      flags = [ "--disable-up-arrow" ];
    };

    programs.zsh = {
      enable = true;
      dotDir = "${config.xdg.configHome}/zsh";
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      historySubstringSearch.enable = true;

      # Preserve existing ~/.zsh_history
      history.path = "${config.home.homeDirectory}/.zsh_history";

      oh-my-zsh = {
        enable = true;
        theme = "robbyrussell";
        plugins = [
          "git"
          "fzf"
          "colored-man-pages"
        ];
      };

      envExtra = ''
        # Ensure Nix is on PATH even if OS updates overwrite /etc/zshrc
        if [ -e '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' ]; then
          . '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh'
        fi

        # Keep zcompdump in XDG cache (versioned so /bin/zsh and Nix zsh never clash)
        mkdir -p "${config.xdg.cacheHome}/zsh"
        export ZSH_COMPDUMP="${config.xdg.cacheHome}/zsh/zcompdump-''${ZSH_VERSION}"

        # Cargo environment
        [ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
      '';

      profileExtra = lib.mkAfter ''
        # Keep Nix packages ahead of macOS path_helper (/usr/bin) and Homebrew
        export PATH="/etc/profiles/per-user/$USER/bin:$HOME/.nix-profile/bin:/run/current-system/sw/bin:/nix/var/nix/profiles/default/bin:$PATH"
      '';

      initContent = lib.mkMerge [
        # Load fzf-tab after oh-my-zsh (800) and fzf (910), before syntax-highlighting (1200)
        (lib.mkOrder 950 ''
          source ${pkgs.zsh-fzf-tab}/share/fzf-tab/fzf-tab.plugin.zsh
          zstyle ':completion:*:git-checkout:*' sort false
          zstyle ':completion:*' menu no
          zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls -1 --color=always $realpath 2>/dev/null || ls -1 $realpath'
          zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls -1 --color=always $realpath 2>/dev/null || ls -1 $realpath'
        '')

        ''
          # Preferred editor for local and remote sessions
          if [[ -n $SSH_CONNECTION ]]; then
            export EDITOR='vim'
            PROMPT="%F{yellow}SSH@%M "$PROMPT
          else
            export EDITOR='nvim'
          fi

          # pyenv (if installed)
          export PYENV_ROOT="$HOME/.pyenv"
          [[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
          if command -v pyenv >/dev/null 2>&1; then
            eval "$(pyenv init - zsh)"
          fi

          # Make directory and cd into it
          mkcd() {
            mkdir -p "$1" && cd "$1"
          }

          ${rotomFn}
        ''
      ];
    };

    programs.bash = {
      enable = true;

      profileExtra = ''
        if [ -e '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' ]; then
          . '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh'
        fi
        [ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
      '';

      initExtra = rotomFn;
    };
  };
}
