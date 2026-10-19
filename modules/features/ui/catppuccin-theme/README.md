- [ch/catppuccin-flavor-cycle](#sec-1)
- [Setup catppuccin-theme](#sec-2)


# ch/catppuccin-flavor-cycle<a id="sec-1"></a>

```emacs-lisp
;; Basic theme configuration
(defun ch/catppuccin-flavor-cycle ()
  "Cycle through the flavors of catppuccin."
  (interactive)
  (setopt catppuccin-flavor
          (car (nth (mod ( + 1 (-find-index #'(lambda (x) (equal (car x) catppuccin-flavor)) catppuccin-flavor-alist))
                         (length catppuccin-flavor-alist))
                    catppuccin-flavor-alist)
               ))
  (catppuccin-reload))
```

# Setup catppuccin-theme<a id="sec-2"></a>

```emacs-lisp
(setup (:package catppuccin-theme)
    ;; (:only-if (not (and (featurep 'dank-emacs-theme) (load-theme 'dank-emacs :no-confirm)))
    (:require)
    (:set catppuccin-flavor 'mocha)
    (:once-loaded (load-theme 'catppuccin :no-confirm))
    (:hook 'server-after-make-frame-hook #'catppuccin-reload)
    (:bind ch/settings-prefix-map "c" #'ch/catppuccin-flavor-cycle)
    )
```
