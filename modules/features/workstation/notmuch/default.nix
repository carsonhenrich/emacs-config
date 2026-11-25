{
  __findFile,
  inputs,
  den,
  features,
  lib,
  ...
}:
{
  features.workstation.notmuch = {
    READMEs =
      { emacsConfig, ... }:
      [
        ./README.org
      ]
      ++ lib.optionals (emacsConfig.hasAspect.forClass "emacsTwist" features.ui.consult) [
        ./consult-notmuch.org
      ];
  };
}
