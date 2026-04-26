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
    path = ./_recipes;
  }
  # {
  #   name = "melpa-mirror";
  #   type = "elpa";
  #   path = inputs.elpa-mirrors.outPath + "/melpa/elpa-packages.eld";
  #   core-src = emacsPackage.src;
  #   exclude = getFromArchive;
  # }
  # {
  #   name = "nongnu-mirror";
  #   type = "elpa";
  #   path = inputs.elpa-mirrors.outPath + "/nongnu/elpa-packages.eld";
  #   core-src = emacsPackage.src;
  #   exclude = getFromArchive;

  # }
  # {
  #   name = "gnu-mirror";
  #   type = "elpa";
  #   path = inputs.gnu-elpa.outPath + "/gnu/elpa-packages.eld";
  #   core-src = emacsPackage.src;
  #   exclude = getFromArchive;
  # }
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
    name = "epkgs";
    type = "gitmodules";
    path = inputs.epkgs.outPath + "/.gitmodules";
    exclude = getFromArchive;
  }
  # {
  #   name = "melpa-archive-mirror";
  #   type = "archive-contents";
  #   path = "${inputs.elpa-mirrors.outPath}/melpa/archive-contents";
  #   base-url = "file:${inputs.elpa-mirrors.outPath}/melpa/";
  # }
  # {
  #   name = "gnu-archive-mirror";
  #   type = "archive-contents";
  #   path = "${inputs.elpa-mirrors.outPath}/gnu/archive-contents";
  #   base-url = "file:${inputs.elpa-mirrors.outPath}/gnu/";
  # }
  # {
  #   name = "nongnu-archive-mirror";
  #   type = "archive-contents";
  #   path = "${inputs.elpa-mirrors.outPath}/gnu/archive-contents";
  #   base-url = "file:${inputs.elpa-mirrors.outPath}/nongnu/";
  # }
  # I prefer not to use these inputs as there is no real way to lock them, even
  # with a locked archive-contents you'll still need the actual files
  {
    name = "nongnu-archive";
    type = "archive";
    url = "https://elpa.nongnu.org/nongnu/";
  }
  {
    name = "gnu-archive";
    type = "archive";
    url = "https://elpa.gnu.org/packages/";
  }
]
