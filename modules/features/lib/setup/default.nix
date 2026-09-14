{
  __findFile,
  inputs,
  lib,
  ...
}:
{
  features.lib.provides.setup = {
    includes = [
      <features/lib/general-minimal>
      <features/lib/once>
      <features/lib/bind>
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
