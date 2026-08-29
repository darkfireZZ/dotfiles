# Firefox's colors.
#
# The mapping is ours, under ./templates/firefox, because tinted-theming has no
# Firefox template as of 2026-08-29.
#
# It lands as the profile's userChrome.css, which Firefox reads only when
# toolkit.legacyUserProfileCustomizations.stylesheets is on — see
# `home/.mozilla/firefox/default/user.js`.
{ pkgs, ... }:

{
  home.file.".mozilla/firefox/default/chrome/userChrome.css".source = import ./render.nix pkgs {
    name = "firefox";
    src = ./templates/firefox;
    file = "userChrome.css";
  };
}
