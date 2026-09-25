{ __findFile, inputs, ... }: {
  features.modes.provides.config = {
    READMEs = [
      ./README.org
    ];
  };
}
