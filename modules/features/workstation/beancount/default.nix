{ __findFile, inputs, ... }: {
  features.workstation.provides.beancount = {
    localRegistry = {
      beancount = "(beancount :fetcher github :repo \"beancount/beancount-mode\")";
    };
    READMEs = [
      ./README.org
    ];
  };
}
