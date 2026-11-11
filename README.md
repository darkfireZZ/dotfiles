# dotfiles

Nicola Bruhin's dotfiles.

## The goal (WIP)

Installing these dotfiles is one command, on any machine, with nothing to
arrange beforehand.

Where there is Nix, that command installs the programs as well as their
configuration, and what comes out is the whole setup. Where there is no Nix,
the same holds for the configuration alone: the files land, and what they
configure is whatever that machine already has.

As a consequence, the setup should degrade gracefully if Nix isn't present, if
programs are missing, if no color scheme is configured or i fanything else
outside the control of these dotfiles is missing or broken.

## Layers

| layer | needs | holds |
|---|---|---|
| `home/` | nothing | config files, symlinked into place |
| `modules/home/` | Nix | user programs, via home-manager |
| `modules/system/` | NixOS and root | drivers, seat, daemons, PAM; exported as `nixosModules.default` |

Put anything in the lowest layer that can carry it. What decides the layer is
what owns it on the machine, not whether it needs root. gnupg ran as a system
service but belongs to the account, so it is in `modules/home/`. The compositor
is in `modules/system/`, because a machine whose desktop belongs to something
else must not get a second one.

Mango shows the split. The compositor, its session, `waylock` and
`brightnessctl` are system-layer. `ghostty` and `firefox` are home-layer, since
any desktop wants them. `wpctl` comes with PipeWire. Mango's `config.conf` is a
plain file in `home/.config/mango/`.

Only `home/` is meant to work anywhere; the Nix layers assume a machine with a
display. charge, defined in the infra repo, is the only machine using
`modules/system/`.
