- [Initial consult-notmuch-address Input](#sec-1)
- [Setup [consult-notmuch](https://codeberg.org/jao/consult-notmuch)](#sec-2)


# Initial consult-notmuch-address Input<a id="sec-1"></a>

```emacs-lisp
(defcustom ch/consult-notmuch-address-default-initial-input
  "from:"
  "The initial-addr to be used by `ch/consult-notmuch-address' when none is provided."
  :type 'string)
(defun ch/consult-notmuch--address-prompt ()
  (consult--read (consult--async-pipeline
                  (consult--process-collection
                   #'consult-notmuch--address-command))
                 :prompt "Notmuch addresses: "
                 :sort nil
                 :initial ch/consult-notmuch-address-default-initial-input
                 :category 'notmuch-address))
(advice-add 'consult-notmuch--address-prompt :override #'ch/consult-notmuch--address-prompt)
```

# Setup [consult-notmuch](https://codeberg.org/jao/consult-notmuch)<a id="sec-2"></a>

```emacs-lisp
(setup (:package consult-notmuch)
  (bind-keys
   :map ch/apps-prefix-map
   ("C-m" . consult-notmuch-address)
   :map ch/search-prefix-map
   ("m" . consult-notmuch)
   ("M-m"  . consult-notmuch-tree))
  (setopt
   consult-notmuch-newest-first t
   consult-notmuch-result-format notmuch-search-result-format
   consult-notmuch-show-single-message t
   )
  )
```
