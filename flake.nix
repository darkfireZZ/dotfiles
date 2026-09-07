{
  description = "Nicola Bruhin's dotfiles.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Sources rather than flakes: the templates that modules/theme builds the
    # terminal's and neovim's colors from.
    tinted-shell = {
      url = "github:tinted-theming/tinted-shell";
      flake = false;
    };

    tinted-vim = {
      url = "github:tinted-theming/tinted-vim";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      tinted-shell,
      tinted-vim,
      ...
    }:
    {
      # The dotfiles themselves — packages and files, and nothing about who or
      # where. Import this where something else already runs home-manager: a
      # NixOS machine instantiates it per user, so it knows the account and the
      # package set and can only be given content to add. `lib.mkHome` below is
      # this same content wrapped in a whole configuration, for machines where
      # nothing else runs home-manager at all.
      #
      # `pkgs` comes from the importer, so packages resolve against the nixpkgs
      # it already trusts. Its lock file still gains nodes for what is pinned
      # here, though; point nixpkgs at its own with
      #
      #   dotfiles.inputs.nixpkgs.follows = "nixpkgs";
      #
      # A module rather than the bare directory, because the sources under
      # `inputs` that no nixpkgs provides have to reach the modules somehow.
      # Handing them over here rather than asking the importer for them is what
      # keeps importing this a matter of naming it and nothing else.
      homeModules.default =
        { ... }:
        {
          imports = [ ./modules ];
          _module.args = { inherit tinted-shell tinted-vim; };
        };

      # Builds a whole configuration for one account, for machines where
      # nothing else runs home-manager.
      #
      # Identity is a parameter, so this repository holds no list of the
      # accounts or machines it is installed on; a machine states its own.
      #
      # `extraModules` is where a machine's own configuration belongs.
      lib.mkHome =
        {
          username,
          homeDirectory ? "/home/${username}",
          system ? "x86_64-linux",
          extraModules ? [ ],
        }:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfreePredicate = pkg: nixpkgs.lib.getName pkg == "claude-code";
          };
          modules = [
            self.homeModules.default
            { home = { inherit username homeDirectory; }; }
          ]
          ++ extraModules;
        };

      # Taking the formatter from the pinned nixpkgs rather than from whatever
      # happens to be installed makes formatting a property of this repository
      # instead of a property of whoever is editing it.
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;
    };
}
