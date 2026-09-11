# The dotfiles as a home-manager module.
#
# Nothing here names a flake input. A module is a function: `pkgs` and `lib`
# arrive from whoever imports it, so the same module serves this repository's
# own `homeConfigurations` and a NixOS machine elsewhere, each resolving
# packages against the nixpkgs it already trusts. A source that no nixpkgs
# provides arrives the same way, as an argument `homeModules.default` fills in
# from what the flake pins.
#
# Split so that an optional layer can be added later without restructuring:
# everything here is meant to be wanted on every machine, and anything that is
# not becomes a sibling module that a consumer imports as well.
{ lib, ... }:

{
  imports = [
    ./cursor.nix
    ./files.nix
    ./firefox.nix
    ./packages.nix
    ./seed.nix
    ./theme.nix
  ];

  # The command that installs these dotfiles, installed by them.
  # Off by itself where home-manager runs as a NixOS module and the standalone
  # command is wrong.
  programs.home-manager.enable = true;

  home.stateVersion = lib.mkDefault "26.05";
}
