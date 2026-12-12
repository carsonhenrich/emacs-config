# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  __findFile,
  inputs,
  lib,
  ...
}:
{
  features.lib.setup = {
    includes = [
      <features/lib/general-minimal>
      <features/lib/once>
      <features/lib/bind>
    ];
    READMEs = [
      ./README.org
    ];

    emacsTwist.environmentArgs = {
      extraPackages = [ "setup" ];
      initParser = inputs.twist.lib.parseSetup { inherit lib; } { };
    };
  };
}
