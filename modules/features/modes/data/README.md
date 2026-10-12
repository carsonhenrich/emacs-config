Major modes and tools for file formats often used to transmit data.

# Setup JSON

```emacs-lisp
(setup json-ts-mode
  (:nixpkgs "vscode-langservers-extracted"
            "jq")
  (:org-babel-lang nil "json")
  (:match-file "*.json"
               "*.lock"
               )
  )

(setup (:package consult-jq)
  (:load-after json-ts-mode)
  (setopt consult-jq-completion-styles '(basic partial-completion)
          consult-jq-json-buffer-mode #'json-ts-mode
          )
  (:when-loaded
    (bind-keys :map json-ts-mode-map ("C-c C-j" . consult-jq))
    )
  )

(setup (:package jq-mode)
  (:org-babel-lang jq "jq")
  )
```

## Testing

```jq
.name
```

# Setup CSV/TSV

```emacs-lisp
(setup (:package csv-mode
                 rainbow-csv)
  (:match-file "*.csv"
               "*.tsv")
  (:org-babel-lang nil "csv" "tsv")
  (:hook #'csv-align-mode
         #'csv-header-line
                 #'csv-field-index-mode
         #'rainbow-csv-mode
         #'stripe-buffer-mode
         )
  )

```
