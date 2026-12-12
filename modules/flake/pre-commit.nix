# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{ inputs, lib, ... }:
{
  flake-file.inputs = {
    git-hooks-nix.url = lib.mkDefault "github:cachix/git-hooks.nix";
    git-hooks-nix.inputs.nixpkgs.follows = lib.mkDefault "nixpkgs";
  };

  imports = [
    inputs.git-hooks-nix.flakeModule
  ];

  perSystem =
    {
      config,
      pkgs,
      ...
    }:
    let
      cfg = config.pre-commit;
    in
    {
      devenv.shells.default = {
        enterShell = cfg.installationScript;
        packages = cfg.settings.enabledPackages ++ [
          cfg.settings.package
          cfg.settings.gitPackage
        ];
      };

      formatter =
        with cfg.settings;
        pkgs.writeShellScriptBin "pre-commit-run" ''
          ${pkgs.lib.getExe package} run --all-files --config ${configFile}
        '';

      pre-commit = {
        check.enable = true;
        settings = {
          package = pkgs.prek;
          addGcRoot = true;
          excludes = [
            "LICENSES/.*"
            "secrets/.*"
            "flake.lock"
            "flake.nix"
            ".envrc"
            ".direnv/.*"
            ".gitignore"
            "AGENTS.md"
          ];
          # See https://pre-commit.com/#confining-hooks-to-run-at-certain-stages
          default_stages = [ "pre-commit" ];
          hooks = {
            ripsecrets.enable = true;
            trim-trailing-whitespace = {
              enable = true;
              # A whitespace-only line inside a tangled block: trimming it
              # changes the generated init.el. Drop this once that change is
              # accepted.
              excludes = [ "modules/features/ui/hl-todo/README.org" ];
            };
            keep-sorted = {
              enable = true;

            };

            # Upstream wires conform to the commit-msg stage. Here it runs on
            # push, so `fixup!` and `WIP:` commits stay possible locally: it
            # takes no file names and checks the commits being pushed.
            conform = {
              enable = true;
              stages = [ "pre-push" ];
              pass_filenames = false;
              always_run = true;
              entry = toString (
                pkgs.writeShellScript "conform-pre-push" ''
                  if [ -n "''${PRE_COMMIT_FROM_REF:-}" ] && [ -n "''${PRE_COMMIT_TO_REF:-}" ]; then
                    exec ${lib.getExe pkgs.conform} enforce \
                      --revision-range "$PRE_COMMIT_FROM_REF..$PRE_COMMIT_TO_REF"
                  fi
                  # A first push has no range to compare: check the tip commit.
                  exec ${lib.getExe pkgs.conform} enforce
                ''
              );
            };

            reuse = {
              enable = true;
              stages = [ "pre-push" ];
              # At the locked nixpkgs, sphinxHook runs only the html builder,
              # so reuse's `man` output is never written and the package
              # fails to build (and is not in the binary cache). Drop the
              # man page until nixpkgs is updated past the fix.
              package = pkgs.reuse.overridePythonAttrs (old: {
                outputs = lib.remove "man" old.outputs;
                sphinxBuilders = [ "html" ];
              });
            };

            # TODO: Would really love to setup hunspell with a project local
            # personal dictionary and integrate that with emacs (dir-locals) so
            # that I can just use my typical tooling for interacting with hunspell
            # hunspell = { enable = true; types = [ "text" ]; };
          };
        };
      };
    };
}
