# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{ __findFile, ... }:
{
  features.tools.tempel = {
    localRegistry = {
      eglot-tempel = "(eglot-tempel :fetcher github :repo \"fejfighter/eglot-tempel\")";
    };

    # packagesFromTarball = [
    #   "tempel"
    # ];

    READMEs = { emacsConfig, ... }: [
      ./README.org
    ];
  };
}
