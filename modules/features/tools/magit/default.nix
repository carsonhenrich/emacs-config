# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  __findFile,
  features,
  lib,
  ...
}:
{
  features.tools.magit = {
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
