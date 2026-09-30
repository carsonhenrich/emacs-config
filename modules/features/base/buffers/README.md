- [Buffers](#sec-1)


# Buffers<a id="sec-1"></a>

Buffer defaults and ibuffer.

```emacs-lisp
;; Buffer configuration
(setup buffer.c
  (setopt tab-width 4
          fill-column 80)
  )

;; Interactive Buffer list
(setup ibuffer
  (bind-keys ("<remap> <list-buffers>" . ibuffer-other-window))
  )
```
