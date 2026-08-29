# zathura's colors.
#
# The mapping is ours, under ./templates/zathura, because as of 2026-08-28
# https://github.com/HaoZeke/base16-zathura has not been touched since 2022. It
# is a tinted-theming template all the same, so any builder renders it and
# nothing about it is particular to Nix.
#
# zathura resolves a relative `include` against the path it opened rather than
# against whatever that path resolves to, which is what lets the built file sit
# beside a zathurarc that is itself a symlink into the store.
{ pkgs, ... }:

{
  home.file.".config/zathura/colors".source = import ./render.nix pkgs {
    name = "zathura";
    src = ./templates/zathura;
    file = "colors";
  };
}
