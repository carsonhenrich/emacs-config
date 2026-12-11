# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

_: {
  features.modes.nix = {
    localRegistry = {
      magit-nix3 = "(magit-nix3 :fetcher github :repo \"emacs-twist/nix3.el\" :files (\"extra/magit-nix3.el\"))";
      nix3 = "(nix3 :fetcher github :repo \"emacs-twist/nix3.el\")";
    };
    READMEs = [
      ./README.org
    ];
  };
}
