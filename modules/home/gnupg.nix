# gpg-agent, and a pinentry for it to ask with.
#
# Needs GPG_TTY, which ../../home/.bashrc exports. See `man gpg-agent` for more
# information.
{ pkgs, ... }:

{
  services.gpg-agent = {
    enable = true;
    pinentry.package = pkgs.pinentry-curses;
  };
}
