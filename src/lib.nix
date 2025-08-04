# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{ inputs, root, lib, pkgs, ... }:
let
  org = inputs.org-babel.lib;
  treeSitterLoadPath = lib.pipe
    pkgs.tree-sitter-grammars
    [
      (lib.filterAttrs (name: _: name != "recurseForDerivations"))
      lib.attrValues
      (map (drv: {
        # Some grammars don't contain "tree-sitter-" as the prefix,
        # so add it explicitly.
        name = "libtree-sitter-${
        lib.pipe (lib.getName drv) [
          (lib.removeSuffix "-grammar")
          (lib.removePrefix "tree-sitter-")
        ]
      }${pkgs.stdenv.targetPlatform.extensions.sharedLibrary}";
        path = "${drv}/parser";
      }))
      (pkgs.linkFarm "treesit-grammars")
    ];


  Readme = ../README.org;
  twist-args = {
    exportManifest = true;
    extraPackages = [ "setup" ];
    initParser = inputs.twist.lib.parseSetup { inherit lib; } { };
    inputOverrides = root.input-overrides;
    configurationRevision = with builtins; "${substring 0 7 (hashFile "sha256" Readme)}";
    lockDir = ./.lock;
  };
in
rec {
  filterReadme = filename: filters:
    pkgs.tangleOrgBabelFile filename Readme {
      processLines = lines: lib.pipe lines filters;
    };


  earlySelector = org.selectHeadlines (org.tag "early");
  earlyFilter = org.excludeHeadlines (org.tag "early");
  archiveFilter = org.excludeHeadlines (org.tag "ARCHIVE");
  featureFilter = features: org.excludeHeadlines (s: (org.tag "@.*" s && !lib.any (tag: org.tag "@${tag}" s) features));

  makeTempEmacs =
    { name ? "emacs-temp"
    , emacs-env ? root.packages.emacs-env-base
    , earlyInitEl ? root.packages.earlyInitEl-base
    }:
    let
      # NOTE I already build initFiles into a single file
      initEl = builtins.head emacs-env.initFiles;
    in
    pkgs.writeShellScript name ''
      set +u
      set -x

      initdir="$(mktemp --tmpdir -d ${name}-XXX)"

      cleanup() {
        rm -rf "$initdir"
      }

      trap cleanup ERR EXIT

      ln -s ${initEl} "$initdir/init.el"
      ln -s ${earlyInitEl} "$initdir/early-init.el"

      ${emacs-env}/bin/emacs --init-directory="$initdir" "$@"
    '';

  makeConfig =
    { initFiles ? [
        (filterReadme "init.el" [
          archiveFilter
          earlyFilter
          (featureFilter [ ])
        ])
      ]
    , pkgs
    , nativeCompileAheadDefault ? true
    , emacsPackage ? root.packages.emacs
    ,
    }: (inputs.twist.lib.makeEnv
      (twist-args // {
        inherit pkgs;
        inherit emacsPackage;
        inherit initFiles;
        inherit nativeCompileAheadDefault;
        inherit (root) registries;
        extraSiteStartElisp = ''
          (add-to-list 'treesit-extra-load-path "${treeSitterLoadPath}/")
        '';
      })).overrideScope
      (
        _final: prev: {
          elispPackages = prev.elispPackages.overrideScope root.package-overrides;
        }
      );
}
