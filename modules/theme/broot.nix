# broot's colors.
#
# The mapping is ours, under ./templates/broot, because as of 2026-09-09 no
# tinted-theming template for broot exists: none of the eighty repositories in
# the organisation is one, and no `base16-broot` or `tinted-broot` is published
# elsewhere.
#
# `mkForce` because broot doesn't support optional imports at the time of
# writing. We fix this by providing a placeholder skin.hjson in the case no
# color scheme is present. However, if we do provide a theme, we need to
# overwrite it, hence `mkForce`.
{ lib, pkgs, ... }:

{
  home.file.".config/broot/skin.hjson".source = lib.mkForce (
    import ./render.nix pkgs {
      name = "broot";
      src = ./templates/broot;
      file = "skin.hjson";
    }
  );
}
