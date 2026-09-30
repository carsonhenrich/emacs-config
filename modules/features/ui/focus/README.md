- [Focus](#sec-1)


# Focus<a id="sec-1"></a>

Dim unfocused regions and toggle read-only.

```emacs-lisp
(setup (:package focus)
  (bind-keys
   :map ch/settings-prefix-map
   ("f" . focus-mode)
   ("F" . focus-read-only-mode)
   )
  )
```
