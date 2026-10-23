{ __findFile, inputs, ... }: {
  features.modes.C = {
    READMEs = [
      ./README.org
    ];
  };
}
