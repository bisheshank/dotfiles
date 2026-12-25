{ ... }:
{
  imports = [
    ../modules/base.nix
    ../modules/linux.nix
  ];

  dotfiles.host = "arch";
}
