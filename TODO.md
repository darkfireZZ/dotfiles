# TODO

Work worth doing that no current change covers. Delete an item once it is done.

## Replace mirror-screen

`home/.scripts/mirror-screen` only handles the simple case. It collects every
non-primary output into a single variable, so a second external display makes
`xrandr --output` fail, and it mirrors at the primary's preferred mode rather
than its current one. Decide what mirroring more than one display should do,
then rewrite or replace it.

## Empty unmigrated/

Everything under `unmigrated/` still has to be reviewed and moved into `home/`,
or dropped. The directory goes when it is empty, and the migration is done.

## Decide what a symbolic link under `home/` means

A link is copied into the store verbatim and `$HOME` is linked to that copy, so
a relative target resolves inside the store tree: against a read-only duplicate
if it names something `home/` also provides, and against nothing at all if it
does not. Neither is likely to be what the link was written to mean.

Nothing under `home/` is a link yet, so nothing is broken. Nothing waiting in
`unmigrated/` is one either: `.claude`'s two links were dropped rather than
carried over, so the question is still open but no longer blocks anything.

## Point this machine's flake at the repository, not at a checkout

`~/.config/home-manager/flake.nix` instantiates `lib.mkHome` for this account,
and takes the dotfiles as `path:` into the working checkout because the
home-manager support is still on an unpublished branch. Once that branch is
published the input becomes the repository's own URL, and the file stops being
true of exactly one directory on exactly one machine.
