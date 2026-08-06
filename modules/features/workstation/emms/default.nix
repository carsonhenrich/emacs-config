{ __findFile, inputs, ... }: {
  features.workstation.provides.emms = {
    packageOverrides =
      { overrideFromNixpkgs, ... }:
      final: prev: {
        emms = overrideFromNixpkgs "emms" {
          inherit (prev.emms) src;
        };
      };
    inputOverrides = _: {
      emms = _: _: {
        origin = {
          # git.savannah.org is unstable
          type = "github";
          owner = "emacsmirror";
          repo = "emms";
          ref = "master";
        };
      };
    };
    READMEs = [
      ./README.org
    ];
  };
}
