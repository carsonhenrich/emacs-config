{
  __findFile,
  inputs,
  den,
  features,
  lib,
  ...
}:
{
  features.tools.provides.eglot = {
    localRegistry = {
      eglot-tempel = "(eglot-tempel :fetcher github :repo \"fejfighter/eglot-tempel\")";
    };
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
