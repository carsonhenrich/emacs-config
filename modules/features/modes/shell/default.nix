{ __findFile, inputs, ... }: {
  features.modes.shell = {
    READMEs = [
      ./README.org
    ];
  };
}
