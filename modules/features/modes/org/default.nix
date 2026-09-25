{ __findFile, ... }: {
  features.modes.provides.org = {
    localRegistry = {
      org-pandoc-import = "(org-pandoc-import :fetcher github :repo \"tecosaur/org-pandoc-import\")";
      org-modern-indent = "(org-modern-indent :fetcher github :repo \"jdtsmith/org-modern-indent\")";
      consult-org-clock = "(consult-org-clock :fetcher github :repo \"overideal/consult-org-clock\")";
    };

    # packagesFromTarball = [
    #   "org-modern"
    #   "org-transclusion"
    # ];

    # inputOverrides = _: {
    #   org = _: _: {
    #     origin = {
    #       # git.savannah.org is unstable
    #       type = "github";
    #       owner = "elpa-mirrors";
    #       repo = "org-mode";
    #       ref = "bugfix";
    #     };
    #   };
    # };

    READMEs = [
      ./README.org
    ];
  };
}
