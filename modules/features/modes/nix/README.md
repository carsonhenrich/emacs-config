
# Setup [nix-mode](https://github.com/NixOS/nix-mode)

```emacs-lisp
(setup (:package nix-mode)
  ;; See [[https://nix-community.github.io/nixd/md_nixd_2docs_2configuration.html#autotoc_md15][nixd: Configuration]] for configuring nixd
  (:nixpkgs "nil"
                        ;; TODO: Override this package
                        ;; WARN: "nixd" v2.9.1 segfault issue
                        "nixpkgs-fmt"
                        )
  (:match-file "*.nix")
  (:eglot-server "nil");; WARN: "nixd" v2.9.1 segfault issue
  (:mode-repl nix-repl)
  (:org-babel-lang nix "nix")
  )

(setup nix-drv-mode
  (:match-file "*.drv"))
```

# Setup [AntonHakansson/org-nix-shell](https://github.com/AntonHakansson/org-nix-shell/tree/main) and [emacsmirror/ob-nix](https://github.com/emacsmirror/ob-nix)

```emacs-lisp
(setup (:package ob-nix))

;; Allow running code blocks with a nix shell enabled
(setup (:package org-nix-shell)
  ;; TODO: Fix the frequent errors this package causes
  ;; For now manual execution of the mode seems to work best
  ;; (:hook-into 'org-mode-hook)

  )
```

## Example

```nix
{ pkgs ? import <nixpkgs> {} }:
pkgs.mkShell {
  buildInputs = with pkgs; [ python3 ];
}
```

```python
print("hello from python")
```

# Setup [emacs-twist/nix3.el](https://github.com/emacs-twist/nix3.el)

```emacs-lisp
(setup (:package nix3)
  (:bind ch/code-prefix-map "n" #'nix3-transient)
  )

(setup (:package magit-nix3)
  (:once "magit"
         (magit-nix3-flake-mode t))
  )
```
