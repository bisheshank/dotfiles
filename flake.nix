{
  description = "Bisheshank's multi-machine Home Manager dotfiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, nixvim, ... }:
    let
      mkHome = { system, username, host }:
        let
          pkgs = nixpkgs.legacyPackages.${system};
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
      homeConfigurations = {
        # Primary MacBook Pro (Apple Silicon)
        macbook = mkHome {
          system = "aarch64-darwin";
          username = "bisheshankc.aryal";
          host = ./hosts/macbook.nix;
        };
        # Default alias for `home-manager switch --flake ~/dev/dotfiles` on this Mac
        "bisheshankc.aryal" = self.homeConfigurations.macbook;

        # Arch Linux desktop (Sway + GUI tools)
        arch = mkHome {
          system = "x86_64-linux";
          username = "bisheshank";
          host = ./hosts/arch.nix;
        };

        # Headless Linux server (CLI + editor only, no GUI)
        server = mkHome {
          system = "x86_64-linux";
          username = "bisheshank";
          host = ./hosts/server.nix;
        };
      };
    };
}
