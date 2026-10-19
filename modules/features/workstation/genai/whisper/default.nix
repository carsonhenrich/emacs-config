_: {
  features.workstation.provides.genai.provides.whisper = {
    packageOverrides = { pkgs, ... }: { overrideFromNixpkgs, ... }: final: prev: {
      whisper-live = prev.whisper-live.overrideAttrs (o: {
        buildInputs = o.buildInputs ++ (with final; [ request ]);
      });
    };

    localRegistry = {
      whisper-live = "(whisper-live :fetcher github :repo \"ywatanabe1989/whisper-live.el\" :commit \"aca5eacb221b63f42e44b92d68ae84bd7bb9e4fc\" :files (:defaults \"src/*.el\"))";
    };

    READMEs = [
      ./README.org
    ];
  };
}
