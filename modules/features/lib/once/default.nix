{ __findFile, ... }: {
  features.lib.provides.once = {
    localRegistry = {
      once = "(once :fetcher github :repo \"emacs-magus/once\")";
      once-setup = "(once :fetcher github :repo \"emacs-magus/once\" :files (\"once-setup/*.el\"))";
    };
    READMEs = [
      ./README.org
    ];
  };
}
