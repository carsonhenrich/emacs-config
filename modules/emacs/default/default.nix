# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later
{
  __findFile,
  lib,
  inputs,
  den,
  emacsConfigs,
  ...
}:
let
  system = "x86_64-linux";
in
{
  flake-file.inputs = {
    # TODO: Move this input
    fetch-url.url = "github:carsonhenrich/fetch-url";
  };

  den.emacsConfigurations.${system}.default = {
    aspect = emacsConfigs.default;
  };

  emacsConfigs.default = {
    includes = [
      (<den/unfree> [
        "copilot-language-server"
      ])
      <features/lib/setup>
      <features/lib/tree-sitter-grammars>
      <features/modes/C>
      <features/modes/config>
      <features/modes/data>
      <features/modes/diagrams>
      <features/modes/documents>
      <features/modes/elisp>
      <features/modes/go>
      <features/modes/haskell>
      <features/modes/java>
      <features/modes/javascript>
      <features/modes/lua>
      <features/modes/markdown>
      <features/modes/nix>
      <features/modes/org>
      <features/modes/python>
      <features/modes/rust>
      <features/modes/shell>
      <features/modes/sql>
      <features/modes/web>
      <features/startup>
      <features/tools/dirvish>
      <features/tools/eglot>
      <features/tools/eshell>
      <features/tools/magit>
      <features/tools/tempel>
      <features/tools/vterm>
      <features/ui/consult>
      <features/ui/dashboard>
      <features/ui/embark>
      <features/ui/helpful>
      <features/workstation/beancount>
      <features/workstation/calibredb>
      <features/workstation/elfeed>
      <features/workstation/genai/aidermacs>
      <features/workstation/genai/gptel>
      <features/workstation/genai/mcp>
      <features/workstation/genai/minuet>
      <features/workstation/genai/whisper>
      <features/workstation/khalel>
      <features/workstation/notmuch>
      <features/workstation/org-msg>
    ];

    # packagesFromTarball = [
    #   "async"
    #   "auctex"
    #   "cape"
    #   "consult"
    #   "consult-denote"
    #   "corfu"
    #   "denote"
    #   "denote-journal"
    #   "denote-org"
    #   "jinx"
    #   "marginalia"
    #   "org-modern"
    #   "org-transclusion"
    #   "persist"
    #   "plz"
    #   "tempel"
    #   "vertico"
    # ];

    localRegistry = {
      twist = "(twist :fetcher github :repo \"emacs-twist/twist.el\")";
      lv = "(lv :fetcher github :repo \"abo-abo/hydra\")";
      ement = "(ement :fetcher github :repo \"alphapapa/ement.el\" :ref \"master\")";
      browser-hist = "(browser-hist :fetcher github :repo \"agzam/browser-hist.el\")";
    };

    inputOverrides = { pkgs, ... }: {
      emms = _: _: {
        origin = {
          # git.savannah.org is unstable
          type = "github";
          owner = "emacsmirror";
          repo = "emms";
          ref = "master";
        };
      };
      persist = _: prev: {
        files = removeAttrs prev.files [ "persist.texi" ];
      };
    };

    packageOverrides =
      { pkgs, overrideFromNixpkgs, ... }:
      final: prev: {

        emms = overrideFromNixpkgs "emms" {
          inherit (prev.emms) src;
        };

        whisper-live = prev.whisper-live.overrideAttrs (o: {
          buildInputs = o.buildInputs ++ (with final; [ request ]);
        });

        jinx = prev.jinx.overrideAttrs (
          o:
          let
            libExt = pkgs.stdenv.hostPlatform.extensions.sharedLibrary;
          in
          {
            nativeBuildInputs = (o.nativeBuildInputs or [ ]) ++ [
              pkgs.pkg-config
            ];

            buildInputs = (o.buildInputs or [ ]) ++ [ pkgs.enchant_2 ];

            postBuild = ''
              NIX_CFLAGS_COMPILE="$($PKG_CONFIG --cflags enchant-2) $NIX_CFLAGS_COMPILE"
              $CC -shared -o jinx-mod${libExt} jinx-mod.c -lenchant-2
            '';

            postInstall =
              (o.postInstall or "")
              + "\n"
              + ''
                outd=$(echo $out/share/emacs/site-lisp/)
                install -m444 --target-directory=$outd jinx-mod${libExt}
                rm $outd/jinx-mod.c $outd/emacs-module.h
              '';
          }
        );
      };
    READMEs = [
      ./README.org
    ];

    emacsTwist =
      { pkgs, ... }:
      {
        nixpkgsOverlays = [
          inputs.fetch-url.overlays.default
        ];

        environmentArgs = {
          emacsPackage = pkgs.emacs31-pgtk;
          exportManifest = true;
          # configurationRevision = with builtins; "${substring 0 7 (hashFile "sha256" Readme)}";
          lockDir = ./_lock;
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
