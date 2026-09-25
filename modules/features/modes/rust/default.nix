{ __findFile, ... }: {
  features.modes.provides.rust = {
    READMEs = [
      ./README.org
    ];
  };
}
