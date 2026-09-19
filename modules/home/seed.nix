# Files that $HOME needs before a program will start, and that something other
# than these dotfiles owns from then on.
#
# Copied rather than linked, and only where nothing is there already. `home/`
# cannot serve: it deploys read-only links into the store, and every file here
# exists precisely so that a writer can replace it. The writer today is tinty,
# whose hook overwrites the copy with a real theme the first time a scheme is
# applied.
#
# Nothing in here is wanted in the long run. A file lands here only because a
# program refuses to start without it; see TODO.md for the ones that do.
#
# `home/.scripts/dotfiles` does the same where there is no Nix, so a change to
# one belongs in the other.
{ lib, ... }:

let
  root = builtins.path {
    path = ../../seed;
    name = "dotfiles-seed";
  };

  # `install -D` makes the parent directories, and the test leaves anything
  # already at that path alone — including a file this copied on an earlier
  # activation and something has since rewritten.
  copy = target: ''
    if [ ! -e "$HOME/${target}" ]
    then
        $DRY_RUN_CMD install -Dm644 ${root}/${target} "$HOME/${target}"
    fi
  '';
in

{
  home.activation.seed = lib.hm.dag.entryAfter [ "writeBoundary" ] (
    lib.concatMapStrings copy (import ./tree.nix lib root)
  );
}
