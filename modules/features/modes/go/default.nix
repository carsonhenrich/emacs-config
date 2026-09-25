{ __findFile, inputs, ... }: {
  features.modes.provides.go = {
    READMEs = [
      ./README.org
    ];
  };
}
