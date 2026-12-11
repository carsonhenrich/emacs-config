# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{ __findFile, inputs, ... }: {
  features.workstation.emms = {

    packageOverrides = _: [
      (overrideFromNixpkgs: final: prev: {
        emms = overrideFromNixpkgs "emms" {
          inherit (prev.emms) src;
        };
      })
    ];

    inputOverrides = {
      emms = _: _: {
        origin = {
          # git.savannah.org is unstable
          type = "github";
          owner = "emacsmirror";
          repo = "emms";
          ref = "master";
        };
      };
    };
    READMEs = [
      ./README.org
    ];
  };
}
