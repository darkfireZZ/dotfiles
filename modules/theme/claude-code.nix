# Claude Code's colors.
#
# tinted-theming's own template, which offers two flavors of the same theme.
# The static one is a JSON file mustache alone can write; the executable one is
# a node script that prints the same JSON after doing the arithmetic mustache
# cannot. That arithmetic is the whole difference between the two: base16 has no
# lighter twin of an accent for the spinner's shimmer to reach for, and no muted
# green or red for a diff to sit on, so the static flavor leaves both to
# whatever Claude Code would have used. This takes the executable one and runs
# it here, so what lands in $HOME is still a plain file and no machine needs
# node to read its own colors.
#
# Claude Code finds a theme by the name of its file: `tinted.json` is the theme
# `custom:tinted`, which `home/.claude/settings.json` asks for. A missing file
# is not an error — a copy of `home/` without the theme built falls back to
# Claude Code's own dark theme rather than to no colors at all.
{ pkgs, tinted-claude-code, ... }:

let
  script = import ./render.nix pkgs {
    name = "claude-code";
    src = "${tinted-claude-code}/templates";
    # The script name is theme-dependent, so we use a glob. The static flavor
    # is built alongside it and lands under themes/, which this does not match.
    file = "scripts/*.js";
  };
in

{
  home.file.".claude/themes/tinted.json".source = pkgs.runCommand "theme-claude-code" {
    nativeBuildInputs = [ pkgs.nodejs ];
  } "node ${script} > $out";
}
