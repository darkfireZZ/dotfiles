# Builds one application's configuration from ./scheme.yaml.
#
# The scheme file and the templates are both tinted-theming's, so the
# transformation is theirs rather than ours: `tinty build` reads a scheme and a
# template and writes the application's own configuration format. Nix supplies
# the inputs and keeps the result, and nothing here ever learns a color. The
# same command run by hand produces the same file, so a machine without Nix is
# one that runs the build itself rather than one that needs a second
# implementation.
#
# Arguments:
#
#   name  What to call the result. It names the derivation, and so it is what
#         `$HOME` shows as the target of the symlink and what a build log calls
#         the step. Nothing reads it.
#
#   src   A directory of template files: a `config.yaml` and the mustache files
#         it names. Ours are under `./templates`; someone else's is the
#         `templates` directory of their repository.
#
#   file  Which of the built files to keep, as a shell glob against the
#         directory the template was built in. Matching anything other than
#         exactly one file is an error.
#
#         A template usually builds several files — tinted-shell's builds both
#         `scripts/base16-<scheme>.sh` and `fish/base16-<scheme>.fish` from one
#         scheme — so one of them has to be chosen. A glob rather than a name
#         because the built name contains the scheme's, and writing it here
#         would make this the second place to change when the scheme does.
#
# Returns the built file as a store path.
pkgs:
{
  name,
  src,
  file,
}:

pkgs.runCommand "theme-${name}" { nativeBuildInputs = [ pkgs.tinty ]; } ''
  # tinty writes its output into the template directory and wants a home
  # directory to keep a configuration file in. The store gives it neither.
  export HOME="$PWD" XDG_CONFIG_HOME="$PWD/config"
  mkdir -p template
  cp -r --no-preserve=mode ${src} template/templates
  chmod -R u+w template

  scheme=${./scheme.yaml}
  system=$(sed -n 's/^system:[[:space:]]*"\?\([a-z0-9]\+\)"\?.*/\1/p' "$scheme")
  [ -n "$system" ] || { echo "the scheme names no system" >&2; exit 1; }
  install -Dm444 "$scheme" "data/repos/schemes/$system/theme.yaml"

  tinty build ./template --data-dir ./data --quiet

  set -- template/${file}
  [ "$#" -eq 1 ] && [ -f "$1" ] || {
    echo "'${file}' matched $# built files, expected one: $*" >&2
    exit 1
  }
  cp "$1" "$out"
''
