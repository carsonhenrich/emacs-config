- [Persistence](#sec-1)


# Persistence<a id="sec-1"></a>

Auto-revert, savehist, saveplace, recentf.

```emacs-lisp
;; Auto-revert for file watching
(setup autorevert
  (:with-mode global-auto-revert-mode
    (:hook-into 'after-init-hook))
  (setopt global-auto-revert-non-file-buffers t
          auto-revert-avoid-polling t)
  )
;; Save history, last location in a file, and recent files
(setup savehist
  (setopt savehist-additional-variables '(search-ring regexp-search-ring))
  (:when-loaded
    (savehist-mode 1))
  )

(setup saveplace
  (:with-mode save-place-mode
    (:hook-into 'after-init-hook))
  )

(setup recentf
  (:hook-into 'after-init-hook)
  (setopt recentf-max-saved-items 500
          recentf-auto-cleanup 'never
          ;; Exclude the matching directories from recentf
          recentf-exclude (list
                           (rx bos (or
                                    (: "/nix/store/" (* anychar))
                                    (: (eval user-emacs-directory) (* anychar))
                                    )
                               eos))
          )
  )
```
