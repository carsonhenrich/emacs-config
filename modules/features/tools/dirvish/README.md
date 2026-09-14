
# Setup [Dirvish](elisp:(consult-gh "alexluigit/dirvish"))

Improved dired, this one is definitely a quality of life package but having used this package the ability to preview many different filetypes and fully replace my file explorer is too good to give up.

```emacs-lisp
(setup (:package dirvish)
  (:require-incrementally)
  (:hook #'toggle-hide-cursor)
  ;; Dependencies https://github.com/alexluigit/dirvish/blob/main/docs/CUSTOMIZING.org#install-dependencies-for-an-enhanced-preview-experience
  (:nixpkgs
   "vips"
   "epub-thumbnailer"
   "ffmpegthumbnailer"
   "mediainfo"
   "imagemagick"
   "p7zip"
   "poppler"
   )

  (:bind
   ch/apps-prefix-map
   "f"    #'dirvish-side
   "C-f" #'dirvish
   )

  (:set
   dirvish-side-auto-close t
   dirvish-reuse-session t
   dirvish-peek-key 'any
   dirvish-large-directory-threshold 50000
   dirvish-subtree-state-style 'nerd

   dirvish-mode-line-format '(:left (sort symlink) :right (omit yank index))
   dirvish-attributes '(nerd-icons file-time file-size collapse subtree-state vc-state git-msg)
   dirvish-path-separators (list
                            (format "  %s " (nerd-icons-codicon "nf-cod-home"))
                            (format "  %s " (nerd-icons-codicon "nf-cod-root_folder"))
                            (format " %s " (nerd-icons-faicon "nf-fa-angle_right")))
   dirvish-emerge-groups '(("Directories"  (predicate .  directories))
                           ("Symlinks"     (predicate .  symlinks))
                           ("Plaintext"    (extensions "md" "txt" "org"))
                           ("Documents"    (extensions "pdf" "tex" "bib" "epub"))
                           ("Video"        (extensions "mp4" "mkv" "webm"))
                           ("Pictures"     (extensions "jpg" "png" "svg" "gif"))
                           ("Audio"        (extensions "mp3" "flac" "wav" "ape" "aac"))
                           ("Archives"     (extensions "gz" "rar" "zip"))
                           )
   dirvish-quick-access-entries
   (mapcar (lambda (item) (list (nth 0 item) (expand-file-name (nth 1 item)) (nth 2 item)))
           '(("h" "~/"                "Home")
             ("H" "~/.config/hive"    "Hive")
             ("o" "~/org"             "Org")
             ("d" "~/Downloads/"      "Downloads")
             ("D" "~/Desktop/"        "Desktop")))
   )

  (:once-loaded
        (dirvish-override-dired-mode)
        (dirvish-peek-mode)
        (dirvish-side-follow-mode)

    (:bind
     "TAB"     #'dirvish-subtree-toggle
     "M-n"     #'dired-next-dirline
     "I"       #'dired-insert-subdir
     "K"       #'dired-kill-subdir
     "M-p"     #'dired-prev-dirline
     "b"       #'dired-up-directory
     "M-f"     #'dirvish-history-go-forward
     "M-b"     #'dirvish-history-go-backward
     "C-c ^"   #'dirvish-quicksort
     "C-c C-w" #'wdired-change-to-wdired-mode
     "C-c C-b" #'dirvish-quick-access
     "C-c C-r" #'dirvish-mark-menu
     "C-c C-e" #'dirvish-emerge-menu
     "C-c C-f" #'dirvish-file-info-menu
     "C-c C-t" #'dirvish-layout-switch
     "C-c C-y" #'dirvish-yank-menu
     "C-c C-n" #'dirvish-narrow
     "C-c C-v" #'dirvish-vc-menu
     "C-c C-l" #'dirvish-ls-switches-menu
     "C-c C-s" #'dirvish-setup-menu
     "C-c C-j" #'dirvish-fd-jump
     "C-c C-=" #'dirvish-total-file-size
     )

        (dirvish-define-preview eza (file)
      "Use `eza' to generate directory preview."
      :require ("eza") ; tell Dirvish to check if we have the executable
      (when (file-directory-p file) ; we only interest in directories here
        `(shell . ("eza" "-al" "--color=always" "--icons=always"
                   "--group-directories-first" ,file))))

    (push 'eza dirvish-preview-dispatchers))
  )
```
