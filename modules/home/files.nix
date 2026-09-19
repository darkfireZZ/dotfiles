# Deploys every file under `home/` to the same path within `$HOME`.
#
# The tree is enumerated, never listed: adding a file to `home/` deploys it, and
# there is no second place recording which files exist for the tree to drift
# away from. That is also why the files sit at their real relative paths rather
# than in a flat directory with a mapping beside it — the layout is the mapping.
#
# `home/.scripts/dotfiles` is this same rule where there is no Nix, linking into
# a checkout rather than into the store. The two have to agree on what counts as
# a deployed file, so a change to one belongs in the other.
{ lib, ... }:

let
  # Taken into the store on its own rather than reached through the flake's
  # source, so that the store path each file is linked from depends on `home/`
  # alone. Editing this comment would otherwise relink every file in `$HOME`.
  root = builtins.path {
    path = ../../home;
    name = "dotfiles-home";
  };
in

{
  # `source` is a path into the store, so what lands in `$HOME` is a read-only
  # symlink: editing a deployed dotfile in place fails loudly instead of
  # silently diverging from the repository that is supposed to define it.
  home.file = lib.genAttrs (import ./tree.nix lib root) (target: {
    source = root + "/${target}";
  });
}
