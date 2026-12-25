{ pkgs, ... }:
let
  # Intel-compatible SMC battery charge limiter (batt is Apple Silicon-only)
  bclm = pkgs.stdenvNoCC.mkDerivation {
    pname = "bclm";
    version = "0.1.0";

    src = pkgs.fetchurl {
      url = "https://github.com/zackelia/bclm/releases/download/v0.1.0/bclm.zip";
      hash = "sha256-PwFI4QeEboPHuFKC2YzoYRYJCEkg/wdXq0oBeDfVSpc=";
    };

    nativeBuildInputs = [ pkgs.unzip ];
    dontUnpack = true;
    dontFixup = true;

    installPhase = ''
      runHook preInstall
      mkdir -p "$out/bin"
      unzip -q "$src" -d "$out/bin"
      chmod +x "$out/bin/bclm"
      runHook postInstall
    '';

    meta = {
      description = "macOS command-line utility to limit max battery charge";
      homepage = "https://github.com/zackelia/bclm";
      platforms = [
        "x86_64-darwin"
        "aarch64-darwin"
      ];
    };
  };
in
{
  # Hostname & home-server networking
  networking = {
    computerName = "ditto";
    hostName = "ditto";
    localHostName = "ditto";
    wakeOnLan.enable = true;
  };

  # Keep the laptop awake as a home server while letting the display sleep
  power = {
    restartAfterFreeze = true;
    sleep = {
      computer = "never";
      harddisk = "never";
      display = 5;
    };
  };

  # Keep the Intel i9 cool on AC, stay awake with lid closed, and cap battery at 80%
  system.activationScripts.postActivation.text = ''
    /usr/bin/pmset -c lowpowermode 1 disksleep 0
    /usr/bin/pmset -a disablesleep 1
    ${bclm}/bin/bclm write 80
  '';

  # Re-apply the 80% SMC battery charge cap at boot
  launchd.daemons.bclm = {
    serviceConfig = {
      ProgramArguments = [
        "${bclm}/bin/bclm"
        "write"
        "80"
      ];
      RunAtLoad = true;
    };
  };

  # Shiny Ditto MOTD banner
  environment.etc."motd".text = builtins.readFile ./ditto;

  # System-wide CLI + Intel macOS GUI apps (installed into /Applications/Nix Apps)
  environment.systemPackages = with pkgs; [
    aerospace
    bclm
    ghostty-bin
    git
  ];

  # Lix installer manages /etc/nix/nix.conf and nix-daemon on Intel macOS
  nix.enable = false;

  # Homebrew dropped Intel macOS support
  homebrew.enable = false;
}
