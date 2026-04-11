# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later
{
  lib,
  inputs,
  self,
  ...
}:
{
  flake-file.inputs = {
    # This flake exports a homeManager Module
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    org-babel.url = "github:emacs-twist/org-babel";
    emacs = {
      url = "github:emacs-mirror/emacs";
      flake = false;
    };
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

    fetch-url.url = "github:carsonhenrich/fetch-url";
    epkgs = {
      url = "github:emacsmirror/epkgs";
      flake = false;
    };
    emacs-overlay = {
      url = "github:nix-community/emacs-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
#   flake.unfree = [ "copilot-language-server" ];
#   homeModules = {
#     twist = {
#       imports = [
#         # inputs.twist.homeModules.emacs-twist
#         # TODO: Get rid of this we're doing it in better ways now!
#         # (import ./modules/home-module.nix {
#         #   inherit lib-makeConfig;
#         #   inherit overlays;
#         # })
#       ];
#     };
#   };

#   perSystem = { lib, system, config, ... }: {
#     nixpkgs.config = {
#       allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) self.flake.unfree;
#     };

#     # packages = rec {
#     #   emacs = getEmacsFromPkgs pkgs;

#     #   initEl-base = pkgs.writeText "init.el" (filterReadme [
#     #     archiveFilter
#     #     earlyFilter
#     #     (featureFilter [ ])
#     #   ]);
#     #   initEl-all-features = pkgs.writeText "init.el" (filterReadme [
#     #     archiveFilter
#     #     earlyFilter
#     #   ]);

#     #   earlyInitEl-base = pkgs.writeText "early-init.el" (filterReadme [
#     #     archiveFilter
#     #     earlySelector
#     #     (featureFilter [ ])
#     #   ]);
#     #   earlyInitEl-all-features = pkgs.writeText "early-init.el" (filterReadme [
#     #     earlySelector
#     #     archiveFilter
#     #   ]);

#     #   emacs-env-base = makeConfig {
#     #     inherit pkgs;
#     #   };
#     #   emacs-env-all-features = makeConfig {
#     #     inherit pkgs;
#     #     initFile = pkgs.writeText "init.el" (filterReadme [
#     #       archiveFilter
#     #       earlyFilter
#     #     ]);
#     #   };

#     #   emacs-temp-base = pkgs.callPackage ./nix/lib/tmpInitDirWrapper.nix { } {
#     #     emacs-env = emacs-env-base;
#     #     earlyInitEl = earlyInitEl-base;
#     #   };
#     #   emacs-temp-all-features = pkgs.callPackage ./nix/lib/tmpInitDirWrapper.nix { } {
#     #     emacs-env = emacs-env-all-features;
#     #     earlyInitEl = earlyInitEl-all-features;
#     #   };
#     # };

#     apps = config.packages.emacs-env-all-features.makeApps { lockDirName = "./nix/twist/.lock"; };
#     checks = {
#       inherit (config.packages.emacs-env-all-features) depsCheck;
#       # Check if the elisp packages (and not the nixpkgs dependencies) are successfully built.
#       elisp-packages = config.packages.emacs-env-all-features.overrideScope (
#         _tself: _tsuper: {
#           executablePackages = [ ];
#         }
#       );
#     };
#   };
# }
