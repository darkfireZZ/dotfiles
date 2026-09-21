{ pkgs, lib, ... }:

let
  theme = "Simp1e";
  size = 32;
in

{
  # The cursor theme package.
  environment.systemPackages = [ pkgs.simp1e-cursors ];

  # Set cursor theme and size for mango at /etc/mango/cursor.conf. The file
  # is imported by `mango/config.conf`.
  environment.etc."mango/cursor.conf".text = ''
    cursor_theme=${theme}
    cursor_size=${toString size}
  '';

  # Set cursor theme and size for GTK. On Wayland it asks xdg-desktop-portal
  # for `org.gnome.desktop.interface`, which answers Adwaita at 24 unless set
  # here.
  programs.dconf = {
    enable = true;
    profiles.user.databases = [
      {
        settings."org/gnome/desktop/interface" = {
          cursor-theme = theme;
          # NixOS's dconf module will not type a bare integer.
          cursor-size = lib.gvariant.mkInt32 size;
        };
      }
    ];
  };
}
