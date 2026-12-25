{ ... }:
{
  # Headless machine: CLI tools, shell, git, ssh, tmux, nvim only (no GUI apps)
  imports = [
    ../modules/base.nix
  ];

  dotfiles.host = "server";
}
