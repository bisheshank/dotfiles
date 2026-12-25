{ ... }:
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    # Put private/internal hosts in ~/.ssh/config.local (never committed)
    includes = [ "~/.ssh/config.local" ];

    settings = {
      ditto = {
        HostName = "ditto";
        User = "home";
      };

      "*" = {
        IdentityFile = "~/.ssh/id_ed25519";
        IdentitiesOnly = "yes";
        AddKeysToAgent = "yes";
        ForwardAgent = "no";
        ServerAliveInterval = 60;
        ServerAliveCountMax = 3;
        Port = 22;
      };
    };
  };
}
