{ __findFile, inputs, ... }: {
  features.modes.provides.C = {
    READMEs = [
      ./README.org
    ];
  };
}
