_: {
  features.workstation.genai.agent-shell = {
    localRegistry = {
      agent-shell = "(agent-shell :fetcher github :repo \"xenodium/agent-shell\")";
      agent-shell-sidebar = "(agent-shell-sidebar :fetcher github :repo \"cmacrae/agent-shell-sidebar\")";
      ob-agent-shell = "(ob-agent-shell :fetcher github :repo \"eddof13/ob-agent-shell\")";
      agent-shell-org-transcript = "(agent-shell-org-transcript :fetcher github :repo \"lllShamanlll/agent-shell-org-transcript\")";
      agent-shell-org-config = "(agent-shell-org-config :fetcher github :repo \"lllShamanlll/agent-shell-org-config\")";
      agent-shell-links = "(agent-shell-links :fetcher github :repo \"ultronozm/agent-shell-links.el\")";
      agent-shell-queue = "(agent-shell-queue :fetcher github :repo \"tychoish/agent-shell-queue\")";
    };
    READMEs = [
      ./README.org
    ];
  };
}
