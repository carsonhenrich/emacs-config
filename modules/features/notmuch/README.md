- [[View HTML MIME Parts in Xwidgets](https://www.reddit.com/r/emacs/comments/1knr564/display_html_emails_in_xwidgeteaf_with_notmuch_no/)](#sec-1)
- [Sending Mail with Lieer for Gmail Accounts](#sec-2)
- [Custom Tag Change Groups](#sec-3)
- [Faces](#sec-4)
- [Address Completion Using Corfu](#sec-5)
- [Override notmuch-tag-format-tags](#sec-6)
- [Setup [Notmuch.el](https:notmuchmail.org/notmuch-emacs)](#sec-7)


# [View HTML MIME Parts in Xwidgets](https://www.reddit.com/r/emacs/comments/1knr564/display_html_emails_in_xwidgeteaf_with_notmuch_no/)<a id="sec-1"></a>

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

# Sending Mail with Lieer for Gmail Accounts<a id="sec-2"></a>

```emacs-lisp
(defcustom ch/address-to-maildir-alist ()
  "An `alist' mapping notmuch From: addresses to their maildir."
  :type '(alist :key-type string
                                :value-type directory)
  )

(defun ch/notmuch-sendmail-lieer-setup ()
  (let* ((from (message-fetch-field "from"))
                 (address (if (s-contains? "<" from)
                                          (cadr (s-match (rx "<" (group (* (not "@"))"@" (* anything)) ">") from ))
                                        from))
                 )
        (if (s-matches? thing-at-point-email-regexp address)
                (let ((maildir (or (expand-file-name address (getenv "XDG_MAIL_DIR")) (alist-get address ch/address-to-maildir-alist))))
                  (if (and (not (eq nil maildir)) (file-exists-p maildir))
                          (when (file-exists-p (expand-file-name ".gmailieer.json" maildir))
                                (setq sendmail-program "gmi"
                                          notmuch-fcc-dirs 'nil ;; Don't save sent emails to disk (gmail will ensure they sync back)
                                          message-sendmail-extra-arguments `("send" "--quiet" "-t" "-C" ,maildir)
                                          )
                                )
                        (message (concat "Cannot find maildir for address:" address))))
          (message (concat "Cannot get email address in from header.\nReceived:" address))
          )
        )
  )
```

# Custom Tag Change Groups<a id="sec-3"></a>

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

# Faces<a id="sec-4"></a>

```emacs-lisp
(defmacro def-notmuch-tag-face (tag spec)
  "Define a face for use in `notmuch-tag-formats'.

The face will be named \"notmuch-tag-{TAG}\" and the SPEC will define
the face."
  `(defface ,(intern (concat "notmuch-tag-" tag))
         ,spec
         ,(concat "Default face used for the " tag " tag.\n\nFor use in `notmuch-tag-formats'")
         :group 'notmuch-faces))
(face-spec-set 'notmuch-search-trash-face '((t :inherit shadow)))
(face-spec-set 'notmuch-search-flagged-face '((t :foreground nil :slant  italic :box (:line-width (1 . 1) :color "#fab387" :style flat-button))))
(face-spec-set 'notmuch-search-unread-face  '((t :weight bold :box (:line-width (1 . 1) :color "#f38ba8" :style flat-button))))
(def-notmuch-tag-face "default"    '((t )))
(def-notmuch-tag-face "trash"     '((t  :inherit  nerd-icons-dsilver)))
(def-notmuch-tag-face "unread"     '((t  :inherit  nerd-icons-red)))
(def-notmuch-tag-face "flagged"    '((t  :inherit ner-icons-red)))
(def-notmuch-tag-face "inbox"      '((t  :inherit nerd-icons-orange)))
(def-notmuch-tag-face "important"  '((t  :inherit nerd-icons-yellow)))
(def-notmuch-tag-face "categories" '((t  :inherit nerd-icons-green)))
(def-notmuch-tag-face "spam"       '((t  :inherit nerd-icons-dmaroon)))
(def-notmuch-tag-face "sent"       '((t  :inherit nerd-icons-lmaroon)))
(def-notmuch-tag-face "attachment" '((t  :inherit nerd-icons-lsilver)))
(def-notmuch-tag-face "lists"      '((t  :inherit nerd-icons-blue)))
(def-notmuch-tag-face "to-me"      '((t  :inherit nerd-icons-cyan)))
```

# Address Completion Using Corfu<a id="sec-5"></a>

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

# Override notmuch-tag-format-tags<a id="sec-6"></a>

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

# Setup [Notmuch.el](https:notmuchmail.org/notmuch-emacs)<a id="sec-7"></a>

```emacs-lisp
(setup (:package notmuch)
  (:nixpkgs "lieer")
  (:also-load org-msg)
  (autoload 'notmuch "notmuch" "notmuch mail" t)
  (bind-keys
   :map ch/apps-prefix-map
   ("m" . notmuch)
   ("C-m" . notmuch-mua-mail)
   )
  (setopt
   mail-user-agent 'notmuch-user-agent
   send-mail-function #'sendmail-send-it
   notmuch-address-internal-completion '(received nil)
   notmuch-show-elide-non-matching-messages nil
   notmuch-show-logo nil
   notmuch-show-depth-limit 3
   notmuch-show-height-limit 5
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

   notmuch-tag-formats
   '(("flagged" (propertize (nerd-icons-mdicon "nf-md-flag") 'face 'notmuch-tag-flagged))
     ("in_.*")
         ("lists\\..*")
         ("YELLOW_STAR")
         ("trash" (propertize (nerd-icons-faicon "nf-fa-trash") 'face 'notmuch-tag-trash))
         ("spam" (propertize (nerd-icons-faicon "nf-fa-poop") 'face 'notmuch-tag-spam))
         ("unread" (propertize (nerd-icons-mdicon "nf-md-email") 'face 'notmuch-tag-unread))
         ("inbox" (propertize (nerd-icons-mdicon "nf-md-inbox_full") 'face 'notmuch-tag-inbox))
     ("lists" (propertize (nerd-icons-faicon "nf-fa-list") 'face 'nerd-tag-lists))
         ("attachment" (propertize (nerd-icons-faicon "nf-fa-paperclip") 'face 'notmuch-tag-attachment))
         ("to-me" (propertize (nerd-icons-faicon "nf-fa-person") 'face 'notmuch-tag-to-me))
     ("personal" (propertize (nerd-icons-mdicon "nf-md-bag_personal") 'face 'notmuch-tag-categories))
     ("sent" (propertize (nerd-icons-mdicon "nf-md-email_send") 'face 'notmuch-tag-sent))
     ("passed" (propertize (nerd-icons-faicon "nf-fa-mail_forward") 'face 'notmuch-tag-sent))
         ("replied" (propertize (nerd-icons-faicon "nf-fa-mail_reply") 'face 'notmuch-tag-sent))
         ("updates" (propertize (nerd-icons-mdicon "nf-md-update") 'face 'notmuch-tag-categories))
     ("forums" (propertize (nerd-icons-mdicon "nf-md-forum") 'face 'notmuch-tag-categories))
         ("social" (propertize (nerd-icons-mdicon "nf-md-account_group") 'face 'notmuch-tag-categories))
         ("promotions" (propertize (nerd-icons-mdicon "nf-md-shopping") 'face 'notmuch-tag-categories))
         ("new" (propertize (nerd-icons-mdicon "nf-md-plus_box") 'face 'notmuch-tag-unread))
         ("important" (propertize (nerd-icons-faicon "nf-fa-exclamation_triangle") 'face 'notmuch-tag-important))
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


  (:when-loaded
        (org-msg-mode)
        (add-hook 'notmuch-mua-send-hook #'notmuch-mua-subject-check)
        (add-hook 'notmuch-mua-send-hook #'notmuch-mua-attachment-check)
        (add-hook 'org-msg-edit-mode-hook #'ch/notmuch-sendmail-lieer-setup)
        (bind-keys
         :map notmuch-tree-mode-map
         ("E" . nil)
         ("Z" . nil)
         ("l" . notmuch-tree-tag)
         ("/" . notmuch-tree-filter)
         ("e" . notmuch-tree-edit-search)
         ("Z" . notmuch-search-from-tree-current-query)
         :map notmuch-search-mode-map
         ("E" . nil)
         ("Z" . nil)
         ("l" . notmuch-search-tag)
         ("/" . notmuch-search-filter)
         ("e" . notmuch-search-edit-search)
         ("Z" . notmuch-tree-from-search-current-query)
         :map notmuch-tree-outline-mode-map
         ("C-M-i" . nil)
         ("<backtab>" . outline-cycle-buffer)
         )
        ;; TODO: Get Address completion working https://github.com/doomemacs/core/issues/7747
        (add-hook 'org-msg-edit-mode-hook
                          (lambda () (make-local-variable 'completion-at-point-functions)
                                (add-to-list 'completion-at-point-functions (cape-company-to-capf 'ch/notmuch-company-cape))
                                ))
        ))
```
