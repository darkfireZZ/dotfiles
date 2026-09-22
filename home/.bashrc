# What a shell offers the person typing into it: the colors of the terminal,
# aliases, helper functions, the prompt. All of it is for a human at a
# terminal; none of it changes how the programs that shell runs behave. The
# environment that does is set once per session in .profile.
#
# The interactive guard is load bearing. Bash also reads this file for
# non-interactive commands whose standard input is a socket, which is how sshd
# runs them, and anything printed on that path makes rsync and scp fail with
# "protocol version mismatch -- is your shell clean?".

if [[ $- == *i* ]]
then
    # Tinted-theming color scheme for the terminal.
    if [[ -r ~/.config/tinted-theming/terminal.sh ]]
    then
        . ~/.config/tinted-theming/terminal.sh
    fi

    # Required by `gpg-agent`. See `man gpg-agent` for more information.
    GPG_TTY=$(tty)
    export GPG_TTY

    # Programmable completion. This is the engine, not the completions: it
    # registers a loader that finds a command's completion script under
    # bash-completion/completions in each XDG_DATA_DIRS entry the first time
    # that command is completed. So what a machine has installed is what
    # completes, whether it was installed from here or by its package manager.
    for candidate in \
        "$HOME/.nix-profile/share/bash-completion/bash_completion" \
        /usr/share/bash-completion/bash_completion
    do
        if [[ -r $candidate ]]
        then
            . "$candidate"
            break
        fi
    done
    unset candidate

    alias diff='diff --color=auto'
    alias claude='claude --dangerously-skip-permissions'
    alias claude-safe='\claude'

    # Short alias to quickly open files.
    #
    # Unguarded, unlike the eza aliases below: those shadow commands a machine
    # already has and must not break them, while this one shadows nothing.
    alias uf='xdg-open'

    # Shadow ls and tree only where eza exists, so that a machine without it
    # keeps the commands it does have.
    if command -v eza > /dev/null
    then
        alias ls='eza'
        alias tree='eza --tree'
    fi

    # broot's `br`, which is a shell function and not the binary because the
    # point of it is to leave you in the directory you navigated to: broot
    # writes the command it wants run to a file, and only a function can run
    # that `cd` in this shell rather than in a subshell that then exits.
    #
    # Asked of the installed broot instead of pasting the function it prints,
    # so the wrapper cannot drift from the binary whose output it evaluates.
    if command -v broot > /dev/null
    then
        eval "$(broot --print-shell-function bash)"
    fi

    # proj - Quickly jump to or set your current project directory
    #
    # Usage:
    #   proj                # Change directory to the previously saved project directory
    #   proj <directory>    # Save <directory> as the current project directory
    proj() {
        local proj_dir
        if [ "$#" -eq 0 ]; then
            proj_dir=$(cat ~/.proj 2> /dev/null)
            if [ "$proj_dir" ]; then
                cd "$proj_dir" || return
            else
                echo "error: could not determine proj directory" >&2
            fi
        elif [ "$#" -eq 1 ]; then
            proj_dir=$(realpath "$1")
            if [ -d "$proj_dir" ]; then
                echo "$proj_dir" > ~/.proj
            else
                echo "error: directory does not exist: $proj_dir" >&2
            fi
        else
            echo "error: too many arguments" >&2
        fi
    }

    # launch - Start a program detached from a terminal and close the terminal
    #
    # Usage:
    #   launch <program> [argument...]
    #
    # The program is put in a session of its own, so that the SIGHUP the
    # kernel sends when the terminal goes away has nowhere to arrive.
    launch() {
        local program
        if [ "$#" -eq 0 ]; then
            echo "usage: launch <program> [argument...]" >&2
            return 2
        fi

        # setsid reports the fork, not the exec. With -f it returns success
        # the moment it has a child, before that child has looked for the
        # program, so its status cannot stand in for "the program started" and
        # a typo would close the terminal over nothing. Resolving the command
        # here is what makes leaving conditional on having launched something.
        program=$(command -v -- "$1")
        if [ ! -x "$program" ]; then
            echo "error: not an executable: $1" >&2
            return 127
        fi
        shift

        setsid -f "$program" "$@" < /dev/null > /dev/null 2>&1 || return

        exit
    }

    gen_prompt() {
        # \[ and \] tell bash that what they enclose takes up no space on
        # screen. Without them it counts the escapes as printed characters,
        # overestimates how wide the prompt is, and readline puts the cursor in
        # the wrong place once a typed line approaches the width of the
        # terminal.
        local RESET='\[\033[0m\]'
        local BOLD='\[\033[1m\]'
        local GREEN='\[\033[32m\]'
        local BLUE='\[\033[34m\]'

        local PRIMARY="${RESET}${BOLD}${BLUE}"
        local SECONDARY="${RESET}${GREEN}"

        local DIRECTORY
        if [ "$PWD" = "$HOME" ]; then
            DIRECTORY='~'
        else
            DIRECTORY=$(basename "$PWD")
        fi

        PS1="$(printf '\n%s┌──(%s)-[%s]\n└─%s$%s ' \
          "${SECONDARY}" \
          "${PRIMARY}${USER}@${HOSTNAME}${SECONDARY}" \
          "${RESET}${DIRECTORY}${SECONDARY}" \
          "${PRIMARY}" \
          "${RESET}")"
    }

    PROMPT_COMMAND='gen_prompt'

    # direnv: per-directory environments.
    # Must stay after PROMPT_COMMAND is assigned: the hook prepends itself,
    # so an earlier eval would be overwritten rather than preserved.
    if command -v direnv > /dev/null
    then
        eval "$(direnv hook bash)"
    fi
fi
