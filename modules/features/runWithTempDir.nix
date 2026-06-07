# SPDX-FileCopyrightText: 2023-2025 Akira Komamura
# SPDX-License-Identifier: MIT
{
  lib,
  self,
  ...
}:
{
  features.runWithTempDir =
    { emacs, ... }: # TODO: Define the emacs ctx
    {
      packages = lib.optionalAttrs (emacs ? "env") (
        {
          pkgs,
          emacsConfig,
          config,
          ...
        }:
        let
          # Make all init and early-init config into one file each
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
          initFile = mergeFilesWithName "init.el" emacs.env.initFiles;
          earlyInitFile = mergeFilesWithName "early-init.el" emacs.env.initFiles;
        in
        {
          "emacsConfig_${emacs.name}-withTempDir" =

            pkgs.writeShellScriptBin "-temp" ''
              set +u
              set -x

              initdir="$(mktemp --tmpdir -d emacs-config-${emacs.name}-XXX)"

              cleanup() {
                rm -rf "$initdir"
              }

              trap cleanup ERR EXIT

              ln -s ${initFile}/init.el "$initdir/init.el"
              ln -s ${earlyInitFile}/early-init.el "$initdir/early-init.el"

              ${emacs.env}/bin/emacs --init-directory="$initdir" "$@"
            '';
        }
      );
    };
}
