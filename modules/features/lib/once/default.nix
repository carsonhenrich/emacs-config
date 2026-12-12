# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{ __findFile, ... }: {
  features.lib.once = {
    localRegistry = {
      once = "(once :fetcher github :repo \"emacs-magus/once\")";
      once-setup = "(once :fetcher github :repo \"emacs-magus/once\" :files (\"once-setup/*.el\"))";
    };
    READMEs = [
      ./README.org
    ];
  };
}
