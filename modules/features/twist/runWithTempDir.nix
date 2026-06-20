# SPDX-FileCopyrightText: 2023-2025 Akira Komamura
# SPDX-License-Identifier: MIT
{
  lib,
  self,
  ...
}:
{
  features.twist.provides.runWithTempDir =
    { emacsConfig, ... }:
    {
      packages = lib.optionalAttrs (emacsConfig ? "intoAttr") (
        {
          pkgs,
          ...
        }:
        let
          # Make all init and early-init config into one file each
          resolvedConfig = lib.getAttrFromPath emacsConfig.intoAttr self;
          mergeFilesWithName =
            filename: sources:
            pkgs.runCommandLocal filename { } ''
              mkdir -p $out
              touch $out/${filename}
              for file in ${builtins.concatStringsSep " " (lib.filter (file: file.name == filename) sources)}
              do
                cat "$file" >> $out/${filename}
                  echo >> $out/${filename}
              done
            '';
          initFile = mergeFilesWithName "init.el" resolvedConfig.initFiles;
          earlyInitFile = mergeFilesWithName "early-init.el" resolvedConfig.initFiles;
        in
        {
          "emacsConfig_${emacsConfig.name}-withTempDir" =

            pkgs.writeShellScriptBin "-temp" ''
              set +u
              set -x

              initdir="$(mktemp --tmpdir -d emacs-config-${emacsConfig.name}-XXX)"

              cleanup() {
                rm -rf "$initdir"
              }

              trap cleanup ERR EXIT

              ln -s ${initFile}/init.el "$initdir/init.el"
              ln -s ${earlyInitFile}/early-init.el "$initdir/early-init.el"

              ${resolvedConfig}/bin/emacs --init-directory="$initdir" "$@"
            '';
        }
      );
    };
}
