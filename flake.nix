{
  description = "Nicola Bruhin's dotfiles.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Sources rather than flakes: the templates that modules/theme builds the
    # terminal's, neovim's and Claude Code's colors from.
    tinted-claude-code = {
      url = "github:tinted-theming/tinted-claude-code";
      flake = false;
    };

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
      tinted-claude-code,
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
          _module.args = {
            inherit tinted-claude-code tinted-shell tinted-vim;
          };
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

      # The test suite, run against pinned tools in a sandbox rather than
      # against whatever the machine happens to have lying around.
      #
      # Each entry names a different shell and a different set of utilities to
      # verify that these dotfiles install with a POSIX shell and nothing more.
      checks.x86_64-linux =
        let
          pkgs = nixpkgs.legacyPackages.x86_64-linux;

          # home/ and test/ are taken separately rather than through the
          # flake's whole source, so that editing the README does not rerun
          # the suite.
          suite =
            name: shell: tools:
            pkgs.runCommand "dotfiles-test-${name}" { } ''
              mkdir checkout
              cp -R ${./home} checkout/home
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
