{
  inputs,
  lib,
  den,
  emacs,
  self,
  ...
}:
let
  emacsSystemType = lib.types.submodule (
    { name, ... }:
    {
      freeformType = lib.types.attrsOf (emacsType name);
    }
  );

  emacsType =
    system:
    lib.types.submodule (
      {
        name,
        config,
        ...
      }:
      {
        freeformType = lib.types.attrsOf lib.types.anything;
        imports = [ den.schema.emacsConfiguration ];
        config._module.args.emacs = config;
        options = {
          name = strOpt "emacs configuration name" name;
          system = strOpt "platform system" system;
          env = lib.mkOption {
            readOnly = true;
            visible = true;
            type = with lib.types; nullOr package;
            default = self.emacsConfigurations.${config.name} or null;
            description = "The final evaluated configuration";
          };
          description = strOpt "emacs config description" "${config.class}.${config.name}@${config.system}";
          pkgs = lib.mkOption {
            description = ''
              nixpkgs instance used to build the emacs configuration.
            '';
            example = lib.literalExpression "inputs.nixpkgs.legacyPackages.\${emacs.system}";
            type = lib.types.raw;
            defaultText = lib.literalExpression "inputs.nixpkgs.legacyPackages.\${emacs.system}";
            default = inputs.nixpkgs.legacyPackages.${config.system};
          };
          class = lib.mkOption {
            description = ''
              Emacs Configuration Class.

              Set manually only if you have defined an alternative class for
              emacs configuration.
            '';
            type = lib.types.str;
            default = "emacs";
          };
          aspect = lib.mkOption {
            description = "Aspect that configures this host.";
            type = lib.types.raw; # no merging
            defaultText = "flake.emacs.<name>";
            default = emacs.${config.name};
          };
          mainModule = lib.mkOption {
            internal = true;
            visible = false;
            readOnly = true;
            type = lib.types.deferredModule;
            defaultText = "den.lib.aspects.resolve config.class config.resolved";
            default = den.lib.aspects.resolve config.class config.resolved;
          };
        };
      }
    );

  strOpt =
    description: default:
    lib.mkOption {
      type = lib.types.str;
      inherit description default;
    };
in
{
  options.den.emacsConfigurations = lib.mkOption {
    description = "Emacs configuration declarations";
    default = { };
    type = lib.types.attrsOf emacsSystemType;
  };

  config = {
    den.classes.emacs = { };
    den.schema = {
      emacsConfiguration = {
        imports = [ den.schema.conf ];
        includes = [ den.lib.twist.aspect ];
      };
    };
  };
}
