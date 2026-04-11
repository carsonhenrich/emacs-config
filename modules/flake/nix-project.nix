{ inputs, lib, ... }:
{
  flake-file.inputs.nix-project = {
    url = lib.mkDefault "github:shajra/nix-project";
    inputs = {
      treefmt-nix.follows = "treefmt-nix";
      flake-parts.follows = "flake-parts";
    };
  };

  imports = [
    inputs.nix-project.flakeModules.org2gfm
  ];

  perSystem =
    { config, pkgs, ... }:
    let
      pkg = config.org2gfm.finalPackage;
      inherit (pkgs.python314Packages) grip;
    in
    {

      devenv.shells.default = {
        packages = [ pkg ];
        scripts = {
          "project-docview" = {
            description = "View Current GitHub Markdown Documentation in Browser";
            exec = "${lib.getExe grip} -b $@";
          };
          "project-docgen" = {
            description = "Generate GitHub Markdown from Org files";
            exec = ''${lib.getExe pkg} -e "$@"'';
          };
        };
      };

      pre-commit.settings.hooks.org2gfm = {
        entry = "${lib.getExe pkg} -E ";
        enable = true;
        description = "Translate all *.org files to GitHub Formatted Markdown equivalent";
        package = pkg;
        files = "^.*.org$";
        excludes = [ "docs/internal/.*" ];
        stages = [ "pre-commit" ];
        after = [ "treefmt" ];
      };

      org2gfm = {
        settings = {
          envKeep = [
            "LANG"
            "LOCALE_ARCHIVE"
          ];
          pathPackages = [
            pkgs.coreutils
          ];
          pathExtras = [
            "/bin"
          ];
          evaluate = true;
        };
      };

    };
}
