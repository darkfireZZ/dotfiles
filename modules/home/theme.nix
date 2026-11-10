# Install the color scheme for all applications every activation.

{ lib, pkgs, ... }:

{
  home.packages = [ pkgs.tinty ];

  # `dotfiles theme` is what an install ends with where there is no Nix, so
  # running it here leaves one implementation of what theming a machine means.
  #
  # Out of the store rather than out of `$HOME`: the deployed copy is there by
  # the time this runs, but depending on it would make an activation that
  # writes the files also the activation that reads one of them back.
  home.activation.theme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    # The profile is not necessarily linked yet, and what an activation happens
    # to have on its PATH is not this step's to rely on, so name everything the
    # script and the hooks it ends up running reach for.
    export PATH="${
      lib.makeBinPath [
        pkgs.tinty
        pkgs.git # tinty clones the template repositories
        pkgs.nodejs # required by the tinted-claude-code hook
        pkgs.dconf # required by the color-scheme hook
        pkgs.bash # tinty runs every hook through `sh -c`
        pkgs.coreutils
        pkgs.findutils
      ]
    }''${PATH:+:$PATH}"

    # The script has a dry run of its own, which reports what it would build
    # and apply. `$DRY_RUN_CMD` would only echo this line back.
    ${../../home/.scripts/dotfiles} theme ''${DRY_RUN:+--dry-run} \
        || echo "theme: failed with $?; the colors may be stale" >&2
  '';
}
