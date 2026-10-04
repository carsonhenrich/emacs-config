_: {
  features.workstation.provides.genai.provides.agent-shell = {
    localRegistry = {
      agent-shell = "(agent-shell :fetcher github :repo \"xenodium/agent-shell\")";
    };
    READMEs = [
      ./README.org
    ];
  };
}
