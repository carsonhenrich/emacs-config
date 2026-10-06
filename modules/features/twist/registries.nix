# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
# SPDX-License-Identifier: AGPL-3.0-or-later
{
  inputs,
  lib,
  den,
  ...
}:
{
  den.quirks = {
    localRegistry.description = "Package definitions for the local elispPackages Registry ";
    packagesFromTarball.description = "Package definitions which should only be fulfilled by the gnu-archive or nongnu-archive registries";
  };

  flake-file.inputs = {
    elpa-mirrors = {
      url = "git+https://github.com/d12frosted/elpa-mirror?shallow=1&ref=master";
      flake = false;
    };
    melpa = {
      url = "github:melpa/melpa";
      flake = false;
    };
    gnu-elpa = {
      url = "github:elpa-mirrors/elpa";
      flake = false;
    };
    nongnu-elpa = {
      url = "github:elpa-mirrors/nongnu";
      flake = false;
    };
    epkgs = {
      url = "github:emacsmirror/epkgs";
      flake = false;
    };
  };

  features.twist.provides.registries =
    {
      emacsConfig,
      ...
    }:
    {
      emacsTwist =
        {
          config,
          pkgs,
          localRegistry,
          packagesFromTarball,
          ...
        }:
        let
          combinedLocalRegistry =
            with lib;
            pkgs.linkFarm "emacsConfig-localRegistry" (
              mapAttrs' (name: value: {
                name = "recipes/${name}";
                value =
                  if lib.isPath value then
                    value
                  else if isString value then
                    pkgs.writeTextFile {
                      inherit name;
                      text = value;
                    }
                  else
                    abort "Local Registry Entry '${name}' is niether a Path nor a String, value: ${toString value}";
              }) (mergeAttrsList localRegistry)
            );
        in
        {
          # NOTE: I don't currently need much flexibility in the registry
          # department, but from a 1 aspect == 1 concern POV the localRegistry
          # part really should be factored into it's own aspect
          environmentArgs.registries = [
            {
              name = "local";
              type = "melpa";
              path = combinedLocalRegistry.outPath + "/recipes";
              exclude = packagesFromTarball;
            }
            {
              name = "melpa";
              type = "melpa";
              path = inputs.melpa.outPath + "/recipes";
              exclude = packagesFromTarball;
            }
            {
              name = "gnu";
              type = "elpa";
              path = inputs.gnu-elpa.outPath + "/elpa-packages";
              core-src = config.environmentArgs.emacsPackage.src;
              auto-sync-only = true;
              exclude = packagesFromTarball;
            }
            {
              name = "nongnu";
              type = "elpa";
              path = inputs.nongnu-elpa.outPath + "/elpa-packages";
              exclude = packagesFromTarball;
            }
            {
              name = "epkgs";
              type = "gitmodules";
              path = inputs.epkgs.outPath + "/.gitmodules";
              exclude = packagesFromTarball;
            }
            # {
            #   name = "gnu-archive";
            #   type = "archive";
            #   url = "https://elpa.gnu.org/devel/";
            # }
            {
              name = "gnu-backup";
              type = "elpa";
              path = inputs.gnu-elpa.outPath + "/elpa-packages";
              core-src = config.environmentArgs.emacsPackage.src;
            }
            # {
            #   name = "nongnu-archive";
            #   type = "archive";
            #   url = "https://elpa.nongnu.org/nongnu-devel/";
            # }

          ];
        };
    };
}
