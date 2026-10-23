{ __findFile, inputs, ... }: {
  features.modes.elisp = {
    READMEs = [
      ./README.org
    ];
  };
}
