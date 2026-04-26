{
  inputs,
  lib,
  den,
  emacs,
  self,
  ...
}:
let
  emacsConfigsOption = lib.mkOption {
    description = "den emacs configuration definition";
    default = { };
    defaultText = lib.literalExpression "{ }";
    type = lib.types.attrsOf emacsSystemType;
  };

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
        imports = [ den.schema.emacs ];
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
          instantiate = lib.mkOption {
            description = ''
              Function used to instantiate the Emacs configuration.

              Depends on class, defaults to:
              `emacs`: inputs.twist.lib.makeEnv

              Set explicitly if you need:
                - a custom input name, eg, nixos-unstable.
                - adding specialArgs when absolutely required.
            '';
            example = lib.literalExpression "flake.lib.makeEnv";
            type = lib.types.raw;
            default =
              {
                emacs =
                  module:
                  let
                    emacsConfig =
                      (lib.evalModules {
                        modules = [
                          module
                          { config._module.args.pkgs = config.pkgs; }
                        ];
                      }).config;
                  in
                  (inputs.twist.lib.makeEnv emacsConfig.environmentArgs).overrideScope (
                    final: prev: {
                      elispPackages = prev.elispPackages.overrideScope emacsConfig.packageOverrides;
                    }
                  );
              }
              .${config.class};
          };
          intoAttr = lib.mkOption {
            description = ''
              Flake attr where to add the named result of this configuration.
              flake.<intoAttr>.<name>

              Depending on class, defaults to:
              `emacs`: emacsConfigurations
            '';
            example = lib.literalExpression ''[  "emacsConfigs" name ]'';
            type = lib.types.listOf lib.types.str;
            defaultText = lib.literalExpression ''[  "emacsConfigurations" name ]'';
            default =
              {
                emacs = [
                  "emacsConfigurations"
                  config.name
                ];
              }
              .${config.class};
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

  emacsFwd =
    { emacs }:
    den.provides.forward {
      each = lib.optional (emacs.intoAttr != [ ]) true;
      fromClass = _: emacs.class;
      intoClass = _: "flake";
      intoPath = _: [ "flake" ];
      fromAspect = _: den.ctx.emacs { inherit emacs; };
      mapModule = _: module: (lib.setAttrByPath emacs.intoAttr (emacs.instantiate module));
    };
in
{

  options.den.emacs = emacsConfigsOption;
  config = {
    den.schema.emacs = {
      imports = [ den.schema.conf ];
    };
    den.ctx = {
      emacs = {
        into.default = lib.singleton;
        provides.emacs = { emacs }: den.lib.parametric.fixedTo { inherit emacs; } emacs.aspect;
        includes = [ den.lib.twist.aspect ];
      };
      flake-system = {
        into.emacs =
          {
            system,
          }:
          map (emacs: { inherit emacs; }) (builtins.attrValues den.emacs.${system} or { });
        provides.emacs = _: emacsFwd;
      };
    };
  };
}
