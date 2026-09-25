- [Utility Functions](#sec-1)
- [Setup [jeremy-compostella/org-msg](https://github.com/jeremy-compostella/org-msg)](#sec-2)


# Utility Functions<a id="sec-1"></a>

Inspiration taken from this [Reddit Comment](https://www.reddit.com/r/orgmode/comments/g1pxzh/comment/fnncb5d/?utm_source=share&utm_medium=web3x&utm_name=web3xcss&utm_term=1&utm_content=share_button)

```emacs-lisp
(defun ch/org-msg-confirm-send ()
  "Double-check before sending a message with org-msg."
  (interactive)
  (when (yes-or-no-p "Do you want to send this message? ")
        (org-msg-ctrl-c-ctrl-c)))

(defun ch/org-msg-if-reply-goto-body (&rest _args)
  "Jump past org preamble in reply."
  (when (org-msg-message-fetch-field "subject")
        (search-forward org-msg-separator nil t)
        (previous-line 2)))
```

# Setup [jeremy-compostella/org-msg](https://github.com/jeremy-compostella/org-msg)<a id="sec-2"></a>

```emacs-lisp
(setup (:package org-msg)
  (:hook-into 'message-mode-hook)
  (:hook (lambda () (auto-fill-mode -1)))
  ;; Source: https://emacs.stackexchange.com/a/34431/49141
  (:once "message"
        (:set message-cite-style 'message-cite-style-gmail))
  (:once-loaded
        (advice-add 'org-msg-post-setup :after #'ch/org-msg-if-reply-goto-body)
        (bind-keys :map org-msg-edit-mode-map ("C-c C-c" . ch/org-msg-confirm-send)))
  (setopt org-msg-greeting-fmt "\nHi%s,\n\n"
          org-msg-greeting-name-limit 3
          ;; org-msg-recipient-names (("" . "")) ;; NOTE: Simply here as a reminder this option exists
          org-msg-default-alternatives
          '((new           . (text html))
            (reply-to-html . (text html))
            (reply-to-text . (text)))
          org-msg-convert-citation t
                  org-msg-text-plain-alternative t
          org-msg-signature "\n\n#+begin_signature\n--\n*Carson Henrich*\n#+end_signature\n"
          )
  )
```
