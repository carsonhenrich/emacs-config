- [Interface](#sec-1)


# Interface<a id="sec-1"></a>

Core Emacs interface defaults (UI chrome, scrolling, tabs, customize, cursor).

```emacs-lisp
;; Basic Emacs Interface Things
(setup emacs
  ;; Disable some UI elements
  (tool-bar-mode -1)
  (menu-bar-mode -1)
  (scroll-bar-mode -1)
  (indent-tabs-mode -1)
  (bind-keys
   ("C-<tab>" . tab-next)
   ("C-S-<tab>" . tab-previous)
   ("C-M-<tab>" . tab-switcher)
   )
  (setopt use-short-answers t ;; y-or-n-p instead of yes-or-no-p?
          disabled-command-function nil ;; If I'm running a function, please let me, thx
          async-shell-command-buffer 'new-buffer ;; Memory is free, if I asked you to do something dumb, let me be stupid
          quit-window-kill-buffer 't
          ;; Disable startup screen
          inhibit-startup-screen t
          initial-scratch-message nil
          ;; Better scrolling
          scroll-margin 3
          scroll-conservatively 101
          scroll-preserve-screen-position t
          ;; Better window management
          split-width-threshold 160
          split-height-threshold 60
          ;; Better frame management
          frame-resize-pixelwise t
          frame-inhibit-implied-resize t
          )
  )
(setup tab-bar
  (setopt tab-bar-show nil
          tab-bar-new-tab-choice #'dashboard-open))
;; Customize system
(setup customize
  ;; Store customizations in a separate file
  (setq custom-file (locate-user-emacs-file "custom.el"))
  (load custom-file :no-error-if-file-is-missing)
  )
(defun toggle-hide-cursor ()
  "Toggle the cursor in current buffer."
  (interactive)
  (setq-local cursor-type (not cursor-type)))

(bind-keys :map ch/settings-prefix-map ("|" . toggle-hide-cursor))
```
