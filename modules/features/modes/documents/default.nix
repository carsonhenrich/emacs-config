{ __findFile, inputs, ... }: {
  features.modes.documents = {
    packageOverrides = _: [
      (overrideFromNixpkgs: final: prev: {
        pdf-tools = overrideFromNixpkgs "pdf-tools" { };
        auctex = overrideFromNixpkgs "auctex" { };
      })
    ];

    # packagesFromTarball = [
    #   "auctex"
    # ];

    READMEs = [
      ./README.org
    ];
  };
}
