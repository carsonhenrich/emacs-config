_: {
  features.tools.provides.magit = {
    READMEs = [
      ./README.org
    ];
    localRegistry = {
      magit-difftastic = "(magit-difftastic :fetcher github :repo \"rschmukler/magit-difftastic\")";
    };

  };
}
