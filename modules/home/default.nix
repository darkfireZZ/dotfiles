{ lib, ... }:

{
  imports = [
    ./cursor.nix
    ./files.nix
    ./firefox.nix
    ./gnupg.nix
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
