{
  inputs,
  den,
  lib,
  ...
}:
{
  config.flake-file.inputs = {
    # TODO: Move this input
    fetch-url.url = "github:carsonhenrich/fetch-url";
    # TODO: Move this input
    # This flake exports a homeManager Module
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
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
