{ __findFile, ... }: {
  features.modes.rust = {
    READMEs = [
      ./README.org
    ];
  };
}
