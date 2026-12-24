{ ... }:
{
  imports = [
    ../../modules/base.nix
    ../../modules/darwin.nix
  ];

  # Machine-specific overrides go here, e.g.:
  # programs.git.settings.user.email = lib.mkForce "work@example.com";
  # home.packages = with pkgs; [ ... ];
}
