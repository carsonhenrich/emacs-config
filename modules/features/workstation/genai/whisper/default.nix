_: {
  features.workstation.provides.genai.provides.whisper = {
    localRegistry = {
      whisper-live = "(whisper-live :fetcher github :repo \"ywatanabe1989/whisper-live.el\" :commit \"aca5eacb221b63f42e44b92d68ae84bd7bb9e4fc\" :files (:defaults \"src/*.el\"))";
    };
    READMEs = [
      ./README.org
    ];
  };
}
