{ __findFile, ... }: {
  features.modes.provides.haskell = {
    READMEs = [
      ./README.org
    ];
  };
}
