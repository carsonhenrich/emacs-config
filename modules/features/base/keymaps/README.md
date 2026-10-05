- [ch/ prefix maps and global keybindings](#sec-1)
- [Keybinding interface](#sec-2)


# ch/ prefix maps and global keybindings     :early:<a id="sec-1"></a>

```emacs-lisp
;; Organized keybinding structure maps under C-c.
(setup keymaps
  (:bind global-map
         "C-x g"   #'revert-buffer
         "C-x C-|" #'align
         "C-x M-|" #'align-regexp
         "C-x M-k" #'kmacro-keymap
         "C-x C-n" #'scratch-buffer
         "C-x C-k" (lambda () (interactive) (kill-buffer nil))
         "M-s"     (setq ch/search-prefix-map     (make-sparse-keymap))
         "C-c n"   (setq ch/notes-prefix-map      (make-sparse-keymap))
         "C-x 9"   (setq ch/activities-prefix-map (make-sparse-keymap))
         "C-x ,"   (setq ch/settings-prefix-map   (make-sparse-keymap))
         "C-c o"   (setq ch/apps-prefix-map       (make-sparse-keymap))
         "C-c z"   (setq ch/code-prefix-map       (make-sparse-keymap))
         )
  )
```

# Keybinding interface<a id="sec-2"></a>

Packages and configuration which allows for better ergonomics of using and binding keymaps.

```emacs-lisp
;; Allow the repeating of keybinds without retyping the full sequence
(setup repeat
  (:once 'server-after-make-frame-hook))

;; Which-key for keybinding hints
(setup which-key
  (:hook-into 'after-init-hook)
  (:bind help-map
                 "C-b" #'describe-bindings
                 "b" #'which-key-show-top-level)
  (with-eval-after-load 'golden-ratio
        (add-to-list 'golden-ratio-inhibit-functions
                                 (lambda ()
                   (and which-key--buffer
                                                (window-live-p (get-buffer-window which-key--buffer))))))
  (setopt which-key-idle-delay 0.3
          which-key-min-display-lines 3
          which-key-max-display-columns 5
          which-key-idle-secondary-delay 0.05
          which-key-show-early-on-C-h t
          which-key-popup-type 'side-window
          which-key-add-column-padding 1)
  )
(setup (:package hydra))
```
