{ __findFile, inputs, ... }: {
  features.lib.general-minimal = {
    READMEs = [
      ./README.org
    ];
  };
}
