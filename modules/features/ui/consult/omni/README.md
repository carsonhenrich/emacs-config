- [Define Custom consult-omni-multi](#sec-1)
- [Setup](#sec-2)
- [Setup [browser-hist](https://github.com/agzam/browser-hist.el)](#sec-3)


# Define Custom consult-omni-multi<a id="sec-1"></a>

```emacs-lisp
(defmacro ch/consult-omni-defmulti (sym sources)
  "Define a custom multi-source consult omni interactive command"
  (let* ((str (symbol-name sym))
         (str-sources (concat str "-sources"))
         (sym-sources (intern str-sources))
         )
    `(progn
       (defcustom ,sym-sources ,sources
         ,(format "Sources to be used with `%s'" str)
         )

       (defun ,sym (&optional initial prompt sources no-callback &rest args)
         ,(format "Custom interactive consult-omni

This is similar to `consult-omni-multi', but runs the search on
web sources defined in `%s'.
See `consult-omni-multi' for more details.
" str-sources)
         (interactive "P")
         (let ((prompt (or prompt (concat "[" (propertize ,str 'face 'consult-omni-prompt-face) "]" " Search:  ")))
               (sources (or sources ,sym-sources)))
           (consult-omni-multi initial prompt sources no-callback args)))
       )
    )
  )

(ch/consult-omni-defmulti consult-omni-system '("locate"
                                                "ripgrep-all"
                                                "Apps"
                                                "Process"
                                                "man"
                                                ))

(ch/consult-omni-defmulti consult-omni-emacs '("calc"
                                               "consult buffer sources"
                                               "buffers text search"
                                               "Projects"
                                               ))

;; The goal here is to investigate or discover, using only local resources
(ch/consult-omni-defmulti consult-omni-local '("Browser History"
                                               "Dictionary"
                                               "elfeed"
                                               "mu4e"
                                               "Notes Search"
                                               "Org Agenda"
                                               ))

;; The goal here is to investigate or discover, allowing non-local resources
(ch/consult-omni-defmulti consult-omni-remote (append
                                               consult-omni-local-sources
                                               '("Brave"
                                                 "Brave AutoSuggest"
                                                 "Wikipedia"
                                                 "StackOverflow"
                                                 "Invidious"
                                                 "GitHub"
                                                 )))

;; The goal here is explicit research
(ch/consult-omni-defmulti consult-omni-scholar '("Notes Search"
                                                 "Scopus"
                                                 "PubMed"
                                                 "OpenAlex"
                                                 "doiorg"
                                                 ))
```

# Setup<a id="sec-2"></a>

```emacs-lisp
(setup (:package consult-omni mpv)
  (:load-after consult)
  (:nixpkgs "gh"
            "fd")
  (:also-load mu4e
              elfeed
              denote
              ispell)
  (:autoload consult-omni)
  (:require consult-omni-sources
            consult-omni-embark)

  (consult-omni-sources-load-modules)
  (bind-keys
   ("C-c <SPC>" . consult-omni)
   :map embark-file-map
   ("X" . consult-omni-open-with-app))

  (setq consult-omni-dict-external-dictionary-url
        (concat "https://dict.org/bin/Dict?"
                (url-build-query-string `((Form "Dict2")
                                          (Database "*")
                                          (Strategy ,consult-omni-dict-default-strategy)
                                          (Query))
                                        nil
                                        t)
                "%s")
        )

  (setopt ch/search-web-handler #'consult-omni-remote
          ;; consult-omni-gptel-backend ch/gptel-ollama-backend
          consult-omni-locate-args consult-locate-args
          consult-omni-process-backend "proced"
          consult-omni-notes-files (flatten-list (list (denote-directories))) ;; guarantees a list
          consult-omni--notes-new-func #'consult-omni--notes-new-create-denote
          consult-omni-alternate-browse-function #'eww-browse-url
          consult-omni-apps-open-command-args "uwsm app --"
          consult-omni-brave-api-key (lambda () (get-secret "BRAVE_AUTOSUGGEST_API_KEY"))
          consult-omni-brave-autosuggest-api-key (lambda () (get-secret "BRAVE_SEARCH_API_KEY"))
          consult-omni-default-autosuggest-command #'consult-omni-brave-autosuggest
          consult-omni-default-browse-function #'browse-url
          consult-omni-default-count 5
          consult-omni-default-preview-function #'eww-browse-url
          consult-omni-default-search-engine "Brave"
          consult-omni-default-interactive-command #'consult-omni-multi

          consult-omni-dict-use-single-buffer t
          consult-omni-dict-number-of-lines 1
          consult-omni-dict-predicate #'always
          consult-omni-dict-default-strategy dictionary-default-strategy
          consult-omni-dict-search-interface dictionary-search-interface
          consult-omni-dict-server dictionary-server

          consult-omni-dynamic-input-debounce 0.8
          consult-omni-dynamic-input-throttle 1.6
          consult-omni-dynamic-input-throttle 1.8
          consult-omni-embark-default-term #'vterm
          consult-omni-embark-video-default-player  #'mpv-play-url
          consult-omni-gptel-model "OpenRouter:tngtech/deepseek-r1t2-chimera:free"
          consult-omni-open-with-prompt "  "
          consult-omni-projects-default-projects-folder project-directory
          consult-omni-projects-vc-backend 'magit
          consult-omni-ripgrep-all-args (append consult-omni-ripgrep-all-args '("--max-count=10" "--max-columns-preview"))
          consult-omni-show-preview t
          consult-omni-url-queue-timeout 60
          consult-omni-url-use-queue nil
          ;; Consult omni shouldn't require internet access by default
          consult-omni-multi-sources (append
                                      consult-omni-system-sources
                                      consult-omni-emacs-sources
                                      consult-omni-local-sources
                                      ))


  ;; "Google AutoSuggest"
  ;; "Google"
  ;; "DuckDuckGo API"

  ;; "ChatGPT"
  ;; "Bing"

  (defvar-keymap embark-become-consult-omni-map
    :doc "Embark become keymap for shell commands."
    :parent embark-meta-map
    "SPC" #'consult-omni-multi
    "C-l" #'consult-omni-local
    "C-r" #'consult-omni-remote
    "C-s" #'consult-omni-scholar
    "C-e" #'consult-omni-emacs
    "g"   #'consult-omni-gptel
    "h"   #'consult-omni-github
    "w"   #'consult-omni-wikipedia
    "y"   #'consult-omni-invidious
    "e"   #'consult-omni-elfeed
    "m"   #'consult-omni-mu4e
    "o"   #'consult-omni-org-agenda
    "n"   #'consult-omni-notes-search
    "s"   #'consult-omni-buffers-text-search
    "H"   #'consult-omni-browser-history
    )

  (add-to-list 'embark-become-keymaps embark-become-consult-omni-map)
  )
```

# Setup [browser-hist](https://github.com/agzam/browser-hist.el)<a id="sec-3"></a>

```emacs-lisp
(setup (:package browser-hist)
  (:require embark)
  (setq browser-hist-default-browser 'firefox)
  )
```
