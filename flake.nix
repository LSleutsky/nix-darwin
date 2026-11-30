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
      url = "github:LnL7/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-homebrew = {
      url = "github:zhaofengli-wip/nix-homebrew";
      inputs.brew-src = {
        url = "github:Homebrew/brew";
        flake = false;
      };
    };
  };

  outputs = { self, darwin, nixpkgs, home-manager, nix-homebrew, ... } @inputs:

  let
    user = "lush";
    nixpkgsConfig = {
      config = {
        allowUnfree = true;
        allowUnsupportedSystem = true;
        allowBroken = true;
      };
    };
  in
  {
    darwinConfigurations = rec {
      odinsbeard = darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        lib = nixpkgs.lib;
        specialArgs = { inherit inputs; };
        modules = [
          ({ pkgs, ... }: {
            nix.settings = {
              experimental-features = [ "nix-command" "flakes" ];
            };
          })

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
          {
            nixpkgs.overlays = [
              (final: prev: {
                buildEnv = args:
                  let
                    args' =
                      if builtins.hasAttr "pathsToLink" args && builtins.isString args.pathsToLink
                      then args // { pathsToLink = [ args.pathsToLink ]; }
                      else args;
                  in
                    prev.buildEnv args';

                gitfetch = prev.gitfetch.overridePythonAttrs (old: {
                  propagatedBuildInputs = (old.propagatedBuildInputs or []) ++ [
                    prev.python3Packages.webcolors
                  ];
                });

                fnm = prev.fnm.overrideAttrs (old: {
                  nativeBuildInputs = old.nativeBuildInputs ++ [ prev.pkg-config ];
                  buildInputs = (old.buildInputs or []) ++ [ prev.zstd ];
                });
              })
            ];
          }
          ./hosts/darwin
        ];
      };
    };
  };
}
