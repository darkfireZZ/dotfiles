{ ... }:

{
  imports = [
    ./audio.nix
    ./bluetooth.nix
    ./cursor.nix
    ./desktop.nix
    ./keyboard.nix
    ./locale.nix
  ];

  # Let generic Linux binaries run, e.g. ones that programs download at
  # runtime.
  programs.nix-ld.enable = true;
}
