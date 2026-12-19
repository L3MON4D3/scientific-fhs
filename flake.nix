{
  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.xz";
    jetls.url = "github:l3mon4d3/jetls-nix";
    multiverse.url = "github:fzakaria/nixpkgs-multiverse";
  };
  outputs =
    { self, nixpkgs, ... }@inputs:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
      juliaPackages = import ./julia.nix {
        inherit (pkgs) lib;
        multiverse = inputs.multiverse.multiverse.${system};
      };
      jetls = inputs.jetls.packages.${system}.jetls;
      fhs = pkgs.callPackage ./fhs.nix {
        inherit juliaPackages jetls;
        enableNVIDIA = false;
        enableGraphical = true;
        juliaVersion = "1.12.5";
      };
    in
    {
      nixosModules.default = import ./module.nix;
      legacyPackages.${system}.julia = juliaPackages;
      packages.${system}.scientific-fhs = fhs;
      devShells.${system}.default = fhs.env;
    };
}
