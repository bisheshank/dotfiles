{ ... }:
{
  imports = [
    ../../modules/base.nix
    ../../modules/darwin.nix
  ];

  # Quick shortcuts to the home server (ditto) over Tailscale
  home.shellAliases = {
    ditto-files = "open smb://home@ditto";
    ditto-screen = "open vnc://ditto";
  };
}
