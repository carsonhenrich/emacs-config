I typically have fish as my default shell but bash is simply too ubiquitous to ever truly escape.

# Setup Bash

```emacs-lisp
(setup bash-ts-mode
  (:org-babel-lang shell "bash")
  (:nixpkgs "bash-language-server")
  )
```

## Testing

```bash
echo "Hello world"
```

# Setup Fish

```emacs-lisp
(setup (:package fish-mode)
  (:nixpkgs "fish-lsp")
  (:match-file "*.fish")
  (:org-babel-lang shell "fish")
  (:local-hook before-save-hook #'fish_indent-before-save)
  )
```

## Testing

```fish
echo "Hello world"
```
