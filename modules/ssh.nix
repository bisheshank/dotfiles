{ ... }:
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    # Put private/internal hosts in ~/.ssh/config.local (never committed)
    includes = [ "~/.ssh/config.local" ];

    settings = {
      "*" = {
        IdentityFile = "~/.ssh/id_rsa";
        AddKeysToAgent = "yes";
        ForwardAgent = "yes";
        Port = 22;
      };

      "github.com" = {
        IdentityFile = "~/.ssh/id_ed25519";
      };
    };
  };
}
