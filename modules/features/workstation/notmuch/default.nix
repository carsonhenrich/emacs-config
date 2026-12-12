# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  __findFile,
  inputs,
  den,
  features,
  lib,
  ...
}:
{
  features.workstation.notmuch = {
    READMEs =
      { emacsConfig, ... }:
      [
        ./README.org
      ]
      ++ lib.optionals (emacsConfig.hasAspect.forClass "emacsTwist" features.ui.consult) [
        ./consult-notmuch.org
      ];
    # MELPA's recipe fetches from git.notmuchmail.org, which refuses to serve
    # commits by hash once master has moved past them, so locked revs become
    # unfetchable. Use the GitHub mirror instead.
    localRegistry = {
      notmuch = "(notmuch :fetcher github :repo \"notmuch/notmuch\" :files (\"emacs/*.el\" \"emacs/*.svg\"))";
    };
  };
}
