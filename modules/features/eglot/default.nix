{ __findFile, inputs, ... }: {
  features.eglot = {
    includes = [
      <features/consult/eglot>
    ];
    localRegistry = {
      eglot-tempel = "(eglot-tempel :fetcher github :repo \"fejfighter/eglot-tempel\")";
    };
    READMEs = [
      ./README.org
    ];
  };
}
