# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later
{
  description = "My Nightmare of an Emacs Configuration, powered by emacs-twist/twist.nix";
  inputs = {
    # Nixpkgs
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-25.05";
    nixpkgs.follows = "nixpkgs-unstable";
    devenv.url = "github:cachix/devenv";

    # Configuration Framework
    flakelight.url = "github:nix-community/flakelight";

    # Simplify Imports
    haumea.url = "github:nix-community/haumea";

    # Secrets Managagement
    sops-nix = {
      url = "github:mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Emacs Things
    twist.url = "github:emacs-twist/twist.nix";
    org-babel.url = "github:emacs-twist/org-babel";
    emacs = {
      url = "github:emacs-mirror/emacs";
      flake = false;
    };
    melpa = {
      url = "github:melpa/melpa";
      flake = false;
    };
    gnu-elpa = {
      url = "github:elpa-mirrors/elpa";
      flake = false;
    };
    nongnu-elpa = {
      url = "github:elpa-mirrors/nongnu";
      flake = false;
    };
    emacs-overlay = {
      url = "github:nix-community/emacs-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs = { self, flakelight, nixpkgs, devenv, ... }@inputs: flakelight ./. (
    { lib, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; overlays = withOverlays; };
      withOverlays = with inputs; [
        emacs-overlay.overlays.default
        org-babel.overlays.default
      ];
      nix = inputs.haumea.lib.load
        {
          src = ./src;
          inputs = {
            inherit inputs lib pkgs;
          };
          transformer = inputs.haumea.lib.transformers.liftDefault;
        };
    in
    rec {
      systems = lib.systems.flakeExposed;
      inherit inputs withOverlays;
      inherit (nix) packages;


      apps = with nix.lib; with nix.packages; {
        emacs-temp-base = makeTempEmacs { };
        emacs-temp-all-features = makeTempEmacs {
          emacs-env = emacs-env-all-features;
          earlyInitEl = earlyInitEl-all-features;
        };
        devenv-up = self.devShells.${system}.default.config.procfileScript;
        devenv-test = self.devShells.${system}.default.config.test;
      } // nix.packages.emacs-env-all-features.makeApps {
        lockDirName = "src/.lock";
      };

      outputs = {
        inherit (nix) lib;
      };


      devShell = pkgs: devenv.lib.mkShell {
        inherit inputs pkgs;
        modules = [
          ({ pkgs, config, lib, ... }: {
            # https://devenv.sh/basics/

            # https://devenv.sh/packages/
            packages =
              (with inputs; [
                sops-nix.packages.${system}.ssh-to-pgp
              ]) ++ (with pkgs; [
                git
                nix-tree
                sops
                ssh-to-age
                age
                age-plugin-yubikey
              ]) ++ config.git-hooks.enabledPackages;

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
                # NOTE Options available for all hooks
                # hello = {
                #   # We don't edit the `name` should be 'hello' in this case
                #   # We don't edit the `id` defaults to `name`
                #   # We don't edit `raw` unless needed for a workaround
                #   enable = true;
                #   description = "Say Hello";
                #   package = pkgs.hello;
                #   extraPackages = with pkgs; [ ];
                #   entry = "hello";
                #   args = [ "" ];
                #   fail_fast = false;
                #   always_run = false;
                #   stages = config.git-hooks.default_stages;
                #   before = [ config.git-hooks.hooks.goodbye.id ];
                #   after = [ ];
                #   excludes = [ ];
                #   # NOTE https://pre-commit.com/#filtering-files-with-types
                #   types = [ ];
                #   types_or = [ ];
                #   exclude_types = [ ];
                #   require_serial = false;
                #   verbose = false;
                #   pass_filenames = true;
                #   language = "system";
                # };
                typos = {
                  enable = true;
                  settings = {
                    diff = true;
                    format = "brief";
                    locale = "en-us";
                    ignored-words = [ ];
                    configuration = ''
                    '';
                    exclude = ''
                    '';
                  };
                };
                ripsecrets = {
                  enable = true;
                  # settings.additionalPatterns = [ ];
                };

                nil.enable = true;
                statix = {
                  enable = true;
                  # settings.ignore = [ ];
                };

                treefmt = {
                  enable = true;
                  excludes = [
                    "README.org"
                    "REUSE.toml"
                    "src/recipes/.*"
                    "src/.lock/.*"
                    ".*\.lisp"
                  ];
                  settings.formatters = with pkgs; [
                    nixpkgs-fmt
                  ];
                };

                conform = {
                  enable = true;
                  fail_fast = true;
                  # Run before all other hooks
                  before = lib.mapAttrsToList
                    (_: v: v.id)
                    (lib.filterAttrs (n: _: n == "conform") config.git-hooks.hooks);
                };

                reuse = {
                  enable = true;
                  stages = [ "pre-push" ];
                };
              };
            };

            # https://devenv.sh/processes/
            # processes.cargo-watch.exec = "cargo-watch";

            # https://devenv.sh/services/
            # services.postgres.enable = true;

            # https://devenv.sh/scripts/

            # enterShell = ''
            #   hello
            #   git --version
            # '';

            # https://devenv.sh/tasks/
            # tasks = {
            #   "myproj:setup".exec = "mytool build";
            #   "devenv:enterShell".after = [ "myproj:setup" ];
            # };

            # https://devenv.sh/tests/
            # enterTest = ''
            #   echo "Running tests"
            #   git --version | grep --color=auto "${pkgs.git.version}"
            # '';

            # See full reference at https://devenv.sh/reference/options/
          })
        ];
      };
    }
  );
}



