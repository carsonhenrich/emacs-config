- [Files](#sec-1)


# Files<a id="sec-1"></a>

File I/O, lock files, archives, and crypto.

```emacs-lisp
(setup arc-mode
  (:set archive-zip-extract '("unzip" "-q" "-p")))
(setup epg-config
  (setopt epg-pinentry-mode 'loopback))
;; Lock Files to prevent outside editing
(setup filelock.c
  (setopt create-lockfiles nil ;; No lockfiles
          )
  )

;; Low-level setup of filesystem access
(setup fileio.c
  (setopt delete-by-moving-to-trash t)
  )

;; Defines Emacs filesystem functions
(setup files
  (setopt large-file-warning-threshold 50000000
          make-backup-files  nil ;; No backups, that's what version control is for
          confirm-kill-emacs #'yes-or-no-p ;; Confirm on kill emacs
          safe-local-variable-values '((buffer-read-only . 1))
          )
  )
```
