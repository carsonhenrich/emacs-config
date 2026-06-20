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

  den.emacsConfigurations.${system}.default = {
    pkgs = import inputs.nixpkgs {
      inherit system overlays;
    };
    aspect = emacsConfigs.default;
  };

  emacsConfigs.default = {
    includes = [
      (<den/unfree> [
        "copilot-language-server"
      ])
      <features/makeApps>
      <features/runWithTempDir>
      <features/tree-sitter-grammars>
      <features/registries>
      <features/packageOverrides>
      <features/inputOverrides>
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
      mu4e = "(mu4e :fetcher github :repo \"djcb/mu\" :files (\"share/emacs/site-lisp/mu4e/*.el\"))";
      meow = "(meow :fetcher github :repo \"meow-edit/meow\")";
      lv = "(lv :fetcher github :repo \"abo-abo/hydra\")";
      "fabric-gpt.el" = "(fabric-gpt.el :fetcher github :repo \"rajp152k/fabric-gpt.el\")";
      ement = "(ement :fetcher github :repo \"alphapapa/ement.el\" :ref \"master\")";
      embark-consult = "(embark-consult :fetcher github :repo \"oantolin/embark\" :files (\"embark.el\" \"embark-consult.el\"))";
      consult-omni = "(consult-omni :fetcher github :repo \"armindarvish/consult-omni\" :files (:defaults \"sources/*.el\" (:exclude \"sources/consult-omni-notmuch.el\")))";
      consult-mu = "(consult-mu :fetcher github :repo \"armindarvish/consult-mu\" :files (:defaults \"extras/*.el\"))";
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
      mu4e = _: _: {
        src = pkgs.mu.mu4e;
      };

      persist = _: prev: {
        files = removeAttrs prev.files [ "persist.texi" ];
      };
    };

    packageOverrides =
      { pkgs, ... }:
      final: prev:
      let
        # HACK Listen I don't love this way of doing it either but it works
        overlaidFromNixpkgs =
          pkgName: extraOverrides:
          pkgs.emacsPackages.${pkgName}.overrideAttrs (
            o:
            extraOverrides
            // {
              postInstall =
                (o.postInstall or "")
                + "\n"
                + ''
                  mv $out/share/emacs/site-lisp/elpa/${o.pname}-${o.version}/* "$out/share/emacs/site-lisp/"
                  rmdir -p --ignore-fail-on-non-empty "$out/share/emacs/site-lisp/elpa/${o.pname}-${o.version}/"
                '';
            }
          );
      in
      {

        emms = overlaidFromNixpkgs "emms" {
          inherit (prev.emms) src;
        };

        auctex = overlaidFromNixpkgs "auctex" { };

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

        # === === === Requires Mu4e === === ===
        mu4e-query-fragments = prev.mu4e-query-fragments.overrideAttrs (o: {
          buildInputs = o.buildInputs ++ (with final; [ mu4e ]);
        });

        consult-mu = prev.consult-mu.overrideAttrs (o: {
          buildInputs =
            o.buildInputs
            ++ (with final; [
              mu4e
              embark
            ]);
        });

        consult-omni = prev.consult-omni.overrideAttrs (o: {
          src = pkgs.fetchFromGitHub {
            owner = "carsonhenrich";
            repo = "consult-omni";
            rev = "90b92e732c0abc32cdc41a24d4fc511b60c9bb54";
            sha256 = "sha256-uCiponj7H2UzHISPcMyCao/Ii5rTvGXYasKskShXsXw=";
          };
          buildInputs =
            o.buildInputs
            ++ (with final; [
              embark-consult
              consult-mu
              browser-hist
              elfeed
              consult-gh
              mu4e
              yaml
              gptel
              markdown-mode
              ox-gfm
              embark
              s
            ]);
        });
      };

    emacsTwist =
      { pkgs, ... }:
      let
        ob = inputs.org-babel.lib;
        Readme = ./README.org;
        earlySelector = ob.selectHeadlines (ob.tag "early");
        earlyFilter = ob.excludeHeadlines (ob.tag "early");
        archiveFilter = ob.excludeHeadlines (ob.tag "ARCHIVE");
        filterReadme =
          filters:
          ob.tangleOrgBabel { transformLines = lines: lib.pipe lines filters; } (builtins.readFile Readme);
      in

      {
        environmentArgs = {
          emacsPackage = pkgs.emacs31-pgtk;
          exportManifest = true;
          extraPackages = [ "setup" ];
          initParser = inputs.twist.lib.parseSetup { inherit lib; } { };
          configurationRevision = with builtins; "${substring 0 7 (hashFile "sha256" Readme)}";
          lockDir = ./_lock;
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
