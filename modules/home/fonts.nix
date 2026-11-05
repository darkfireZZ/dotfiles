# The typefaces ../../home/.config/fontconfig/fonts.conf makes the defaults.
#
# Installing a font into the profile is not enough for fontconfig to see it:
# the system's configuration lists only the system's own font directories.
# `fonts.fontconfig.enable` adds the profile's to them.
{ pkgs, ... }:

{
  fonts.fontconfig.enable = true;

  home.packages = with pkgs; [
    # Only the sans. The whole of Plex is seventeen families, among them the
    # Chinese, Japanese and Korean ones, a third of a gigabyte together.
    ibm-plex.sans
    jetbrains-mono
    source-serif
  ];
}
