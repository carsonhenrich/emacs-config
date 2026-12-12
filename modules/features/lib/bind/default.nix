# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

{ inputs, lib, ... }: {
  features.lib.bind = {
    localRegistry = {
      bind = "(bind :fetcher github :repo \"repelliuss/bind\")";
      bind-setup = "(bind-setup :fetcher github :repo \"repelliuss/bind\" :files (\"extensions/bind-setup.el\"))";
    };
    READMEs = [
      ./README.org
    ];
  };
}
