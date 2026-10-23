{ __findFile, inputs, ... }: {
  features.modes.markdown = {
    READMEs = [
      ./README.org
    ];
  };
}
