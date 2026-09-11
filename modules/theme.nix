# Install the color scheme for all applications every activation.

{ lib, pkgs, ... }:

{
  home.packages = [ pkgs.tinty ];

  # Make the colors appear at every activation.
  #
  # `home/.scripts/dotfiles` does the same three things where there is no Nix,
  # so a change to one belongs in the other.
  home.activation.theme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    # The profile is not necessarily linked yet, so name what this needs.
    export PATH="${
      lib.makeBinPath [
        pkgs.tinty
        pkgs.git
        pkgs.nodejs
      ]
    }''${PATH:+:$PATH}"

    # Clones the template repositories that are missing and leaves the rest
    # alone, so only a machine that has never had a theme needs the network. A
    # failure is reported and not fatal: an offline switch is not a failed one.
    $DRY_RUN_CMD tinty install || echo "theme: tinty install failed" >&2

    # Render our own templates. tinty renders a template on demand only for a
    # scheme it did not ship.
    #
    # The stamp records what they were built from, which under Nix
    # is a store path and so changes exactly when a template does. It is
    # written through the same command as the build, so that a dry run leaves
    # it alone rather than filling it with an echoed command line.
    for item in "$HOME"/.local/share/tinted-theming/items/*/
    do
        if [ ! -e "$item/templates/config.yaml" ]
        then
            continue
        fi
        source=$(readlink -f "$item/templates/config.yaml")
        if [ "$(cat "$item/.built-from" 2> /dev/null || true)" = "$source" ]
        then
            continue
        fi
        if $DRY_RUN_CMD tinty build "$item"
        then
            $DRY_RUN_CMD sh -c 'printf "%s\n" "$1" > "$2"' _ \
                "$source" "$item/.built-from"
        fi
    done

    # Reapplies the scheme last chosen, or `default-scheme` where none ever
    # was. This is what writes every file the items name.
    $DRY_RUN_CMD tinty init || echo "theme: tinty init failed" >&2
  '';
}
