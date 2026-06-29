# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
# SPDX-License-Identifier: AGPL-3.0-or-later
{ inputs, lib, ... }:
{
  den.quirks = {
    packageOverrides.description = "A set of functions keyed by package name for overridding the derivation of each elisp package";
  };

  features.twist.provides.packageOverrides =
    {
      emacsConfig,
      ...
    }:
    {
      emacsTwist =
        {
          config,
          pkgs,
          packageOverrides,
          ...
        }:
        let
          # HACK: Listen I don't love this way of doing it either but it works
          overrideFromNixpkgs =
            pkgName: extraOverrides:
            pkgs.emacsPackages.${pkgName}.overrideAttrs (
              o:
              extraOverrides
              // {
                postInstall =
                  (o.postInstall or "")
                  + "\n"
                  + ''
                    mv $out/share/emacs/site-lisp/elpa/${o.pname}-${o.version}/* "$out/share/emacs/site-lisp/"
                    rmdir -p --ignore-fail-on-non-empty "$out/share/emacs/site-lisp/elpa/${o.pname}-${o.version}/"
                  '';
              }
            );
        in
        {
          packageOverrides =
            with lib;
            composeManyExtensions (
              map (
                entry:
                entry {
                  inherit
                    config
                    pkgs
                    emacsConfig
                    overrideFromNixpkgs
                    ;
                }
              ) packageOverrides
            );
        };
    };
}
