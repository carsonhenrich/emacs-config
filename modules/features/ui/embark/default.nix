# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  features.ui.embark = {
    localRegistry = {
      embark-consult = "(embark-consult :fetcher github :repo \"oantolin/embark\" :files (\"embark.el\" \"embark-consult.el\"))";
    };
    READMEs = [
      ./README.org
    ];
  };
}
