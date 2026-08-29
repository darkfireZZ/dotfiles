# neovim's colors.
#
# The built colorscheme sets `g:colors_name` to the scheme's own name, so
# `:colorscheme` reports which scheme is loaded even though the file it came
# from is named for its role. init.vim says `colorscheme theme` and never names
# a scheme.
{ pkgs, tinted-vim, ... }:

{
  home.file.".config/nvim/colors/theme.vim".source = import ./render.nix pkgs {
    name = "neovim";
    src = "${tinted-vim}/templates";
    # The colorscheme name is theme-dependent, so we use a glob.
    file = "colors/*.vim";
  };
}
