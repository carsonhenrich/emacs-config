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
          ob.tangleOrgBabel { processLines = lines: lib.pipe lines filters; } (builtins.readFile Readme);
      in

      {
        packageOverrides = import ./_package-overrides.nix { inherit inputs pkgs; };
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
