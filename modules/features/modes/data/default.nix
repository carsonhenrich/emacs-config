{ __findFile, ... }: {
  features.modes.provides.data = {
    localRegistry = {
      consult-jq = "(consult-jq :fetcher github :repo \"bigbuger/consult-jq\")";
      rainbow-csv = "(rainbow-csv :fetcher github :repo \"emacs-vs/rainbow-csv\")";
    };

    READMEs = [
      ./README.org
    ];
  };
}
