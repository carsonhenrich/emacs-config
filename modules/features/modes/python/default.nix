{ __findFile, inputs, ... }: {
  features.modes.python = {
    READMEs = [
      ./README.org
    ];
  };
}
