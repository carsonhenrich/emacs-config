# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{ __findFile, inputs, ... }: {
  features.lib.general-minimal = {
    READMEs = [
      ./README.org
    ];
  };
}
