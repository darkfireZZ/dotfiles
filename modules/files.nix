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
    path = ../home;
    name = "dotfiles-home";
  };

  # Every file below `dir`, as a path relative to `root`.
  #
  # Built up from `readDir`'s plain directory entry names rather than by
  # subtracting a prefix from the absolute paths: a string sliced out of a
  # store path keeps a reference to it, and `home.file` refuses such a string
  # as a key. Anything that is not a directory is deployed as one entry,
  # symbolic links included — a link is copied into the store verbatim and what
  # reaches $HOME points at that copy, so a relative target resolves inside the
  # store tree rather than inside $HOME.
  targetsBelow =
    dir: prefix:
    lib.concatLists (
      lib.mapAttrsToList (
        name: type:
        let
          target = if prefix == "" then name else "${prefix}/${name}";
        in
        if type == "directory" then targetsBelow (dir + "/${name}") target else [ target ]
      ) (builtins.readDir dir)
    );
in

{
  # `source` is a path into the store, so what lands in `$HOME` is a read-only
  # symlink: editing a deployed dotfile in place fails loudly instead of
  # silently diverging from the repository that is supposed to define it.
  home.file = lib.genAttrs (targetsBelow root "") (target: {
    source = root + "/${target}";
  });
}
