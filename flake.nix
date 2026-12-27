{
  description = "Description for the project";

  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    inputs@{ self, flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        inputs.flake-parts.flakeModules.partitions
        ./flake-module.nix
      ];

      # Outputs are only evaluated when the named partition is loaded.
      # Consumers of this flake as a dependency do not see these inputs.
      partitionedAttrs.checks = "ci";
      partitionedAttrs.formatter = "ci";
      partitionedAttrs.devShells = "dev";

      # CI partition: inputs needed by `nix fmt` and `nix flake check`.
      partitions.ci = {
        extraInputsFlake = ./nix/ci;
        module.imports = [ ./nix/ci/formatter.nix ];
      };

      # Dev partition: everything needed interactively by `nix develop`.
      partitions.dev = {
        module.imports = [ ./nix/dev/devshells.nix ];
      };
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      perSystem =
        {
          pkgs,
          self',
          lib,
          system,
          ...
        }:
        {
          packages.default = self'.packages.script-exec;
          packages.script-exec = pkgs.callPackage ./pkgs/script-exec { };
        };
      flake = {
        nixosConfigurations.my-example-machine = inputs.nixpkgs.lib.nixosSystem {
          #inherit system pkgs;
          system = "x86_64-linux";
          modules = [
            ./examples
            self.nixosModules.default
          ];
        };
        flakeModule = ./flake-module.nix;
        nixosModules.default = {
          imports = [
            ./modules/closedPorts.nix
            ./modules/config.nix
            ./modules/http.nix
            ./modules/localCommands.nix
            ./modules/rawCommands.nix
          ];
        };
      };
    };
}
