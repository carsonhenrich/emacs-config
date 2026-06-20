# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
# SPDX-License-Identifier: AGPL-3.0-or-later
{ inputs, lib, ... }:
{
  den.quirks = {
    inputOverrides.description = "A set of functions keyed by package name for overridding the input to each package";
  };

  features.twist.provides.inputOverrides =
    {
      emacsConfig,
      ...
    }:
    {
      emacsTwist =
        {
          config,
          pkgs,
          inputOverrides,
          ...
        }:
        {
          environmentArgs.inputOverrides =
            with lib;
            listToAttrs (
              concatMap (
                entry:
                attrsToList (entry {
                  inherit config pkgs emacsConfig;
                })
              ) inputOverrides
            );
        };
    };
}
