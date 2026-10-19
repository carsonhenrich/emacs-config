_: {
  features.workstation.provides.mu4e = {
    READMEs = [
      ./README.org
    ];
    localRegistry = {
      mu4e = "(mu4e :fetcher github :repo \"djcb/mu\" :files (\"share/emacs/site-lisp/mu4e/*.el\"))";
      consult-mu = "(consult-mu :fetcher github :repo \"armindarvish/consult-mu\" :files (:defaults \"extras/*.el\"))";
    };

    inputOverrides = { pkgs, ... }: {
      mu4e = _: _: {
        src = pkgs.mu.mu4e;
      };
    };

    packageOverrides = _: _: final: prev: {
      mu4e-query-fragments = prev.mu4e-query-fragments.overrideAttrs (o: {
        buildInputs = o.buildInputs ++ (with final; [ mu4e ]);
      });
    };
  };
}
