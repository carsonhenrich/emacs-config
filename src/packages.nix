# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later
# TODO Credit to cmacrae
{ root, pkgs, ... }:
with root.lib; rec {
  emacs = pkgs.emacs-git-pgtk;

  initEl-base = filterReadme "init.el" [
    archiveFilter
    earlyFilter
    (featureFilter [ ])
  ];

  earlyInitEl-base = filterReadme "early-init.el" [
    earlySelector
    archiveFilter
    (featureFilter [ ])
  ];

  emacs-env-base = makeConfig {
    inherit pkgs;
  };

  initEl-all-features = filterReadme "init.el" [
    archiveFilter
    earlyFilter
  ];

  earlyInitEl-all-features = filterReadme "early-init.el" [
    earlySelector
    archiveFilter
  ];

  emacs-env-all-features = makeConfig {
    inherit pkgs;
    initFiles = [ initEl-all-features ];
  };
}
