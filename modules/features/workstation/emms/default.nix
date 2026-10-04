{ __findFile, inputs, ... }: {
  features.workstation.provides.emms = {
    packageOverrides =
      { overrideFromNixpkgs, ... }:
      final: prev: {
        emms = overrideFromNixpkgs "emms" {
          inherit (prev.emms) src;
        };
      };
    READMEs = [
      ./README.org
    ];
  };
}
