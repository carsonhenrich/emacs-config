{ __findFile, inputs, ... }: {
  features.workstation.provides.khalel = {
    READMEs = [
      ./README.org
    ];
  };
}
