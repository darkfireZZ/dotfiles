# The mouse cursor.
#
{ pkgs, lib, ... }:

{
  home.pointerCursor = {
    enable = true;
    package = pkgs.simp1e-cursors;
    name = "Simp1e";
    size = lib.mkDefault 32;
  };
}
