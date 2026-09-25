{ __findFile, inputs, ... }: {
  features.modes.provides.python = {
    READMEs = [
      ./README.org
    ];
  };
}
