{
  description = "Cthulhu, Storm Dragon's desktop-agnostic Linux screen reader, packaged for Nix";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/d4f25a3e562008648d45bcf2d70bcc7422cad84e";

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      overlays.default = final: prev: {
        cthulhu = final.callPackage ./package.nix { };
      };

      packages.${system} = rec {
        cthulhu = pkgs.callPackage ./package.nix { };
        default = cthulhu;
      };
    };
}
