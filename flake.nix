{
  description = "Bisheshank's multi-machine nix-darwin + Home Manager dotfiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Pinned 26.05 inputs for Intel macOS (last release with x86_64-darwin binary cache)
    nixpkgs-intel.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
    nix-darwin-intel = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs-intel";
    };
    home-manager-intel = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs-intel";
    };
    nixvim-intel = {
      url = "github:nix-community/nixvim/nixos-26.05";
      inputs.nixpkgs.follows = "nixpkgs-intel";
    };
  };

  outputs =
    { self
    , nixpkgs
    , nix-darwin
    , home-manager
    , nixvim
    , nixpkgs-intel
    , nix-darwin-intel
    , home-manager-intel
    , nixvim-intel
    , ...
    }:
    let
      mkPkgsFrom = pkgsInput: system:
        import pkgsInput {
          inherit system;
          config.allowUnfree = true;
        };

      mkHomeWith = { pkgsInput, hmInput, nixvimInput, system, username, host }:
        let
          pkgs = mkPkgsFrom pkgsInput system;
          homeDirectory =
            if pkgs.stdenv.hostPlatform.isDarwin
            then "/Users/${username}"
            else "/home/${username}";
        in
        hmInput.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = [
            nixvimInput.homeModules.nixvim
            {
              home = {
                inherit username homeDirectory;
                stateVersion = "25.11";
              };
            }
            host
          ];
        };

      mkHome = { system, username, host }:
        mkHomeWith {
          pkgsInput = nixpkgs;
          hmInput = home-manager;
          nixvimInput = nixvim;
          inherit system username host;
        };

      mkDarwinWith = { darwinInput, hmInput, nixvimInput, system, username, hostDir }:
        darwinInput.lib.darwinSystem {
          inherit system;
          modules = [
            ./modules/darwin-system.nix
            hostDir
            hmInput.darwinModules.home-manager
            {
              system.primaryUser = username;
              users.users.${username} = {
                name = username;
                home = "/Users/${username}";
              };
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "hm-backup";
                users.${username} = {
                  imports = [
                    nixvimInput.homeModules.nixvim
                    (hostDir + "/home.nix")
                  ];
                  home.stateVersion = "25.11";
                };
              };
            }
          ];
        };

      mkDarwin = { system, username, hostDir }:
        mkDarwinWith {
          darwinInput = nix-darwin;
          hmInput = home-manager;
          nixvimInput = nixvim;
          inherit system username hostDir;
        };
    in
    {
      # macOS system + Home Manager configuration (apply with `sudo darwin-rebuild switch --flake ~/dev/dotfiles#macbook`)
      darwinConfigurations = {
        macbook = mkDarwin {
          system = "aarch64-darwin";
          username = "bisheshankc.aryal";
          hostDir = ./hosts/macbook;
        };
        mudkip = self.darwinConfigurations.macbook;

        macbook-intel = mkDarwinWith {
          darwinInput = nix-darwin-intel;
          hmInput = home-manager-intel;
          nixvimInput = nixvim-intel;
          system = "x86_64-darwin";
          username = "home";
          hostDir = ./hosts/macbook-intel;
        };
        ditto = self.darwinConfigurations.macbook-intel;
      };

      # Standalone Home Manager configurations (macOS user-only fallback + Linux hosts)
      homeConfigurations = {
        macbook = mkHome {
          system = "aarch64-darwin";
          username = "bisheshankc.aryal";
          host = ./hosts/macbook/home.nix;
        };
        "bisheshankc.aryal" = self.homeConfigurations.macbook;
        mudkip = self.homeConfigurations.macbook;

        macbook-intel = mkHomeWith {
          pkgsInput = nixpkgs-intel;
          hmInput = home-manager-intel;
          nixvimInput = nixvim-intel;
          system = "x86_64-darwin";
          username = "home";
          host = ./hosts/macbook-intel/home.nix;
        };
        home = self.homeConfigurations.macbook-intel;
        ditto = self.homeConfigurations.macbook-intel;

        arch = mkHome {
          system = "x86_64-linux";
          username = "bisheshank";
          host = ./hosts/arch.nix;
        };
        bisheshank = self.homeConfigurations.arch;

        server = mkHome {
          system = "x86_64-linux";
          username = "bisheshank";
          host = ./hosts/server.nix;
        };
      };
    };
}
