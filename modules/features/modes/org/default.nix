# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{ __findFile, ... }: {
  features.modes.org = {
    localRegistry = {
      org-pandoc-import = "(org-pandoc-import :fetcher github :repo \"tecosaur/org-pandoc-import\")";
      org-modern-indent = "(org-modern-indent :fetcher github :repo \"jdtsmith/org-modern-indent\")";
      consult-org-clock = "(consult-org-clock :fetcher github :repo \"overideal/consult-org-clock\")";
      org-ql = " (org-ql :fetcher github :repo \"alphapapa/org-ql\" :files (:defaults (:exclude \"helm-org-ql.el\")))";
    };

    inputOverrides.org = _: _: {
      origin = {
        # git.savannah.org is unstable
        type = "github";
        owner = "elpa-mirrors";
        repo = "org-mode";
        ref = "bugfix";
      };
    };

    # packagesFromTarball = [
    #   # "denote"
    #   # "denote-journal"
    #   # "denote-org"
    #   # "consult-denote"
    #   "org-modern"
    #   "org-transclusion"
    # ];

    READMEs = [
      ./README.org
    ];
  };
}
