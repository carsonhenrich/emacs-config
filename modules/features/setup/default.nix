{ inputs, lib, ... }: {
  features.setup = {
    READMEs = [
      ./README.org
    ];
    emacsTwist.environmentArgs = {
      extraPackages = [ "setup" ];
      initParser = inputs.twist.lib.parseSetup { inherit lib; } { };
    };
  };
}
