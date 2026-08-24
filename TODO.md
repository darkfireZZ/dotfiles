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
