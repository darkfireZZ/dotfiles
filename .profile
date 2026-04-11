
export EDITOR=nvim
export VISUAL=$EDITOR

export PAGER="bat --plain"

# Personal scripts to PATH
export PATH=~/.scripts:$PATH
export PATH=~/.scripts/backup:$PATH
# Manually installed binaries
export PATH=$PATH:~/.bin
export PATH=~/.local/bin:$PATH
# Programs installed using cargo
export PATH=$PATH:~/.cargo/bin

. ~/.bashrc

# Auto-start X if on TTY1
# This is at the end of the script so that environment variables are still set
if [ -z "$DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
    exec startx
fi

