- [Setup [emacs-magus/once](https://github.com/emacs-magus/once/tree/master) and [emacs-magus/once/once-setup](https://github.com/emacs-magus/once/tree/master#setupel)](#sec-1)
- [Setup Macros](#sec-2)
  - [`:once-loaded` (Replaces `:when-loaded`)](#sec-2-1)
  - [`:match-file` (Replaces `:match-file` and `:file-match`)](#sec-2-2)

# Setup [emacs-magus/once](https://github.com/emacs-magus/once/tree/master) and [emacs-magus/once/once-setup](https://github.com/emacs-magus/once/tree/master#setupel)     :early:<a id="sec-1"></a>

-   The following `once` macros are defined as setup macros (**See once-setup-keyword-aliases for aliases to these**):
    -   `:once`: Run code one time once some simple or complex condition (involving hooks, advice, package/file loads, and extra checks) is met
    -   `:once-x-require`: Once “x” condition is met, require some package(s)
    -   `:once-require-incrementally`: Space out requiring many packages during idle time (equivalent to Doom’s :defer-incrementally)
-   Once eval-after-load Alternatives: See [here](https://github.com/emacs-magus/once/tree/master#eval-after-load-alternatives) for explanation of the difference from their built-in counterparts
    -   `once-eval-after-load / once-after-load`: An eval-after-load alternative
    -   `once-with-eval-after-load / once-with`: A with-eval-after-load alternative (see [here](https://github.com/emacs-magus/once/tree/master#eval-after-load-alternatives) for explanation of the difference from with-eval-after-load)

```emacs-lisp
(setup (:package once)
  (:require once once-incrementally)
  (:set once-shorthand t)
  (once-enable-incremental-loading)
  )

;; once-setup must be separately installed
(setup (:package once-setup)
  (eval-and-compile
    ;; must set before loading
    (setq once-setup-keyword-aliases
          '(:once-x-require :require-once :once-require-incrementally :require-incrementally)))
  (:require once-setup))
```

# Setup Macros     :early:<a id="sec-2"></a>

## `:once-loaded` (Replaces `:when-loaded`)<a id="sec-2-1"></a>

```emacs-lisp
;; Remove `:when-loaded' and `:also-load' (to :also-load use with :require)
;; XXXX: Commented to allow migration
;; (assq-delete-all :when-loaded setup-macros))

;; Source: [[https://github.com/noctuid/dotfiles/blob/6c4dd9178a1fb5c1075f8dfd0a7fecbcd3692e8b/emacs/.emacs.d/awaken.org?plain=1#L847-L853][noctuid/dotfiles/emacs/.emacs.d/awaken.org]]
(setup-define (once-setup--keyword :once-loaded)
  (lambda (&rest body)
    `(once-with-eval-after-load ',(setup-get 'feature) ,@body))
  :documentation
  "Evaluate BODY once (with once.el), when current feature loads."
  :debug '(body)
  :indent 0)
```

## `:match-file` (Replaces `:match-file` and `:file-match`)<a id="sec-2-2"></a>

```emacs-lisp
;; Remove `:match-file' and `:file-match'
;; XXXX: Commented to allow migration
;; (dolist (macro '(:match-file :file-match))
;;   (assq-delete-all macro setup-macros))

;; Original Source: [[https://github.com/noctuid/dotfiles/blob/6c4dd9178a1fb5c1075f8dfd0a7fecbcd3692e8b/emacs/.emacs.d/awaken.org?plain=1#L875-L882][noctuid/dotfiles/emacs/.emacs.d/awaken.org]]
;; Then adapted for :match-file as opposed to :file-match
;; alternative version of :match-file that supports specifying mode
(setup-define :mode
  (lambda (pat &optional mode)
    (let ((mode (or mode (setup-get 'mode))))
      `(cl-pushnew (cons ,(wildcard-to-regexp pat) ',mode) auto-mode-alist)))
  :repeatable nil)
```
