{
  inputs,
  lib,
  den,
  self,
  emacsConfigs,
  __findFile,
  ...
}:
let
  inherit (import "${inputs.den}/nix/lib/entities/_types.nix" { inherit lib den; })
    strOpt
    lookupAspect
    mainModuleOption
    resolveResultOption
    pathSetByScopeOption
    resolvedCtxModule
    ;

  schemaLib = den.lib.schema;
  innerType = lib.types.attrsOf emacsSystemType;

  emacsConfigsOption = lib.mkOption {
    description = "den emacs configuration definition";
    default = { };
    defaultText = lib.literalExpression "{ }";
    type = innerType;
  };

  emacsSystemType = lib.types.submodule (
    { name, ... }:
    {
      freeformType = lib.types.attrsOf (emacsType name);
    }
  );

  # WARN: emacsConfig.pkgs removed so that nixpkgs.hostPlatform and the other
  # nixpkgs options can be used, pretty sure this won't work since emacs-twist
  # doesn't define a nixpkgs option.
  emacsType =
    system:
    schemaLib.mkInstanceType den.schema.emacsConfig {
      strict = false;
      extraModules = [
        (resolvedCtxModule "emacsConfig")
        ({ name, config, ... }: {
          options = {
            configName = strOpt "emacsConfig name" config.name;
            description = strOpt "emacsConfig description" "${config.class}.${config.name}@${config.system}";
            system = strOpt "platform system" system;
            class = strOpt "emacsConfig class" "emacsTwist";
            aspect = lib.mkOption {
              description = "Aspect that configures this emacsConfig.";
              type = lib.types.raw; # no merging
              defaultText = "den.aspects.<name>";
              default = lookupAspect den config;
            };
            pkgs = lib.mkOption {
              description = ''
                nixpkgs instance used to build the emacs configuration.
              '';
              example = lib.literalExpression "inputs.nixpkgs.legacyPackages.\${emacs.system}";
              type = lib.types.raw;
              defaultText = lib.literalExpression "inputs.nixpkgs.legacyPackages.\${emacs.system}";
              default = inputs.nixpkgs.legacyPackages.${config.system};
            };

            instantiate = lib.mkOption {
              description = ''
                Function used to instantiate the Emacs configuration.

                Depends on class, defaults to:
                `emacsTwist`: inputs.twist.lib.makeEnv

                Set explicitly if you need:
                  - a custom input name, eg, nixos-unstable.
                  - adding specialArgs when absolutely required.
              '';
              example = lib.literalExpression "flake.lib.makeEnv";
              type = lib.types.raw;
              default =
                {
                  emacsTwist =
                    { modules, ... }:
                    let
                      evaled =
                        (lib.evalModules {
                          modules = [
                            { _module.args.pkgs = config.pkgs; }
                          ]
                          ++ modules;
                        }).config;
                      twistConfig = inputs.twist.lib.makeEnv evaled.environmentArgs;
                    in
                    if (evaled.packageOverrides != null) then
                      twistConfig.overrideScope (
                        final: prev: {
                          elispPackages = prev.elispPackages.overrideScope evaled.packageOverrides;
                        }
                      )
                    else
                      break twistConfig;
                }
                .${config.class};
            };
            intoAttr = lib.mkOption {
              description = ''
                Flake attr where to add the named result of this configuration.
                flake.<intoAttr>.<name>

                Depending on class, defaults to:
                `emacsTwist`: emacsTwistConfigurations
              '';
              example = lib.literalExpression ''[  "emacsConfigurations" name ]'';
              type = lib.types.listOf lib.types.str;
              default =
                {
                  emacsTwist = [
                    "emacsTwistConfigurations"
                    name
                  ];
                }
                .${config.class};
            };
            mainModule = mainModuleOption den config;
            __resolveResult = resolveResultOption den config;
            __pathSetByScope = pathSetByScopeOption den "emacsConfig" config;
          };

        })
      ];
    };
in
{
  # TODO: Convert this file to the policy API.
  # Based on: [[https://den.denful.dev/reference/policies/#flake-output-traversal-flakenix][den.policies | den]], I think the method will look like: flake-system -route-> emacs -instantiate-> emacsConfig
  options.den.emacsConfigurations = emacsConfigsOption;

  config = {
    den.classes.emacsTwist = { };
    den.schema = {
      emacsConfig = {
        imports = [ den.schema.conf ];
        includes = [
          den.aspects.emacsConfigOptions
        ];
      };
    };
  };
}
