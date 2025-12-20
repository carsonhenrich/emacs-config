# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{ inputs, ... }:
{
  imports = [
    inputs.devenv.flakeModule
  ];

  perSystem = { pkgs, system, config, lib, inputs', ... }: {
    devenv.shells.default = {
      # https://devenv.sh/basics/

      # https://devenv.sh/packages/
      packages = with pkgs; [
        git
        nix-tree
      ];

      env = {
        NIX_CONFIG = "extra-experimental-features = nix-command flakes";
      };

      # https://devenv.sh/languages/
      languages = {
        nix = {
          enable = true;
          lsp.package = pkgs.nil;
        };
      };

      # https://devenv.sh/git-hooks/
      git-hooks = {
        addGcRoot = true;
        excludes = [ ];
        # See https://pre-commit.com/#confining-hooks-to-run-at-certain-stages
        default_stages = [
          "pre-commit"
        ];

        hooks = {
          ripsecrets.enable = true;
          nil.enable = true;
          statix.enable = true;

          reuse = {
            enable = true;
            stages = [ "pre-push" ];
          };

          conform = {
            enable = true;
            fail_fast = true;
            stages = [ "pre-push" ];
          };

          typos = {
            enable = true;
            settings = {
              diff = true;
              format = "brief";
              locale = "en-us";
              ignored-words = [
                "calibre"
                "proced"
                "gud"
              ];
              configuration = ''
                    '';
              exclude = ''
                    '';
            };
          };

          treefmt = {
            enable = true;
            excludes = [
              "README\.org"
              "REUSE\.toml"
              "src/recipes/.*"
              "src/\.lock/.*"
              ".*\.lisp"
            ];
            settings.formatters = with pkgs; [
              nixpkgs-fmt
              shfmt
              prettier
            ];
          };
        };
      };
    };
  };
}
