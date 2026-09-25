{ __findFile, inputs, ... }: {
  features.modes.provides.lua = {
    READMEs = [
      ./README.org
    ];
  };
}
