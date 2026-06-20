# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
# SPDX-License-Identifier: AGPL-3.0-or-later
{ inputs, lib, ... }:
{
  den.quirks = {
    packageOverrides.description = "A set of functions keyed by package name for overridding the derivation of each elisp package";
  };

  features.twist.provides.packageOverrides =
    {
      emacsConfig,
      ...
    }:
    {
      emacsTwist =
        {
          config,
          pkgs,
          packageOverrides,
          ...
        }:
        {
          packageOverrides =
            with lib;
            composeManyExtensions (map (entry: entry { inherit config pkgs emacsConfig; }) packageOverrides);
        };
    };
}
