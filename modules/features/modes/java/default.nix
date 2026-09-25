{ __findFile, inputs, ... }: {
  features.modes.provides.java = {
    READMEs = [
      ./README.org
    ];
  };
}
