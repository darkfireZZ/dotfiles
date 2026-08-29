# The terminal's colors.
{ pkgs, tinted-shell, ... }:

{
  home.file.".config/tinted-theming/terminal.sh".source = import ./render.nix pkgs {
    name = "terminal";
    src = "${tinted-shell}/templates";
    # The script name is theme-dependent, so we use a glob.
    file = "scripts/*.sh";
  };
}
