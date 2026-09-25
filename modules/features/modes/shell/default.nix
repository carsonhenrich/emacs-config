{ __findFile, inputs, ... }: {
  features.modes.provides.shell = {
    READMEs = [
      ./README.org
    ];
  };
}
