- [Set notmuch.el as Mail Client](#sec-1)
- [[View HTML MIME Parts in Xwidgets](https://www.reddit.com/r/emacs/comments/1knr564/display_html_emails_in_xwidgeteaf_with_notmuch_no/)](#sec-2)
- [Open EML Files](#sec-3)
- [`senadmail-program` -> [Lieer](https://github.com/gauteh/lieer/wiki/Emacs-and-Lieer), for Gmail Accounts](#sec-4)
- [Custom Tag Change Groups](#sec-5)
- [Address Completion Using Corfu](#sec-6)
- [Override notmuch-tag-format-tags](#sec-7)
- [Setup [notmuch.el](https:notmuchmail.org/notmuch-emacs)](#sec-8)
- [Setup [publicimageltd/notmuch-bookmarks](https://github.com/publicimageltd/notmuch-bookmarks)](#sec-9)
- [Setup [tarsius/notmuch-addr](https://github.com/tarsius/notmuch-addr)](#sec-10)
- [Setup [protesilaos/notmuch-indicator](https://github.com/protesilaos/notmuch-indicator)](#sec-11)
- [Capture Emails to Agenda](#sec-12)
- [Setup [tarsius/ol-notmuch](https://github.com/tarsius/ol-notmuch)](#sec-13)
- [HOLD Setup [tarsius/notmuch-transient](https://github.com/tarsius/notmuch-transient)](#sec-14)


# Set notmuch.el as Mail Client     :early:<a id="sec-1"></a>

Done as part of the early config to ensure it happens before anything (namely [org-msg](file:///home/carsonhenrich/Src/emacs-config/modules/features/workstation/org-msg/)) can depend upon it.

```emacs-lisp
(setq mail-user-agent 'notmuch-user-agent)
```

# [View HTML MIME Parts in Xwidgets](https://www.reddit.com/r/emacs/comments/1knr564/display_html_emails_in_xwidgeteaf_with_notmuch_no/)<a id="sec-2"></a>

```emacs-lisp
(defun ch/notmuch-display-email-in-xwidget ()
  "Display the HTML email content in xwidget-webkit.
  This function requires the current MIME part to be of type
  text/html. If the content is not HTML, it falls back to calling
  `notmuch-show-view-part'.  Similarly, if xwidget support is
  unavailable in the current Emacs build, it fallbacks to
  `notmuch-show-view-part'."
  (interactive)
  (if-let* ((mime-part (ignore-errors (notmuch-show-current-part-handle)))
            (is-html-mime (equal (caadr mime-part) "text/html"))
            (has-xwidget (featurep 'xwidget-internal)))
      (notmuch-show-apply-to-current-part-handle
       (lambda (handle)
         (let ((tempf (make-temp-file "notmuch"
                                      nil
                                      ".html"
                                      (with-current-buffer (car handle)
                                        (buffer-string)))))
           (xwidget-webkit-browse-url (concat "file://" tempf))
           (run-with-idle-timer 3 nil #'delete-file tempf))))
    (notmuch-show-view-part)))
```

# Open EML Files<a id="sec-3"></a>

Source: [gnus - How to open .eml files with mu4e? - Emacs Stack Exchange](https://emacs.stackexchange.com/questions/63932/how-to-open-eml-files-with-mu4e)

```emacs-lisp
(defun view-eml-as-gnus-group (file)
  "Open Gnus and create a Gnus group from EML FILE if
it does not already exist."
  (let* ((file-name (file-name-nondirectory file))
         (group-name (car (cl-member file-name gnus-group-list :test 'string-suffix-p))))
    (gnus)
    (if group-name
        (progn
          (message "Group '%s' already exists." group-name)
          (gnus-group-jump-to-group group-name))  ;; Enter the existing group
      (progn
        (gnus-group-make-doc-group file nil)  ;; Create the group
        ))))

(define-derived-mode eml-mode fundamental-mode "EML"
  "Major mode for editing .eml files."
  (local-set-key (kbd "C-c C-c") 'view-eml-buffer-file-in-gnus))
(add-to-list 'auto-mode-alist '("\\.eml\\'" . eml-mode))
(defun view-eml-buffer-file-in-gnus ()
  "View EML buffer file in Gnus."
  (interactive)
  (view-eml-as-gnus-group (buffer-file-name)))
```

# `senadmail-program` -> [Lieer](https://github.com/gauteh/lieer/wiki/Emacs-and-Lieer), for Gmail Accounts<a id="sec-4"></a>

```emacs-lisp
(defcustom ch/address-to-maildir-alist ()
  "An `alist' mapping notmuch From: addresses to their maildir."
  :type '(alist :key-type string
                                :value-type directory)
  )

(defun ch/notmuch-sendmail-setup ()
  (let* ((from (message-fetch-field "from"))
                 (address (if (s-contains? "<" from)
                                          (cadr (s-match (rx "<" (group (* (not "@"))"@" (* anything)) ">") from ))
                                        from))
                 )
        (if (s-matches? thing-at-point-email-regexp address)
                (let ((maildir (or (expand-file-name address (getenv "XDG_MAIL_DIR")) (alist-get address ch/address-to-maildir-alist))))
                  (if (and (not (eq nil maildir)) (file-exists-p maildir))
                          (if (file-exists-p (expand-file-name ".gmailieer.json" maildir))
                                  (setq-local
                                   sendmail-program "gmi"
                                   notmuch-fcc-dirs 'nil ;; Don't save sent emails to disk (gmail will ensure they sync back)
                                   message-sendmail-extra-arguments `("send" "--quiet" "-t" "-C" ,maildir)
                                   )
                                (setq-local
                                 message-sendmail-extra-arguments `("-a" ,address)
                                 )
                                )
                        (message (concat "Cannot find maildir for address:" address))))
          (message (concat "Cannot get email address in from header.\nReceived:" address))
          )
        )
  )
(add-hook 'message-send-hook #'ch/notmuch-sendmail-setup)
```

# Custom Tag Change Groups<a id="sec-5"></a>

```emacs-lisp
(defcustom notmuch-trash-tags '("-inbox" "+trash")
  "List of tag changes to apply to a message or a thread when it is trashed.

Tags starting with \"+\" (or not starting with either \"+\" or
\"-\") in the list will be added, and tags starting with \"-\"
will be removed from the message or thread being archived.

For example, if you wanted to remove an \"inbox\" tag and add a
\"trash\" tag, you would set:
    (\"-inbox\" \"+trash\")"
  :type '(repeat string)
  :group 'notmuch-search
  :group 'notmuch-show)

(defcustom notmuch-spam-tags '("+spam" "-inbox")
  "List of tag changes to apply to a message or a thread when it is marked spam.

Tags starting with \"+\" (or not starting with either \"+\" or
\"-\") in the list will be added, and tags starting with \"-\"
will be removed from the message or thread being archived.

For example, if you wanted to remove an \"inbox\" tag and add a
\"spam\" tag, you would set:
    (\"-inbox\" \"+spam\")"
  :type '(repeat string)
  :group 'notmuch-search
  :group 'notmuch-show)

(defcustom notmuch-flag-tags '("+flagged")
  "List of tag changes to apply to a message or a thread when it is flagged.

Tags starting with \"+\" (or not starting with either \"+\" or
\"-\") in the list will be added, and tags starting with \"-\"
will be removed from the message or thread being archived.

For example, if you wanted to remove an \"inbox\" tag and add a
\"flagged\" tag, you would set:
    (\"-inbox\" \"+flagged\")"
  :type '(repeat string)
  :group 'notmuch-search
  :group 'notmuch-show)
```

# Address Completion Using Corfu<a id="sec-6"></a>

```emacs-lisp
(defun company-grab (regexp &optional expression limit)
  (when (looking-back regexp limit)
    (or (match-string-no-properties (or expression 0)) "")))

(defun ch/notmuch-company-cape (command &optional arg &rest _ignore)
  "`company-mode' completion back-end for `notmuch'."
  (interactive (list 'interactive))
  (let ((case-fold-search t)
                (completion-ignore-case t))
    (cl-case command
      (prefix (and (or (derived-mode-p 'message-mode)
                                           (derived-mode-p 'org-msg-edit-mode))
                                   (looking-back
                                        (concat notmuch-address-completion-headers-regexp ".*")
                                        (line-beginning-position))
                   (setq notmuch-company-last-prefix
                                                 (company-grab "[:,][ \t]*\\(.*\\)" 1 (point-at-bol)))))
      (candidates (cond
                                   ((notmuch-address--harvest-ready)
                                        ;; Update harvested addressed from time to time
                                        (notmuch-address-harvest-trigger)
                                        (notmuch-address-matching arg))
                                   (t
                                        (cons :async
                                                  (lambda (callback)
                                                        ;; First run quick asynchronous harvest
                                                        ;; based on what the user entered so far
                                                        (notmuch-address-harvest
                                                         arg nil
                                                         (lambda (_proc _event)
                                                           (funcall callback (notmuch-address-matching arg))
                                                           ;; Then start the (potentially long-running)
                                                           ;; full asynchronous harvest if necessary
                                                           (notmuch-address-harvest-trigger))))))))
      (match (if (string-match notmuch-company-last-prefix arg)
                                 (match-end 0)
                           0))
      (post-completion
       (run-hook-with-args 'notmuch-address-post-completion-functions arg))
      (no-cache t))))
```

# Override notmuch-tag-format-tags<a id="sec-7"></a>

```emacs-lisp
(defun ch/notmuch-tag-format-tags (tags orig-tags &optional face)
  "Return a string representing formatted TAGS."
  (let ((face (or face 'notmuch-tag-face))
                (all-tags   (delete-dups (append tags orig-tags nil))))
    (notmuch-apply-face
     (mapconcat #'identity
                                (sort ;; Sort in reverse order the output of the tag formatting, this means any icons will come first
                                 ;; nil indicates that the tag was deliberately hidden
                                 (delq nil (mapcar (apply-partially #'notmuch-tag-format-tag tags orig-tags)
                                                                   all-tags)) #'string>)
                                " ")
     face
     t)))

(advice-add 'notmuch-tag-format-tags :override #'ch/notmuch-tag-format-tags)
```

# Setup [notmuch.el](https:notmuchmail.org/notmuch-emacs)<a id="sec-8"></a>

```emacs-lisp
(setup (:package notmuch)
  (:nixpkgs "lieer")
  (:hook 'notmuch-mua-send-hook
                 '(notmuch-mua-subject-check
                   notmuch-mua-attachment-check
                   ))
  (:hook 'org-msg-edit-mode-hook
                 (lambda ()
                   (make-local-variable 'completion-at-point-functions)
                   (add-to-list 'completion-at-point-functions (cape-company-to-capf 'ch/notmuch-company-cape))
                   )
                 )
  (:bind
   (ch/apps-prefix-map
    "m" #'notmuch
    "C-m" #'notmuch-mua-mail
    )
   (ch/search-prefix-map
    "m" #'notmuch-search
    "M-m" #'notmuch-tree
    )
   )

  (:face notmuch-search-trash-face ((t :inherit shadow))
         notmuch-search-flagged-face ((t :foreground unspecified :slant  italic :box (:line-width (1 . 1) :color "tan1" :style flat-button)))
         notmuch-search-unread-face  ((t :weight bold :box (:line-width (1 . 1) :color "red3" :style flat-button)))
                 )
  (:once-loaded
        (org-msg-mode)
        (:unbind
     (notmuch-tree-mode-map "E" "Z")
     (notmuch-search-mode-map "E" "Z")
     (notmuch-tree-outline-mode-map "C-M-i")
         )
        (:bind
         ((list notmuch-show-mode-map)
          "'" #'link-hint-open-link)
         ((list notmuch-show-part-map)
      "x" #'ch/notmuch-display-email-in-xwidget)
         ((list notmuch-tree-mode-map)
      "l" #'notmuch-tree-tag
      "/" #'notmuch-tree-filter
      "e" #'notmuch-tree-edit-search
      "Z" #'notmuch-search-from-tree-current-query
      )
         ((list notmuch-search-mode-map)
      "l" #'notmuch-search-tag
      "/" #'notmuch-search-filter
      "e" #'notmuch-search-edit-search
      "Z" #'notmuch-tree-from-search-current-query
      )
         ((list notmuch-tree-outline-mode-map)
      "<backtab>" #'outline-cycle-buffer
      )
         )
        )

  (:set mail~-user-agent 'notmuch-user-agent
                message-kill-buffer-on-exit 't
                send-mail-function #'sendmail-send-it
                notmuch-address-internal-completion '(received nil)
                notmuch-show-elide-non-matching-messages nil
                notmuch-show-logo nil
                notmuch-show-depth-limit nil
                notmuch-show-height-limit nil
                notmuch-show-part-button-default-action 'notmuch-show-interactively-view-part
                notmuch-show-imenu-indent t
                notmuch-show-indent-multipart t
                notmuch-show-indent-messages-width 1
                notmuch-always-prompt-for-sender t
                notmuch-show-all-multipart/alternative-parts nil
                notmuch-mua-compose-in 'new-window
                notmuch-show-all-tags-list t
                notmuch-show-all-tags-list t
                notmuch-tree-outline-enabled t
                notmuch-show-relative-dates t
                notmuch-tree-outline-auto-close t
                notmuch-tree-outline-open-on-next t
                notmuch-message-headers '("Subject" "To" "Cc" "Date")
                notmuch-hello-thousands-separator ","
                notmuch-search-oldest-first 'nil
                notmuch-fcc-dirs nil
                notmuch-show-mark-read-tags '("-unread")
                notmuch-archive-tags '("-inbox")
                notmuch-search-result-format '(("date" . "%-12s ") ("count" . "%-7s")  ("tags" . " %-30.30s ") ("authors" . "%-40s") ("subject" . " %-s"))
                notmuch-tree-result-format '(("date" . "%-12s ") ("tags" . " %-30.30s ") ("authors" . "%-40s") ((("tree" . "%-s") ("subject" . " %-s")) . "%-s"))
                notmuch-unthreaded-result-format '(("date" . "%-12s ") ("tags" . " %-30.30s ") ("authors" . "%-40s") ("subject" . " %-s"))
                notmuch-search-line-faces
                '(("unread" . notmuch-search-unread-face)
          ("flagged" . notmuch-search-flagged-face)
          ("trash" . notmuch-search-trash-face)
          )
                notmuch-tagging-keys
                '(("a" notmuch-archive-tags "Archive")
          ("r" notmuch-show-mark-read-tags "Mark read")
          ("f" notmuch-flag-tags "Flag")
          ("s" notmuch-spam-tags "Mark as spam")
          ("d" notmuch-trash-tags "Trash")
          )
                notmuch-saved-searches
                '((:name "inbox" :query "tag:inbox" :key "i")
          (:name "unread" :query "tag:unread AND tag:inbox" :key "u")
          (:name "flagged" :query "tag:flagged" :key "f")
          (:name "sent" :query "tag:sent":key "s")
          (:name "drafts" :query "tag:draft" :key "d")
          (:name "all mail" :query "*" :key "a")
          (:name "junk" :query "tag:spam" :key "j")
          (:name "trash" :query "tag:trash" :key "t")
          )
                )
  (:once "nerd-icons"
        (:set notmuch-tag-formats
                  `(;; Don't Display
                        ("in_.*") ;; WARN:
                        ("in/.*")
                        ("lists/.*")
                        ;; Stars
                        ("blue_star"     (propertize (nerd-icons-faicon "nf-fa-star")                 'face '(:foreground "blue")))
                        ("green_star"    (propertize (nerd-icons-faicon "nf-fa-star")                 'face '(:foreground "green")))
                        ("orange_star"   (propertize (nerd-icons-faicon "nf-fa-star")                 'face '(:foreground "orange")))
                        ("purple_star"   (propertize (nerd-icons-faicon "nf-fa-star")                 'face '(:foreground "purple")))
                        ("red_star"      (propertize (nerd-icons-faicon "nf-fa-star")                 'face '(:foreground "red")))
                        ("yellow_star"   (propertize (nerd-icons-faicon "nf-fa-star")                 'face '(:foreground "yellow")))
                        ;; Circles
                        ("blue_circle"   (propertize (nerd-icons-faicon "nf-fa-circle")               'face '(:foreground "blue")))
                        ("green_circle"  (propertize (nerd-icons-faicon "nf-fa-circle")               'face '(:foreground "green")))
                        ("orange_circle" (propertize (nerd-icons-faicon "nf-fa-circle")               'face '(:foreground "orange")))
                        ("purple_circle" (propertize (nerd-icons-faicon "nf-fa-circle")               'face '(:foreground "purple")))
                        ("red_circle"    (propertize (nerd-icons-faicon "nf-fa-circle")               'face '(:foreground "red")))
                        ("yellow_circle" (propertize (nerd-icons-faicon "nf-fa-circle")               'face '(:foreground "yellow")))
                        ;; Special
                        ("new"           (propertize (nerd-icons-mdicon "nf-md-plus_box")             'face '(:foreground "red")))
                        ("trash"         (propertize (nerd-icons-faicon "nf-fa-trash")                'face '(:foreground "grey")))
                        ("spam"          (propertize (nerd-icons-faicon "nf-fa-poop")                 'face '(:foreground "brown")))
                        ("unread"        (propertize (nerd-icons-mdicon "nf-md-email")                'face '(:foreground "DarkRed")))
                        ("inbox"         (propertize (nerd-icons-mdicon "nf-md-inbox_full")           'face '(:foreground "orange")))
                        ("important"     (propertize (nerd-icons-faicon "nf-fa-exclamation_triangle") 'face '(:foreground "gold")))
                        ("flagged"       (propertize (nerd-icons-mdicon "nf-md-flag")                 'face '(:foreground "tomato")))
                        ("attachment"    (propertize (nerd-icons-faicon "nf-fa-paperclip")            'face '(:foreground "azure4")))
                        ("sent"          (propertize (nerd-icons-mdicon "nf-md-email_send")           'face '(:foreground "green3")))
                        ("passed"        (propertize (nerd-icons-faicon "nf-fa-mail_forward")         'face '(:foreground "green3")))
                        ("replied"       (propertize (nerd-icons-faicon "nf-fa-mail_reply")           'face '(:foreground "green3")))
                        ;; Categories
                        ("personal"      (propertize (nerd-icons-faicon "nf-fa-person")               'face '(:foreground "DarkOliveGreen")))
                        ("updates"       (propertize (nerd-icons-mdicon "nf-md-update")               'face '(:foreground "DarkOliveGreen")))
                        ("forums"        (propertize (nerd-icons-mdicon "nf-md-forum")                'face '(:foreground "DarkOliveGreen")))
                        ("social"        (propertize (nerd-icons-mdicon "nf-md-account_group")        'face '(:foreground "DarkOliveGreen")))
                        ("promotions"    (propertize (nerd-icons-mdicon "nf-md-shopping")             'face '(:foreground "DarkOliveGreen")))
                        ;; Other
                        ("lists"         (propertize (nerd-icons-faicon "nf-fa-list")                 'face '(:foreground "medium slate blue")))
                        ("to-me"         (propertize (nerd-icons-mdicon "nf-md-home_import_outline")  'face '(:foreground "medium violet red")))
                        )
                  )
        )
  )
```

# Setup [publicimageltd/notmuch-bookmarks](https://github.com/publicimageltd/notmuch-bookmarks)<a id="sec-9"></a>

```emacs-lisp
(setup (:package notmuch-bookmarks)
  (:once "notmuch"
        (notmuch-bookmarks-mode)
        (notmuch-bookmarks-annotation-mode)
        )
  )
```

# Setup [tarsius/notmuch-addr](https://github.com/tarsius/notmuch-addr)<a id="sec-10"></a>

```emacs-lisp
(setup (:package notmuch-addr)
  (:once "notmuch-address"
        (notmuch-addr-setup)))
```

# Setup [protesilaos/notmuch-indicator](https://github.com/protesilaos/notmuch-indicator)<a id="sec-11"></a>

> This package renders an indicator with an email count of the \`notmuch\` index on the Emacs mode line. The underlying mechanism is that of \`notmuch-count(1)\`, which is used to find the number of items that match the given search terms. In practice, the user can define one or more searches and display their counters. These form a string which realistically is like: \`@50 😱1000 ♥️0\` for unread messages, bills, and fan letters, respectively.
>
> -   Package name (GNU ELPA): \`notmuch-indicator\`
> -   Official manual: <https://protesilaos.com/emacs/notmuch-indicator>
> -   Change log: <https://protesilaos.com/emacs/notmuch-indicator-changelog>
> -   Git repositories:
>     -   GitHub: <https://github.com/protesilaos/notmuch-indicator>
>     -   GitLab: <https://gitlab.com/protesilaos/notmuch-indicator>
> -   Backronym: notmuch-&#x2026; Interested in Neatly Displayed Indicators that Count Any Terms Ordinarily Requested.

```emacs-lisp
(setup (:package notmuch-indicator)
  (:once "notmuch")
  (:set notmuch-indicator-refresh-count 60 ;; Refresh indicator every 60 seconds
                notmuch-indicator-hide-empty-counter 't
                notmuch-indicator-args '((:terms "tag:unread and tag:inbox" :label "📬")))
  )
```

# Capture Emails to Agenda<a id="sec-12"></a>

Function for correctly storing a link to an email courtesy of [emacs - Using org-capture-templates with mu4e - Stack Overflow](https://stackoverflow.com/questions/17254967/using-org-capture-templates-with-mu4e)

```emacs-lisp
(defun ch/org-capture-template-mail ()
  "The base template used by task templates"
  (concat "* %a%? :references:mail:\n"
                  ":PROPERTIES:\n"
                  ":CREATED:      %U\n"
                  ":STYLE:        %:type\n"
                  ":ROAM_REFS:    %a\n"
                  ":MESSAGE_DATE: %(org-insert-timestamp (org-encode-time (parse-time-string \"%:date\")) 't 't)\n"
                  ":MESSAGE_ID:   %:message-id\n"
                  ":SUBJECT:      %:subject\n"
                  ":FROM:         %:from\n"
                  ":TO:           %:to\n"
                  ":END:\n"
                  "%(ch/org-insert-string-as-quote \"%i\")\n"
                  ))
```

# Setup [tarsius/ol-notmuch](https://github.com/tarsius/ol-notmuch)<a id="sec-13"></a>

```emacs-lisp
(setup (:package ol-notmuch)
  (:require-once "notmuch")
  (:once "org-capture"
        (:set (append org-capture-templates-contexts) `("m" ((in-mode . ,(rx bos "notmuch-" (or "show" "tree") "-mode" eos))))
                  (append org-capture-templates) `("m" "Mail" entry (file ch/org-inbox-file)
                                                                                   ,(ch/org-capture-template-mail))
                  ))
  )
```

# HOLD Setup [tarsius/notmuch-transient](https://github.com/tarsius/notmuch-transient)<a id="sec-14"></a>

:CREATED: <span class="timestamp-wrapper"><span class="timestamp">[2026-07-07 Tue 10:37]</span></span>
