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
