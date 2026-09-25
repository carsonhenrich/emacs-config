- [Haskell](#sec-1)
  - [Testing](#sec-1-1)

# Haskell<a id="sec-1"></a>

```emacs-lisp
(setup (:package haskell-mode)
  (:nixpkgs "ghc" "cabal-install" "haskell-language-server")
  (:org-babel-lang haskell "haskell" "hs")
  (:eglot-server "haskell-language-server-wrapper" "--lsp" )
  (:match-file "*.hs"))

(setup (:package flymake-haskell-multi)
  (:nixpkgs "hlint")
  (:hook 'haskell-mode-hook #'flymake-haskell-multi-load)
  )

(setup (:package nix-haskell-mode)
  (:load-after haskell-mode)
  (:hook-into 'haskell-mode-hook))
```

## Testing<a id="sec-1-1"></a>

```haskell
putStrLn "Hello, World!"
```
