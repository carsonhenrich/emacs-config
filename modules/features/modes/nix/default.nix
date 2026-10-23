_: {
  features.modes.nix = {
    localRegistry = {
      magit-nix3 = "(magit-nix3 :fetcher github :repo \"emacs-twist/nix3.el\" :files (\"extra/magit-nix3.el\"))";
      nix3 = "(nix3 :fetcher github :repo \"emacs-twist/nix3.el\")";
    };
    READMEs = [
      ./README.org
    ];
  };
}
