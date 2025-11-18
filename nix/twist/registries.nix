#
# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
# SPDX-License-Identifier: AGPL-3.0-or-later
{ inputs, emacsPackage, ... }:
let
  # Get these from tarball for the info pages
  getFromArchive = [
    "async"
    "auctex"
    "cape"
    "consult"
    "consult-denote"
    "corfu"
    "denote"
    "denote-journal"
    "denote-org"
    "ement"
    "jinx"
    "marginalia"
    "org-modern"
    "org-transclusion"
    "persist"
    "plz"
    "tempel"
    "vertico"
  ];
in
[
  {
    name = "local";
    type = "melpa";
    path = ./recipes;
  }


  {
    name = "melpa";
    type = "melpa";
    path = inputs.melpa.outPath + "/recipes";
    exclude = getFromArchive;
  }

  {
    name = "gnu";
    type = "elpa";
    path = inputs.gnu-elpa.outPath + "/elpa-packages";
    core-src = emacsPackage.src;
    auto-sync-only = true;
    exclude = getFromArchive;
  }

  {
    name = "nongnu";
    type = "elpa";
    path = inputs.nongnu-elpa.outPath + "/elpa-packages";
    exclude = getFromArchive;
  }
  {
    name = "jcs-elpa";
    type = "melpa";
    path = inputs.jcs-elpa.outPath + "/recipes";
    exclude = getFromArchive;
  }

  {
    name = "gnu-archive";
    type = "archive-contents";
    path = inputs.gnu-elpa-archive;
    base-url = "https://elpa.gnu.org/packages/";
  }



  {
    name = "nongnu-archive";
    type = "archive-contents";
    path = inputs.nongnu-elpa-archive;
    base-url = "https://elpa.nongnu.org/nongnu/";
  }

]
