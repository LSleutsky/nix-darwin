{
  description = "Nix Darwin Configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    gitfetch = {
      url = "github:Matars/gitfetch";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    rmatrix = {
      url = "github:Fierthraix/rmatrix";
      flake = false;
    };

    darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
  };

  outputs = { self, darwin, nixpkgs, home-manager, nix-homebrew, ... } @inputs:

  let
    # I read the account from `sudo`, so the same config installs under any username; this needs `--impure`.
    user =
      let sudoUser = builtins.getEnv "SUDO_USER";
      in if sudoUser == "" then throw "Build this through sudo with --impure: run update-darwin." else sudoUser;
    nixpkgsConfig = {
      config = {
        allowUnfree = true;
      };
    };
  in
  {
    darwinConfigurations = {
      mac = darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        specialArgs = { inherit inputs; };
        modules = [
          home-manager.darwinModules.home-manager
          nix-homebrew.darwinModules.nix-homebrew

          ({ config, ... }: {
            system.primaryUser = user;
          })

          {
            nix-homebrew = {
              enable = true;
              user = "${user}";
              autoMigrate = true;
              # `brew update-report` only accepts 40-hex revisions, and nix-homebrew's own placeholder is "nix".
              extraEnv = {
                HOMEBREW_UPDATE_BEFORE = "0000000000000000000000000000000000000000";
                HOMEBREW_UPDATE_AFTER = "0000000000000000000000000000000000000000";
              };
            };
          }
          {
            nixpkgs = nixpkgsConfig;
            home-manager.extraSpecialArgs = { inherit inputs; };
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.${user} = import ./modules/home-manager;
          }
          ./hosts/darwin
        ];
      };
    };
  };
}
