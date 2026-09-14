- [Setup [Eshell](https://www.gnu.org/software/emacs/manual/html_mono/eshell.html)](#sec-1)


# Setup [Eshell](https://www.gnu.org/software/emacs/manual/html_mono/eshell.html)<a id="sec-1"></a>

```emacs-lisp
(setup eshell
  (:bind
   (ch/apps-prefix-map "e" #'eshell)
   (project-prefix-map "e" #'project-eshell)
   )
  (:set (append project-switch-commands) '(project-eshell "Eshell"))
  (:once "esh-mode"
    (:bind eshell-mode-map "<remap> <display-local-help>" #'man)
    )
  )
```
