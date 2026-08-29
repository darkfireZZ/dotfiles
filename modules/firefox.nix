# Firefox config.
#
# Everything else about this browser lives under `home/.mozilla/firefox/`, as
# files a machine without Nix can use too. The default search engine cannot:
# Firefox keeps it in the profile's binary settings, signed with a hash salted
# by the profile directory's name, and discards any value it did not write
# itself. An enterprise policy is the supported way to state one, and Firefox
# reads policies from beside the binary rather than from `$HOME` — so a policy
# can only be attached to the package, which is what this module does.
#
# The cost is that the search engine follows the browser installed from here.
# Where these dotfiles are deployed but Firefox comes from elsewhere, it has to
# be chosen by hand.
{ pkgs, ... }:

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
    })
  ];
}
