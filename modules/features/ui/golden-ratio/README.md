- [Golden Ratio](#sec-1)


# Golden Ratio<a id="sec-1"></a>

Automatic window resizing.

```emacs-lisp
(setup (:package golden-ratio)
  (:once after-init-hook)
  (:set golden-ratio-auto-scale t)
  (:bind
   (ch/settings-prefix-map "g" #'golden-ratio-mode)
   (window-prefix-map "g" #'golden-ratio)
   )
  )
```
