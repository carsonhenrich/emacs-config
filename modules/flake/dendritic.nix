# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  inputs,
  lib,
  den,
  ...
}:
{

  # other inputs may be defined at a module using them.
  flake-file.inputs = {
    flake-aspects.url = lib.mkDefault "github:denful/flake-aspects";
    den.url = lib.mkDefault "github:denful/den";
    flake-file.url = lib.mkDefault "github:denful/flake-file";
  };

  _module.args.__findFile = den.lib.__findFile;
  imports = [
    # keep-sorted start
    (inputs.den.namespace "ch" false) # Configuration that is truly not going to be useful unless you are me
    (inputs.den.namespace "emacsConfigs" true) # Ready to use Emacs Configurations
    (inputs.den.namespace "features" true) # Reuseable elements of an Emacs Configuation
    inputs.den.flakeModules.dendritic
    inputs.flake-aspects.flakeModule
    inputs.flake-file.flakeModules.dendritic
    # keep-sorted end
  ];

}
