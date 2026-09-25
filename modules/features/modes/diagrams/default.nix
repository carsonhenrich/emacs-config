{ __findFile, inputs, ... }: {
  features.modes.provides.diagrams = {
    READMEs = [
      ./README.org
    ];
  };
}
