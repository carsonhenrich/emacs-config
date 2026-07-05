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
      # <features/consult>
      # <features/vertico>
      <features/beancount>
      <features/dashboard>
      <features/eglot>
      <features/embark>
      <features/helpful>
      <features/programming/javascript>
      <features/setup>
      <features/startup>
      <features/workstation/calibredb>
      <features/workstation/elfeed>
      <features/workstation/notmuch>
      <features/workstation/org-msg>
      <features/tree-sitter-grammars>
    ];

    packagesFromTarball = [
      "async"
      "auctex"
      "cape"
      "consult"
      "consult-denote"
      "corfu"
      "denote"
      "denote-journal"
      "denote-org"
      "jinx"
      "marginalia"
      "org-modern"
      "org-transclusion"
      "persist"
      "plz"
      "tempel"
      "vertico"
    ];

    localRegistry = {
      whisper-live = "(whisper-live :fetcher github :repo \"ywatanabe1989/whisper-live.el\" :commit \"aca5eacb221b63f42e44b92d68ae84bd7bb9e4fc\" :files (:defaults \"src/*.el\"))";
      twist = "(twist :fetcher github :repo \"emacs-twist/twist.el\")";
      org-pandoc-import = "(org-pandoc-import :fetcher github :repo \"tecosaur/org-pandoc-import\")";
      org-modern-indent = "(org-modern-indent :fetcher github :repo \"jdtsmith/org-modern-indent\")";
      lv = "(lv :fetcher github :repo \"abo-abo/hydra\")";
      "fabric-gpt.el" = "(fabric-gpt.el :fetcher github :repo \"rajp152k/fabric-gpt.el\")";
      ement = "(ement :fetcher github :repo \"alphapapa/ement.el\" :ref \"master\")";
      browser-hist = "(browser-hist :fetcher github :repo \"agzam/browser-hist.el\")";
      consult-jq = "(consult-jq :fetcher github :repo \"bigbuger/consult-jq\")";
      consult-org-clock = "(consult-org-clock :fetcher github :repo \"overideal/consult-org-clock\")";
      gptel = "(gptel :fetcher github :repo \"karthink/gptel\")";
      magit-nix3 = "(magit-nix3 :fetcher github :repo \"emacs-twist/nix3.el\" :files (\"extra/magit-nix3.el\"))";
      mcp = "(mcp :fetcher github :repo \"lizqwerscott/mcp.el\")";
      mcp-server = "(mcp-server :fetcher github :repo \"utsahi/mcp-server.el\")";
      nix3 = "(nix3 :fetcher github :repo \"emacs-twist/nix3.el\")";
      rainbow-csv = "(rainbow-csv :fetcher github :repo \"emacs-vs/rainbow-csv\")";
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
      org = _: _: {
        origin = {
          # git.savannah.org is unstable
          type = "github";
          owner = "elpa-mirrors";
          repo = "org-mode";
          ref = "bugfix";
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

        pdf-tools = overrideFromNixpkgs "pdf-tools" { };

        auctex = overrideFromNixpkgs "auctex" { };

        forge = prev.forge.overrideAttrs (o: {
          buildInputs = o.buildInputs ++ (with pkgs; [ git ]);
        });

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

        consult-gh-forge = prev.consult-gh-forge.overrideAttrs (o: {
          nativeBuildInputs = with pkgs; [
            git
          ];
        });

        vterm = prev.vterm.overrideAttrs (o: {
          nativeBuildInputs = with pkgs; [
            cmake
            gcc
          ];
          buildInputs = o.buildInputs ++ (with pkgs; [ libvterm-neovim ]);
          cmakeFlags = [ "-DEMACS_SOURCE=${pkgs.emacs.src}" ];
          preBuild = ''
            mkdir -p build
            cd build
            cmake ..
            make
            install -m444 -t . ../*.so
            install -m600 -t . ../*.el
            cp -r -t . ../etc
            rm -rf {CMake*,build,*.c,*.h,Makefile,*.cmake}
          '';
        });

        magit-delta = prev.magit-delta.overrideAttrs (o: {
          buildInputs =
            o.buildInputs
            ++ (with final; [
              dash
            ]);
        });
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
