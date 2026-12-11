# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{ inputs, lib, ... }:
{
  flake-file.inputs.treefmt-nix = {
    url = lib.mkDefault "github:numtide/treefmt-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  imports = [
    inputs.treefmt-nix.flakeModule
  ];

  perSystem =
    { config, pkgs, ... }:
    let
      treefmt = config.treefmt.build.wrapper;
    in
    {
      pre-commit.settings.hooks.treefmt = {
        enable = true;
        package = treefmt;
      };

      devenv.shells.default = {
        packages = [
          treefmt
        ]
        ++ builtins.attrValues config.treefmt.build.programs;
        scripts = {
          "project-fmt" = {
            description = "Format all files in one command";
            exec = ''${lib.getExe treefmt} "$@"'';
          };
        };
      };
      treefmt = {
        flakeCheck = false; # Handled via Pre-Commit
        flakeFormatter = false; # Handled via Pre-Commit
        projectRoot = inputs.flake-file;
        programs = {
          nixfmt.enable = true;
          deadnix = {
            enable = true;
            no-lambda-arg = true; # Allow for __findFile an 'unused' input
            no-lambda-pattern-names = true; # Allow for nixpkgs.callPackage
          };
          nixf-diagnose = {
            enable = true;
            ignore = [
              # Allow for __findFile an 'unused' and overriding input
              "sema-primop-overridden"
              "sema-unused-def-lambda-noarg-formal"
              # Module functions name the _module.args they want passed on
              # through `@args` (quirk_READMEs.nix), so these are not unused.
              "sema-unused-def-lambda-witharg-formal"
            ];
          };
          statix.enable = true;
        };
        settings.on-unmatched = lib.mkDefault "fatal";
        settings.global.excludes = [
          # keep-sorted start
          "*.el"
          "*.lisp"
          "*.md"
          "*.org"
          "*.toml" # no TOML formatter is configured
          "*/.gitignore"
          "*/flake.lock"
          ".*"
          ".*/*"
          ".devenv/*"
          ".direnv/*"
          "LICENSES/*"
          "flake.lock"
          "flake.nix"
          "secrets/*"
          # keep-sorted end
        ];
      };
    };
}
