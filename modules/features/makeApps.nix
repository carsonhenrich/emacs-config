# SPDX-FileCopyrightText: 2023-2025 Akira Komamura
# SPDX-License-Identifier: MIT
{
  lib,
  self,
  ...
}:
{
  features.makeApps =
    { emacs, ... }: # TODO: Define the emacs ctx
    {
      apps = lib.optionalAttrs (emacs ? "env") (
        with lib;
        listToAttrs (
          concatMap (
            emacsConfig:
            map
              (app: {
                inherit (app) value;
                name = "emacsConfig_${emacsConfig.name}-${app.name}";
              })
              (
                attrsToList (
                  emacsConfig.value.makeApps { lockDirName = "./modules/emacs/${emacsConfig.name}/_lock"; }
                )
              )
          ) (attrsToList self.emacsConfigurations)
        )
      );
    };
}
