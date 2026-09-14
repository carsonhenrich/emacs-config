{ __findFile, lib, ... }:
{
  features.lib.provides.tree-sitter-grammars = {
    emacsTwist =
      { pkgs, ... }:
      let
        # TODO: Switch to pkgs.tree-sitter-grammars.allGrammars
        treeSitterLoadPath = lib.pipe pkgs.tree-sitter-grammars [
          (lib.filterAttrs (
            name: _:
            !builtins.elem name [
              "recurseForDerivations"
              "tree-sitter-razor"
            ]
          ))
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
      in
      {
        environmentArgs.extraSiteStartElisp = ''
          (add-to-list 'treesit-extra-load-path "${treeSitterLoadPath}/")
        '';
      };
  };
}
