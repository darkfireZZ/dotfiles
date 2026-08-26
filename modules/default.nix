# The dotfiles as a home-manager module.
#
# Deliberately free of flake inputs. A module is a function: `pkgs` and `lib`
# arrive from whoever imports it, so the same module serves this repository's
# own `homeConfigurations` and a NixOS machine elsewhere, each resolving
# packages against the nixpkgs it already trusts.
#
# Split so that an optional layer can be added later without restructuring:
# everything here is meant to be wanted on every machine, and anything that is
# not becomes a sibling module that a consumer imports as well.
{ lib, ... }:

{
  imports = [
    ./files.nix
    ./packages.nix
  ];

  home.stateVersion = lib.mkDefault "26.05";
}
