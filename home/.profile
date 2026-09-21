# Session environment, in POSIX sh.
#
# This file is read once at the start of a session: by the login shell, by sh
# and dash as well as bash, and by display managers before they launch a
# desktop. It therefore holds what is inherited and must be set exactly once -
# environment variables, PATH, session startup. Things a shell has to establish
# for itself, because no child process inherits them - aliases, functions, the
# prompt - live in .bashrc, which this file sources at the end.
#
# Two rules follow from who reads it. It cannot use bash syntax, and everything
# in it has to survive running twice, because login shells nest.

# Prepend to PATH if the directory exists and is not already listed, so that a
# nested login shell does not grow PATH.
prepend_path() {
    [ -d "$1" ] || return 0
    case ":$PATH:" in
        *":$1:"*) return 0 ;;
    esac
    PATH=$1:$PATH
}

# Where home-manager installs what it manages. Nix's installer normally
# arranges this by appending to this file, which it cannot do once the file is
# a read-only symlink into the store.
prepend_path "$HOME/.nix-profile/bin"

# None of these is on every system's default PATH
prepend_path "$HOME/.cargo/bin"
prepend_path "$HOME/.local/bin"
# A skill that ships a command states that the command is on PATH rather than
# naming a path to itself, so that the skill reads the same under every agent.
# Putting its directory here is what makes that true, and is why nothing has to
# link the command into a directory that already is on PATH.
prepend_path "$HOME/.claude/skills/gpt-image-bridge/bin"
# Last prepended ends up first, so our own commands win over installed ones.
prepend_path "$HOME/.scripts"
export PATH
unset -f prepend_path

# Home manager session variables. Absent on a machine without Nix.
if [ -r "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh" ]
then
    . "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh"
fi

# Pick tools after PATH is complete, so that anything installed into the
# directories above can be found here.

# The first editor that exists wins. If none does, EDITOR stays unset.
for candidate in nvim vim nano
do
    if command -v "$candidate" > /dev/null
    then
        EDITOR=$candidate
        export EDITOR
        break
    fi
done
unset candidate

# VISUAL once meant a full-screen editor as opposed to a line editor, a
# distinction that died with printing terminals. Every candidate above is
# full-screen, so the two variables say the same thing.
if [ -n "$EDITOR" ]
then
    VISUAL=$EDITOR
    export VISUAL
fi

# The first pager that exists wins. If none does, PAGER stays unset.
if command -v bat > /dev/null
then
    PAGER='bat --plain'
    export PAGER
elif command -v less > /dev/null
then
    PAGER=less
    export PAGER
fi

# bat colours from a theme of its own by default. Use the sixteen colours the
# terminal defines instead.
if command -v bat > /dev/null
then
    BAT_THEME=base16
    export BAT_THEME
fi

if command -v firefox > /dev/null
then
    BROWSER=firefox
    export BROWSER
fi

# How to open a program that has to run in a terminal. This is a convention
# several programs happen to share. fuzzel for example runs `$TERMINAL -e` when
# a desktop entry asks for a terminal.
if command -v ghostty > /dev/null
then
    TERMINAL=ghostty
    export TERMINAL
fi

# A login shell reads this file and not .bashrc, so without this an interactive
# login - a tty, ssh, su - would have no aliases and no prompt. Guarded because
# sh and dash read this file too and cannot parse what .bashrc contains.
if [ -n "$BASH_VERSION" ] && [ -r "$HOME/.bashrc" ]
then
    . "$HOME/.bashrc"
fi
