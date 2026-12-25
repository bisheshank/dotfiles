{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # Core CLI utilities
    coreutils
    curl
    fastfetch
    fd
    jq
    ranger
    ripgrep
    tokei
    tree
    wget

    # Documents & writing
    pandoc
    typst

    # Languages & runtimes
    bun
    go
    nodejs
    rustup
    uv

    # Cloud & AI CLIs
    claude-code
    kubectl
    opencode
  ];
}
