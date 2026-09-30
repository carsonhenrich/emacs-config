- [Activities](#sec-1)


# Activities<a id="sec-1"></a>

Save and restore window/buffer activities.

```emacs-lisp
(setup (:package activities)
  (activities-mode)
  (activities-tabs-mode)
  (setopt activities-bookmark-store t)
  ;; Prevent `edebug' default bindings from interfering.
  (bind-keys
   :map ch/activities-prefix-map
   ("n" . activities-new)
   ("d" . activities-define)
   ("r" . activities-resume)
   ("s" . activities-suspend)
   ("k" . activities-kill)
   ("C-k" . activities-discard)
   ("RET" . activities-switch)
   ("b" . activities-switch-buffer)
   ("v" . activities-revert)
   ("l" . activities-list)
   )
  )
```
