- [Window](#sec-1)


# Window<a id="sec-1"></a>

Built-in window and frame management.

```emacs-lisp
(setup xdisp.c (setq frame-title-format "Emacs: %b"))

(setup windmove
  (bind-keys
   :map window-prefix-map
   :repeat-map windmove-repeat-map
   ("<left>"    . windmove-left)
   ("<down>"    . windmove-down)
   ("<up>"      . windmove-up)
   ("<right>"   . windmove-right)
   ("S-<left>"  . windmove-swap-states-left)
   ("S-<right>" . windmove-swap-states-right)
   ("S-<up>"    . windmove-swap-states-up)
   ("S-<down>"  . windmove-swap-states-down)
   )
  )

(defun display-buffer-same-window-unless-one-window (buffer alist)
  "Display BUFFER in the selected window, if other windows exist.

  ALIST is an association list of action symbols and values.  See
  Info node (elisp) Buffer Display Action Alists for details of
  such alists.

  If `one-window-p' returns non-nil for BUFFER's name, call
  display-buffer-same-window and return its value.  Otherwise,
  return nil."
  (unless (one-window-p 't)
    (display-buffer-same-window buffer alist)))

(setup window
  (setopt split-height-threshold 80
          split-width-threshold 160
          )
  (bind-keys
   :map window-prefix-map
   ("-" . fit-window-to-buffer)
   ("0" . delete-windows-on)
   ("1" . delete-other-windows)
   ("2" . split-root-window-below)
   ("3" . split-root-window-right)
   ("4" . tab-window-detach)
   ("5" . tear-off-window)
   ("d" . toggle-window-dedicated)
   ("q" . quit-window)
   ("s" . window-toggle-side-windows)
   )

  (defvar-keymap window-repeat-map
    :doc "Shrink and Grow Windows"
    :repeat t
    "^" #'enlarge-window
    "-" #'shrink-window
    "}" #'enlarge-window-horizontally
    "{" #'shrink-window-horizontally
    )
  )
(setup winner
  (:hook-into 'after-init-hook)
  (defvar-keymap winner-repeat-map
    :parent window-prefix-map
    :doc "Undo and Redo Changes in Window Layout"
    :repeat t
    "C-<left>"  #'winner-undo
    "C-<right>" #'winner-redo
    "<left>"  #'winner-undo
    "<right>" #'winner-redo
    )
  )
```
