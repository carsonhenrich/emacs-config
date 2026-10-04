{ lib, inputs, ... }:

{
  flake-file.inputs = {
    devenv = {
      url = lib.mkDefault "github:cachix/devenv";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mk-shell-bin.url = "github:rrbutani/nix-mk-shell-bin";
    jailed-agents.url = "git+file:/home/carsonhenrich/Src/jailed-agents";
    nix2container = {
      url = "github:nlewo/nix2container";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  imports = [
    inputs.devenv.flakeModule
  ];

  perSystem =
    {
      pkgs,
      config,
      self',
      system,
      ...
    }:
    {
      devenv.shells.default = {
        # DOCS: https://devenv.sh/basics/
        # DOCS: Full API Reference https://devenv.sh/reference/options/

        # DOCS: https://devenv.sh/packages/
        packages = with pkgs; [
          git
          direnv
          devenv
          (inputs.jailed-agents.lib.${system}.makeJailedOpencode {
            extraPkgs = [
            ];
          })
        ];
        # DOCS: https://devenv.sh/scripts/
        scripts = {
          "project-nix-chk" = {
            description = "Run all nix checks/tests/linters";
            exec = "nix -L flake check --show-trace";
          };
          "project-nix-upd" = {
            description = "Update nix input(s)";
            exec = "nix run .#write-flake --impure;nix flake update $@";
          };
        };

        enterShell = "devenv info";

        # DOCS: https://devenv.sh/languages/
        # DOCS: https://devenv.sh/processes/
        # DOCS: https://devenv.sh/services/
        # DOCS: https://devenv.sh/tasks/
        # DOCS: https://devenv.sh/tests/
        # DOCS: https://devenv.sh/git-hooks/
      };
    };
}
