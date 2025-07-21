
if [[ $- == *i* ]]
then
    alias diff='diff --color=auto'
    alias ls='eza'
    alias tree='eza --tree'

    alias proj="cd $HOME/proj"

    # Always use the CLI interface of veracrypt
    alias veracrypt='veracrypt --text'

    # Somehow mutt messes up my terminal colors. This is a workaround.
    # https://github.com/neomutt/neomutt/issues/518
    alias mutt='TERM=screen-256color mutt'

    # feh themes
    alias fehthumb="feh --theme thumb"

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

        if [ $PWD = $HOME ]; then
            DIRECTORY='~'
        else
            DIRECTORY=$(basename $PWD)
        fi

        PS1="$(printf '\n%s┌──(%s)-[%s]\n└─%s$%s ' \
          "${SECONDARY}" \
          "${PRIMARY}${USERNAME}@${HOSTNAME}${SECONDARY}" \
          "${RESET}${DIRECTORY}${SECONDARY}" \
          "${PRIMARY}" \
          "${RESET}")"
    }

    PROMPT_COMMAND='gen_prompt'
fi

