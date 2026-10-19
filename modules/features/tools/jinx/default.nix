# SPDX-FileCopyrightText: 2026 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later
_: {
  features.tools.provides.jinx = {
    # packagesFromTarball = [
    #   "jinx"
    # ];

    packageOverrides = { pkgs, ... }: [
      (overrideFromNixpkgs: final: prev: {
        jinx = prev.jinx.overrideAttrs (
          o:
          let
            libExt = pkgs.stdenv.hostPlatform.extensions.sharedLibrary;
          in
          {
            nativeBuildInputs = (o.nativeBuildInputs or [ ]) ++ [
              pkgs.pkg-config
            ];

            buildInputs = (o.buildInputs or [ ]) ++ [ pkgs.enchant_2 ];

            postBuild = ''
              NIX_CFLAGS_COMPILE="$($PKG_CONFIG --cflags enchant-2) $NIX_CFLAGS_COMPILE"
              $CC -shared -o jinx-mod${libExt} jinx-mod.c -lenchant-2
            '';

            postInstall =
              (o.postInstall or "")
              + "\n"
              + ''
                outd=$(echo $out/share/emacs/site-lisp/)
                install -m444 --target-directory=$outd jinx-mod${libExt}
                rm $outd/jinx-mod.c $outd/emacs-module.h
              '';
          }
        );
      })
    ];

    READMEs = [
      ./README.org
    ];
  };
}
