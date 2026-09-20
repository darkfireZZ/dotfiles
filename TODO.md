# TODO

Work worth doing that no current change covers. Delete an item once it is done.

## Document the layer split

Nothing in this repository says what the three layers are. `home/` needs
nothing, `modules/home/` needs Nix, `modules/system/` needs NixOS and root, and
the rule for placing anything is the lowest layer that can carry it — but that
is written down only in `~/charge/README.md`, which is outside this repository
and describes it from the outside. The README here stops at the goal, and each
module header explains its own file without ever naming the scheme the file
sits in.

What has to be said is what the axis is. It is ownership rather than privilege:
a layer answers what else on the machine is already in charge of the desktop,
and needing root falls out of that rather than defining it. gnupg is the worked
example in one direction — it ran as a system service, it belongs to the
account, so it moved — and the compositor is the other, because a machine whose
desktop something else owns must not have a second one installed under it.

Then read what is already written against it. Inside this repository the prose
still holds: `modules/home/files.nix`, `modules/home/seed.nix` and
`home/.scripts/dotfiles` describe one rule from both sides and agree.
`~/charge/README.md`'s *The split* section was brought back into line on
2026-09-20 and is accurate today, but it is another directory's file describing
this one, and it went stale once already. It is what this item replaces, not a
second place to keep current.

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

## Install without Nix in one command

`dotfiles install` deploys `home/` as links into the checkout and
`dotfiles uninstall` takes them away again, so the configuration itself now
arrives repeatably. Getting the checkout onto the machine is still a clone by
hand, so the whole of it is two commands and one of them is written down
nowhere.

Write the bootstrap that a README can be copied from, and have it hand over to
`dotfiles install`. It serves *Install with one command where there is Nix* as
well, so it wants writing once rather than twice. `dotfiles update` — pull,
then install again — is the other half of living with a checkout, and does not
exist either.

## Replace mirror-screen

`home/.scripts/mirror-screen` only handles the simple case. It collects every
non-primary output into a single variable, so a second external display makes
`xrandr --output` fail, and it mirrors at the primary's preferred mode rather
than its current one. Decide what mirroring more than one display should do,
then rewrite or replace it.

## Point this machine's flake at the repository, not at a checkout

`~/.config/home-manager/flake.nix` instantiates `lib.mkHome` for this account,
and takes the dotfiles as `path:` into the working checkout because the
home-manager support is still on an unpublished branch. Once that branch is
published the input becomes the repository's own URL, and the file stops being
true of exactly one directory on exactly one machine.

## Give broot a syntax highlighting theme built from the scheme

`home/.config/broot/conf.hjson` names `EightiesDark` by hand, which is the one
colour these dotfiles do not get from the applied scheme. It fits only because
base16 Eighties is Chris Kempson's port of his own Tomorrow Night Eighties, so
the accent colours are the same ones; `tinty apply` anything else and there is
no longer a right answer to give it.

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

`seed/.config/broot/skin.hjson` holds nothing but an explanation of why it
exists. `conf.hjson` imports that name, and broot 1.59.0 treats an import it
cannot find as a broken configuration and refuses to start, so a machine where
no scheme has been applied yet would otherwise have no file manager at all.

`seed/` is a whole deployment mechanism — copy a file where nothing is there,
in `modules/home/seed.nix` and again in `home/.scripts/dotfiles` — carried for that
one file. It goes with it.

An import is a path or a `{luma, file}` pair and there is no way to mark one
optional. Check whether a later broot has one, and if not, propose it: either
an `optional` field, or treating a missing import as a warning the way a
missing include is treated elsewhere.
