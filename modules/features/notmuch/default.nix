{ __findFile, inputs, ... }: {
  features.notmuch = {
    includes = [
      <features/consult/notmuch> # WARN: This doesn't check for consult aspect inclusion
    ];
    localRegistry = {
      notmuch = "(notmuch :fetcher git :repo \"https://git.notmuchmail.org/git/notmuch\" :files (\"emacs/*.el\"))";
    };
    READMEs = [
      ./README.org
    ];
  };
}
