# SPDX-FileCopyrightText: 2023-2025 Akira Komamura
# SPDX-License-Identifier: MIT
{
  lib,
  self,
  ...
}:
{
  features.twist.provides.makeApps.apps =
    { emacsConfig, ... }:
    with lib;
    optionalAttrs (emacsConfig ? "intoAttr") lib.listToAttrs (
      map
        (app: {
          inherit (app) value;
          name = "emacsConfig_${emacsConfig.name}-${app.name}";
        })
        (
          attrsToList (
            (getAttrFromPath emacsConfig.intoAttr self).makeApps {
              lockDirName = "./modules/emacs/${emacsConfig.name}/_lock";
            }
          )
        )
    );
}
