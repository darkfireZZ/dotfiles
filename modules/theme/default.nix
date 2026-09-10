# Everything these dotfiles know about color, in one directory.
#
# `scheme.yaml` is the single source: a tinted-theming scheme file.
# Changing the color scheme means replacing that one file — nothing else
# should name a scheme or a color.
#
# Around it sits one module per application. Each hands `./render.nix` a
# tinted-theming template and gets back that application's own configuration
# format, built from the scheme. The rule for adding an application: point at a
# maintained template upstream if one exists, and write one under `./templates`
# if it does not. Either way the mapping is a template rather than something
# particular to Nix, so the same build runs by hand where there is no Nix.
{
  imports = [
    ./broot.nix
    ./claude-code.nix
    ./firefox.nix
    ./neovim.nix
    ./terminal.nix
    ./zathura.nix
  ];
}
