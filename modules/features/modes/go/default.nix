{ __findFile, inputs, ... }: {
  features.modes.go = {
    READMEs = [
      ./README.org
    ];
  };
}
