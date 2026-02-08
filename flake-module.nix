# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2024-2025 Akira Komamura
# SPDX-License-Identifier: MIT

{ lib, inputs, ... }:
let
  lib-makeConfig = import ./nix/lib/makeConfig.nix { inherit inputs lib getEmacsFromPkgs; Readme = ./emacs-config.org; };
  inherit (lib-makeConfig) makeConfig filterReadme archiveFilter earlyFilter earlySelector featureFilter;
  inherit (inputs.haumea.lib) load loaders;
  getEmacsFromPkgs = pkgs: pkgs.emacs-pgtk;

  overlays = with inputs; [
    emacs-overlay.overlays.default
    org-babel.overlays.default
    (final: prev: {
      epdfinfo = prev.emacsPackages.pdf-tools.overrideAttrs (o: {
        postInstall = "${o.postInstall}\\\n mkdir $out/bin;\\\n cp \"$out/share/emacs/site-lisp/elpa/${o.pname}-${o.version}/epdfinfo\" $out/bin";
      } // (load {
        src = ./pkgs;
        inputs = prev; # Call packages using prev
        loader = loaders.callPackage;
      }));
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

  perSystem = { lib, system, config, ... }:
    let
      pkgs = import inputs.nixpkgs {
        inherit system overlays;
        config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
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
