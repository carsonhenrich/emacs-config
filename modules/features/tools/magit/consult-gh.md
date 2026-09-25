- [Setup](#sec-1)


# Setup<a id="sec-1"></a>

```emacs-lisp
(setup (:package consult-gh
                 consult-gh-embark
                 consult-gh-forge
                 consult-gh-nerd-icons
                 consult-gh-with-pr-review
                 )
  (:nixpkgs git gh)
  (:load-after consult)
  (bind-keys :map ch/search-prefix-map ("v" . consult-gh))
  (consult-gh-embark-mode +1)
  (consult-gh-forge-mode +1)
  )
```
