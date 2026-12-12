# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{ __findFile, ... }: {
  features.twist = {
    includes = [
      <features/twist/emacsConfigOptions>
      <features/twist/makeApps>
      <features/twist/runWithTempDir>
      <features/twist/quirk_READMEs>
      <features/twist/quirk_inputOverrides>
      <features/twist/quirk_packageOverrides>
      <features/twist/quirk_registries>
    ];
  };
}
