# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later
{
  __findFile,
  lib,
  inputs,
  emacs,
  ...
}:
let
  system = "x86_64-linux";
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
  # TODO: Move to configuration via aspects
  #   homeModules = {
  #     twist = {
  #       imports = [
  #         # inputs.twist.homeModules.emacs-twist
  #         # TODO: Get rid of this we're doing it in better ways now!
  #         # (import ./modules/home-module.nix {
  #         #   inherit lib-makeConfig;
  #         #   inherit overlays;
  #         # })
  #       ];
  #     };
  #   };

  den.emacs.${system}.default = {
    pkgs = import inputs.nixpkgs {
      inherit system overlays;
    };
    aspect = emacs.default;
  };

  emacs.default = {
    includes = [
      (<den/unfree> [
        "copilot-language-server"
      ])
      <features/runWithTempDir>
      <features/tree-sitter-grammars>
    ];

    emacs =
      { pkgs, ... }:
      let
        ob = inputs.org-babel.lib;
        Readme = ./README.org;
        earlySelector = ob.selectHeadlines (ob.tag "early");
        earlyFilter = ob.excludeHeadlines (ob.tag "early");
        archiveFilter = ob.excludeHeadlines (ob.tag "ARCHIVE");
        filterReadme =
          filters:
          ob.tangleOrgBabel { processLines = lines: lib.pipe lines filters; } (builtins.readFile Readme);
      in

      {
        packageOverrides = import ./_package-overrides.nix { inherit inputs pkgs; };
        environmentArgs = rec {
          emacsPackage = pkgs.emacs-pgtk;
          exportManifest = true;
          extraPackages = [ "setup" ];
          initParser = inputs.twist.lib.parseSetup { inherit lib; } { };
          configurationRevision = with builtins; "${substring 0 7 (hashFile "sha256" Readme)}";
          lockDir = ./_lock;
          inputOverrides = import ./_input-overrides.nix { inherit inputs pkgs; };
          # WARN: Define this packageOverrides option

          registries = import ./_registries.nix { inherit inputs pkgs emacsPackage; };
          initFiles = [
            (pkgs.writeText "init.el" (filterReadme [
              archiveFilter
              earlyFilter
            ]))
            (pkgs.writeText "early-init.el" (filterReadme [
              archiveFilter
              earlySelector
            ]))

          ];
        };
      };

    packages =
      {
        lib,
        system,
        config,
        ...
      }:
      {

        #     #   initEl-base = pkgs.writeText "init.el" (filterReadme [
        #     #     archiveFilter
        #     #     earlyFilter
        #     #     (featureFilter [ ])
        #     #   ]);
        #     #   initEl-all-features = pkgs.writeText "init.el" (filterReadme [
        #     #     archiveFilter
        #     #     earlyFilter
        #     #   ]);

        #     #   earlyInitEl-base = pkgs.writeText "early-init.el" (filterReadme [
        #     #     archiveFilter
        #     #     earlySelector
        #     #     (featureFilter [ ])
        #     #   ]);
        #     #   earlyInitEl-all-features = pkgs.writeText "early-init.el" (filterReadme [
        #     #     earlySelector
        #     #     archiveFilter
        #     #   ]);

        #     #   emacs-env-base = makeConfig {
        #     #     inherit pkgs;
        #     #   };
        #     #   emacs-env-all-features = makeConfig {
        #     #     inherit pkgs;
        #     #     initFile = pkgs.writeText "init.el" (filterReadme [
        #     #       archiveFilter
        #     #       earlyFilter
        #     #     ]);
        #     #   };

        #     #   emacs-temp-base = pkgs.callPackage ./nix/lib/tmpInitDirWrapper.nix { } {
        #     #     emacs-env = emacs-env-base;
        #     #     earlyInitEl = earlyInitEl-base;
        #     #   };
        #     #   emacs-temp-all-features = pkgs.callPackage ./nix/lib/tmpInitDirWrapper.nix { } {
        #     #     emacs-env = emacs-env-all-features;
        #     #     earlyInitEl = earlyInitEl-all-features;
        #     #   };
        #     # };

        #     apps = config.packages.emacs-env-all-features.makeApps { lockDirName = "./nix/twist/.lock"; };
        #     checks = {
        #       inherit (config.packages.emacs-env-all-features) depsCheck;
        #       # Check if the elisp packages (and not the nixpkgs dependencies) are successfully built.
        #       elisp-packages = config.packages.emacs-env-all-features.overrideScope (
        #         _tself: _tsuper: {
        #           executablePackages = [ ];
        #         }
        #       );
        #     };
      };
  };
}
