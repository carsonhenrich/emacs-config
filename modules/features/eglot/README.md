- [Why Eglot?](#sec-1)
  - [TLDR](#sec-1-1)
- [Custom `:eglot-server` Setup Macro](#sec-2)
- [Toggle Eglot](#sec-3)
- [Setup [GNU ELPA - eglot](https://elpa.gnu.org/packages/eglot.html)](#sec-4)
- [Setup [fejfighter/eglot-tempel: bridge for tempel templates with eglot](https://github.com/fejfighter/eglot-tempel)](#sec-5)
- [Setup [eldoc](https://elpa.gnu.org/packages/eldoc.html)](#sec-6)
- [Setup [casouri/eldoc-box](https://github.com/casouri/eldoc-box)](#sec-7)


# Why Eglot?<a id="sec-1"></a>

I have used `lsp-mode` in the past and found a decent amount of success with it. I started looking at `eglot` once it was upstreamed into emacs core, I found that `eglot` had better integration with other packages that I was already using and decided to evaluate it more thoroughly.

In practice `eglot` made me realize there were many compromises I'd made with `lsp-mode` or places where I had to do more work than I'd prefer to.

## TLDR<a id="sec-1-1"></a>

-   **Benefit**: For me, `eglot` "just worked" more often than not, especially in integrating with builtin emacs packages.
-   **Cost**: Most LSP servers seem to assume you are using `lsp-mode` in their editor setup documentation for emacs.

# Custom `:eglot-server` Setup Macro     :early:<a id="sec-2"></a>

```emacs-lisp
(eval-when-compile
  (defsetup
   :eglot-server (&rest assoc)
   :documentation "Associate program with the current mode or specified mode(s) so eglot knows who to talk to"
   (let ((head (car assoc))
                 (tail (cdr assoc)))
         `(with-eval-after-load 'eglot
                (if (stringp ,head)
                        (push (cons ',(setup-get 'mode) ',assoc) eglot-server-programs)
                  (push (cons ,head  ',tail) eglot-server-programs))))))
```

# Toggle Eglot<a id="sec-3"></a>

```emacs-lisp
(defun ch/eglot-toggle ()
  "Toggle eglot server(s), for the current buffer/project."
  (interactive)
  (if (eglot-managed-p) (call-interactively #'eglot-shutdown)
    (eglot-ensure)))

(bind ch/code-prefix-map (:autoload :eglot "l" #'ch/eglot-toggle))
```

# Setup [GNU ELPA - eglot](https://elpa.gnu.org/packages/eglot.html)<a id="sec-4"></a>

```emacs-lisp
(setup eglot
  (:require jsonrpc)
  (:hook 'prog-mode-hook #'eglot-ensure)
  (:set eglot-report-progress nil  ; Prevent minibuffer spam
                eglot-autoshutdown t
                eglot-confirm-server-edits nil
                eglot-sync-connect nil
                ;;jsonrpc-event-hook nil ;; Optimization for eglot
                (prepend ch/default-capfs) #'eglot-completion-at-point
                (append* completion-category-overrides)
                '((eglot (styles orderless partial-completion))
                  (eglot-capf (styles orderless partial-completion)))
                )
  (:bind ch/code-prefix-map
                 "a"    #'eglot-code-actions
                 "f"    #'eglot-format-buffer
                 "r"    #'eglot-rename
                 "d"    #'eglot-find-declaration
                 "C-d"  #'eglot-find-implementation
                 )
  (:with-hook eglot-managed-mode-hook
;;	(:hook #'ch/setup-capfs)
        (:local-hook before-save-hook #'eglot-format))
  (:once "flymake"
        (:set (prepend eldoc-documentation-functions) #'flymake-eldoc-function) ;; Show flymake diagnostics first.
        )
  (:once "cape"
        ;; Enable cache busting, depending on if your server returns
        ;; sufficiently many candidates in the first place.
        (:add-advice eglot-completion-at-point :around #'cape-wrap-buster)
        )
  )
```

# Setup [fejfighter/eglot-tempel: bridge for tempel templates with eglot](https://github.com/fejfighter/eglot-tempel)<a id="sec-5"></a>

```emacs-lisp
(setup (:package eglot-tempel)
  (:once "eglot"))
```

# Setup [eldoc](https://elpa.gnu.org/packages/eldoc.html)<a id="sec-6"></a>

```emacs-lisp
(setup eldoc
  (:set eldoc-echo-area-prefer-doc-buffer 'maybe
                eldoc-documentation-function 'eldoc-documentation-compose-eagerly
                ))
```

# Setup [casouri/eldoc-box](https://github.com/casouri/eldoc-box)<a id="sec-7"></a>

```emacs-lisp
(setup (:package eldoc-box)
  (:hook 'eldoc-mode-hook #'eldoc-box-hover-mode)
  (:set eldoc-box-only-multi-line 't)
  (:bind global-map "C-`" #'eldoc-box-help-at-point)
  )
```
