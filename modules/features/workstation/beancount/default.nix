# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{ __findFile, inputs, ... }: {
  features.workstation.beancount = {
    localRegistry = {
      beancount = "(beancount :fetcher github :repo \"beancount/beancount-mode\")";
    };
    READMEs = [
      ./README.org
    ];
  };
}
