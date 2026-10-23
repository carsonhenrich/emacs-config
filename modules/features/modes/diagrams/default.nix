{ __findFile, inputs, ... }: {
  features.modes.diagrams = {
    READMEs = [
      ./README.org
    ];
  };
}
