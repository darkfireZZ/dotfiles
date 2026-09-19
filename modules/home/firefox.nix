# Firefox config.
#
# Everything else about this browser lives under `home/.mozilla/firefox/`, as
# files a machine without Nix can use too. What is here is what cannot be a
# file. The default search engine, because Firefox keeps it in the profile's
# binary settings signed with a hash salted by the profile directory's name,
# and discards any value it did not write itself. The add-ons, because a list
# of them is something Firefox accepts only as an enterprise policy. And a
# policy is read from beside the binary rather than from `$HOME`, so it can
# only be attached to the package, which is what this module does.
#
# The cost is that both follow the browser installed from here. Where these
# dotfiles are deployed but Firefox comes from elsewhere, both have to be set
# up by hand.
{ pkgs, ... }:

let
  # An add-on installed from addons.mozilla.org, named by its slug there, with
  # its button in `area`: "navbar" for the toolbar itself, "menupanel" for the
  # panel behind the puzzle-piece button. Stated for every add-on rather than
  # left to the manifest, so that where a button goes is this repository's
  # decision and not its author's.
  #
  # `area` decides where a button is placed the first time it is placed and
  # never again — a profile that already has one remembers where it was put.
  #
  # The version is deliberately not pinned. What this repository decides is
  # which add-ons a browser has, not which build of one it runs: an add-on
  # updates itself from the same place whatever is written here, and a security
  # fix should not wait for a flake update.
  fromAMO = slug: area: {
    installation_mode = "force_installed";
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
    default_area = area;
  };
in

{
  home.packages = [
    (pkgs.firefox.override {
      # `Add` makes Kagi an engine the browser ships with rather than one a
      # profile installed, and `Default` selects it before anyone chooses
      # otherwise. Neither is locked: picking another engine still works, and
      # still sticks.
      extraPolicies.SearchEngines = {
        Default = "Kagi";
        Add = [
          {
            Name = "Kagi";
            Alias = "kagi";
            Method = "GET";
            # Deliberately without the token that an engine installed from
            # kagi.com carries: that token authenticates the account, and this
            # repository is public. Searches authenticate by session cookie.
            URLTemplate = "https://kagi.com/search?q={searchTerms}";
            # Inlined so that drawing the icon fetches nothing.
            IconURL = "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAACNUlEQVR4AWJABoDeywFmriiIwq+xjTe/7X+DMqht27Yb1rZt27Ztt0HtBrV12sny9vnPZDc5q3vunO/5DnboVbGDzv3TR+wkCOsjuPZuKqX9/4KmFcLOmINsjIY4izPDAO7DRSGCu710FINVbdOraXxcpAq+W0/oXodA5NeivvZ+ztawU+aEe7iEkJTAwZ4APmoFDTw2ljCitV+XphHyMzjUGwDLE8C3LYT21Q1BBhXJJTQpT9g+VBDg+XJCRopzeGwM4fHS8DwRgN/bCVmpHOBO7OU5YgCDmhtD2lYlHBlLODia0LOucXxiRzkAQ/G9I42eHUONPhGAd+vUosXzrb1FclXv+w0CAJemq0X7N7L2qoeC5woA3JmrFq1X2tLLY4r37jz5cwBpSYSvW4yejxt5TPwc8CslUS1coRjh57bwOH8vW0T15KULArxcwUW96eNGQYCl/byFj2kneCc8Os5b+OwePE8I4PcOQmaqGvBwMaFROf//sTF+5aQRGpcnfNnM8wQBrs9Sw0v4nAuKAuwbqQJkpEQZ4NQk4zFuVZkwrYu5+Hlwf5EgwIcNhLhY75dg/TKEX1KP46ldvISr+rPDDYCLLmj5AHXB6Va96zl3S66X5d+3Eh4t8V+GT5YSni0nvF5FeLvOf6jer+dLUQXgw/duvcOynJsDybM6KZ4QE+O/ZJf1d/Dv0EsHWjP9kBQA7yHjVhvFmWpzKgbhLjzcnKrteWn/OSHfnvPJ7q+tV4vM/Au0eZOUH1iexgAAAABJRU5ErkJggg==";
          }
        ];
        # No SuggestURLTemplate — search suggestions are off, see
        # `home/.mozilla/firefox/default/user.js`.
      };

      # Add-ons, keyed by the identifier their manifest declares. Force-installed
      # rather than merely offered, for the same reason the files under `home/`
      # are deployed read-only: what a machine has is decided here, and turning
      # one off is an edit to this file.
      extraPolicies.ExtensionSettings = {
        "uBlock0@raymondhill.net" = fromAMO "ublock-origin" "navbar";
        "{7be2ba16-0f1e-4d93-9ebc-5164397477a9}" = fromAMO "videospeed" "navbar";
      };
    })
  ];
}
