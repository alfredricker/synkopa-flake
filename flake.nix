{
  description = "Synkopa DAW, packaged from the upstream .deb release (unofficial)";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      # Pinned version, URL and hash of the upstream .deb; kept current by
      # .github/workflows/update.yml, so following this flake follows new releases.
      release = builtins.fromJSON (builtins.readFile ./release.json);
    in
    {
      packages.${system} = rec {
        synkopa = pkgs.callPackage ./package.nix { inherit release; };
        default = synkopa;
      };

      apps.${system}.default = {
        type = "app";
        program = "${self.packages.${system}.synkopa}/bin/synkopa-app";
      };

      overlays.default = final: prev: {
        synkopa = final.callPackage ./package.nix { inherit release; };
      };
    };
}
