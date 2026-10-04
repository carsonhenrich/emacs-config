# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
# SPDX-License-Identifier: AGPL-3.0-or-later
_: {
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
          self,
          inputs,
          lib,
          emacsConfig,
          inputOverrides,
          ...
        }@args:
        let
          safeArgs = lib.removeAttrs args [ "inputOverrides" ];
        in
        {
          environmentArgs.inputOverrides =
            with lib;
            mergeAttrsList (
              map (entry: (if (isFunction entry) then (entry safeArgs) else entry)) inputOverrides
            );
        };
    };
}
