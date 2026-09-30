- [Yequake](#sec-1)


# Yequake<a id="sec-1"></a>

Popup Emacs windows.

```emacs-lisp
(defun yequake-org-agenda ()
  (require 'org-agenda)
  (let* ((buffer (get-buffer-create "yequake-org-agenda")))
    (switch-to-buffer buffer)
    (setq-local org-agenda-window-setup 'only-window); agenda takes whole window
    (display-line-numbers-mode -1)
    (org-agenda nil "a")
    (toggle-window-dedicated)
    (kill-buffer buffer)
    )
  )

(setup (:package yequake)
  (setq yequake-frames
        `(("yequake-org-agenda"
           (width . 0.5)
           (height . 0.5)
           (alpha . 1.0)
           (buffer-fns . (yequake-org-agenda))
           (frame-parameters . ((undecorated . t)
                                (skip-taskbar . t)
                                (window-system . pgtk))
                             ))))
  )
```
