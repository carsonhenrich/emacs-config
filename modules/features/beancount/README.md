- [Setup [beancount-mode](https://github.com/beancount/beancount-mode)](#sec-1)


# Setup [beancount-mode](https://github.com/beancount/beancount-mode)<a id="sec-1"></a>

```emacs-lisp
(setup (:package beancount)
  (:nixpkgs "beancount"
                        "fava"
                        "beancount-language-server"
                        )
  ;; [[https://github.com/polarmutex/beancount-language-server#emacs][polarmutex/beancount-language-server: Emacs Editor Config]]
  (:eglot-server "beancount-language-server" :initializationOptions
                 ;; Optional: Only needed for multi-file projects with include directives
                 ;; :journal_file "/path/to/main.beancount"
                 '(:completion '(:fuzzy_match_accounts t)
                                                           :formatting '(:prefix_width 30 :currency_column 60 :number_currency_spacing 1)))
  (:match-file
   "*.beancount"
   "*.bean")
  (:hook outline-minor-mode
                 flymake-bean-check-enable)
  (setopt beancount-highlight-transaction-at-point t
                  beancount-electric-currency t)
  (:when-loaded
        (bind-keys
         :map beancount-mode-map
         ("M-n" . beancount-goto-next-transaction)
         ("M-p" . beancount-goto-previous-transaction)
         ("C-c C-u" . outline-up-heading)
         ("C-c C-n" . outline-next-visible-heading)
         ("C-c C-p" . outline-previous-visible-heading)
         )
        )
  )
```
