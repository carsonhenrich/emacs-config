- [Capture Emails to Agenda](#sec-1)
- [Open EML Files](#sec-2)
- [[djcb/mu4e](https:github.com/emacsmirror/mu4e)](#sec-3)
  - [mu4e-headers](#sec-3-1)
  - [mu4e-view](#sec-3-2)
  - [mu4e-context](#sec-3-3)
  - [mu4e-bookmarks](#sec-3-4)
  - [mu4e-compose](#sec-3-5)
- [[armindarvish/consult-mu](https://github.com/armindarvish/consult-mu)](#sec-4)


# Capture Emails to Agenda<a id="sec-1"></a>

Function for correctly storing a link to an email courtesy of [emacs - Using org-capture-templates with mu4e - Stack Overflow](https://stackoverflow.com/questions/17254967/using-org-capture-templates-with-mu4e)

```emacs-lisp
(setup mu4e
  (:when-loaded
    (:require org denote-journal)
    (defun ch/org-capture-template-email ()
      "The base template used by task templates"
      (concat "* TODO %a :MAIL:\n"
              ":PROPERTIES:\n"
              ":CREATED: %U\n"
              ":FROM:    %:from\n"
              ":TO:      %:to\n"
              ":END:"))

    (:with-hook org-store-link-functions
      (:hook
       (defun org-mu4e-store-link ()
         "Store a link to a mu4e query or message."
         (cond
          ;; storing links to queries
          ((eq major-mode 'mu4e-headers-mode)
           (let* ((query (mu4e-last-query))
                  desc link)
             (org-store-link-props :type "mu4e" :query query)
             (setq
              desc (concat "mu4e:query:" query)
              link desc)
             (org-add-link-props :link link :description desc)
             link))
          ;; storing links to messages
          ((eq major-mode 'mu4e-view-mode)
           (let* ((msg  (mu4e-message-at-point))
                  (msgid   (or (plist-get msg :message-id) "<none>"))
                  (from (car (car (mu4e-message-field msg :from))))
                  (to (car (car (mu4e-message-field msg :to))))
                  (subject (mu4e-message-field msg :subject))
                  link)
             (setq link (concat "mu4e:msgid:" msgid))
             (org-store-link-props :type "mu4e" :link link :message-id msgid)
             (setq link (concat "mu4e:msgid:" msgid))
             (org-store-link-props :type "mu4e" :from from :to to :subject subject :message-id msgid)

             (org-add-link-props :link link :description (funcall org-mu4e-link-desc-func msg))
             link))))))


    ;; NOTE: 90% sure this is correct syntax but setopt warns on the value, but
    ;; it also warns on the example in the docs so who knows, seems like it
    ;; should be (option (string :tag Replace by template)) in the def but
    ;; whatever.
    (:require org)
    (setq org-capture-templates-contexts
          (cons `("m" ((in-mode . ,(rx bos "mu4e-" (or "view" "headers") "-mode" eos))))
                org-capture-templates-contexts))
    (setopt org-capture-templates
            (cons `("m" "Mail" entry (file denote-journal-path-to-new-or-existing-entry)
                    ,(ch/org-capture-template-email))
                  org-capture-templates)
            )

    (org-add-link-type "mu4e" 'org-mu4e-open)))
```

# Open EML Files<a id="sec-2"></a>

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

# [djcb/mu4e](https:github.com/emacsmirror/mu4e)<a id="sec-3"></a>

```emacs-lisp
(defvar ch/mu4e-inbox-folder nil)
(defvar ch/mu4e-junk-folder nil)
(defcustom ch/org-capture-email-tag "EMAIL"
  "Tag to be added to captures created from emails"
  :type 'string)
;; Allows you to define reusable partial queries that can be used to generate novel queries
;; TODO Define some fragments
(setup (:package mu4e-query-fragments))
(setup (:package mu4e)
  (:nixpkgs mu isync msmtp)
  (:also-load org-msg mu4e-query-fragments)

  ;; Setup to deal with cal invites
  (:require mu4e-icalendar)
  (add-hook 'emacs-startup-hook (lambda ()
                                  (unless (mu4e-running-p)
                                    (with-demoted-errors ;; If we can't get the lock on the mu db that's fine
                                                                                (mu4e 't)))))
  (:when-loaded (mu4e-icalendar-setup))
  (bind-keys
   :map  ch/apps-prefix-map
   ("m" . mu4e)
   ("C-m" . mu4e-compose-new)
   )

  (:with-mode mu4e-main-mode
    (:hook writeroom-mode))

  (bind-keys
   :map mu4e-main-mode-map
   ("s" . mu4e-search-edit)
   ("S" . mu4e-search)
   ("J" . mu4e-search-maildir)
   ("I" . mu4e-update-index)
   )
  (setopt doom-modeline-mu4e t
          mu4e-search-results-limit -1
          mu4e-mu-binary (executable-find "mu")
          mu4e-get-mail-command (concat (executable-find "mbsync") " -a")
          mu4e-notification-support t
          mu4e-attachment-dir "~/Downloads"
          mu4e-completing-read-function #'completing-read
          mu4e-use-fancy-chars t
          mu4e-confirm-quit t
          mu4e-split-view 'single-window
          message-kill-buffer-on-exit t
          message-citation-line-format "%N @ %Y-%m-%d %H:%M :\n"
          message-citation-line-function #'message-insert-formatted-citation-line
          message-mail-user-agent 'mu4e-user-agent
          mail-user-agent 'mu4e-user-agent
          mu4e-update-interval 300
          mu4e-hide-index-messages t ;; Hide minibuffer spam
          mu4e-index-cleanup t
          ma4e-trash-without-flag t ;; don't flag just move to the trash folder
          mu4e-index-lazy-check nil    ;; mbsync sometimes makes changes that get past a lazy check
          mu4e-change-filenames-when-moving 't
          ))
```

## mu4e-headers<a id="sec-3-1"></a>

```emacs-lisp
(defvar +mu4e-header-colorized-faces
  '(nerd-icons-green
    nerd-icons-lblue
    nerd-icons-purple-alt
    nerd-icons-blue-alt
    nerd-icons-purple
    nerd-icons-yellow))

(defvar +mu4e-header--maildir-colors nil)
(defun +mu4e-colorize-str (str &optional unique herring)
  "Apply a face from `+mu4e-header-colorized-faces' to STR.
        If HERRING is set, it will be used to determine the face instead of STR.
        Will try to make unique when non-nil UNIQUE,
        a quoted symbol for a alist of current strings and faces provided."
  (unless herring
    (setq herring str))
  (put-text-property
   0 (length str)
   'face
   (list
    (if (not unique)
        (+mu4e--str-color-face herring str)
      (let ((unique-alist (eval unique)))
        (unless (assoc herring unique-alist)
          (if (> (length unique-alist) (length +mu4e-header-colorized-faces))
              (push (cons herring (+mu4e--str-color-face herring)) unique-alist)
            (let ((offset 0) color color?)
              (while (not color)
                (setq color? (+mu4e--str-color-face herring offset))
                (if (not (rassoc color? unique-alist))
                    (setq color color?)
                  (setq offset (1+ offset))
                  (when (> offset (length +mu4e-header-colorized-faces))
                    (message "Warning: +mu4e-colorize-str was called with non-unique-alist UNIQUE-alist alist.")
                    (setq color (+mu4e--str-color-face herring)))))
              (push (cons herring color) unique-alist)))
          (set unique unique-alist))
        (cdr (assoc herring unique-alist))))
    'default)
   str)
  str)

(defun +mu4e--str-color-face (str &optional offset)
  "Select a face from `+mu4e-header-colorized-faces' based on
      STR and any integer OFFSET."
  (let* ((str-sum (apply #'+ (mapcar (lambda (c) (% c 3)) str)))
         (color (nth (% (+ str-sum (if offset offset 0))
                        (length +mu4e-header-colorized-faces))
                     +mu4e-header-colorized-faces)))
    color))

(defun ch/mu4e-toggle-include-related (&optional arg)
  "Toggle whether or not to include related messages in
`mu4e-headers-buffer' if exists"
  (interactive)
  (save-excursion
    (let ((buffer (mu4e-get-headers-buffer))
          (arg (or arg (not mu4e-search-include-related))))
      (when buffer
        (setq mu4e-search-include-related arg)
        (mu4e-search-rerun))
      )
    )
  )

(setup mu4e-headers
  (:unbind "C-<tab>")
  (:hook toggle-hide-cursor)
  (bind-keys
   :map mu4e-headers-mode-map
   ("s" . mu4e-search-edit)
   ("S" . mu4e-search)
   ("J" . mu4e-search-maildir)
   ("C-c C-v" . ch/mu4e-view-split-cycle)
   ("i" . ch/mu4e-toggle-include-related)
   ("U" . mu4e-update-mail-and-index)
   ("I" . mu4e-update-index)
   ("m" . mu4e-headers-mark-for-something)
   ("M" . mu4e-headers-mark-for-move)
   ("X" . mu4e-mark-resolve-deferred-marks)
   )

  (setq mu4e-header-info-custom
        '((:account .
                    (:name "Account"
                           :shortname "Account"
                           :help "which account/maildir this email belongs to"
                           :function
                           (lambda (msg)
                             (let ((maildir (replace-regexp-in-string
                                             "\\`/?\\([^/]+\\)/.*\\'" "\\1"
                                             (mu4e-message-field msg :maildir))))
                               (replace-regexp-in-string
                                "^gmail"
                                (propertize "g" 'face 'bold-italic)
                                maildir)
                               '+mu4e-header--maildir-colors
                               maildir))))
          (:account-stripe .
                           (:name "Account Stripe"
                                  :shortname "▐"
                                  :help "Which account/maildir this email belongs to"
                                  :function
                                  (lambda (msg)
                                    (let ((account (replace-regexp-in-string
                                                    "\\`/?\\([^/]+\\)/.*\\'" "\\1"
                                                    (mu4e-message-field msg :maildir))))
                                      (propertize
                                       (+mu4e-colorize-str "▌" '+mu4e-header--maildir-colors account)
                                       'help-echo account)))))
          (:short-maildir .
                          (:name "Shortened Maildir"
                                 :shortname "Maildir*"
                                 :help "The path starting from the account maildir"
                                 :function
                                 (lambda (msg)
                                   (let ((short-maildir
                                          (replace-regexp-in-string
                                           "\\`/?\\([^/]+\\)/\\(.*\\)\\'" "\\2"
                                           (mu4e-message-field msg :maildir)))
                                         (account (replace-regexp-in-string
                                                   "\\`/?\\([^/]+\\)/\\(.*\\)\\'" "\\1"
                                                   (mu4e-message-field msg :maildir))))
                                     (+mu4e-colorize-str short-maildir '+mu4e-header--maildir-colors account)))))
          (:recipnum .
                     (:name "Number of recipients"
                            :shortname " ⭷"
                            :help "Number of recipients for this message"
                            :function
                            (lambda (msg)
                              (propertize (format "%2d"
                                                  (+ (length (mu4e-message-field msg :to))
                                                     (length (mu4e-message-field msg :cc))))
                                          'face 'mu4e-footer-face))))))

  (setopt mu4e-headers-time-format "%T"
          mu4e-headers-date-format "%F"
          mu4e-headers-from-or-to-prefix '("" . " ")
          mu4e-headers-show-threads nil
          mu4e-header-include-related nil
          mu4e-headers-visible-lines 12
          org-mu4e-link-query-in-headers-mode nil
          mu4e-headers-new-mark '("N". " ")
          mu4e-headers-draft-mark '("D". " ")
          mu4e-headers-unread-mark '("u". " ")
          mu4e-headers-flagged-mark '("F" . " ")
          mu4e-headers-seen-mark '("S". " ")
          mu4e-headers-replied-mark '("R". " ")
          mu4e-headers-passed-mark '("P". " ")
          mu4e-headers-attach-mark '("a". " ")
          mu4e-headers-list-mark '("L". " ")
          mu4e-headers-trashed-mark '("T". " ")
          mu4e-headers-calendar-mark '("c". " ")
          mu4e-headers-personal-mark '("p". " ")
          mu4e-headers-signed-mark '("s". " ")
          mu4e-headers-encrypted-mark '("x". " ")
          mu4e-modeline-all-read '("R:" . " ")
          mu4e-modeline-all-clear '("C:" . " ")
          mu4e-modeline-new-items '("N:" . " ")
          mu4e-modeline-unread-items '("U:" . " ")
          mu4e-headers-fields
          '((:account-stripe . 1)
            (:human-date . 10)
            (:flags . 9) ; 4 Icons flags + 1
            (:labels . 30)
            (:from-or-to . 20)
            (:short-maildir . 20)
            (:subject))
                  ;; 120 <= 1 + 9 + 10 + 20 + 20 + 30 + x <= 30
          mu4e-headers-actions (append '(("view in browser" . mu4e-action-view-in-browser)
                                         ("save attachment" . mu4e-view-save-attachments))
                                       mu4e-headers-actions
                                       )
          mu4e-view-actions mu4e-headers-actions
          )
  )
```

## mu4e-view<a id="sec-3-2"></a>

```emacs-lisp
(defun ch/mu4e-view-split-cycle ()
  "Cycle through the `mu4e-split-view' options."
  (interactive)
  (setq mu4e-split-view (pcase mu4e-split-view
                          ('single-window 'vertical)
                          ('vertical 'horizontal)
                          ('horizontal 'single-window))))


(setup mu4e-view
  (:hook 'toggle-word-wrap
                 writeroom-mode)
  (:once-loaded
        (:bind "s"       #'mu4e-search-edit
                   "S"       #'mu4e-search
                   "i"       #'ch/mu4e-toggle-include-related
                   "RET"     #'browse-url-at-point
                   "C-c C-o" #'browse-url-at-point
                   "C-c C-v" #'ch/mu4e-view-split-cycle
                   "J"       #'mu4e-search-maildir
                   "U"       #'mu4e-update-mail-and-index
                   "I"       #'mu4e-update-index
                   "m"       #'mu4e-view-mark-for-something
                   "M"       #'mu4e-view-mark-for-move
                   "'"       #'link-hint-open-link
                   "X"       #'mu4e-mark-resolve-deferred-marks
                   ))
  (:set mu4e-view-auto-mark-as-read t)
  )
```

## mu4e-context<a id="sec-3-3"></a>

```emacs-lisp
(defun ch/mu4e-context-set-maildirs ()
  (setq mu4e-maildir-shortcuts
        `((:name "Inbox"    :maildir ,ch/mu4e-inbox-folder  :key ?i)
          (:name "All Mail" :maildir ,mu4e-refile-folder    :key ?a)
          (:name "Drafts"   :maildir ,mu4e-drafts-folder    :key ?d)
          (:name "Junk"     :maildir ,ch/mu4e-junk-folder   :key ?j)
          (:name "Trash"    :maildir ,mu4e-trash-folder     :key ?t))))

(setup mu4e-context
  (:when-loaded
    (:with-hook mu4e-context-changed-hook
      (:hook ch/mu4e-context-set-maildirs))
    (setopt mu4e-context-policy 'pick-first)
    (setq mu4e-contexts `(,(make-mu4e-context
                            :name "1_gmail"
                            :match-func
                            (lambda (msg)
                              (when msg (string-prefix-p "/gmail1" (mu4e-message-field msg :maildir))))
                            :vars '((user-mail-address   . "carson03henrich@gmail.com")
                                    (user-full-name      . "Carson Henrich")
                                    (smtpmail-smtp-user  . "carson03henrich@gmail.com")
                                    (mu4e-drafts-folder  . "/gmail1/Drafts")
                                    (mu4e-refile-folder  . "/gmail1/All Mail")
                                    (mu4e-sent-folder    . "/gmail1/All Mail")
                                    (ch/mu4e-inbox-folder . "/gmail1/All Mail")
                                    (ch/mu4e-junk-folder . "/gmail1/Junk")
                                    (mu4e-trash-folder   . "/gmail1/Trash")))
                          ,(make-mu4e-context
                            :name "2_gmail"
                            :match-func
                            (lambda (msg)
                              (when msg (string-prefix-p "/gmail2" (mu4e-message-field msg :maildir))))
                            :vars '((user-mail-address   . "carson3henrich@gmail.com")
                                    (user-full-name      . "Carson Henrich")
                                    (smtpmail-smtp-user  . "carson3henrich@gmail.com")
                                    (mu4e-drafts-folder  . "/gmail2/Drafts")
                                    (mu4e-refile-folder  . "/gmail2/All Mail")
                                    (mu4e-sent-folder    . "/gmail2/All Mail")
                                    (ch/mu4e-inbox-folder . "/gmail2/All Mail")
                                    (ch/mu4e-junk-folder . "/gmail2/Junk")
                                    (mu4e-trash-folder   . "/gmail2/Trash")))
                          ,(make-mu4e-context
                            :name "western"
                            :match-func (lambda (msg)
                                          (when msg (string-prefix-p "/school" (mu4e-message-field msg :maildir))))
                            :vars '((user-mail-address   . "henricc5@wwu.edu")
                                    (user-full-name      . "Carson Henrich")
                                    (smtpmail-smtp-user  . "henricc5@wwu.edu")
                                    (mu4e-drafts-folder  . "/school/Drafts")
                                    (mu4e-refile-folder  . "/school/Archive")
                                    (mu4e-sent-folder    . "/school/Sent")
                                    (ch/mu4e-inbox-folder . "/school/Inbox")
                                    (ch/mu4e-junk-folder . "/school/Junk")
                                    (mu4e-trash-folder   . "/school/Trash")))))))
```

## mu4e-bookmarks<a id="sec-3-4"></a>

```emacs-lisp
(defcustom ch/mu4e-article-senders '()
  "Email Senders which ALWAYS indicate an article email")
(defcustom ch/mu4e-alert-senders '()
  "Email Senders which ALWAYS indicate an alert email")
(defcustom ch/mu4e-employment-senders '()
  "Email Senders which ALWAYS indicate a employment email")
(defcustom ch/mu4e-transaction-senders '()
  "Email Senders which ALWAYS indicate a transaction email")
(setup mu4e-bookmarks
  (:when-loaded
    (mu4e 't) ;; Need to startup the mu4e process
    (cl-flet ((from-any (addresses) (mapconcat (lambda (x) (concat "from:" x)) addresses " or ")))
      (setopt mu4e-bookmarks
              `((:key ?u
                      :name "Unread messages"
                      :query ,(concat "flag:unread AND "
                                      "NOT maildir:/Trash$/ AND "
                                      "NOT maildir:/Junk$/")
                      :favorite t
                      )
                (:key ?a :name "Actionable"       :query "label:actionable")
                (:key ?* :name "All Mail"         :query "")
                (:key ?t :name "Today's messages" :query "date:today..now")
                (:key ?w :name "Last 7 days"      :query "date:7d..now")
                (:key ?f :name "Flagged messages" :query "flag:flagged")
                (:key ?! :name "Alerts"           :query ,(concat "not maildir:/Trash$/ and (label:alert or (from:no* and from:reply*)" (if ch/mu4e-alert-senders
                                                                                                                                            (concat " or " (from-any ch/mu4e-alert-senders)) nil) ")"))
                (:key ?E :name "Employment"       :query ,(concat "not maildir:/Trash$/ and (label:employment" (if ch/mu4e-employment-senders
                                                                                                                   (concat " or " (from-any ch/mu4e-employment-senders)) nil) ")"))
                (:key ?a :name "Articles"         :query ,(concat "not maildir:/Trash$/ and (label:article" (if ch/mu4e-article-senders
                                                                                                                (concat " or " (from-any ch/mu4e-article-senders)) nil) ")"))
                (:key ?$ :name "Transactions"     :query ,(concat "not maildir:/Trash$/ and (label:transaction or subject:receipt or subject:order" (if ch/mu4e-transaction-senders
                                                                                                                                                        (concat " or " (from-any ch/mu4e-transaction-senders)) nil) ")"))
                (:key ?s :name "Sent"             :query ,(from-any (mu4e-personal-addresses)))
                )
              ch/mu4e-article-senders '("werehere@mail.beehiiv.com"
                                        "discourse@discourse.nixos.org"
                                        )
              ch/mu4e-alert-senders '("CARFAX@carcare.no-reply.carfax.com"
                                      "digital-ocean@wawu-union.org"
                                      "calendar-notification@google.com"
                                      "drive-shares-dm-noreply@google.com"
                                      "noreply*"
                                      "notif*"
                                      "alert*"
                                      )
              ch/mu4e-employment-senders '("EnerSysDP2-jobnotification@noreply12.jobs2web.com"
                                           "donotreply@match.indeed.com"
                                           "messages-noreply@linkedin.com"
                                           "info@wayup.com"
                                           )

              ch/mu4e-transaction-senders '("support@privacy.com"
                                            "CustomerService@cngc.com"
                                            "no-reply@amazon.com"
                                            "venmo@venmo.com"
                                            "servicing.info@lendkey.com"
                                            "donotreply@appfolio.com"
                                            "SoFi@o.sofi.org"
                                            )
              )
      )
    ))
```

## mu4e-compose<a id="sec-3-5"></a>

<div class="org-center">
<p>
Hooks related to <code>mu4e-compose-mode</code> are set with a depth &lt; 0 so that the will be
placed before the buffer is transitioned to <code>OrgMsg</code> otherwise they do not run
</p>
</div>

```emacs-lisp
(defun timu/add-cc-and-bcc ()
  "My Function to automatically add Cc & Bcc: headers.
   This is in the mu4e compose mode."
  (save-excursion (message-add-header "Cc:\n"))
  (save-excursion (message-add-header "Bcc:\n")))

(defun ch/mu4e-set-reply-sender ()
  "Select which of your participating addresses in the previous message, that should
      be the sender of this reply."
  (save-excursion
    (when mu4e-compose-parent-message ;; Ensures this is a reply
      (let* ((participants (-filter
                            #'(lambda (rcv) (mu4e-personal-address-p (plist-get rcv :email)))
                            (append
                             (mu4e-message-field mu4e-compose-parent-message :to)
                             (mu4e-message-field mu4e-compose-parent-message :cc)
                             (mu4e-message-field mu4e-compose-parent-message :bcc)
                             (mu4e-message-field mu4e-compose-parent-message :from)))) ;; Allows for replying to yourself
             (participant (if (cdr participants)
                              (widget-choose "Select an Email to Reply from:"
                                             (mapcar (lambda (p) (cons (plist-get p :email) p)) participants))
                            (car participants)))
             (email (plist-get participant :email))
             (name (plist-get participant :name))
             (from-header (concat "From: " (message-make-from name email))))

        (when participant
          (message-remove-header "From")
          (message-add-header from-header))))))

(setup mu4e-compose
  (setopt ;; don't keep message compose buffers around after sending:
   message-citation-line-format "On %Y-%m-%d at %R %Z, %f wrote..."
   message-kill-buffer-on-exit t
   mu4e-compose-format-flowed t
   mu4e-compose-context-policy 'ask
   ;; send function
   send-mail-function 'sendmail-send-it
   message-send-mail-function 'sendmail-send-it
   message-sendmail-extra-arguments '("--read-envelope-from")
   message-sendmail-f-is-evil t
   ;; send program:
   sendmail-program (executable-find "msmtp")
   ;; select the right sender email from the context.
   mail-specify-envelope-from t
   message-sendmail-envelope-from 'header
   mail-envelope-from 'header)

  (add-hook 'mu4e-compose-mode-hook (lambda () (eglot-ensure)) -10) ;; Start up harper for composing emails
  (add-hook 'mu4e-compose-mode-hook 'timu/add-cc-and-bcc -10)
  (add-hook 'mu4e-compose-mode-hook (lambda () (flyspell-mode t)) -10)
  (add-hook 'mu4e-compose-mode-hook (lambda () (auto-fill-mode t)) -10)
  (add-hook 'mu4e-compose-mode-hook 'ch/mu4e-set-reply-sender -10))
```

# [armindarvish/consult-mu](https://github.com/armindarvish/consult-mu)<a id="sec-4"></a>

```emacs-lisp
(setup (:package consult-mu)
  (:require consult-mu-embark
            consult-mu-compose
            consult-mu-compose-embark
            consult-mu-contacts
            consult-mu-contacts-embark)
  (setopt consult-mu-default-command 'consult-mu-async
          consult-mu-group-by :date
          consult-mu-contacts-group-by :name
          consult-mu-saved-searches-async (mapcar (lambda (entry) (plist-get entry :query))
                                                  mu4e-bookmarks)
          consult-mu-saved-searches-dynamic (mapcar (lambda (entry) (plist-get entry :query))
                                                    mu4e-bookmarks)
          consult-mu-mark-previewed-as-read nil
          consult-mu-mark-preview-key "C-o"
          consult-mu-compose-preview-key "C-M-o"
          consult-mu-action #'consult-mu--view-action
          consult-mu-embark-attach-file-key "C-a"
          consult-mu-contacts-ignore-list '("^.*no.*reply.*")
          consult-mu-contacts-ignore-case-fold-search t)
  (consult-mu-compose-embark-bind-attach-file-key)
  ;; choose if you want to use dired for attaching files (choice of 'always, 'in-dired, or nil)
  (bind-keys
   :map ch/search-prefix-map
   ("m" . consult-mu)
   ("M-m" . consult-mu-contacts)
   )
  )
```
