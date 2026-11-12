# Programs that should exist wherever these dotfiles are installed.
#
# `pkgs` is the consumer's, never one this repository pins, so each machine
# resolves these names against the nixpkgs it already trusts.
#
# What belongs here: a program that is the same program on any operating system,
# so that installing these dotfiles anywhere brings it along. What does not:
# what the machine itself provides — a display server, a kernel module, a daemon
# — and a project's toolchain, whose version its own build should pin rather
# than inherit from whoever happens to be typing.
{ pkgs, ... }:

let
  ankiWithAddons = pkgs.anki.withAddons [
    pkgs.ankiAddons.anki-connect # lets agents read and add cards
    # Colors Anki with the tinty scheme. The same directory is deployed into
    # `addons21` for an Anki without Nix; this one reads add-ons only from here.
    (pkgs.anki-utils.buildAnkiAddon {
      pname = "tinted";
      version = "1.0";
      src = ../../home/.local/share/Anki2/addons21/tinted;
    })
  ];
in
{
  home.packages = with pkgs; [
    acpi
    # Anki 26.09.3+ ignores its "User interface size" preference
    # (https://github.com/ankitects/anki/issues/5676), so the 125% set there is
    # applied here instead. Drop once a release carries the fix (PR #5686).
    (symlinkJoin {
      name = "anki-${anki.version}";
      paths = [ ankiWithAddons ];
      nativeBuildInputs = [ makeWrapper ];
      postBuild = ''
        rm $out/bin/anki
        makeWrapper ${ankiWithAddons}/bin/anki $out/bin/anki \
          --set-default QT_SCALE_FACTOR 1.25
      '';
    })
    bash-completion
    bat
    broot
    checkbashisms
    chromium
    claude-code # unfree: a consumer supplying its own pkgs must permit it
    # unfree, and not in nixpkgs: a consumer supplying its own pkgs must permit
    # it and apply the overlay of the flake's `claude-desktop` input
    claude-desktop
    codex
    curl
    direnv
    dnsutils # dig, nslookup
    eza
    feh
    ffmpeg-headless
    gh
    ghostty
    git
    gnupg
    htop
    jq
    less
    libarchive # bsdtar, used for broot's archive previews
    libnotify # notify-send
    libreoffice
    man-pages
    mupdf
    neovim
    newsboat
    nodejs # runs the Codex plugin's hooks, which .claude/settings.json enables
    openconnect # used by .scripts/ethvpn
    pandoc
    (pass.withExtensions (exts: [ exts.pass-otp ]))
    poppler-utils
    python3
    rclone
    restic
    ripgrep
    rsync
    shellcheck
    signal-desktop
    tokei
    traceroute
    typst
    unzip
    vim
    vlc
    wget
    whois
    xdg-utils
    yt-dlp
    zathura
    zip
  ];
}
