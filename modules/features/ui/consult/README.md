- [Setup](#sec-1)

A package providing an extensive library of searching functions built around completing read, allowing for interactive and performant, narrowing and selecting of choices.

# Setup<a id="sec-1"></a>

```emacs-lisp
(setup (:package consult)
  (:require-incrementally
    consult-autoloads
    consult-kmacro
    consult-imenu
    consult-xref
    consult-compile
    consult-flymake
    consult-org
    consult-register
    flymake
    consult-info
    )

  (bind-keys
   ("M-#" . consult-register-load)
   ("M-'" . consult-register-store)
   ("C-M-#" . consult-register)
   ("M-y" . consult-yank-pop)
   ("C-M-y" . consult-yank-replace)
   ("<remap> <man>" . consult-man)
   ("<remap> <info>" . consult-info)
   ("<remap> <imenu>" . consult-imenu)
   ("<remap> <switch-to-buffer>" . consult-buffer)
   ("<remap> <switch-to-buffer-other-window>" . consult-buffer-other-window)
   ("<remap> <switch-to-buffer-other-frame>" . consult-buffer-other-frame)
   ("<remap> <bookmark-jump>" . consult-bookmark)
   ("<remap> <repeat-complex-command>" . consult-complex-command)
   ("<remap> <project-switch-to-buffer>" . consult-project-buffer)
   ("<remap> <next-matching-history-element>" . consult-history)
   ("<remap> <prev-matching-history-element>" . consult-history)
   ("<remap> <commint-history-isearch>" . consult-history)
   ("<remap> <commint-history-isearch-regexp>" . consult-history)
   ("<remap> <commint-history-isearch-backward>" . consult-history)
   ("<remap> <commint-history-isearch-backward-regexp>" . consult-history)
   :map help-map
   ("i" . consult-info)
   ("C-m" . consult-man)
   :map isearch-mode-map
   ("M-e" . consult-isearch-history)
   :map ch/search-prefix-map
   ("x" . consult-mode-command)
   ("k" . consult-kmacro)
   ("e" . consult-flymake)
   ("M-e" . consult-compile-error)
   ("v" . consult-git-grep)
   ("o" . consult-outline)
   ("M-o" . occur)
   ("r" . consult-recent-file)
   ("h" . consult-history)
   ("s" . consult-isearch-history)
   ("#" . consult-goto-line)
   ("<RET>" . consult-mark)
   ("M-<RET>" . consult-global-mark)
   ("i" . consult-imenu)
   ("M-i" . consult-imenu-multi)
   ("u" . consult-focus-lines)
   ("M-u" . consult-keep-lines)
   ("l" . consult-line)
   ("M-l" . consult-line-multi)
   ("g" . consult-ripgrep)
   ("M-g" . consult-grep)
   ("f" . consult-fd)
   ("M-f" . consult-find)
   ("b" . consult-buffer)
   ("M-b" . consult-bookmark)
   )

  (setopt completion-in-region-function #'consult-completion-in-region
          consult-preview-key "C-o"
          consult-locate-args "plocate"
          register-preview-delay 0.5
          register-preview-function #'consult-register-format
          xref-show-xrefs-function #'consult-xref
          xref-show-definitions-function #'consult-xref)

  (add-hook 'completion-list-mode-hook #'consult-preview-at-point-mode)
  (advice-add 'register-preview :override #'consult-register-window)
  (:when-loaded
    (consult-customize
     consult-theme
     consult-ripgrep consult-git-grep consult-grep
     consult-bookmark consult-recent-file consult-xref
     consult-source-bookmark consult-source-recent-file
     consult-source-project-recent-file
     :preview-key '(:debounce 0.2 any))
    (consult-customize consult-source-recent-file :hidden t)
    (setopt consult-narrow-key "M-o")
    )
  )
```
