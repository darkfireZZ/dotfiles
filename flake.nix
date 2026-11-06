{
  description = "Nicola Bruhin's dotfiles.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Anthropic's official Linux beta of Claude Desktop, repackaged from their
    # .deb, which nixpkgs does not carry. Applied as an overlay in `mkHome`.
    claude-desktop = {
      url = "github:poeck/claude-desktop-nix-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      claude-desktop,
      ...
    }:
    {
      # The dotfiles themselves: application configs and packages.
      homeModules.default = ./modules/home;

      # A complete desktop configuration running the mango tiling window
      # manager.
      nixosModules.default = ./modules/system;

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
            overlays = [ claude-desktop.overlays.default ];
            config.allowUnfreePredicate =
              pkg:
              builtins.elem (nixpkgs.lib.getName pkg) [
                "claude-code"
                "claude-desktop"
              ];
          };
          modules = [
            self.homeModules.default
            { home = { inherit username homeDirectory; }; }
          ]
          ++ extraModules;
        };

      # The test suite, run against pinned tools in a sandbox rather than
      # against whatever the machine happens to have lying around.
      #
      # Each entry names a different shell and a different set of utilities to
      # verify that these dotfiles install with a POSIX shell and nothing more.
      checks.x86_64-linux =
        let
          pkgs = nixpkgs.legacyPackages.x86_64-linux;

          # home/, seed/ and test/ are taken separately rather than through
          # the flake's whole source, so that editing the README does not
          # rerun the suite.
          suite =
            name: shell: tools:
            pkgs.runCommand "dotfiles-test-${name}" { } ''
              mkdir checkout
              cp -R ${./home} checkout/home
              cp -R ${./seed} checkout/seed
              cp -R ${./test} checkout/test
              chmod -R u+w checkout

              # Everything the script and its test are allowed to need.
              export PATH=${pkgs.lib.makeBinPath tools}
              # So that the shell under test runs the script too, and not only
              # the file that exercises it.
              export DOTFILES_SHELL=${shell}

              ${shell} checkout/test/install
              touch $out
            '';
        in
        {
          # The reference for what a POSIX shell actually provides.
          dash = suite "dash" "${pkgs.dash}/bin/dash" [
            pkgs.coreutils
            pkgs.findutils
          ];

          # One binary for the shell and every utility, with none of GNU's
          # additions to either: the machine that has the least.
          busybox = suite "busybox" "${pkgs.busybox}/bin/ash" [ pkgs.busybox ];

          # What /bin/sh usually turns out to be.
          bash = suite "bash" "${pkgs.bash}/bin/sh" [
            pkgs.coreutils
            pkgs.findutils
          ];

          shellcheck = pkgs.runCommand "dotfiles-shellcheck" { } ''
            ${pkgs.shellcheck}/bin/shellcheck --shell=sh \
              ${./home}/.scripts/dotfiles ${./test}/install
            touch $out
          '';
        };

      # Taking the formatter from the pinned nixpkgs rather than from whatever
      # happens to be installed makes formatting a property of this repository
      # instead of a property of whoever is editing it.
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;
    };
}
