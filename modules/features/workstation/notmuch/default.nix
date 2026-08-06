{ __findFile, inputs, ... }: {
  features.workstation.provides.notmuch = {
    includes = [
      <features/consult/notmuch> # WARN: This doesn't check for consult aspect inclusion
    ];
    READMEs = [
      ./README.org
    ];
  };
}
