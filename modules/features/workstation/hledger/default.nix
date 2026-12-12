# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

_: {
  features.workstation.hleger = {
    READMEs = [
      ./README.org
    ];
    emacsTwist.nixpkgsOverlays = [
      (_: final: prev: {
        hledger-lsp =
          let
            pname = "hledger-lsp";
            version = "0.2.4";
            owner = "juev";
            repo = "hledger-lsp";
          in
          final.buildGoModule {
            inherit pname version;
            src = final.fetchFromGitHub {
              inherit owner repo;
              rev = "v${version}";
              sha256 = "sha256-PZSP9bLcOIHgsBo3wnh5k4Irx2YOxDfrO/UVJ/nzagw=";
            };
            vendorHash = "sha256-Oo/8LCX6svcH/0vCowzOiAhlif9LJfNrU3OgNiZDupo=";
            meta = with final.lib; {
              homepage = "https://github.com/${owner}/${repo}";
              description = "Language Server Protocol (LSP) implementation for hledger journal files";
              mainProgram = "hledger-lsp";
              license = licenses.mit;
            };
          };
      })
    ];
  };
}
