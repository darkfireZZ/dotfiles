# The mouse cursor.
#
{ pkgs, lib, ... }:

{
  home.pointerCursor = {
    package = pkgs.simp1e-cursors;
    name = "Simp1e";
    size = lib.mkDefault 32;
  };
}
