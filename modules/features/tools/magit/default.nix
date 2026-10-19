{
  __findFile,
  features,
  lib,
  ...
}:
{
  features.tools.provides.magit = {
    READMEs =
      { emacsConfig, ... }:
      [
        ./README.org
      ]
      ++ lib.optionals (emacsConfig.hasAspect.forClass "emacsTwist" features.ui.consult) [
        ./consult-gh.org
      ];
    localRegistry = {
      magit-difftastic = "(magit-difftastic :fetcher github :repo \"rschmukler/magit-difftastic\")";
    };
    packageOverrides =
      { pkgs, emacsConfig, ... }:
      [
        (
          overrideFromNixpkgs: final: prev:
          {
            magit-delta = prev.magit-delta.overrideAttrs (o: {
              buildInputs =
                o.buildInputs
                ++ (with final; [
                  dash
                ]);
            });
            forge = prev.forge.overrideAttrs (o: {
              buildInputs = o.buildInputs ++ (with pkgs; [ git ]);
            });

          }
          // lib.optionalAttrs (emacsConfig.hasAspect.forClass "emacsTwist" features.ui.consult) {
            consult-gh-forge = prev.consult-gh-forge.overrideAttrs (o: {
              nativeBuildInputs = with pkgs; [
                git
              ];
            });
          }
        )
      ];
  };
}
