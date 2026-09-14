- [Open Vterm at Project Root](#sec-1)
- [Setup [Vterm](elisp:(consult-gh "akermu/emacs-libvterm"))](#sec-2)


# Open Vterm at Project Root<a id="sec-1"></a>

```emacs-lisp
(defun project-vterm ()
  (interactive)
  (defvar vterm-buffer-name)
  (let* ((default-directory (project-root (project-current t)))
         (vterm-buffer-name (project-prefixed-buffer-name "vterm"))
         (vterm-buffer (get-buffer vterm-buffer-name)))
    (if (and vterm-buffer (not current-prefix-arg))
        (pop-to-buffer vterm-buffer (bound-and-true-p display-comint-buffer-action))
      (vterm t))))
```

# Setup [Vterm](elisp:(consult-gh "akermu/emacs-libvterm"))<a id="sec-2"></a>

Interactive Terminal Emulator in Emacs

```emacs-lisp
(setup (:package vterm)
  (:bind
   (ch/apps-prefix-map "t" #'vterm)
   (project-prefix-map "t" #'project-vterm)
   )
  (:set (append project-switch-commands) '(project-vterm "Vterm"))
  (:when-loaded
        (:bind vterm-mode-map "<remap> <display-local-help>" #'man)
        )
  )
```
