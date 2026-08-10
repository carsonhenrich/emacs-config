_: {
  features.workstation.provides.genai.provides.gptel = {
    localRegistry = {
      gptel = "(gptel :fetcher github :repo \"karthink/gptel\")";
      "fabric-gpt.el" = "(fabric-gpt.el :fetcher github :repo \"rajp152k/fabric-gpt.el\")";
    };
    READMEs = [
      ./README.org
    ];
  };
}
