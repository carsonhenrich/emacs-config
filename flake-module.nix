# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2024-2025 Akira Komamura
# SPDX-License-Identifier: MIT

{ lib, inputs, ... }:
let
  lib-makeConfig = import ./nix/lib/makeConfig.nix {
    inherit inputs lib getEmacsFromPkgs;
    Readme = ./emacs-config.org;
  };
  inherit (lib-makeConfig)
    makeConfig
    filterReadme
    archiveFilter
    earlyFilter
    earlySelector
    featureFilter
    ;
  getEmacsFromPkgs = pkgs: pkgs.emacs-pgtk;
  overlays = with inputs; [
    emacs-overlay.overlays.default
    org-babel.overlays.default
    fetch-url.overlays.default
    (final: prev: {
      epdfinfo = prev.emacsPackages.pdf-tools.overrideAttrs (o: {
        postInstall = "${o.postInstall}\\\n mkdir $out/bin;\\\n cp \"$out/share/emacs/site-lisp/elpa/${o.pname}-${o.version}/epdfinfo\" $out/bin";
      });

      hledger-lsp =
        let
          pname = "hledger-lsp";
          version = "0.2.4";
          owner = "juev";
          repo = "hledger-lsp";
        in
        final.buildGoModule {
          inherit pname version;
          src = final.fetchFromGitHub {
            inherit owner repo;
            rev = "v${version}";
            sha256 = "sha256-PZSP9bLcOIHgsBo3wnh5k4Irx2YOxDfrO/UVJ/nzagw=";
          };
          vendorHash = "sha256-Oo/8LCX6svcH/0vCowzOiAhlif9LJfNrU3OgNiZDupo=";
          meta = with final.lib; {
            homepage = "https://github.com/${owner}/${repo}";
            description = "Language Server Protocol (LSP) implementation for hledger journal files";
            mainProgram = "hledger-lsp";
            license = licenses.mit;
          };
        };
    })
  ];

in
{
  flake = {
    homeModules = {
      twist = {
        imports = [
          inputs.twist.homeModules.emacs-twist
          (import ./modules/home-module.nix {
            inherit lib-makeConfig;
            inherit overlays;
          })
        ];
      };
    };
  };

  perSystem =
    {
      lib,
      system,
      config,
      ...
    }:
    let
      pkgs = import inputs.nixpkgs {
        inherit system overlays;
        config.allowUnfreePredicate =
          pkg:
          builtins.elem (lib.getName pkg) [
            "copilot-language-server"
          ];
      };
    in
    {
      _module.args = {
        inherit makeConfig;
        inherit pkgs;
      };

      packages = rec {
        emacs = getEmacsFromPkgs pkgs;

        initEl-base = pkgs.writeText "init.el" (filterReadme [
          archiveFilter
          earlyFilter
          (featureFilter [ ])
        ]);
        initEl-all-features = pkgs.writeText "init.el" (filterReadme [
          archiveFilter
          earlyFilter
        ]);

        earlyInitEl-base = pkgs.writeText "early-init.el" (filterReadme [
          archiveFilter
          earlySelector
          (featureFilter [ ])
        ]);
        earlyInitEl-all-features = pkgs.writeText "early-init.el" (filterReadme [
          earlySelector
          archiveFilter
        ]);

        emacs-env-base = makeConfig {
          inherit pkgs;
        };
        emacs-env-all-features = makeConfig {
          inherit pkgs;
          initFile = pkgs.writeText "init.el" (filterReadme [
            archiveFilter
            earlyFilter
          ]);
        };

        emacs-temp-base = pkgs.callPackage ./nix/lib/tmpInitDirWrapper.nix { } {
          emacs-env = emacs-env-base;
          earlyInitEl = earlyInitEl-base;
        };
        emacs-temp-all-features = pkgs.callPackage ./nix/lib/tmpInitDirWrapper.nix { } {
          emacs-env = emacs-env-all-features;
          earlyInitEl = earlyInitEl-all-features;
        };
      };

      apps = config.packages.emacs-env-all-features.makeApps { lockDirName = "./nix/twist/.lock"; };
      checks = {
        inherit (config.packages.emacs-env-all-features) depsCheck;
        # Check if the elisp packages are successfully built.
        elisp-packages = config.packages.emacs-env-all-features.overrideScope (
          _tself: _tsuper: {
            executablePackages = [ ];
          }
        );
      };
    };
}
