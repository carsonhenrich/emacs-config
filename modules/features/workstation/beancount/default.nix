{ __findFile, inputs, ... }: {
  features.workstation.beancount = {
    localRegistry = {
      beancount = "(beancount :fetcher github :repo \"beancount/beancount-mode\")";
    };
    READMEs = [
      ./README.org
    ];
  };
}
