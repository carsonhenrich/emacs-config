{ __findFile, ... }:
{
  features.tools.provides.tempel = {
    localRegistry = {
      eglot-tempel = "(eglot-tempel :fetcher github :repo \"fejfighter/eglot-tempel\")";
    };

    # packagesFromTarball = [
    #   "tempel"
    # ];

    READMEs = { emacsConfig, ... }: [
      ./README.org
    ];
  };
}
