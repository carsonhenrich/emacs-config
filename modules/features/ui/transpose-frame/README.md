- [Transpose Frame](#sec-1)


# Transpose Frame<a id="sec-1"></a>

Mirror, rotate, and transpose window layouts.

```emacs-lisp
(setup (:package transpose-frame)
  (:bind window-prefix-map
         "t" #'transpose-frame
         "v" #'flip-frame
         "h" #'flop-frame
         "r" #'rotate-frame-clockwise
         "R" #'rotate-frame-anticlockwise
         )

  (defvar-keymap window-layout-repeat-map
    :parent window-prefix-map
    :doc "Mirror, Rotate, and Transpose Windows"
    :repeat t
    "t"         #'transpose-frame
    "v"         #'flip-frame
    "h"         #'flop-frame
    "r"         #'rotate-frame-clockwise
    "R"         #'rotate-frame-anticlockwise
    )
  )
```
