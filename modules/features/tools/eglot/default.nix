{
  __findFile,
  features,
  lib,
  ...
}:
{
  features.tools.provides.eglot = {
    READMEs =
      { emacsConfig, ... }:
      [
        ./README.org
      ]
      ++ lib.optionals (emacsConfig.hasAspect.forClass "emacsTwist" features.ui.consult) [
        ./consult-eglot.org
      ];
  };
}
