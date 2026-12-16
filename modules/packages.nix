{ pkgs, ... }:
{
  home.packages = with pkgs; [
    ripgrep
    fd
    tree
    wget
    curl
    ranger
    go
    rustup
    nodejs
  ];
}
