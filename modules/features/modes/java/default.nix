{ __findFile, inputs, ... }: {
  features.modes.java = {
    READMEs = [
      ./README.org
    ];
  };
}
