Comprehensive Org mode setup for note-taking, task management, and literate programming.

# Core Org Mode Setup

```emacs-lisp
;; Org mode configuration
(defun ch/fix-org-block-background ()
  "Setup blocks to match the background"
  (set-face-background 'org-block (face-background 'default))
  (set-face-background 'org-block-begin-line (face-background 'default))
  (set-face-background 'org-block-end-line (face-background 'default)))

(advice-add 'consult-org-clock-goto :before (lambda (&optional _select) (other-window-prefix)) '((name . other-window-prefix-wrapped)))

(defun ch/org-clock-add-note (&optional select)
  "Use `consult-org-clock-goto' add a note to a recently clocked-in item.

  See `consult-org-clock-goto' help for usage of SELECT, adds notes using `org-add-note'."
  (interactive)
  (save-window-excursion (consult-org-clock-goto select)
                         (org-add-note)))
(defcustom ch/org-agenda-habit-file (expand-file-name "habits.org" org-directory)
  "The file in which habits should be stored"
  :type 'file)

(setopt org-default-notes-file (expand-file-name "inbox.org" org-directory))
(defcustom ch/org-inbox-file org-default-notes-file
  "The file in which notes should be captured"
  :type 'file)

(setup (:package org
                 org-contrib
                 )
  (:hook #'ch/fix-org-block-background
         #'stripe-table-mode
         )
  (:hook '(org-clock-goto-hook org-agenda-after-show-hook)
         '(org-narrow-to-subtree org-show-all)
         )
  ;; Autosave org files as often as possible
  (:hook 'org-after-refile-insert #'save-buffer)
  (:hook '(org-clock-in-hook
           org-clock-out-hook
           auto-save-hook
           )
         #'org-save-all-org-buffers)
  (:autoload org-store-link
    org-agenda
    org-capture
    )
  (:bind global-map
         "C-c l"       #'org-store-link
         "C-c C-l"     #'org-insert-link
         "C-c a"       #'org-agenda
         "C-c c"       #'org-capture
         "C-c t"       (setq ch/org-clock-prefix-map (make-sparse-keymap))
         )
  (:bind
   (org-mode-map
    "C-c C-y" (setq ch/org-insert-prefix-map (make-sparse-keymap))
    "C-c C-v" (setq ch/org-babel-prefix-map (make-sparse-keymap))
    "C-,"         #'nil
    "C-'"         #'nil
    "M-n"         #'org-next-visible-heading
    "M-p"         #'org-previous-visible-heading
    "C-c M-h"     #'outline-up-heading
    "C-c M-n"     #'org-next-visible-heading
    "C-c M-p"     #'org-previous-visible-heading
    "C-c C-a"     #'org-attach
    "C-c C-q"     #'org-set-tags-command
    "C-c C-z"     #'org-add-note
    "C-c C-s"     #'org-schedule
    "C-c C-d"     #'org-deadline
    "C-c C-t"     #'org-todo
    "C-c C-;"     #'org-id-get-create
    "C-c C-x p"   #'org-set-property
    "C-c C-x C-d" #'org-decrypt-entry
    "C-c C-x C-f" #'org-emphasize
    "C-c C-x M-d" #'org-encrypt-entry
    "C-c C-e"     #'org-export-dispatch
    "C-c ^"       #'org-sort
    "C-c ,"       #'org-priority
    "C-c <"       #'org-set-effort
    "C-c ."       #'org-time-stamp
    "C-c C-."     #'org-time-stamp-inactive
    "C-c C-w"     #'org-refile
    "C-c C-M-w"   #'org-refile-reverse
    )
   (ch/org-clock-prefix-map
    "e"           #'org-clock-modify-effort-estimate
    "d"           #'org-clock-display
    "j"           #'org-clock-goto
    "k"           #'org-clock-cancel
    "l"           #'org-clock-in-last
    "i"           #'org-clock-in
    "o"           #'org-clock-out
    "r"           #'org-resolve-clocks
    "C-t"         #'org-timer-item
    "t"           #'org-timer
    "z"           #'ch/org-clock-add-note
    ";"           #'org-timer-pause-or-continue
    "//"          #'org-timer-set-timer
    ","           #'org-timer-start
    "."           #'org-timer-stop)
   (ch/notes-prefix-map "C-l" #'org-store-link)
   (ch/org-insert-prefix-map
    "x"           #'org-dynamic-block-insert-dblock
    "d"           #'org-insert-drawer
    "@"           #'org-cite-insert
    "<"           #'org-insert-structure-template
    "|"           #'org-table-create-or-convert-from-region
    "l"           #'org-insert-link
    "M-l"         #'org-insert-last-stored-link
    "C-M-l"       #'org-insert-all-links
    )
   )
  (bind-keys
   :repeat-map org-mode-block-repeat-map
   ("b"           . org-previous-block)
   ("f"           . org-next-block)
   ("M-f"         . org-previous-block)
   ("M-b"         . org-next-block)
   :repeat-map org-mode-link-repeat-map
   ("p"           . org-previous-link)
   ("n"           . org-next-link)
   ("C-p"         . org-previous-link)
   ("C-n"         . org-next-link)
   :repeat-map org-mode-element-repeat-map
   ("<tab>"       . org-cycle)
   ("<backtab>"   . org-shifttab)
   ("^"           . org-up-element)
   ("_"           . org-down-element)
   ("C-^"         . org-up-element)
   ("C-_"         . org-down-element)
   :repeat-map org-mode-heading-repeat-map
   ("<tab>"       . org-cycle)
   ("<backtab>"   . org-shifttab)
   ("u"           . outline-up-heading)
   ("n"           . org-next-visible-heading)
   ("p"           . org-previous-visible-heading)
   )

  ;; WARN: Must have xdg-freedesktop-sounds installed system-wide
  (:set org-clock-sound "/run/current-system/sw/share/sounds/freedesktop/stereo/complete.oga"
        org-confirm-elisp-link-function nil
        org-latex-caption-above nil
        org-archive-location "./archive/%s_archive::"
        org-return-follows-link t
        org-insert-heading-respect-content nil
        org-catch-invisible-edits 'show-and-error
        org-read-date-prefer-future nil
        org-src-preserve-indentation t
        org-enforce-todo-checkbox-dependencies t
        org-enforce-todo-dependencies t
        org-hide-leading-stars t
        org-auto-align-tags t
        org-tags-column 0
        org-tags-sort-function 'org-string<
        org-ellipsis "…"
        org-cycle-inline-images-display t
        ;; Massively slows down preview
        org-startup-with-latex-preview nil
        org-startup-with-inline-images nil
        org-startup-indented t
        org-startup-folded 'show2levels
        org-hide-emphasis-markers t
        org-pretty-entities t
        org-pretty-entities-include-sub-superscripts nil
        org-id-method 'ts
        org-export-with-toc nil
                org-export-with-sub-superscripts '{}
        )

  (:once "org-capture"
    (:set (append* org-capture-templates)
          `(("c" "Capture" entry
                         (file ch/org-inbox-file)
                         ,(concat "* %?"
                      "\n:PROPERTIES:"
                      "\n:CREATED: %U"
                      "\n:END:"
                      "\n\n"
                      "%(unless (string-empty-p \"%i\") \"#+begin_quote\n%i\n#+end_quote\n\n\")"
                      ))
                        ("w" "Web" entry
                         (file ch/org-inbox-file)
                         ,(concat "* %:annotation%? :references:web:"
                      "\n:PROPERTIES:"
                      "\n:CREATED: %U"
                                          "\n:ROAM_REFS: %:annotation"
                      "\n:END:"
                      "\n\n"
                      "%(unless (string-empty-p \"%i\") \"#+begin_quote\n%i\n#+end_quote\n\n\")"
                      ))
                        ;; `("h" "Habit" entry (file ,ch/org-agenda-habit-file)
                        ;;   ,(concat "* TODO %?"
                        ;;            "\nSCHEDULED: %(let* ((start (org-read-date nil 't nil \"Enter the First Occurrence\" (current-time)))
                        ;;                                       (format (org-time-stamp-format (and (boundp 'org-time-was-given) org-time-was-given) 'no-brackets))
                        ;;                                       (repeater \"%^{Specify Repeater|+1w|+1w|++1w|.+1w}\")
                        ;;                                       )
                        ;;                                  (concat \"<\" (format-time-string format start) \" \" repeater \">\"))"
                        ;;            "\n:PROPERTIES:"
                        ;;            "\n:CREATED: %U"
                        ;;            "\n:STYLE: habit"
                        ;;            "\n:END:"
                        ;;            "\n%i\n")
                        ;;   :empty-lines 1)
                        )
                  )
    )
  (:once "ox-extras" (ox-extras-activate '(latex-header-blocks ignore-headlines)))
  (:once-loaded
    (:require-incrementally
      org-protocol
      org-capture
      org-eldoc
      ox-groff
      ox-extra
      ol-bookmark
      ol-elisp-symbol
      ol-man
      )
    )
  )
```

# Org Mode Appearance

## Org Appear - Toggle Visibility of Markup Elements

```emacs-lisp
(setup (:package org-appear)
  (:hook-into 'org-mode-hook)
  (:set org-appear-autolinks      t
        org-appear-autoemphasis   t
        org-appear-autoentities   t
        org-appear-autokeywords   t
        org-appear-autosubmarkers t
        )
  )
```

## Org Modern - Prettier Org-mode

```emacs-lisp
(setup (:package org-modern)
  (:hook-into 'org-mode-hook)
  (:hook 'org-agenda-finalize-hook  #'org-modern-agenda)
  (:set org-modern-hide-stars nil
        org-modern-star 'fold
        org-modern-table nil
        org-modern-block-name '(" " . " ") ; or other chars; so top bracket is drawn promptly
        org-modern-list
        '((?- . "-")
          (?* . "•")
          (?+ . "‣"))
        org-modern-priority
        '((?A . " ")
          (?B . " ")
          (?C . " ")
          (?D . " ")
          (?E . " "))
        )
  (:once "catppuccin-theme"
        (:set
         org-modern-todo-faces
     `(("TODO"   :background ,(catppuccin-color 'base)     :foreground ,(catppuccin-color 'sapphire))
           ("NEXT"   :background ,(catppuccin-color 'base)     :foreground ,(catppuccin-color 'teal))
           ("HOLD"   :background ,(catppuccin-color 'surface2) :foreground ,(catppuccin-color 'lavender))
           ("DONE"   :background ,(catppuccin-color 'base)     :foreground ,(catppuccin-color 'green))
           ("KILL"   :background ,(catppuccin-color 'base)     :foreground ,(catppuccin-color 'red))
           )
         ))
  )

;; Org modern indent - pretty code blocks in org-indent-mode
(setup (:package org-modern-indent)
  (:load-after org-modern)
  (:hook 'org-mode-hook #'org-modern-indent-mode)
  )
```

# Agenda

## Bulk Functions

```emacs-lisp
(defmacro ch/def-org-agenda-bulk-function (command &optional arglist docstring)
  "define a proxy for COMMAND that operates on org headlines for use in
  `org-agenda-bulk-custom-functions'"
  (let* ;; unquote
      ((cmd (if (memq (car-safe command) '(quote function))
                (cadr command)
              command))
       (args (if (equal (car-safe arglist) 'quote)
                 (cadr arglist)
               arglist))
       (name (intern (concat (symbol-name cmd) "-bulk"))))
    `(defun ,name ,args ,docstring
            (interactive)
            (org-agenda-check-no-diary)
            (org-agenda-maybe-loop
             (function ,cmd) nil nil nil
             (let* ((hdmarker (or (org-get-at-bol 'org-hd-marker)
                                  (org-agenda-error)))
                    (buffer (marker-buffer hdmarker))
                    (pos (marker-position hdmarker))
                    (inhibit-read-only t)
                    ) ;; newhead
               (org-with-remote-undo buffer
                 (with-current-buffer buffer
                   (widen)
                   (goto-char pos)
                   (org-fold-show-context 'agenda)
                   (if (and ',args ,@args)
                       (,cmd ,@arglist)
                     (call-interactively ',cmd)))))))))

(defun ch/org-agenda-mark-as-reviewed ()
  "Mark current selected items as 'reviewed' now."
  (interactive)
  (org-set-property "STATUS"  "reviewed")
  (org-set-property "REVIEWED" (format-time-string (org-time-stamp-format t t))))

(ch/def-org-agenda-bulk-function ch/org-agenda-mark-as-reviewed ())
(ch/def-org-agenda-bulk-function org-set-property (property value))

(defun org-agenda-refile-copy (&optional goto rfloc no-update)
  "Refile the item at point, while preserving the refiled subtree.

When called with `\\[universal-argument] \\[universal-argument]', \
go to the location of the last
refiled item.

When called with `\\[universal-argument] \\[universal-argument] \
\\[universal-argument]' prefix or when GOTO is 0, clear
the refile cache.

RFLOC can be a refile location obtained in a different way.

When NO-UPDATE is non-nil, don't redo the agenda buffer."
  (interactive "P")
  (cond
   ((member goto '(0 (64)))
    (org-refile-cache-clear))
   ((equal goto '(16))
    (org-refile-goto-last-stored))
   (t
    (let* ((buffer-orig (buffer-name))
           (marker (or (org-get-at-bol 'org-hd-marker)
                       (org-agenda-error)))
           (buffer (marker-buffer marker))
           ;; (pos (marker-position marker))
           (rfloc (or rfloc
                      (org-refile-get-location
                       (if goto "Goto" "Refile to") buffer
                       org-refile-allow-creating-parent-nodes))))
      (with-current-buffer buffer
        (org-with-wide-buffer
         (goto-char marker)
         (let ((org-agenda-buffer-name buffer-orig))
           (org-remove-subtree-entries-from-agenda))
         (let ((org-refile-keep t))
           (org-refile goto buffer rfloc "Copy")))))
    (unless no-update (org-agenda-redo)))))
```

## Setup org-habit

```emacs-lisp
(setup org-habit
  (:set org-habit-today-glyph ?!
        org-habit-completed-glyph ?+
                org-habit-graph-column (- 120 28)
        )
  )
```

### Resize Habit Graph to Window Size

```emacs-lisp
(defvar +org-habit-graph-padding 2)
(defvar +org-habit-min-width 30)
(defvar +org-habit-graph-window-ratio 0.25)
(defun +org-habit-resize-graph-h ()
  "Right align and resize the consistency graphs based on `+org-habit-graph-window-ratio'"
  (when (featurep 'org-habit)
    (let* ((total-days (float (+ org-habit-preceding-days org-habit-following-days)))
           (preceding-days-ratio (/ org-habit-preceding-days total-days))
           (graph-width (floor (* (window-width) +org-habit-graph-window-ratio)))
           (preceding-days (floor (* graph-width preceding-days-ratio)))
           (following-days (- graph-width preceding-days))
           (graph-column (- (window-width) (+ preceding-days following-days)))
           (graph-column-adjusted (if (> graph-column +org-habit-min-width)
                                      (- graph-column +org-habit-graph-padding)
                                    nil)))
      (setq-local org-habit-preceding-days preceding-days)
      (setq-local org-habit-following-days following-days)
      (setq-local org-habit-graph-column graph-column-adjusted))))
```

## Setup org-super-agenda

```emacs-lisp
(setup (:package org-super-agenda)
  (:hook 'org-agenda-mode-hook #'org-super-agenda-mode -100)
  (:hook #'writeroom-mode)
  (:set
   org-agenda-prefix-format '((agenda . "%-1i %?-12t%?-12s%?-6e") (todo . "  %-5e %-1i") (tags . "%-1i") (search . "%-1i"))
   org-agenda-custom-commands
   `(("a" "Agenda" agenda ""
      ((org-agenda-overriding-header "")
       (org-agenda-include-diary t)
       (org-deadline-warning-days 7)
       (org-agenda-span 'day)
       (org-super-agenda-groups
        '((:name "Inbox" :category "inbox" :order 3)
          (:name "Today" :time-grid t :tag "calendar")
          (:name "Habits" :habit t)
          (:discard (:todo "DONE" :todo "KILL"))
          (:name "Important" :priority "A" :priority "B")
          (:auto-todo t :order 4))
                ))
      (,(expand-file-name "org-agenda-export.html" org-directory))
      )
     ("t" "Tasks" alltodo ""
      ((org-super-agenda-groups
        '((:discard (:habit t :todo "DONE" :todo "KILL" :tag "habit" :scheduled t :deadline t))
          (:name "Important" :priority "A" :priority "B")
          (:name "Inbox" :category "inbox")
          (:ancestor-with-todo ("TODO" :nearestp t) :order 5)
          (:name "HOLD" :todo "HOLD" :order 100)
          (:auto-tags t :order 10)
          )))
      (,(expand-file-name "org-tasks-export.html" org-directory))
      ))
   )
  (:once "nerd-icons"
        (:set org-agenda-category-icon-alist
                  `(("journal" ,(nerd-icons-faicon "nf-fa-book" :height 1.0) nil nil :ascent center)
                        ("calendar" ,(nerd-icons-faicon "nf-fa-calendar" :height 1.0) nil nil :ascent center)
                        ("habit" ,(nerd-icons-faicon "nf-fa-repeat" :height 1.0) nil nil :ascent center)
                        ("meta" ,(nerd-icons-faicon "nf-fa-share_nodes" :height 1.0) nil nil :ascent center)
                        ("inbox" ,(nerd-icons-faicon "nf-fa-inbox" :height 1.0) nil nil :ascent center))
                  ))
  )
```

## Setup Org-Agenda

```emacs-lisp
(setup org-agenda
  (:require-once "org-mode")
  (:hook #'toggle-truncate-lines
                 #'mixed-pitch-mode)
  (:hook 'org-agenda-finalize-hook  #'+org-habit-resize-graph-h 90)
  (:bind global-map "C-c a" #'org-agenda)
  (:when-loaded
        (:bind "V" #'org-revert-all-org-buffers
                   "C-c M-w" #'org-agenda-refile-copy
                   ))

  (:set org-agenda-bulk-custom-functions (append org-agenda-bulk-custom-functions
                                                                                                 '((?Q org-agenda-set-property)
                                                                                                   (?R ch/org-agenda-mark-as-reviewed-bulk)
                                                                                                   (?P org-set-property-bulk)))
                org-agenda-skip-deadline-if-done t
                org-agenda-skip-scheduled-repeats-after-deadline t
                org-agenda-skip-deadline-prewarning-if-scheduled 'pre-scheduled
                org-agenda-skip-scheduled-delay-if-deadline 'post-deadline
                org-habit-show-habits-only-for-today nil
                org-refile-use-outline-path 'file
                org-outline-path-complete-in-steps nil
                org-agenda-start-day nil
                org-agenda-follow-indirect t
                org-agenda-log-mode-add-notes t
                org-agenda-log-mode-items '(closed clock)
                org-agenda-start-with-log-mode nil
                org-priority-highest ?A
                org-priority-default ?C
                org-priority-lowest  ?E
                org-agenda-restore-windows-after-quit t
                                                                                ; Log for everything and log it into a drawer
                org-log-refile 'time
                org-log-done 'time
                org-log-reschedule 'time
                org-log-redeadline 'time
                org-log-done-with-time t
                org-log-note-clock-out nil
                org-log-into-drawer t
                org-agenda-tags-column 0
                org-agenda-sticky t
                org-agenda-files (cl-pushnew org-directory org-agenda-files)
                org-modules (cl-pushnew 'org-habit org-modules)
                org-agenda-window-setup 'only-window
                org-agenda-skip-unavailable-files t
                org-agenda-inhibit-startup t
                ;; TODO This feels to organized for my note taking
                ;; org-global-properties
                ;; '(("STATUS_ALL"        . "DRAFT REVIEW FINAL")
                ;;    ("STYLE_ALL"         . "article source calendar journal note task habit event")
                ;;    ("SOURCE_TYPE_ALL"   . "in-person video audio paper book article document"))
                org-priority-faces '((?A . error)
                                                         (?B . warning)
                                                         (?C . success)
                                                         (?D . (:foreground "white" :weight "bold"))
                                                         (?E . shadow))

                org-refile-targets `((nil . (:maxlevel . 3))
                                                         (org-agenda-files . (:maxlevel . 3))
                                                         (,(defun ch/org-real-buffers () (org-buffer-list 'files t)) . (:maxlevel . 3))
                                                         )

                org-todo-keywords '((sequence "TODO(t)"
                                                                          "NEXT(n!/!)"
                                                                          "HOLD(h!/!)"
                                                                          "|"
                                                                          "DONE(d!)"
                                                                          "KILL(k!)")
                                                        )
                org-todo-keyword-faces '(("[ ]" . org-todo)
                                                                 ("[-]" . org-warning)
                                                                 ("[?]" . org-schedulued)
                                                                 ("[X]" . org-done)
                                                                 ("TODO" . org-todo)
                                                                 ("HOLD" . org-scheduled)
                                                                 ("NEXT" . org-warning)
                                                                 ("DONE" . org-done)
                                                                 ("KILL" . org-archived)
                                                                 ))
  )
```

# Org Babel

## Redisplay Images on Block Evaluation

Taken from the org-mode module from `doom-emacs` will redisplay images after running a code block, especially useful for `mermaid` blocks.

```emacs-lisp
(defun org-redisplay-inline-images-in-babel-result-h ()
  (unless (or
           ;; ...but not while emacs is exporting an org buffer (where
           ;; `org-display-inline-images' can be awfully slow).
           (bound-and-true-p org-export-current-backend)
           ;; ...and not while tangling org buffers (which happens in a temp
           ;; buffer where `buffer-file-name' is nil).
           (string-match-p "^ \\*temp" (buffer-name)))
    (save-excursion
      (when-let ((beg (org-babel-where-is-src-block-result))
                 (end (progn (goto-char beg) (forward-line) (org-babel-result-end))))
        (org-display-inline-images nil nil (min beg end) (max beg end))))))
```

## Setup Org-Babel

```emacs-lisp
(setup ob
  (:require-once "org-mode")
  (:hook 'org-babel-after-execute-hook #'org-redisplay-inline-images-in-babel-result-h)
  (:bind
   (org-src-mode-map "C-c C-c" #'org-edit-src-exit)
   (ch/org-babel-prefix-map
    "C-M-h" #'org-babel-mark-block
    "C-a"   #'org-babel-sha1-hash
    "C-b"   #'org-babel-execute-buffer
    "C-c"   #'org-babel-check-src-block
    "C-d"   #'org-babel-demarcate-block
    "C-e"   #'org-babel-execute-maybe
    "C-f"   #'org-babel-tangle-file
    "C-j"   #'org-babel-insert-header-arg
    "C-l"   #'org-babel-load-in-session
    "C-n"   #'org-babel-next-src-block
    "C-o"   #'org-babel-open-src-block-result
    "C-p"   #'org-babel-previous-src-block
    "C-r"   #'org-babel-goto-named-result
    "C-s"   #'org-babel-execute-subtree
    "C-t"   #'org-babel-tangle
    "C-u"   #'org-babel-goto-src-block-head
    "C-v"   #'org-babel-expand-src-block
    "C-x"   #'org-babel-do-key-sequence-in-edit-buffer
    "C-z"   #'org-babel-switch-to-session
    "I"     #'org-babel-view-src-block-info
    "TAB"   #'org-babel-view-src-block-info
    "a"     #'org-babel-sha1-hash
    "b"     #'org-babel-execute-buffer
    "c"     #'org-babel-check-src-block
    "d"     #'org-babel-demarcate-block
    "e"     #'org-babel-execute-maybe
    "f"     #'org-babel-tangle-file
    "g"     #'org-babel-goto-named-src-block
    "h"     #'org-babel-describe-bindings
    "i"     #'org-babel-lob-ingest
    "j"     #'org-babel-insert-header-arg
    "k"     #'org-babel-remove-result-one-or-many
    "l"     #'org-babel-load-in-session
    "o"     #'org-babel-open-src-block-result
    "r"     #'org-babel-goto-named-result
    "s"     #'org-babel-execute-subtree
    "t"     #'org-babel-tangle
    "u"     #'org-babel-goto-src-block-head
    "v"     #'org-babel-expand-src-block
    "x"     #'org-babel-do-key-sequence-in-edit-buffer
    "z"     #'org-babel-switch-to-session-with-code
        (:repeat "C-n"   #'org-babel-next-src-block
                         "C-p"   #'org-babel-previous-src-block
                         "n"     #'org-babel-next-src-block
                         "p"     #'org-babel-previous-src-block
                         ))
   )


  (advice-add #'org-babel-tangle--unbracketed-link
              :around (lambda (old-fun &rest args)
                        (let (org-link-parameters)
                          (s-replace "]" "\]"
                                     (s-replace "[" "\["
                                                (apply old-fun args)))
                          )))

  (setopt org-confirm-babel-evaluate nil ;; Don't ask when executing a code block
          org-babel-default-header-args '((:session . "none")
                                          (:results . "replace output")
                                          (:comments . "links")
                                          (:exports . "code")
                                          (:cache . "no")
                                          (:noweb . "yes")
                                          (:hlines . "no")
                                          (:tangle . "no")))
  )
```

# Export

## [kawabata/ox-pandoc](https://github.com/kawabata/ox-pandoc)

```emacs-lisp
(setup (:package ox-pandoc)
  (:nixpkgs "pandoc")
  (:load-after org))
```

# Org-Roam

```emacs-lisp
;; NOTE: remember that `insert-for-yank' and `yank-transform-functions' exist
(defun ch/org-insert-string-as-quote (string)
  (save-excursion
        (if (string-empty-p string) (insert "\n")  (format "#+begin_quote\n%s\n#+end_quote\n" string))
        )
  )

(defcustom ch/org-roam-file-header
  (concat "#+title: ${title}\n"
          "#+created: %U\n"
          )
  "Base file header which will be used for all captures with org-roam")

(setup (:package org-roam)
  (:require-incrementally)
  (:bind ch/notes-prefix-map
         "l" #'org-roam-buffer-toggle
         "f" #'org-roam-node-find
         "g" #'org-roam-graph
         "i" #'org-roam-node-insert
         "c" #'org-roam-capture
                 "w" #'org-roam-refile
         )
  (:set
   org-roam-directory (file-truename org-directory)
   (append* org-agenda-files) (mapcar (lambda (path) (expand-file-name path org-roam-directory)) '("inbox.org"
                                                                                                                                                                                                   "documents"
                                                                                                                                                                                                   "articles"
                                                                                                                                                                                                   "articles/journal" ;; TODO:
                                                                                                                                                                                                   "references"))
   org-roam-node-display-template (concat (propertize "${type:10} " 'face 'org-level-1) (propertize "${todo:8} " 'face 'org-todo) "${title:*} " (propertize "${tags:30}" 'face 'org-tag))
   org-roam-db-node-include-function (lambda () (not (-intersection '("ARCHIVED") (org-get-tags))))
   org-roam-capture-templates
   `(("a" "article" plain "%?"
      :if-new (file+head "articles/${slug}.org" ,(concat ch/org-roam-file-header "#+filetags: :articles:\n"))
      :unnarrowed t)
         ("r" "reference" plain "%?"
      :if-new (file+head "references/${title}.org" ,(concat ch/org-roam-file-header "#+filetags: :references:\n"))
          :unnarrowed t)
         ("d" "document" plain "%?"
          :if-new (file+head "documents/${title}.org" ,(concat ch/org-roam-file-header "#+filetags: :documents:\n"))
          :unnarrowed t))
   )
  (:once-loaded
        (org-roam-db-autosync-mode)
        (require 'org-roam-protocol)
        (cl-defmethod org-roam-node-type ((node org-roam-node))
          "Return the TYPE of NODE."
          (condition-case nil
                  (file-name-nondirectory
                   (directory-file-name
                        (file-name-directory
                         (file-relative-name (org-roam-node-file node) org-roam-directory))))
                (error ""))))
  )
```

# Setup [tarsius/orglink](elisp:(consult-gh "tarsius/orglink"))

Org links in non-org files.

```emacs-lisp
(setup (:package orglink)
  (:once "org"
    (global-orglink-mode))
  (:set orglink-activate-in-modes '(conf-mode prog-mode))
  )
```

# Setup [org-download](https://github.com/abo-abo/org-download)

```emacs-lisp
(setup (:package org-download)
  (:load-after org)
  (:nixpkgs "grim" "slurp")
  (add-hook 'dired-mode-hook #'org-download-enable)
  (bind-keys :map ch/org-insert-prefix-map
             ("s" . org-download-screenshot)
             ("y" . org-download-yank)
             ("C-y" . org-download-clipboard)
             )
  (setopt org-download-method 'attach
          org-download-heading-lvl nil
          org-download-timestamp "%Y%m%d-%H%M%S_"
          org-image-actual-width 300
          org-download-screenshot-method "grim -g \"$(slurp)\" %s"
          )
  )
```

# Annotations - [org-noter](https://github.com/org-noter/org-noter)

```emacs-lisp
(setup (:package org-noter)
  (:load-after nov
               pdf-tools)
  (bind-keys
   :map  ch/notes-prefix-map
   ("s" . org-noter)
   )
  (:with-feature pdf-tools
    (:when-loaded
      (bind-keys
       :map pdf-view-mode-map
       ("C-c C-;" . org-noter)
       ("C-c C-t" . org-noter-create-skeleton)
       ("C-c C-i" . org-noter-insert-note)
       ("C-c M-i" . org-noter-insert-precise-note)
       ("C-c C-;" . org-noter-sync-current-page-or-chapter)
       ("C-c C-n" . org-noter-sync-next-page-or-chapter)
       ("C-c C-p" . org-noter-sync-prev-page-or-chapter)
       ("C-c C-q" . org-noter-kill-session)
       )))
  (:when-loaded
    (bind-keys
     :map nov-mode-map
     ("C-c C-;" . org-noter)
     ("C-c C-t" . org-noter-create-skeleton)
     ("C-c C-i" . org-noter-insert-note)
     ("C-c M-i" . org-noter-insert-precise-note)
     ("C-c C-;" . org-noter-sync-current-page-or-chapter)
     ("C-c C-n" . org-noter-sync-next-page-or-chapter)
     ("C-c C-p" . org-noter-sync-prev-page-or-chapter)
     ("C-c C-q" . org-noter-kill-session)
     ))

  (setopt org-noter-notes-search-path
          (mapcar (lambda (x) (expand-file-name x org-directory))
                  '("notes"
                    "journal"
                    )))
  (:when-loaded
    (org-noter-enable-update-renames))
  )
```

# Consult Integration

## consult-org

```emacs-lisp
(defmacro consult-org-capture-target (match scope)
  "Choose a capture target interactively.
This function returns a value suitable for use as the `target' entry of
`org-capture-templates'.  MATCH and SCOPE are as in `org-map-entries'
and determine which entries are offered."
  `(list 'function
         (lambda ()
           (set-buffer (save-window-excursion
                         (consult-org-heading ,match ,scope)
                         (current-buffer))))))
(defcustom ch/consult-org-agenda-match nil
  "MATCH arg to pass to consult-org-heading when looking for agenda items")

(setup consult-org
  (:bind ch/search-prefix-map
         "a" (lambda () (interactive) (consult-org-agenda ch/consult-org-agenda-match))
         )
  (:once "org-mode" (:bind org-mode-map "M-s o" #'consult-org-heading))
  ;; WARN: This breaks the idea of independent notes/tasks, a link/reference would be better
  ;; (:once "org-capture"
  ;;   (:set (append org-capture-templates)
  ;;         `("a" "Agenda"
  ;;           entry ,(consult-org-capture-target ch/consult-org-agenda-match 'agenda)
  ;;           "* %?\n:PROPERTIES:\n:CREATED: %U\n:END:\n%i\n"
  ;;           :empty-lines 1
  ;;           :kill-buffer t)
  ;;         )
  ;;   )
  )
```

## [consult-org-clock](elisp:(consult-gh "overideal/consult-org-clock"))

```emacs-lisp
(defun consult-org-clock-agenda-predicate (entry)
  "Return non-nil if ENTRY belongs to no file or to an org agenda file."
  (let ((file (buffer-file-name (marker-buffer entry))))
    (or (not file) (org-agenda-file-p file))))

(setup (:package consult-org-clock)
  (setq consult-org-clock-predicate-secondary #'consult-org-clock-agenda-predicate)
  (bind-keys
   ("<remap> <org-clock-in>" . consult-org-clock)
   ("<remap> <org-clock-goto>" . consult-org-clock-goto)
   )
  )
```

## [consult-notes](https://github.com/mclear-tools/consult-notes)

```emacs-lisp
(setup (:package consult-notes)
  (:bind
   ch/search-prefix-map
   "n"   #'consult-notes
   "M-n" #'consult-notes-search-in-all-notes
   )

  (:set
   consult-notes-use-rg t
   (append embark-keymap-alist) '(notes . consult-notes-map))
  (setf (alist-get 'notes embark-exporters-alist) #'embark-export-dired)

  (:once-loaded
    (consult-notes-org-roam-mode)
    (:once "marginalia"
      (add-to-list 'marginalia-prompt-categories '("onotes" . notes))))
  )
```

# Setup Org-Transclusion

```emacs-lisp
(setup (:package org-transclusion
                                 org-transclusion-http)
  (:require-incrementally)
  (:hook 'org-transclusion-after-add-functions
                 #'(lambda (beg end)
                         (org-latex-preview '(16))
                         (org-display-inline-images 'includeLinked 'refresh beg end)))

  (:bind org-mode-map
        "C-c i" #'org-transclusion-transient-menu
    "C-c I"   #'org-transclusion-mode)
  (:set
   org-transclusion-add-all-on-activate 't
   org-transclusion-include-first-section 't
   ;;org-transclusion-open-source-display-action-list

   org-transclusion-exclude-elements '(property-drawer clock comment comment-block) ;; See `org-element-all-elements'
   org-transclusion-extensions '(org-transclusion-http
                                                                 org-transclusion-indent-mode
                                                                 org-transclusion-html
                                                                 org-transclusion-font-lock
                                                                 org-transclusion-src-lines
                                                                 )
   )
  (:once-loaded
        (org-transclusion-font-lock-mode +1)
        (org-transclusion-html-mode +1)
        (org-transclusion-src-lines-mode +1)
        (org-transclusion-indent-mode +1)
        )
  )
```

# Setup Org-ql

```emacs-lisp
(setup (:package org-roam-ql)
  )

(setup (:package websocket))
(setup (:package org-roam-ui)
    (:set org-roam-ui-sync-theme t
          org-roam-ui-follow t
          org-roam-ui-update-on-save t
          org-roam-ui-open-on-start t))
```
