{ __findFile, inputs, ... }: {
  features.modes.config = {
    READMEs = [
      ./README.org
    ];
  };
}
