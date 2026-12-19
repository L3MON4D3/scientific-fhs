{ lib, multiverse }:
let
  # Stable Julia releases are selected by exact version, not by the default
  # julia-bin alias (which moves between release series).
  seriesAttrs = {
    "1.10" = "julia_110-bin";
    "1.11" = "julia_111-bin";
    "1.12" = "julia_112-bin";
    "1.13" = "julia_113-bin";
  };
  stableVersionsOf = attr:
    builtins.filter (v: builtins.match "[0-9]+\\.[0-9]+\\.[0-9]+" v != null) (multiverse.versionsOf attr);
  indexed = lib.concatMapAttrs (
    _: attr: lib.genAttrs (stableVersionsOf attr) (version: multiverse.versions.${attr}.${version})
  ) seriesAttrs;

  # Releases missing from the index. Use an official x86_64-linux binary
  # with a pinned historical nixpkgs recipe and runtime. In particular,
  # don't repackage pre-fix Julia releases against glibc 2.44.
  fallbackRevisions = {
    "1.10" = "5785b6bb5eaa";
    "1.11" = "d0797a04b81c";
    "1.12" = "4c1018dae018";
    "1.13" = "23bf3288d87f";
  };
  # https://julialang.org/downloads/oldreleases/ and the official SHA-256 files.
  archiveOverrides = {
    "1.10.1" = "sha256-/pJCWOVdB0QQsTQZXPa4XL6PMH/NBaT90j+JRMWUGnA=";
    "1.10.5" = "sha256-M0l7k8+d1l6EMQJP0dsZy/vjC9eWd1pZ1T4t+ajebcA=";
    "1.10.6" = "sha256-i1NCnhdYXGZHaznysiedogfqDzEMVds480EL3U9qPUk=";
    "1.10.7" = "sha256-IbLGmAaqzxkdfIGAbH2ZGL3aswx7W41CUTicOr4nQzQ=";
    "1.10.13" = "sha256-8r+ggNsptQqb8lD2nprNz9i3xJQJ3uXlVYj5hnBvuL0=";
    "1.11.0" = "sha256-vPgVVT/aLteRBSTIyqGJyOgZGkCnmd2LX77Q2d1riCw=";
    "1.12.0" = "sha256-b4e4/PXvanNx6MedlIrt+guijORER8RG19gucPAVjag=";
    "1.12.2" = "sha256-ptDDnqVzA+vP+nqNRTQpuG6yceFQx8sPWVj+ZZCbSTo=";
    "1.13.0" = "sha256-iXXaYcEopeXe0+cZ6GjajIeB3reteRPTf7mb4CqBkEs=";
    "1.13.5" = "sha256-PkO1EOQXTSz3EdGB7raYD4cRYiTqydjJoOwh1uyKytE=";
  };
  fromArchive =
    version: sha256:
    let
      series = lib.versions.majorMinor version;
      # The initial 1.13 release predates Julia's glibc 2.44 fix too.
      revision = if version == "1.13.0" then fallbackRevisions."1.12" else fallbackRevisions.${series};
      pkgs = multiverse.at revision;
      recipe = import (pkgs.path + "/pkgs/development/compilers/julia/generic-bin.nix");
      base = pkgs.callPackage (recipe { inherit version; sha256.x86_64-linux = sha256; }) { };
      julia = base.overrideAttrs (old: {
        passthru = (old.passthru or { }) // {
          withPackages = pkgs.callPackage (pkgs.path + "/pkgs/development/julia-modules") { inherit julia; };
        };
      });
    in
    julia;
in
lib.mapAttrs fromArchive archiveOverrides // indexed
