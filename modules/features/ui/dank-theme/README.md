- [Setup dank-emacs](#sec-1)


# Setup dank-emacs<a id="sec-1"></a>

```emacs-lisp
(when (f-dir? (expand-file-name "themes" user-emacs-directory))
  (progn
        (setopt custom-theme-directory (expand-file-name "themes" user-emacs-directory))
        (load-theme 'dank-emacs :no-confirm))
  )
(defun ch/reload-dank-theme ()
  "Reload the dank-emacs theme."
  (interactive "*")
  (load-theme 'dank-emacs :no-confirm)
  )

(bind ch/settings-prefix-map
          "c" #'ch/reload-dank-theme)
```
