- [Setup [Helpful](https://github.com/Wilfred/helpful)](#sec-1)


# Setup [Helpful](https://github.com/Wilfred/helpful)<a id="sec-1"></a>

```emacs-lisp
(setup (:package helpful)
  (:bind
   (help-map
    "C-f"   #'apropos-function
    "C-l"   #'apropos-library
    "C-o"   #'apropos
    "C-v"   #'apropos-variable
    "C-x"   #'apropos-command
    "C-p"   #'list-packages
    "d"     #'apropos-documentation
    "p"     #'describe-package
    "u"     #'apropos-user-option
    "f"     #'helpful-callable
    "k"     #'helpful-key
    "l"     #'find-library
    "o"     #'helpful-symbol
    "v"     #'helpful-variable
    "x"     #'helpful-command
    ))
  (:set (append* display-buffer-alist)
        '(((major-mode . helpful-mode)
           (display-buffer-reuse-mode-window
            display-buffer-in-previous-window
            display-buffer-use-least-recent-window
            )
           )
          ((major-mode . Man-mode)
           (display-buffer-reuse-mode-window
            display-buffer-in-previous-window
            display-buffer-use-least-recent-window
            )
           )
          )
        )

  (:once "embark"
    (:bind
     (embark-symbol-map   "h" #'helpful-symbol)
     (embark-function-map "h" #'helpful-callable)
     (embark-variable-map "h" #'helpful-variable)
     (embark-command-map  "h" #'helpful-command)
     (embark-become-help-map
      "f"   #'helpful-callable
      "k"   #'helpful-key
      "o"   #'helpful-symbol
      "v"   #'helpful-variable
      "x"   #'helpful-command
      )
     ))

  (:once "writeroom-mode"
        (:hook #'writeroom-mode))
  )
```
