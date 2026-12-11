# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

_: {
  features.ui.consult.omni = {
    READMEs = [
      ./README.org
    ];

    localRegistry = {
      # TODO: Make the exclude(s) below dymnamic on the aspects included in the configuration
      consult-omni = "(consult-omni :fetcher github :repo \"armindarvish/consult-omni\" :files (:defaults \"sources/*.el\" (:exclude \"sources/consult-omni-notmuch.el\")))";
    };

    packageOverrides = { pkgs, ... }: [
      (_: final: prev: {
        consult-omni = prev.consult-omni.overrideAttrs (o: {
          src = pkgs.fetchFromGitHub {
            owner = "carsonhenrich";
            repo = "consult-omni";
            rev = "90b92e732c0abc32cdc41a24d4fc511b60c9bb54";
            sha256 = "sha256-uCiponj7H2UzHISPcMyCao/Ii5rTvGXYasKskShXsXw=";
          };
          buildInputs =
            o.buildInputs
            ++ (with final; [
              embark-consult
              consult-mu
              browser-hist
              elfeed
              consult-gh
              mu4e
              yaml
              gptel
              markdown-mode
              ox-gfm
              embark
              s
            ]);
        });
      })
    ];
  };
}
