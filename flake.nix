{
  description = "A very customizable SDDM theme that actually looks good";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    git-hooks.url = "github:cachix/git-hooks.nix";
  };

  outputs =
    { self, ... }@inputs:
    let
      system_architecture = "x86_64-linux";
      pkgs = inputs.nixpkgs.legacyPackages.${system_architecture};
    in
    {
      nixosModules =
        let
          akdm = ./nix/module.nix;
        in
        {
          inherit akdm;
          default = akdm;
        };

      packages.${system_architecture} = rec {
        # you may test these themes with `nix run .#default.test`
        # similarly `nix run .#example.test` will work too
        default = pkgs.callPackage ./nix/package.nix {
          # accurate versioning based on git rev for non tagged releases
          gitRev = self.rev or self.dirtyRev or "unknown";
        };

        inherit (default) test;

        # NOTE
        # please use the nixosModule instead
        # this is preserved for historical and educational reasons.
        #
        # an exhaustive example illustrating how themes can be configured
        example =
          let
            zero-bg = pkgs.fetchurl {
              url = "https://www.desktophut.com/files/kV1sBGwNvy-Wallpaperghgh2Prob4.mp4";
              hash = "sha256-VkOAkmFrK9L00+CeYR7BKyij/R1b/WhWuYf0nWjsIkM=";
            };
          in
          default.override {
            # one of configs/<$theme>.conf
            theme = "rei";
            # aditional backgrounds
            extraBackgrounds = [ zero-bg ];
            # overrides config set by <$theme>.conf
            theme-overrides = {
              # Available options: https://github.com/uiriansan/SilentSDDM/wiki/Options
              "LoginScreen.LoginArea.Avatar" = {
                shape = "circle";
                active-border-color = "#ffcfce";
              };
              "LoginScreen" = {
                background = "${zero-bg.name}";
              };
              "LockScreen" = {
                background = "${zero-bg.name}";
              };
            };
          };
      };

      ###############
      #### DEVEL ####
      ###############

      # Run the hooks with `nix fmt`.
      formatter.${system_architecture} = self.checks.${system_architecture}.pre-commit-check.formatter;
      # Run the hooks in a sandbox with `nix flake check`.
      checks.${system_architecture}.pre-commit-check = inputs.git-hooks.lib.${system_architecture}.run {
        src = ./.;
        hooks = {
          deadnix.enable = true;
          nixfmt.enable = true;
          statix.enable = true;

          qmlformat = {
            enable = true;
            name = "qmlformat";
            entry = "${pkgs.kdePackages.qtdeclarative}/bin/qmlformat -i";
            types_or = [ "file" ];
            files = "\\.qml$";
          };
        };
      };
      # Enter a development shell with `nix develop`.
      # The hooks will be installed automatically.
      # Or run pre-commit manually with `nix develop -c pre-commit run --all-files`
      devShells.${system_architecture}.default =
        let
          inherit (self.checks.${system_architecture}.pre-commit-check) shellHook enabledPackages;
        in
        pkgs.mkShell {
          inherit shellHook;
          packages = enabledPackages ++ [
            pkgs.kdePackages.qtdeclarative
          ];
        };
    };
}
