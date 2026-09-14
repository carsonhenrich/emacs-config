# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
# SPDX-License-Identifier: AGPL-3.0-or-later
{ inputs, lib, ... }:
let
  ob = inputs.org-babel.lib;
  makeHeader = fileName: ''
    ;;; ${fileName}.el --- My Emacs Configuration -*- lexical-binding: t; -*-
    ;;; Commentary:
    ;;; go read https://github.com/carsonhenrich/emacs-config/blob/main/README.org
    ;;; Code:
  '';
  makeFooter = fileName: ''
    (provide '${fileName})
    ;;; ${fileName}.el ends here
  '';
in
{
  den.quirks = {
    READMEs.description = "A list of files from which we will extract configurations";
  };

  features.twist.provides.READMEs.emacsTwist =
    {
      config,
      pkgs,
      self,
      inputs,
      lib,
      emacsConfig,
      READMEs,
      ...
    }@args:
    let
      safeArgs = lib.removeAttrs args [ "READMEs" ];
      filterReadmes =
        filters:
        lib.pipe READMEs [
          (map (readme: (if (builtins.isFunction readme) then (readme safeArgs) else readme)))
          lib.flatten
          (map (
            readme:
            ob.tangleOrgBabel {
              transformLines = lines: lib.pipe lines filters;
            } (builtins.readFile readme)
          ))
        ];

      earlyInitLines = lib.concatStringsSep "\n" (
        lib.flatten [
          (lib.singleton (makeHeader "early-init"))
          (filterReadmes [
            (ob.selectHeadlines (ob.tag "early"))
            (ob.excludeHeadlines (ob.tag "ARCHIVE"))
          ])
          (lib.singleton (makeFooter "early-init"))
        ]
      );

      initLines = lib.concatStringsSep "\n" (
        lib.flatten [
          (lib.singleton (makeHeader "init"))
          (filterReadmes [
            (ob.excludeHeadlines (ob.tag "early"))
            (ob.excludeHeadlines (ob.tag "ARCHIVE"))
          ])
          (lib.singleton (makeFooter "init"))
        ]
      );
    in
    {
      environmentArgs.initFiles = [
        (pkgs.writeText "early-init.el" earlyInitLines)
        (pkgs.writeText "init.el" initLines)
      ];
    };
}
