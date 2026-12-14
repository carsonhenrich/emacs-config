# SPDX-FileCopyrightText: 2025 Carson Henrich <carson03henrich@gmail.com>
#
# SPDX-License-Identifier: AGPL-3.0-or-later
{
  __findFile,
  inputs,
  emacsConfigs,
  ...
}:
let
  system = "x86_64-linux";
in
{
  flake-file.inputs = {
    # TODO: Move this input
    fetch-url.url = "github:carsonhenrich/fetch-url";
  };

  den.emacsConfigurations.${system}.default = {
    aspect = emacsConfigs.default;
  };

  emacsConfigs.default = {
    includes = [
      <features/lib/setup>
      <features/lib/tree-sitter-grammars>
      <features/base/keymaps>
      <features/base/directories>
      <features/base/utilities>
      <features/base/package>
      <features/base/files>
      <features/base/buffers>
      <features/base/persistence>
      <features/base/interface>
      <features/base/window>
      <ch/user-info>
      <ch/secrets>
      <features/modes/C>
      <features/modes/config>
      <features/modes/data>
      <features/modes/diagrams>
      <features/modes/documents>
      <features/modes/elisp>
      <features/modes/go>
      <features/modes/haskell>
      <features/modes/java>
      <features/modes/javascript>
      <features/modes/lua>
      <features/modes/markdown>
      <features/modes/nix>
      <features/modes/org>
      <features/modes/org/org-roam>
      <features/modes/python>
      <features/modes/rust>
      <features/modes/shell>
      <features/modes/sql>
      <features/modes/web>
      <features/startup>
      <features/tools/dirvish>
      <features/tools/eglot>
      <features/tools/eshell>
      <features/tools/magit>
      <features/tools/tempel>
      <features/tools/vterm>
      <features/tools/browse-url>
      <features/tools/calc>
      <features/tools/eww>
      <features/tools/flymake>
      <features/tools/jinx>
      <features/tools/dictionary>
      <features/tools/synosaurus>
      <features/tools/verb>
      <features/tools/envrc>
      <features/tools/gdb>
      <features/tools/dape>
      <features/tools/repl-toggle>
      <features/ui/consult>
      <features/ui/dashboard>
      <features/ui/embark>
      <features/ui/helpful>
      <features/ui/vertico>
      <features/ui/marginalia>
      <features/ui/corfu>
      <features/ui/avy>
      <features/ui/isearch>
      <features/ui/project>
      <features/ui/nerd-icons>
      <features/ui/doom-modeline>
      <features/ui/dank-theme>
      <features/ui/mixed-pitch>
      <features/ui/hl-line>
      <features/ui/rainbow-delimiters>
      <features/ui/writeroom>
      <features/ui/line-numbers>
      <features/ui/hideshow>
      <features/ui/hl-todo>
      <features/ui/smartparens>
      <features/ui/stripe-buffer>
      <features/ui/focus>
      <features/ui/git-gutter>
      <features/ui/golden-ratio>
      <features/ui/transpose-frame>
      <features/ui/activities>
      <features/ui/yequake>
      <features/tools/emacs-everywhere>
      <features/workstation/beancount>
      <features/workstation/calibredb>
      <features/workstation/emms>
      <features/workstation/elfeed>
      <features/workstation/genai/agent-shell>
      <features/workstation/genai/gptel>
      <features/workstation/genai/whisper>
      <features/workstation/khalel>
      <features/workstation/notmuch>
      <features/workstation/org-msg>
      <features/workstation/erc>
      <features/workstation/ement>
    ];

    # packagesFromTarball = [
    #   "async"
    #   "persist"
    #   "plz"
    # ];

    localRegistry = {
      twist = "(twist :fetcher github :repo \"emacs-twist/twist.el\")";
      lv = "(lv :fetcher github :repo \"abo-abo/hydra\")";
      ement = "(ement :fetcher github :repo \"alphapapa/ement.el\" :ref \"master\")";
      browser-hist = "(browser-hist :fetcher github :repo \"agzam/browser-hist.el\")";
    };

    inputOverrides = { pkgs, ... }: {
      persist = _: prev: {
        files = removeAttrs prev.files [ "persist.texi" ];
      };
    };

    emacsTwist =
      { pkgs, ... }:
      {
        nixpkgsOverlays = [
          inputs.fetch-url.overlays.default
        ];

        environmentArgs = {
          emacsPackage = pkgs.emacs31-pgtk;
          exportManifest = true;
          # configurationRevision = with builtins; "${substring 0 7 (hashFile "sha256" Readme)}";
          lockDir = ./_lock;
          # Package metadata is read from _lock/metadata.json, so evaluating
          # the configuration does not build one derivation per package to
          # read its headers. `nix run .#emacsConfig_default-lock` rewrites
          # the file.
          persistMetadata = true;
        };
      };

    packages =
      {
        lib,
        system,
        config,
        ...
      }:
      {
        #     checks = {
        #       inherit (config.packages.emacs-env-all-features) depsCheck;
        #       # Check if the elisp packages (and not the nixpkgs dependencies) are successfully built.
        #       elisp-packages = config.packages.emacs-env-all-features.overrideScope (
        #         _tself: _tsuper: {
        #           executablePackages = [ ];
        #         }
        #       );
        #     };
      };
  };
}
