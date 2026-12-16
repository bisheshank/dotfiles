{ config, lib, ... }:
{
  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/.bun/bin"
    "$HOME/.wasmtime/bin"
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

    # Editor
    vim = "nvim";

    # Python
    py = "python3";
    py2 = "python2";

    # Better tools
    cat = "bat --paging=never -pp --theme=TwoDark";
    search = "nvim $(fzf -m --preview=\"cat {}\")";
  };

  programs.bat = {
    enable = true;
    config.theme = "TwoDark";
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    enableBashIntegration = true;
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableZshIntegration = true;
    enableBashIntegration = true;
  };

  programs.zsh = {
    enable = true;
    dotDir = config.home.homeDirectory;
    enableCompletion = true;
    syntaxHighlighting.enable = true;
    historySubstringSearch.enable = true;

    oh-my-zsh = {
      enable = true;
      theme = "robbyrussell";
      plugins = [
        "git"
        "fzf"
        "colored-man-pages"
        "z"
      ];
    };

    envExtra = ''
      # Ensure Nix is on PATH even if OS updates overwrite /etc/zshrc
      if [ -e '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' ]; then
        . '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh'
      fi

      # Cargo environment
      [ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
    '';

    profileExtra = lib.mkAfter ''
      # Keep Nix packages ahead of macOS path_helper (/usr/bin) and Homebrew
      export PATH="$HOME/.nix-profile/bin:/nix/var/nix/profiles/default/bin:$PATH"
    '';

    initContent = ''
      # Preferred editor for local and remote sessions
      if [[ -n $SSH_CONNECTION ]]; then
        export EDITOR='vim'
        PROMPT="%F{yellow}SSH@%M "$PROMPT
      else
        export EDITOR='nvim'
      fi

      # pyenv
      export PYENV_ROOT="$HOME/.pyenv"
      [[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
      if command -v pyenv >/dev/null 2>&1; then
        eval "$(pyenv init - zsh)"
      fi

      # bun
      export BUN_INSTALL="$HOME/.bun"
      [ -s "$BUN_INSTALL/_bun" ] && source "$BUN_INSTALL/_bun"

      # wasmtime
      export WASMTIME_HOME="$HOME/.wasmtime"

      # Make directory and cd into it
      mkcd() {
        mkdir -p "$1" && cd "$1"
      }

      # Generate dynamic '.', '..', '...' parent directory aliases
      generate_up_aliases() {
        local home_depth=$(echo "$HOME" | tr -cd '/' | wc -c)
        local current_depth=$(pwd | tr -cd '/' | wc -c)
        local max_depth=$((current_depth - home_depth))
        local alias_name=""
        local path=".."

        for ((i = 1; i <= max_depth; i++)); do
          alias_name+="."
          alias "$alias_name"="cd $path"
          path+="/.."
        done
      }

      generate_up_aliases
    '';
  };

  programs.bash = {
    enable = true;

    profileExtra = ''
      if [ -e '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' ]; then
        . '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh'
      fi
      [ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
      export PATH="$HOME/.local/bin:$PATH"
    '';

    bashrcExtra = ''
      export PATH="$HOME/.local/bin:$PATH"
    '';
  };
}
