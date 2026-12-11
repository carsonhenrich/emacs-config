# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{ __findFile, ... }: {
  features.modes.data = {
    localRegistry = {
      consult-jq = "(consult-jq :fetcher github :repo \"bigbuger/consult-jq\")";
      rainbow-csv = "(rainbow-csv :fetcher github :repo \"emacs-vs/rainbow-csv\")";
    };

    READMEs = [
      ./README.org
    ];
  };
}
