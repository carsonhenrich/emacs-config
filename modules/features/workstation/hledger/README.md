  - [Financial Tracking - [Hledger](https://hledger.org/)](#sec-1)

# TODO Financial Tracking - [Hledger](https://hledger.org/)     :@finances:<a id="sec-1"></a>

```emacs-lisp
(with-eval-after-load 'hledger-mode
  (defface hledger-warning-face
        '((((background dark))
       :background "Red" :foreground "White")
      (((background light))
       :background "Red" :foreground "White")
      (t :inverse-video t))
        "Face for warning"
        :group 'hledger)
  (defvar hledger-whitespace-amount-regex
        (format "\\s-*%s"
                        (format "\\<%s\\s-*[-]?[0-9]+\\(\\.[0-9]+\\)?\\>"
                                        (regexp-quote hledger-currency-string)))
        "Regular expression for whitespace followed by amount."
        )
  (defun hledger-next-entry ()
        "Move to next entry and pulse."
        (interactive)
        (hledger-next-or-new-entry)
        (hledger-pulse-momentary-current-entry))

  (defun hledger-prev-entry ()
        "Move to last entry and pulse."
        (interactive)
        (hledger-backward-entry)
        (hledger-pulse-momentary-current-entry))

  (defun hledger-popup-balance-at-point ( &rest args )
        "Create docstring of account at point, use in `eldoc-documentation-fuctions'.

Does not use the arguments ARGS."
        (interactive)
        (if-let ((account (thing-at-point 'hledger-account)))
                (hledger-shell-command-to-string
                 (format " balance -N %s " account))
      ))

  (defun hledger-insert-currency-string-postfix ()
        "Insert the amount for a transaction in hledger."
        (beginning-of-line)
        (re-search-forward hledger-whitespace-account-regex)
        (insert (concat "   " hledger-currency-string))
        (re-search-backward (concat " " hledger-currency-string))
        )
  )
(setup (:package hledger-mode)
  (:nixpkgs hledger)
  (:hook hl-todo-mode)
  (:nixpkgs "hledger-lsp")
  (:eglot-server "hledger-lsp")
  (:match-file "*.journal"
               "*.hledger"
               "*.ledger")
  (bind-keys
   :map ch/apps-prefix-map
   ("h" . hledger-run-command)
   :map hledger-mode-map
   ("C-c e" . hledger-jentry)
   ("C->"   . hledger-increment-entry-date)
   ("C-<"   . hledger-decrement-entry-date)
   ("M-p" . hledger-prev-entry)
   ("M-n" . hledger-next-entry)
   ("C-`" . eldoc-box-help-at-point)
   )
  (:local-hook eldoc-documentation-functions #'hledger-popup-balance-at-point)

  (:when-loaded
    (fset 'hledger-insert-rupee
          #'hledger-insert-currency-string-postfix)
    (setopt hledger-jfile (expand-file-name (concat (getenv "XDG_FINANCE_DIR") "/all.journal"))
                        ;; TODO hledger-email-secrets-file (expand-file-name "secrets.el" emacs-assets-directory)
                        hledger-show-expanded-report nil
                        hledger-currency-string "USD"
                        hledger-birth-year "2003"
                        hledger-show-expanded-report t
                        hledger-must-update-accounts t
                        hledger-daily-report-accounts  "expenses"
                        hledger-top-expense-account    "expenses"
                        hledger-top-income-account     "income"
                        hledger-top-asset-account      "assets"
                        hledger-ratios-debt-accounts   "liabilities"
                        hledger-ratios-assets-accounts "assets"
                        hledger-ratios-income-accounts "income"
                        hledger-ratios-liquid-asset-accounts  "assets:banks assets:cash"
                        hledger-ratios-essential-expense-accounts "expenses:home expenses:auto expenses:personal:health"
                        ))
  (:hook (lambda ()
           (make-local-variable 'completion-at-point-functions)
           (add-to-list 'completion-at-point-functions 'hledger-completion-at-point)))

  (:with-mode hledger-view-mode
    (:hook
     (lambda ()
       (run-with-timer 1 nil
                       (lambda ()
                         (when (equal hledger-last-run-command
                                      "balancesheet")
                           ;; TODO highlight frequently changing accounts
                           (highlight-regexp "^.*\\(savings\\|cash\\).*$")
                           (highlight-regexp "^.*credit-card.*$"
                                             'hledger-warning-face))))))))

(setup (:package flymake-hledger)
  (:with-function flymake-hledger-enable
    (:hook-into 'hledger-mode-hook))
  (:when-loaded
    (dolist (check '("ordereddates" "payees" "recentassertions" "tags"))
      (add-to-list 'flymake-hledger-checks check))))
```
