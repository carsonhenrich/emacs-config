{
  __findFile,
  inputs,
  lib,
  ...
}:
{
  features.setup = {
    includes = [
      <features/general-minimal>
      <features/once>
      <features/bind>
    ];
    READMEs = [
      ./README.org
    ];

    emacsTwist.environmentArgs = {
      extraPackages = [ "setup" ];
      initParser = inputs.twist.lib.parseSetup { inherit lib; } { };
    };
  };
}
