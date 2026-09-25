{ __findFile, inputs, ... }: {
  features.modes.provides.elisp = {
    READMEs = [
      ./README.org
    ];
  };
}
