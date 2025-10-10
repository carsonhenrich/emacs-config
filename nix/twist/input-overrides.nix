# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later
{ pkgs, ... }:
{
  # emms = _: _: {
  #   origin = {
  #     # git.savannah.org is unstable
  #     type = "github";
  #     owner = "emacsmirror";
  #     repo = "emms";
  #     ref = "master";
  #   };
  # };
  org = _: _: {
    origin = {
      # git.savannah.org is unstable
      type = "github";
      owner = "elpa-mirrors";
      repo = "org-mode";
      ref = "bugfix";
    };
  };
  mu4e = _: _: {
    src = pkgs.mu.mu4e;
  };

  persist = _: prev: {
    files = builtins.removeAttrs prev.files [ "persist.texi" ];
  };
}
