# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later
{
  description = "My Nightmare of an Emacs Configuration, powered by emacs-twist/twist.nix";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    systems.url = "github:nix-systems/default";

    # Configuration Framework
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    # Automatic Import by directory
    haumea = {
      url = "github:nix-community/haumea/v0.2.2";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # This flake exports a homeManager Module
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };


    twist.url = "github:emacs-twist/twist.nix";
    org-babel.url = "github:emacs-twist/org-babel";
    emacs = {
      url = "github:emacs-mirror/emacs";
      flake = false;
    };
    elpa-mirrors = {
      url = "git+https://github.com/d12frosted/elpa-mirror?shallow=1&ref=master";
      flake = false;
    };

    fetch-url.url = "github:carsonhenrich/fetch-url";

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
    # elpa-mirrors-melpa = {
    #   url = "github:d12frosted/elpa-mirror/melpa/archive-contents";
    #   flake = false;
    # };
    # elpa-mirrors-gnu = {
    #   url = "github:d12frosted/elpa-mirror/gnu/archive-contents";
    #   flake = false;
    # };
    # elpa-mirrors-nongnu = {
    #   url = "github:d12frosted/elpa-mirror/nongnu/archive-contents";
    #   flake = false;
    # };
    epkgs = {
      url = "github:emacsmirror/epkgs";
      flake = false;
    };
    emacs-overlay = {
      url = "github:nix-community/emacs-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

  };

  outputs = { flake-parts, ... }@inputs: flake-parts.lib.mkFlake { inherit inputs; } {
    imports = with inputs; [
      flake-parts.flakeModules.partitions
      ./flake-module.nix
      home-manager.flakeModules.home-manager
    ];

    systems = import inputs.systems;


    partitions = {
      dev = {
        extraInputsFlake = ./partitions/dev;
        module = {
          imports = [ ./partitions/dev/flake-module.nix ];
        };
      };
    };

    partitionedAttrs = {
      devShells = "dev";
      checks = "dev";
    };
  };
}



