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
  };

  outputs = { self, nixpkgs, nix-darwin, home-manager, nixvim, ... }:
    let
      mkPkgs = system:
        import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };

      mkHome = { system, username, host }:
        let
          pkgs = mkPkgs system;
          homeDirectory =
            if pkgs.stdenv.hostPlatform.isDarwin
            then "/Users/${username}"
            else "/home/${username}";
        in
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = [
            nixvim.homeModules.nixvim
            {
              home = {
                inherit username homeDirectory;
                stateVersion = "25.11";
              };
            }
            host
          ];
        };
    in
    {
      # macOS system + Home Manager configuration (apply with `sudo darwin-rebuild switch --flake ~/dev/dotfiles#macbook`)
      darwinConfigurations = {
        macbook = nix-darwin.lib.darwinSystem {
          system = "aarch64-darwin";
          modules = [
            ./hosts/macbook
            home-manager.darwinModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "hm-backup";
                users."bisheshankc.aryal" = {
                  imports = [
                    nixvim.homeModules.nixvim
                    ./hosts/macbook/home.nix
                  ];
                  home.stateVersion = "25.11";
                };
              };
            }
          ];
        };
      };

      # Standalone Home Manager configurations (macOS user-only fallback + Linux hosts)
      homeConfigurations = {
        macbook = mkHome {
          system = "aarch64-darwin";
          username = "bisheshankc.aryal";
          host = ./hosts/macbook/home.nix;
        };
        "bisheshankc.aryal" = self.homeConfigurations.macbook;

        arch = mkHome {
          system = "x86_64-linux";
          username = "bisheshank";
          host = ./hosts/arch.nix;
        };

        server = mkHome {
          system = "x86_64-linux";
          username = "bisheshank";
          host = ./hosts/server.nix;
        };
      };
    };
}
