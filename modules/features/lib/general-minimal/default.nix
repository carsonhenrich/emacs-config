{ __findFile, inputs, ... }: {
  features.lib.provides.general-minimal = {
    READMEs = [
      ./README.org
    ];
  };
}
