
# Text

```emacs-lisp
(setup text-mode
  (:require ispell)
  (:nixpkgs harper)
  (:set-local golden-ratio-max-width 120)
  (:eglot-server
   '(text-mode :language-id "plaintext") "harper-ls" "--stdio"
   :initializationOptions
   (:codeActions (:ForceStable t)
                 :diagnosticSeverity "hint"
                 :isolate-english t
                 :dialect "American"
                 :linters (
                           :SpellCheck :json-false ;; I just use ispell for this
                           :SpelledNumbers t
                           :UseGenitive t
                           :BoringWords t)
                 ))
  (toggle-text-mode-auto-fill)
  (bind-keys :map ch/settings-prefix-map ("w" . toggle-text-mode-auto-fill))
  )
```

# Markdown

```emacs-lisp
(setup markdown-mode
  (:nixpkgs "vscode-langservers-extracted")
  (:match-file "*.md")
  (:hook #'flyspell-mode
         #'writeroom-mode
         #'visual-line-mode
         #'toggle-word-wrap)
  (:set markdown-command "multimarkdown"
        markdown-hide-urls t
        markdown-hide-markup t
        markdown-fontify-code-blocks-natively t
        )
  (:once-loaded (:bind  "C-c C-e" #'markdown-do))
  )
```
