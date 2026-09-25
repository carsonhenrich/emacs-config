
# Setup dockerfile-mode

```emacs-lisp
(setup (:package dockerfile-mode)
  (:nixpkgs "docker" "dockerfile-language-server"))
(setup dockerfile-ts-mode (:mode-remap dockerfile-mode))
```

# Setup just-mode

```emacs-lisp
(setup (:package just-mode)
  (:nixpkgs "just" "just-lsp")
  (:match-file "justfile"
               "Justfile")
  (:eglot-server "just-lsp"))
```

# Setup Makefile-mode

```emacs-lisp
(setup makefile-mode
  (:nixpkgs "cmake-language-server")
  (:match-file "Makefile"
               "makefile")
  (:org-babel-lang makefile "make" "makefile"))
```

# Setup conf-toml-mode

```emacs-lisp
(setup conf-toml-mode
  (:match-file "*.toml"))
(setup toml-ts-mode
  (:mode-remap conf-toml-mode)
  (:org-babel-lang nil "toml")
  )
```

# Setup yaml-ts-mode

```emacs-lisp
(setup yaml-ts-mode
  (:nixpkgs "yaml-language-server"
            "yq")
  ;; TODO: Replace with consult-jq
  (:set-local jq-interactive-command "yq"
              jq-interactive-font-lock-mode #'yaml-mode
              jq-interactive-default-options "--yaml-roundtrip")
  (:org-babel-lang nil "yaml" "yml" "eyaml" "eyml" "raml")
  (:when-loaded
    (bind-keys :map yaml-ts-mode-map ("C-c C-j" . jq-interactively)))
  (:match-file "*.eyaml"
               "*.yaml"
               "*.yml"
               "*.eyml"
               "*.raml")
  )
```
