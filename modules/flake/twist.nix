{
  inputs,
  den,
  lib,
  ...
}:
{
  flake-file.inputs.twist.url = "github:emacs-twist/twist.nix";

  flake.lib.mkEnvFromAspect =
    pkgs: emacsAspect: ctx:
    (
      inputs.twist.makeEnv {
        inherit pkgs;
      }
      // (den.lib.twist.module emacsAspect ctx)
    );

  den.lib.twist.module =
    emacsAspect: ctx:
    let
      inherit (lib) types mkOption mkPackageOption;
      emacsModule = ctx: {
        emacs =
          { config, pkgs, ... }:
          {
            options = {
              emacsPackage = mkPackageOption pkgs "emacs" {
                nullable = false;
                example = "emacs-pgtk";
              };
              lockDir = mkOption {
                type = with types; nullOr path;
                default = null;
                example = "./.lock";
                description = ''
                  Must not be null. Path to the directory in which
                                  the locks are held for emacs packages. '';
              };
              registries = mkOption {
                # TODO: Define Submodule
                type = with types; listOf attrs;
                description = "Must not be an empty list. List of places where emacs packages can be found. ";
                default = [ ];
                example = [
                  {
                    name = "melpa";
                    type = "melpa";
                    path = inputs.melpa.outPath + "/recipes";
                  }
                  {
                    name = "gnu";
                    type = "elpa";
                    path = inputs.gnu-elpa.outPath + "/elpa-packages";
                    core-src = config.emacsPackage.src;
                    auto-sync-only = true;
                  }
                  {
                    name = "nongnu";
                    type = "elpa";
                    path = inputs.nongnu-elpa.outPath + "/elpa-packages";
                  }
                ];

              };
              initFiles = mkOption {
                type = with types; list;
                default = [ ];
                description = "List of init files to be read by the initReader, need not actually be a file. ";
              };
              initParser = mkOption {
                type = with types; functionTo attrs;
                default = inputs.twist.lib.parseUsePackages { };
                example = "inputs.twist.lib.parseSetup { inherit lib; } { };";
                description = "The function which will parse initFiles to find elispPackages and systemPackages that need to be installed.";
              };
              initReader = mkOption {
                type = with types; functionTo attrs;
                default = file: config.initParser (builtins.readFile file);
                description = "The function that will be called on each initFile to read and extract it's dependencies.";
              };
              extraPackages = mkOption {
                type = with types; listOf str;
                default =
                  if builtins.compareVersions config.emacsPackage.version "29" > 0 then [ ] else [ "use-package" ];
                example = [ "setup" ];
                description = "Additional elispPackages which should be installed, useful for setting up requirements of the initParser";
              };
              localPackages = mkOption {
                type = with types; listOf str;
                default = [ ];
                description = ''
                  List of package names that are supposed to be reside in the same repository.
                  These packages won't be declared in the generated flake.nix to not produce
                  meaningless diffs in flake.lock.
                '';
              };
              postCommandOnGeneratingLockDir = mkOption {
                type = with types; nullOr str;
                default = null;
                example = "nix flake update <input name>";
                description = ''
                  Commands to run after running generateLockDir. The command is run at the
                  root of the Git repository containing the lock directory. For example, if
                  you have added the lock directory as a subflake, you can run  (since Nix 2.19) to update the flake input.
                '';
              };
              initialLibraries = mkOption {
                default = null;
                type = with types; nullOr listOf str;
                description = "User-provided list of Emacs built-in libraries";
              };
              addSystemPackages = mkOption {
                type = with types; bool;
                default = true;
                example = false;
                description = "Whether to enable installing (non-elisp) packages on the system.";
              };
              inputOverrides = mkOption {
                type = with types; attrs;
                default = { };
                description = "An attrset of overrides for elisp packages.";
              };
              nativeCompileAheadDefault = mkOption {
                type = with types; bool;
                description = ''
                  Whether to enable native compliation for elisp packages by
                  default. You may choose to specify individual packages with
                  which to skip compilation using the nativeCompileAhead elisp package
                  input (or explicitly compile if this option is false).

                  Native comp will only happen on emacs versions that support it.
                '';
                default = true;
              };
              wantExtraOutputs = mkOption {
                type = with types; bool;
                # WARN: This option implies that you may specify outputs in
                # extraOutputsToInstall without them being installed when this
                # option is false. This doesn't seem to be the case and needs to
                # be fixed.
                description = "Whether to install the additional outputs, specified in extraOutputsToInstall";
                default = true;
                example = false;
              };
              extraOutputsToInstall = mkOption {
                type = with types; listOf str;
                description = "The list of extra outputs which should be installed (if available) for each elisp package";
                example = [ "info" ];
                default = if config.wantExtraOutputs then [ "info" ] else [ ];
              };
              persistMetadata = mkOption {
                # WARN: While I default this to false in keeping with upstream I
                # actually don't see a reason not to have this as true.
                # NEED TO INVESTIGATE how bad Import From Derivation actually is.
                type = with types; bool;
                description = ''
                  Whether to persist package metadata in the lock directory. This is needed to
                  avoid IFD in certain situations.
                '';
                default = false;
              };
              defaultMainIsAscii = mkOption {
                # WARN: While I default this to false in keeping with upstream I
                # actually don't know if I need this to be false. NEEDS TESTING
                # NEED TO INVESTIGATE how bad Import From Derivation actually is.
                type = with types; bool;
                description = ''
                  Assume the main files of all packages contain only ASCII characters. This is
                  a requirement for avoiding IFD, but some libraries actually contain
                  non-ASCII characters, which cannot be parsed with `builtins.readFile`
                  function of Nix.
                '';
                default = false;
              };
              # Export a manifest file of of the package set from the wrapper
              # (experimental). Needed if you use the hot-reloading feature of twist.el.
              exportManifest = mkOption {
                type = with types; bool;
                # TODO: Actually test out the hot reloading feature, I haven't
                # used this at all and I'd like to see if it could be
                # convienient.  I could see ways that by switching the manifest
                # file in something like a .dir-locals.el we might be able to do
                # some really neat things.
                description = ''
                  Export a manifest file of of the package set from the wrapper
                  (experimental). Needed if you use the hot-reloading feature of
                  twist.el.
                '';
                default = false;
              };
              configurationRevision = mkOption {
                type = with types; nullOr str;
                description = "Configuration revision string to place in the emacs wrapper site-start.el and manifest file if exported.";
                default = null;
              };
              extraSiteStartElisp = mkOption {
                type = with types; str;
                description = "Extra configuration to place in the .";
                default = "Extra configuration to place in the site-start.el of the wrapper";
              };
            };
          };
      };
      aspect = den.lib.parametric.fixedTo ctx {
        includes = [
          emacsModule
          emacsAspect
        ];
      };
      module = den.lib.aspects.resolve "emacs" aspect;
    in
    module;
}
