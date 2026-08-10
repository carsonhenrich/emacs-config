_: {
  features.workstation.provides.genai.provides.mcp = {
    localRegistry = {
      mcp = "(mcp :fetcher github :repo \"lizqwerscott/mcp.el\")";
      mcp-server = "(mcp-server :fetcher github :repo \"utsahi/mcp-server.el\")";
    };
    READMEs = [
      ./README.org
    ];
  };
}
