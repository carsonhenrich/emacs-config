- [Setup [lizqwerscott/mcp.el: An MCP Clent within Emacs](https://github.com/lizqwerscott/mcp.el)](#sec-1)
- [Setup [utsahi/mcp-server.el: A library for building mcp servers in Emacs lisp.](https://github.com/utsahi/mcp-server.el)](#sec-2)


# Setup [lizqwerscott/mcp.el: An MCP Clent within Emacs](https://github.com/lizqwerscott/mcp.el)<a id="sec-1"></a>

MCP client for Emacs that enables LLM integration with external tools and services.

```emacs-lisp
;; MCP.el configuration for tool integration
(setup (:package mcp)
  (:load-after gptel mcp-server-lib secrets)
  (:nixpkgs nodejs_24 uv)
  (:require cc-defs)
  (setopt mcp-hub-start-all-server t)
  (setq mcp-hub-servers
        `(("nixos" . (:command "uvx" :args "mcp-nixos"))
          ("fetch" . (:command "uvx" :args "mcp-server-fetch"))
          ("duckduckgo" . (:command "uvx" :args "duckduckgo-mcp-server"))
          ("memory" . (:command "npx" :args "-y @modelcontextprotocol/server-memory"))
          ("sequential-thinking" . (:command "npx" :args "-y @modelcontextprotocol/server-sequential-thinking"))
          ("filesystem" . (:command "npx" :args
                                    ,(c-concat-separated
                                      `("-y" "@modelcontextprotocol/serverk-filesystem" ,(getenv "HOME"))
                                      " ")))
          ("github" . (:command "docker"
                                :args
                                ,(c-concat-separated
                                  `("run" "-i" "--rm" "-e" ,(get-secret "GH_MCP_API_KEY" :env "GH_MCP_API_KEY") "ghcr.io/github/github-mcp-server")
                                  " ")
                                ))
          ("elisp-dev" . (:command "sh" :args
                                   ,(c-concat-separated `(,(expand-file-name "emacs-mcp-stdio.sh" user-emacs-directory)
                                                          "--init-function=elisp-dev-mcp-enable"
                                                          "--stop-function=elisp-dev-mcp-disable")
                                                        " ")
                                   )))
        )

  (:once-loaded
    (:require mcp-hub)
    (message "MCP.el loaded - external tools available for LLM integration")))
```

# Setup [utsahi/mcp-server.el: A library for building mcp servers in Emacs lisp.](https://github.com/utsahi/mcp-server.el)<a id="sec-2"></a>

MCP Server framework allowing the creation of limitless MCP servers, see [the repository](https://github.com/utsahi/mcp-server.el/blob/main/README.org) for more information.

```emacs-lisp
(setup (:package mcp-server-lib)
  (:require-incrementally)
  (:when-loaded
    (require 'mcp-server-lib-commands)
    (unless (file-exists-p (mcp-server-lib-installed-script-path))
      (mcp-server-lib-install))
    )
  )

(setup (:package elisp-dev-mcp)
  (:load-after mcp-server-lib)
  )
```
