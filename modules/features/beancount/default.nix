{ __findFile, inputs, ... }: {
  features.beancount = {
    localRegistry = {
      beancount = "(beancount :fetcher github :repo \"beancount/beancount-mode\")";
    };
    READMEs = [
      ./README.org
    ];
  };
}
