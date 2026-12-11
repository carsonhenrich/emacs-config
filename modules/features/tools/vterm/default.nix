# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later

_: {
  features.tools.vterm = {
    packageOverrides = { pkgs, ... }: [
      (overrideFromNixpkgs: final: prev: {
        vterm = prev.vterm.overrideAttrs (o: {
          nativeBuildInputs = with pkgs; [
            cmake
            gcc
          ];
          buildInputs = o.buildInputs ++ (with pkgs; [ libvterm-neovim ]);
          cmakeFlags = [ "-DEMACS_SOURCE=${pkgs.emacs.src}" ];
          preBuild = ''
            mkdir -p build
            cd build
            cmake ..
            make
            install -m444 -t . ../*.so
            install -m600 -t . ../*.el
            cp -r -t . ../etc
            rm -rf {CMake*,build,*.c,*.h,Makefile,*.cmake}
          '';
        });
      })
    ];

    READMEs = [
      ./README.org
    ];

  };
}
