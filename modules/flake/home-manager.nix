# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later
# TODO: Export a homeManager Module
{ inputs, lib, ... }:
{
  flake-file.inputs.home-manager = {
    url = lib.mkDefault "github:nix-community/home-manager";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  imports = [
    inputs.home-manager.flakeModules.default
  ];

  perSystem =
    { inputs', ... }:
    {
      devenv.shells.default = {
        packages = [
          inputs'.home-manager.packages.default
        ];
      };
    };

}
