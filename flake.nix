{
  description = "Nicola Bruhin's dotfiles.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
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
      # it already trusts. Its lock file still gains nodes for the nixpkgs and
      # home-manager pinned here, though; point those at its own with
      #
      #   dotfiles.inputs.nixpkgs.follows = "nixpkgs";
      homeModules.default = ./modules;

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
          pkgs = nixpkgs.legacyPackages.${system};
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
