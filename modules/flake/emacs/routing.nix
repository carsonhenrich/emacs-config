{
  lib,
  den,
  inputs,
  ...
}:
{
  den = {
    classes.emacs = { };
    policies = {
      emacs-output-to-flake =
        { emacs-output, ... }:
        lib.singleton {
          inherit (emacs-output.config) name;
          value = emacs-output.config;
        };

      emacsConfiguration-to-output =
        { emacsConfiguration, ... }:
        let
          # Resolve the emacs class module for this configuration
          emacsModule = den.lib.aspects.resolve "emacs" emacsConfiguration.resolved;

          # Function to create the actual emacs configuration
          buildEmacsConfig =
            {
              name,
              module,
              system,
            }:
            let
              evaled =
                (lib.evalModules {
                  modules = [
                    module
                  ];
                }).config;
              evaledAndOverriden = (inputs.twist.lib.makeEnv evaled.environmentArgs).overrideScope (
                final: prev: {
                  elispPackages = prev.elispPackages.overrideScope evaled.packageOverrides;
                }
              );
            in
            {
              inherit name system;
              config = evaledAndOverriden;
            };
        in
        den.lib.policy.resolve.to "emacs-output" buildEmacsConfig {
          inherit (emacsConfiguration) name system;
          module = emacsModule;
        };

      flake-to-emacs-configurations =
        { flake, ... }:
        lib.mapAttrsToList (
          name: config:
          den.lib.policy.resolve.to "emacsConfiguration" {
            inherit name;
            inherit (config) system classes;
          }
        ) den.emacsConfigurations;

      emacs-to-flake-parts = _: [
        (den.lib.policy.route {
          fromClass = "emacs";
          intoClass = "flake-parts";
          path = [ "emacsConfigurations" ];
        })
      ];
    };

    schema = {
      emacsConfiguration = {
        imports = [ den.schema.conf ];
        includes = [
          den.lib.twist.aspect
          den.policies.emacs-to-flake-parts
          den.policies.emacsConfiguration-to-output
        ];
      };
      flake = {
        includes = [
          den.policies.emacs-output-to-flake
          den.policies.flake-to-emacs-configurations
        ];
      };
    };
  };
}
