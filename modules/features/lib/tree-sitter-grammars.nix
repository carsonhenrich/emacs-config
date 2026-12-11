# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{ __findFile, lib, ... }:
{
  features.lib.tree-sitter-grammars = {
    emacsTwist =
      { pkgs, ... }:
      let
        # TODO: Switch to pkgs.tree-sitter-grammars.allGrammars
        treeSitterLoadPath =
          with lib;
          pipe pkgs.tree-sitter-grammars.allGrammars [
            (filter (
              drv:
              !builtins.elem drv.pname [
                "tree-sitter-razor"
              ]
            ))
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
      in
      {
        environmentArgs.extraSiteStartElisp = ''
          (add-to-list 'treesit-extra-load-path "${treeSitterLoadPath}/")
        '';
      };
  };
}
