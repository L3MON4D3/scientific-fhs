# A FHS for Scientific Computing (and specifically Julia)

This provides a [Home Manager](https://github.com/nix-community/home-manager) module and a dev shell for x86_64 Linux.

## Julia versions

`julia.nix` exposes stable releases from 1.10.0 through 1.13.5. It selects
historical binary packages from the locked nixpkgs-multiverse index and uses
hash-pinned official binaries with historical nixpkgs recipes for missing
releases. Prereleases are not included. Historical nixpkgs security checks
still apply: being listed does not mean a version is safe or installable.

The dev shell pins its version in `flake.nix`. To try another interpreter
without changing the project pin, run `nix run '.#julia."1.10.4"' -- --version`
(or `nix shell '.#julia."1.10.4"'`). This selects Julia alone, not the FHS shell.
The FHS shell includes JETLS only for Julia 1.12.2 through 1.13.x.

## Home Manager

```nix
# in flake.nix

inputs.scientific-fhs.url = "github:olynch/scientific-fhs"

# in home-manager config

imports = [ inputs.scientific-fhs.homeManagerModules.default ];

programs.scientific-fhs = {
  enable = true;
  juliaVersions = [
    {
      version = "1.12.5";
      default = true;
    }
    { version = "1.10.4"; }
    { version = "1.13.5"; }
  ];
  enableNVIDIA = false;
};
```
