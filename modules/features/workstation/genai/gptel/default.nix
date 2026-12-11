# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

_: {
  features.workstation.genai.gptel = {
    localRegistry = {
      gptel = "(gptel :fetcher github :repo \"karthink/gptel\")";
      "fabric-gpt.el" = "(fabric-gpt.el :fetcher github :repo \"rajp152k/fabric-gpt.el\")";
    };
    READMEs = [
      ./README.org
    ];
  };
}
