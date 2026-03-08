# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later
{ pkgs, ... }:
final: prev:
let
  # HACK Listen I don't love this way of doing it either but it works
  overlaidFromNixpkgs =
    pkgName:
    extraOverrides:
    pkgs.emacsPackages.${pkgName}.overrideAttrs (o: extraOverrides // {
      postInstall = (o.postInstall or "") + "\n" + ''
        mv $out/share/emacs/site-lisp/elpa/${o.pname}-${o.version}/* "$out/share/emacs/site-lisp/"
        rmdir -p --ignore-fail-on-non-empty "$out/share/emacs/site-lisp/elpa/${o.pname}-${o.version}/"
      '';
    });
in
{

  emms = overlaidFromNixpkgs "emms" {
    inherit (prev.emms) src;
  };
  auctex = overlaidFromNixpkgs "auctex" { };

  forge = prev.forge.overrideAttrs (o: {
    buildInputs = o.buildInputs ++ (with pkgs; [ git ]);
  });

  mathjax = prev.mathjax.overrideAttrs (o: {
    buildInputs = o.buildInputs ++ (with pkgs; [ nodejs_23 ]);
  });

  whisper-live = prev.whisper-live.overrideAttrs (o: {
    buildInputs = o.buildInputs ++ (with final; [ request ]);
  });

  treemacs = prev.treemacs.overrideAttrs (o: {
    buildInputs = o.buildInputs ++ (with pkgs; [
      git
      python3
    ]);
  });


  jinx = prev.jinx.overrideAttrs (o:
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

      postInstall = (o.postInstall or "") + "\n" + ''
        outd=$(echo $out/share/emacs/site-lisp/)
        install -m444 --target-directory=$outd jinx-mod${libExt}
        rm $outd/jinx-mod.c $outd/emacs-module.h
      '';
    }
  );

  # consult-gh = prev.consult-gh.overrideAttrs (o: {
  #   buildInputs = o.buildInputs ++ (with final; [
  #     llama
  #     embark-consult
  #     nerd-icons
  #     cond-let
  #     forge
  #     pr-review
  #     magit
  #     magit-section
  #     with-editor
  #     closql
  #     emacsql
  #     yaml
  #     ghub
  #     treepy
  #     embark
  #     transient
  #   ]);
  #   nativeBuildInputs = with pkgs; [
  #     git
  #     gh
  #   ];
  # });

  consult-gh-forge = prev.consult-gh-forge.overrideAttrs (o: {
    nativeBuildInputs = with pkgs; [
      git
    ];
  });


  vterm = prev.vterm.overrideAttrs (o: {
    nativeBuildInputs = with pkgs; [
      cmake
      gcc
    ];
    buildInputs = o.buildInputs ++ (with pkgs;
      [ libvterm-neovim ]);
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

  magit-delta = prev.magit-delta.overrideAttrs (o: {
    buildInputs = o.buildInputs ++ (with final; [
      dash
    ]);
  });


  # === === === Requires Mu4e === === === 
  mu4e-query-fragments = prev.mu4e-query-fragments.overrideAttrs (o: {
    buildInputs = o.buildInputs ++ (with final; [ mu4e ]);
  });

  mu4e-jump-to-list = prev.mu4e-jump-to-list.overrideAttrs (o: {
    buildInputs = o.buildInputs ++ (with final; [ mu4e ]);
  });

  mu4e-overview = prev.mu4e-overview.overrideAttrs (o: {
    buildInputs = o.buildInputs ++ (with final; [ mu4e ]);
  });

  consult-mu = prev.consult-mu.overrideAttrs (o: {
    buildInputs = o.buildInputs ++ (with final; [
      mu4e
      embark
    ]);
  });

  consult-omni = prev.consult-omni.overrideAttrs (o: {
    src = pkgs.fetchFromGitHub {
      owner = "carsonhenrich";
      repo = "consult-omni";
      rev = "90b92e732c0abc32cdc41a24d4fc511b60c9bb54";
      sha256 = "sha256-uCiponj7H2UzHISPcMyCao/Ii5rTvGXYasKskShXsXw=";
    };
    buildInputs = o.buildInputs ++ (with final; [
      embark-consult
      consult-mu
      browser-hist
      elfeed
      consult-gh
      mu4e
      yaml
      gptel
      markdown-mode
      ox-gfm
      embark
      s
    ]);
  });

}

