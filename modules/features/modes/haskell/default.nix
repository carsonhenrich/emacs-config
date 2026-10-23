{ __findFile, ... }: {
  features.modes.haskell = {
    READMEs = [
      ./README.org
    ];
  };
}
