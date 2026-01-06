# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later
{ inputs, ... }: {
  imports = [
    inputs.devshell.flakeModule
    inputs.git-hooks-nix.flakeModule
  ];
  perSystem = { pkgs, lib, self', inputs', config, ... }@args: {
    pre-commit = import ./pre-commit.nix args;
    devshells = import ./devshells.nix args;
  };
}
