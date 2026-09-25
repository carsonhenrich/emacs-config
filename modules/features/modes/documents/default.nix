{ __findFile, inputs, ... }: {
  features.modes.provides.documents = {
    packageOverrides = { pkgs, overrideFromNixpkgs, ... }: final: prev: {
      pdf-tools = overrideFromNixpkgs "pdf-tools" { };
      auctex = overrideFromNixpkgs "auctex" { };
    };

    READMEs = [
      ./README.org
    ];
  };
}
