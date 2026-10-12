- [Writeroom](#sec-1)


# Writeroom<a id="sec-1"></a>

Distraction-free writing (visual-fill-column).

```emacs-lisp
;; Get rid of some distractions when it's time to lock in
(setup (:package writeroom-mode
                 visual-fill-column)
  (:hook #'writeroom-toggle-mode-line)
  (:when-loaded
    (bind-keys
     :map writeroom-mode-map
     ("s-?"   . nil)
     ("C-M-/" . writeroom-toggle-mode-line)
     ("C-M--" . writeroom-decrease-width)
     ("C-M-=" . writeroom-increase-width)
     ("C-M-+" . writeroom-increase-width)
     ("C-M-0" . writeroom-adjust-width)
     ))

  (bind-keys
   :map ch/settings-prefix-map
   ("z" . writeroom-mode)
   :repeat-map ch/writeroom-repeat-map
   ("+" .  writeroom-increase-width)
   ("=" .  writeroom-increase-width)
   ("-" .  writeroom-decrease-width)
   ("0" .  writeroom-adjust-width)
   )

  (setopt writeroom-maximize-window nil
          writeroom-width 120
          writeroom-global-effects nil
          visual-fill-column-enable-sensible-window-split t
          )
  )
```
