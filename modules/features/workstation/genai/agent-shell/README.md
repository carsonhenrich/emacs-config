- [Setup [xenodium/agent-shell](https://github.com/xenodium/agent-shell.git)](#sec-1)


# Setup [xenodium/agent-shell](https://github.com/xenodium/agent-shell.git)<a id="sec-1"></a>

```emacs-lisp
;; MCP.el configuration for tool integration
(setup (:package agent-shell)
  (:hook #'agent-shell-completion-mode)
  (:bind ch/code-prefix-map
                 (:autoload "RET" #'agent-shell))
  (:when-loaded
        (:bind
         "TAB" #'agent-shell-next-item
         "<backtab>" #'agent-shell-previous-item
         "n" #'agent-shell-next-item
         "p" #'agent-shell-previous-item
         "C-M-u" #'agent-shell-backward-up-item
         "r" #'agent-shell-quote-region
         "+" #'agent-shell-image-scale-increase
         "-" #'agent-shell-image-scale-decrease
         "0" #'agent-shell-image-scale-reset
         "C-<tab>" #'agent-shell-cycle-session-mode
         "C-c C-<tab>" #'agent-shell-set-session-mode
         "C-c C-/" #'agent-shell-insert-file
         "C-c C-!" #'agent-shell-insert-shell-command-output
         "C-c C-m" #'agent-shell-set-session-model
         "C-c C-r" #'agent-shell-set-session-thought-level
         "C-c C-o" #'agent-shell-other-buffer
         "C-c C-e" #'agent-shell-set-session-config-option
         "<remap> <yank>" #'agent-shell-yank-dwim
         "C-c M-c" #'agent-shell-submit-override
     "RET" #'newline
     "C-c C-c" #'shell-maker-submit
     "C-c C-k" #'agent-shell-interrupt
         ))
  (:set agent-shell-busy-submit-default-function #'agent-shell-busy-submit-steer
                agent-shell-busy-submit-override-function #'agent-shell-busy-submit-queue 
                agent-shell-confirm-interrupt 't
                agent-shell-context-sources '(files region error line)
                agent-shell-display-action '(display-buffer-same-window-unless-one-window)
                agent-shell-file-display-action '((display-buffer-reuse-window display-buffer-same-window))
                agent-shell-header-style 'graphical
                agent-shell-highlight-blocks 't
                agent-shell-inhibit-system-sleep 't
                agent-shell-persistent-prompt-enabled 't
                agent-shell-prefer-viewport-interaction 'nil
                agent-shell-prompt-queue-merge 't
                agent-shell-screenshot-command '("/usr/bin/import")
                agent-shell-preferred-agent-config 'opencode
                agent-shell-opencode-acp-command '("jailed-opencode" "acp")
                agent-shell-opencode-authentication '((:none . t))
                agent-shell-opencode-default-config-options 'nil
                agent-shell-opencode-default-model-id 'nil
                agent-shell-opencode-default-session-mode-id 'nil
                agent-shell-opencode-environment 'nil
                agent-shell-session-restore-verbosity 'minimal
                agent-shell-session-strategy 'latest
                agent-shell-show-busy-indicator 't
                agent-shell-show-config-icons 't
                agent-shell-show-context-usage-indicator 'detailed
                agent-shell-show-cost-indicator 't
                agent-shell-show-session-id 't
                agent-shell-show-usage-at-turn-end 't
                agent-shell-show-welcome-message 't
                agent-shell-text-file-capabilities 't
                agent-shell-thought-process-expand-by-default 'nil
                agent-shell-thought-process-icon "󰛨"
                agent-shell-tool-use-expand-by-default 't
                agent-shell-user-message-expand-by-default 't
                agent-shell-viewport-dismiss-on-send 'nil
                agent-shell-write-inhibit-minor-modes '(aggressive-indent-mode auto-fill-mode)
                agent-shell-mcp-servers '()
                )
  )
```
