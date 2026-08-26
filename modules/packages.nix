# Programs that should exist wherever these dotfiles are installed.
#
# `pkgs` is the consumer's, never one this repository pins, so each machine
# resolves these names against the nixpkgs it already trusts.
#
# What belongs here: a program that works regardless of what the machine is.
# What does not: anything that only makes sense given what the machine is — a
# display server, a kernel module, a daemon — which is the system's to install;
# and a project's toolchain, whose version its own build should pin rather than
# inherit from whoever happens to be typing.
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    bat
    checkbashisms
    curl
    direnv
    eza
    feh
    gh
    git
    htop
    jq
    less
    man-pages
    neovim
    openconnect # used by .scripts/ethvpn
    pandoc
    (pass.withExtensions (exts: [ exts.pass-otp ]))
    rclone
    restic
    ripgrep
    shellcheck
    tokei
    traceroute
    typst
    unzip
    vim
    wget
    whois
    yt-dlp
    zathura
    zip
  ];
}
