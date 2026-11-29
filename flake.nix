{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }: let
    forEachSystem = nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed;
  in {
    devShells = forEachSystem (system: {
      default = nixpkgs.legacyPackages.${system}.mkShell {
        packages = with nixpkgs.legacyPackages.${system}; [
          bash
          coreutils
          curl
          findutils
          nix
          jq
        ];
      };

      docs = nixpkgs.legacyPackages.${system}.mkShell {
        packages = with nixpkgs.legacyPackages.${system}; [
          bash
          coreutils
          gawk
          gnused
        ];
      };
    });

    packages = forEachSystem (system: {
      default = nixpkgs.legacyPackages.${system}.callPackage ./package.nix { };
    });

    apps = forEachSystem (system: {
      default = {
        type = "app";
        program = nixpkgs.lib.getExe self.outputs.packages.${system}.default;

        meta = {
          description = self.outputs.packages.${system}.default.meta.description;
        };
      };
    });
  };
}
