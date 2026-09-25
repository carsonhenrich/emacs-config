{ __findFile, ... }: {
  features.modes.provides.web = {
    READMEs = [
      ./README.org
    ];
  };
}
