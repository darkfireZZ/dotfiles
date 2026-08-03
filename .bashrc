
if [[ $- == *i* ]]
then
    alias diff='diff --color=auto'
    alias ls='eza'
    alias tree='eza --tree'
    alias claude='claude --dangerously-skip-permissions'
    alias claude-safe='\claude'

    # proj - Quickly jump to or set your current project directory
    #
    # Usage:
    #   proj                # Change directory to the previously saved project directory
    #   proj <directory>    # Save <directory> as the current project directory
    proj() {
        if [ "$#" -eq 0 ]; then
            proj_dir=$(cat ~/.proj 2> /dev/null)
            if [ "$proj_dir" ]; then
                cd "$proj_dir"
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

    # Somehow mutt messes up my terminal colors. This is a workaround.
    # https://github.com/neomutt/neomutt/issues/518
    alias mutt='TERM=screen-256color mutt'

    source "$HOME/.config/up/up.sh"

    BASE16_SHELL="$HOME/.config/base16-shell"
    if [[ -s "$BASE16_SHELL/profile_helper.sh" ]]
    then
        source "$BASE16_SHELL/profile_helper.sh"
    fi

    USERNAME=$(whoami)
    HOSTNAME=$(cat /etc/hostname)

    gen_prompt() {
        RESET='\033[0m'
        BOLD='\033[1m'
        GREEN='\033[32m'
        BLUE='\033[34m'

        PRIMARY="${RESET}${BOLD}${BLUE}"
        SECONDARY="${RESET}${GREEN}"

        if [ "$PWD" = "$HOME" ]; then
            DIRECTORY='~'
        else
            DIRECTORY=$(basename "$PWD")
        fi

        PS1="$(printf '\n%s┌──(%s)-[%s]\n└─%s$%s ' \
          "${SECONDARY}" \
          "${PRIMARY}${USERNAME}@${HOSTNAME}${SECONDARY}" \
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
