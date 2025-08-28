# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later
{
  description = "My Nightmare of an Emacs Configuration, powered by emacs-twist/twist.nix";

  inputs = {
    # Nixpkgs
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-25.05";
    nixpkgs.follows = "nixpkgs-unstable";
    systems.url = "github:nix-systems/default";

    # Configuration Framework
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Secrets Managagement
    sops-nix = {
      url = "github:mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Emacs Things
    twist.url = "github:emacs-twist/twist.nix";
    org-babel.url = "github:emacs-twist/org-babel";
    emacs = {
      url = "github:emacs-mirror/emacs";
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
    emacs-overlay = {
      url = "github:nix-community/emacs-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { flake-parts, ... }@inputs:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = with inputs; [
        flake-parts.flakeModules.partitions
        ./flake-module.nix
        home-manager.flakeModules.home-manager
      ];

      systems = import inputs.systems;

      partitions = {
        devenv = {
          extraInputsFlake = ./partitions/devenv;
          module = {
            imports = [ ./partitions/devenv/flake-module.nix ];
          };
        };
      };

      partitionedAttrs = {
        devShells = "devenv";
      };

      perSystem = { config, system, lib, ... }: { };
    };
}



