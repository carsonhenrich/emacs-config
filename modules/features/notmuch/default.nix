{ inputs, ... }: {
  features.notmuch = {
    localRegistry = {
      notmuch = "(notmuch :fetcher git :repo \"https://git.notmuchmail.org/git/notmuch\" :files (\"emacs/*.el\"))";
    };
    READMEs = [
      ./README.org
    ];
  };
}
