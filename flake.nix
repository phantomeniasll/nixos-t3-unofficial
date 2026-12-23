{
  description = "Unofficial NixOS package for the T3 Code desktop app and t3 CLI";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
  let
    # Upstream's AppImage pinned in source.json is x86_64 only.
    system = "x86_64-linux";
    t3-code = nixpkgs.legacyPackages.${system}.callPackage ./package.nix { };
  in
  {
    packages.${system} = {
      inherit t3-code;
      default = t3-code;
    };

    # Use one of these, not both.
    homeModules.default = import ./home-module.nix self;
    nixosModules.default = import ./nixos-module.nix self;
  };
}
