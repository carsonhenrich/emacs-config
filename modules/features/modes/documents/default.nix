# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{ __findFile, inputs, ... }: {
  features.modes.documents = {
    packageOverrides = _: [
      (overrideFromNixpkgs: final: prev: {
        pdf-tools = overrideFromNixpkgs "pdf-tools" { };
        auctex = overrideFromNixpkgs "auctex" { };
      })
    ];

    # packagesFromTarball = [
    #   "auctex"
    # ];

    READMEs = [
      ./README.org
    ];
  };
}
