{
  lib,
  den,
  ...
}:
let
  inherit (den.lib.policy) resolve;
in
{
  den.policies = {
    system-to-emacs-outputs =
      { system, ... }:
      let
        emacsConfigs = den.emacsConfigurations.${system} or { };
      in
      lib.concatMap (
        emacsConfig:
        lib.optionals (emacsConfig.intoAttr != [ ]) [
          (resolve.to "emacsConfig" { inherit emacsConfig; })
          (den.lib.policy.instantiate emacsConfig)
        ]
      ) (builtins.attrValues emacsConfigs);
  };

  den.schema.flake-system.includes = [
    den.policies.system-to-emacs-outputs
  ];

}
