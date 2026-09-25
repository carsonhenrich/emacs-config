{ __findFile, inputs, ... }: {
  features.modes.provides.markdown = {
    READMEs = [
      ./README.org
    ];
  };
}
