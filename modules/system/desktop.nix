{
  config,
  lib,
  pkgs,
  ...
}:

let
  # greetd starts a command directly rather than through a login shell. Source
  # the profile explicitly so the compositor inherits Home Manager's programs
  # and the commands under ~/.scripts.
  mangoSession = pkgs.writeShellScript "mango-session" ''
    if [ -r "$HOME/.profile" ]; then
      . "$HOME/.profile"
    fi

    export XDG_CURRENT_DESKTOP=mango
    export XDG_SESSION_DESKTOP=mango
    export XDG_SESSION_TYPE=wayland

    exec ${lib.getExe pkgs.uwsm} start -F -- ${lib.getExe config.programs.mango.package}
  '';
in

{
  options.dotfiles.desktop.autoLogin = lib.mkOption {
    type = lib.types.nullOr lib.types.str;
    default = null;
    example = "alice";
    description = ''
      Account to log into mango once at boot, skipping tuigreet. Only sensible
      when a disk passphrase already gates the boot.
    '';
  };

  config = {
    hardware.graphics.enable = true;

    programs.mango.enable = true;

    # UWSM gives a small standalone compositor the graphical-session systemd
    # lifecycle a desktop environment would otherwise establish.
    programs.uwsm = {
      enable = true;
      waylandCompositors.mango = {
        prettyName = "Mango";
        comment = "Mango Wayland compositor managed by UWSM";
        binPath = lib.getExe config.programs.mango.package;
      };
    };

    services.greetd = {
      enable = true;
      useTextGreeter = true;
      settings.default_session.command = "${lib.getExe pkgs.tuigreet} --time --battery --remember --remember-user-session --asterisks --cmd ${mangoSession}";
      # Runs once per boot; logging out falls back to tuigreet above.
      settings.initial_session = lib.mkIf (config.dotfiles.desktop.autoLogin != null) {
        user = config.dotfiles.desktop.autoLogin;
        command = "${mangoSession}";
      };
    };
    services.displayManager.defaultSession = "mango-uwsm";

    security.pam.services.waylock = { };

    environment.systemPackages = with pkgs; [
      # programs used in `mango/config.conf`
      waylock
      brightnessctl
      fuzzel
      grim
      slurp

      # wl-copy and wl-paste. Required by `pass -c`.
      wl-clipboard
    ];
  };
}
