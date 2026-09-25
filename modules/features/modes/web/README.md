- [HTML](#sec-1)
- [CSS](#sec-2)

# HTML<a id="sec-1"></a>

```emacs-lisp
(setup html-mode
  (:package ob-browser)
  (:nixpkgs "vscode-langservers-extracted")
  (:org-babel-lang browser "html" "browser")
  )
```

# CSS<a id="sec-2"></a>

```emacs-lisp
(setup css-mode
  (:nixpkgs "vscode-langservers-extracted"
            "tailwindcss-language-server")
  (:org-babel-lang css "css" "CSS")
  (:with-mode css-ts-mode (:mode-remap css-mode))
  )
```
