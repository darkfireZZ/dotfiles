# TODO

Work worth doing that no current change covers. Delete an item once it is done.

## Install with one command where there is Nix

The flake offers `homeModules.default` and `lib.mkHome`, and neither is
something `home-manager switch --flake` can be pointed at: it wants a
`homeConfigurations` entry named for the account, and there is none, so every
machine has to write a flake of its own first.

Adding those entries means this repository holding a list of the accounts it is
installed on, which is exactly what `lib.mkHome` takes a username to avoid. So
the work is to find the third option — an entry built from the environment, an
installer that writes the machine's flake, or something else — rather than to
add the list.

## Install where there is no Nix at all

Nothing deploys `home/` without Nix. Copying it by hand is what is left, which
is neither one command nor repeatable when the repository changes.

Decide what the copy is — files, or links back into a checkout — and what
running it a second time does, then write it. It cannot depend on anything the
machine may not have, which rules out most of what would otherwise do the job.

## Let neovim start without a built colorscheme

`home/.config/nvim/init.vim` says `colorscheme theme`, and the colorscheme it
names is built by `modules/theme`. Without it every start prints `E185: Cannot
find color scheme 'theme'` and stops at `Press ENTER or type command to
continue`, which is precisely the failure a copy of `home/` onto a machine
without Nix is supposed not to have.

`silent!` in front of it is enough — neovim already falls back to its own
colors, so unlike broot, which refuses to start on an import it cannot find and
needs a placeholder file to import, there is nothing here to supply.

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

## Give broot a syntax highlighting theme built from the scheme

`home/.config/broot/conf.hjson` names `EightiesDark` by hand, which is the one
colour in this repository not built from `modules/theme/scheme.yaml`. It fits
only because base16 Eighties is Chris Kempson's port of his own Tomorrow Night
Eighties, so the accent colours are the same ones; replace the scheme with
anything else and there is no longer a right answer to give it.

The limit is broot's rather than syntect's. broot builds its themes with
`ThemeSet::load_defaults()` and offers a closed enum of the seven that ships
with syntect, in 1.59.0 and on main alike, while syntect itself exposes
`load_from_folder`, `add_from_folder` and `get_theme`. Check whether a later
broot reads a theme from disk, and if none does, offering it upstream looks
small: a path in the configuration, and the themes there added to the set.
Highlighting cannot be delegated to another program instead — a preview
transformer's escape codes are shown rather than read, because broot picks a
preview mode from the content and never reaches `tty` unless asked by hand.

## Stop needing a placeholder broot skin

`home/.config/broot/skin.hjson` holds nothing but an explanation of why it
exists. `conf.hjson` imports that name, and broot 1.59.0 treats an import it
cannot find as a broken configuration and refuses to start, so a copy of
`home/` without the theme built would otherwise leave no file manager at all.

An import is a path or a `{luma, file}` pair and there is no way to mark one
optional. Check whether a later broot has one, and if not, propose it: either
an `optional` field, or treating a missing import as a warning the way a
missing include is treated elsewhere. The placeholder goes when it lands, and
`modules/theme/broot.nix` stops needing `lib.mkForce` to overwrite it.
