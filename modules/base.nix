{ ... }:
{
  imports = [
    ./git.nix
    ./ssh.nix
    ./shell.nix
    ./tmux.nix
    ./nvim.nix
    ./htop.nix
    ./packages.nix
    ./scripts.nix
  ];

  xdg.enable = true;
  programs.home-manager.enable = true;

  xdg.configFile = {
    "nix/nix.conf".text = ''
      experimental-features = nix-command flakes
    '';

    "ranger/rc.conf".text = ''
      set show_hidden true
    '';

    "opencode/opencode.json".text = builtins.toJSON {
      "$schema" = "https://opencode.ai/config.json";
      plugin = [ "opencode-claude-auth" ];
    };
  };
}
