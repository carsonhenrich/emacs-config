
# Setup emacs-lisp-mode

```emacs-lisp
(setup emacs-lisp-mode
  (:mode-repl ielm)
  (:org-babel-lang emacs-lisp "elisp" "emacs-lisp"))

(setup pp
  (bind-keys
   :map ctl-x-map
   ("C-e" . pp-eval-last-sexp)
   ("C-M-e" . pp-macroexpand-last-sexp)
   )
  )
```

## Testing

```emacs-lisp
(message "Hey there chief")
```
