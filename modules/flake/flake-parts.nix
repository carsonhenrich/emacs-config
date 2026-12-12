# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{ inputs, lib, ... }:
{
  flake-file.inputs = {
    # Declared here so flake-file's own defaults (which change between its
    # revisions) do not leak into flake.nix and force a re-lock.
    import-tree.url = "github:vic/import-tree";
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.xz";
    nixpkgs-lib.follows = "nixpkgs";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs-lib";
    };
    systems.url = lib.mkDefault "github:nix-systems/default";
    dmerge = {
      url = lib.mkDefault "github:divnix/dmerge";
      inputs.nixlib.follows = "nixpkgs-lib";
    };
  };
  debug = true;
  systems = import inputs.systems;
}
