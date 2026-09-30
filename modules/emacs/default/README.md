- [Context of an Earlier Configuration](#sec-1)
  - [Migration Roadmap](#sec-1-1)
    - [Migration Strategy](#sec-1-1-1)
    - [Key Principles](#sec-1-1-2)
    - [What We're Keeping from Old Config](#sec-1-1-3)
    - [What We're Improving](#sec-1-1-4)
  - [About This Configuration](#sec-1-2)
    - [Trying This Configuration](#sec-1-2-1)
    - [File Layout](#sec-1-2-2)
    - [Feature System](#sec-1-2-3)
    - [Appearance Configuration](#sec-1-2-4)
  - [References and Inspiration](#sec-1-3)
- [Tools](#sec-2)
  - [Search and Browse the Web - [browse-url.el](elisp:(find-library "browse-url.el"))](#sec-2-1)
  - [Emacs Calculator - [Calc](info:calc)](#sec-2-2)
  - [Emacs Web Wowser - [Eww](info:eww)](#sec-2-3)
    - [Simple HTML Renderer - [shr.el](elisp:(find-library "shr"))](#sec-2-3-1)
  - [Show Git Edit Marks in Gutter - [git-gutter](https://github.com/emacsorphanage/git-gutter)](#sec-2-4)
  - [Syntax Checking and Diagnostics - [Flymake](info:flymake)](#sec-2-5)
  - [Spell Checking - [Jinx](elisp:(consult-gh "minad/jinx"))](#sec-2-6)
  - [Dictionary Search - [Word Search](info:emacs#Word Search)](#sec-2-7)
  - [Thesaurus - [Synosaurus](elisp:(consult-gh "hpdeifel/synosaurus"))](#sec-2-8)
  - [Send HTTP Requests from Org-Mode - [verb](https://github.com/federicotdn/verb)](#sec-2-9)
  - [Activate Development Environments in Directories - [envrc](https://github.com/purcell/envrc)](#sec-2-10)
  - [Debugging](#sec-2-11)
    - [Emacs GDB Interface - [gdb](info:emacs#GDB Graphical Interface)](#sec-2-11-1)
    - [Debug Adaptor Protocol for Emacs - [dape](https://github.com/svaante/dape)](#sec-2-11-2)
  - [Major Mode Dependent REPL Support - [repl-toggle](https://github.com/emacsmirror/repl-toggle)](#sec-2-12)
  - [Go to file line org-protocol](#sec-2-13)
  - [[org-ref](https://github.com/jkitchin/org-ref)](#sec-2-14)
  - [Org Workflow - Denote](#sec-2-15)
  - [IRC Client - [ERC](info:erc)](#sec-2-16)
  - [Matrix Client - [Ement.el](elisp:(consult-gh "alphapapa/ement.el"))](#sec-2-17)


# Context of an Earlier Configuration<a id="sec-1"></a>

## Migration Roadmap<a id="sec-1-1"></a>

This is a fresh start for my Emacs configuration, inspired by akirak/emacs-config's approach to literate programming and maintainable configuration. The goal is to create a clean, well-documented, and modular Emacs setup.

### Migration Strategy<a id="sec-1-1-1"></a>

The migration from old-emacs-config.org will be done systematically:

1.  [X] **Phase 1: Foundation**
    -   [X] Set up basic literate programming structure
    -   [X] Implement core setup.el configuration
    -   [X] Create minimal base configuration
    -   [X] Test basic functionality

2.  [X] **Phase 2: Core Features**
    -   [X] Migrate essential editing features
    -   [X] Set up keybinding system (Meow)
    -   [X] Configure basic UI and theming
    -   [X] Implement file management

3.  [X] **Phase 3: Productivity Tools**
    -   [X] Migrate Embark, Avy, and Hydra
    -   [X] Set up completion and search
    -   [X] Configure project management
    -   [X] Implement buffer management

4.  [X] **Phase 4: Specialized Features**
    -   [X] GUI-specific configuration :@gui:
    -   [X] Workstation features :@workstation:
        -   [X] Email client (mu4e) :@mail:
        -   [X] LaTeX support :@latex:
        -   [X] Document Viewing and Calibre :@docs:
        -   [X] Financial tracking (hledger) :@finances:
        -   [X] Calendar integration (khal) :@calendar:
    -   [X] Spell checking :@spelling:

5.  [X] **Phase 5: Polish and Documentation**
    -   [X] Add comprehensive documentation
    -   [X] Create feature validation
    -   [X] Implement error handling
    -   [X] Performance optimization

### Key Principles<a id="sec-1-1-2"></a>

1.  **Minimal Base**: Keep core configuration lean and fast
2.  **Feature-Based**: Use @feature tags for optional functionality
3.  **Well-Documented**: Explain the "why" behind each decision
4.  **Reproducible**: Maintain Nix-based package management
5.  **Maintainable**: Clear structure and separation of concerns

### What We're Keeping from Old Config<a id="sec-1-1-3"></a>

-   Nix-based package management with emacs-twist
-   Feature-based conditional loading
-   Custom recipes in nix/twist/recipes/
-   Integration with hive (NixOS configuration)
-   Core packages: Embark, Avy, Hydra, Meow

### What We're Improving<a id="sec-1-1-4"></a>

-   Better documentation and explanations
-   Cleaner feature organization
-   More granular feature tags
-   Better error handling
-   Simplified configuration structure
-   Tutorial-style documentation

## About This Configuration<a id="sec-1-2"></a>

This Emacs configuration is built using:

-   **emacs-twist/twist.nix** for package management
-   **Org mode literate programming** for documentation
-   **Nix flakes** for reproducibility
-   **setup.el** as an alternative to use-package
-   **Feature-based loading** for modularity

### Trying This Configuration<a id="sec-1-2-1"></a>

To test this configuration without installing it permanently:

```sh
# Minimal base configuration
nix run github:carsonhenrich/emacs-config#emacs-temp-base

# With all features (may require external dependencies)
nix run github:carsonhenrich/emacs-config#emacs-temp-all-features
```

### File Layout<a id="sec-1-2-2"></a>

-   **emacs-config.org**: This file - the main configuration
-   **old-emacs-config.org**: Previous configuration (for reference)
-   **nix/\***: Nix configuration and custom recipes
-   **modules/\***: (Home-manager) modules

### Feature System<a id="sec-1-2-3"></a>

Features are configuration modules marked with @feature tags and can be enabled/disabled:

-   @gui: GUI-specific configuration (nerd fonts, enhanced visual features)
-   @workstation: Primary workstation features (email, calendar, financial tracking)
    -   @mail: Email client (part of workstation)
    -   @latex: LaTeX editing and compilation (part of workstation)
    -   @hledger: Financial tracking (part of workstation)
    -   @khal: Calendar integration (part of workstation)
-   @hunspell: Spell checking (standalone feature)

### Appearance Configuration<a id="sec-1-2-4"></a>

-   Basic fonts, themes, and modeline are always loaded
-   GUI-specific enhancements (nerd fonts) are in @gui feature

## TODO References and Inspiration<a id="sec-1-3"></a>

-   Note taken on <span class="timestamp-wrapper"><span class="timestamp">[2025-09-21 Sun 19:49] </span></span> Expand on inspirations (ie. mention doom emacs, neovim, terlar, akirak, Sacha Chu, System Crafters, etc.)

This configuration draws inspiration from:

-   **akirak/emacs-config**: Clean literate programming approach
-   **Tecosaur's Emacs Config**: Well-organized Doom Emacs configuration
-   **cmacrae/configs**: Another emacs-twist based configuration
-   **SystemCrafters**: Excellent Emacs tutorials and videos

# Tools<a id="sec-2"></a>

Basic utilities that enhance the Emacs experience.

## Search and Browse the Web - [browse-url.el](elisp:(find-library "browse-url.el"))<a id="sec-2-1"></a>

```emacs-lisp
(defcustom ch/search-web-handler "https://duckduckgo.com/html/?q="
  "How to search. Could be a string that accepts the search query at the end (URL-encoded)
or a function that accepts the text (unencoded)."
  :type '(choice (string :tag "Prefix URL to search engine.")
                 (function :tag "Handler function.")))

(defcustom ch/browse-url-browser-function-choices
  (list #'browse-url-default-browser
        #'browse-url-xdg-open
        #'browse-url-firefox
        #'browse-url-chromium
        #'browse-url-emacs
        #'browse-url-eww
        #'browse-url-chrome
        )
  "Choices that'll be used by `ch/browse-url-choose-browser-function'."
  )

(defun ch/browse-url-choose-browser-function (url &rest args)
  "Ask the user to choose between an internal and external web browser, the choice then persisting."
  (interactive "sURL: ")
  (apply (consult--read
          (mapcar (lambda (fn) (propertize (symbol-name fn) 'consult--candidate fn))
                  ch/browse-url-browser-function-choices)
          :prompt "Choose a browser: "
          :sort nil
          :lookup #'consult--lookup-candidate
          :default (symbol-name 'browse-url-default-browser)
          )
         url args))

(defun ch/open-url-or-search-web (&optional text-or-url)
  (interactive (list (if (region-active-p)
                         (buffer-substring (region-beginning) (region-end))
                       (or
                        (and (derived-mode-p 'org-mode)
                             (let ((elem (org-element-context)))
                               (and (eq (org-element-type elem) 'link)
                                    (buffer-substring-no-properties
                                     (org-element-begin elem)
                                     (org-element-end elem)))))
                        (thing-at-point 'url)
                        (thing-at-point 'email)
                        (thing-at-point 'filename)
                        (thing-at-point 'word)))))
  (catch 'done
    (let (links)
      (with-temp-buffer
        (insert text-or-url)
        (org-mode)
        (goto-char (point-min))
        ;; We add all the links to a list first because following them may change the point
        (while (re-search-forward org-any-link-re nil t)
          (cl-pushnew (match-string-no-properties 0) links))
        (when links
          (dolist (link links)
            (org-link-open-from-string link))
          (throw 'done links))
        ;; Try emails
        (while (re-search-forward thing-at-point-email-regexp nil t)
          (cl-pushnew (match-string-no-properties 0) links))
        (when links
          (compose-mail (string-join links ", "))
          (throw 'done links)))
      ;; Open filename if specified, or do a web search
      (cond
       ((ffap-guesser) (find-file-at-point))
       ((functionp ch/search-web-handler)
        (funcall ch/search-web-handler text-or-url))
       ((stringp ch/search-web-handler)
        (browse-url (concat ch/search-web-handler (url-hexify-string text-or-url))))))))

(setup browse-url
  (keymap-global-set "C-," #'ch/open-url-or-search-web)
  (setopt browse-url-function #'ch/browse-url-choose-browser-function
          browse-url-secondary-browser-function #'browse-url-default-browser
          )
  )
```

## Emacs Calculator - [Calc](info:calc)<a id="sec-2-2"></a>

```emacs-lisp
(setup calc
  (setopt calc-make-windows-dedicated t)
  (bind-keys
   :map ch/apps-prefix-map
   ("="   . quick-calc)
   ("C-=" . calc)
   ))
```

## Emacs Web Wowser - [Eww](info:eww)<a id="sec-2-3"></a>

```emacs-lisp
;; [[https://sachachua.com/blog/2025/07/emacs-open-urls-or-search-the-web-plus-browse-url-handlers/][Source]]
(defun ch/eww-rename-buffer ()
  (when (eq major-mode 'eww-mode)
    (when-let ((string (or (plist-get eww-data :title)
                           (plist-get eww-data :url))))
      (format "*%s - %s*" (or (nerd-icons-mdicon "nf-md-web") "eww") string))))

(setup eww
  (bind-keys :map ch/apps-prefix-map ("b" . browse-url))
  (setopt eww-search-prefix "https://duckduckgo.com/html/?q="
          eww-auto-rename-buffer 'ch/eww-rename-buffer))
```

### Simple HTML Renderer - [shr.el](elisp:(find-library "shr"))<a id="sec-2-3-1"></a>

```emacs-lisp
(setup shr
  ;; I don't want your website's colors I want my colorscheme
  (setq shr-color-visible-luminance-min 80
        shr-color-visible-distance-min 5
        shr-use-colors nil)
  (advice-add #'shr-colorize-region :around
              (defun shr-no-colourise-region (&rest ignore)))
  )
```

## Show Git Edit Marks in Gutter - [git-gutter](https://github.com/emacsorphanage/git-gutter)<a id="sec-2-4"></a>

```emacs-lisp
(setup (:package git-gutter)
  (global-git-gutter-mode 1)
  (defhydra git-gutter-hydra (:hint nil)
    "Git Gutter: "
    ("n"  git-gutter:next-hunk "Next" :column "Navigation")
    ("p"  git-gutter:previous-hunk "Previous")
    ("e"  git-gutter:end-of-hunk "Jump to End of Hunk")
    ("="  git-gutter:popup-hunk "Popup")
    ("s"  git-gutter:stage-hunk "Stage" :column "Edit")
    ("v"  git-gutter:revert-hunk "Revert")
    ("h"  git-gutter:mark-hunk "Mark")
    ("." git-gutter:set-start-revision "Set Base Revision to Diff Against" :column "Misc")
    ("%"  git-gutter:statistic "Show Stats")
    ("q"  nil "quit" :exit t)
    )
  (bind-key "=" #'git-gutter-hydra/body 'ch/code-prefix-map)
  )
```

## Syntax Checking and Diagnostics - [Flymake](info:flymake)<a id="sec-2-5"></a>

Flymake provides a framework for a variety of checks to run and expose errors.

```emacs-lisp
(setup flymake
  (:autoload
      flymake-show-project-diagnostics
    flymake-goto-next-error
    flymake-goto-prev-error
    )
  (:set flymake-show-diagnostics-at-end-of-line 't
        ;;              (prepend eldoc-documentation-functions) #'flymake-eldoc-function
        )
  (:bind ch/code-prefix-map
         "e"   #'flymake-show-project-diagnostics
         "M-n" #'flymake-goto-next-error
         "M-p" #'flymake-goto-prev-error
         )
  )
```

## Spell Checking - [Jinx](elisp:(consult-gh "minad/jinx"))<a id="sec-2-6"></a>

Spell checking configuration with [minad/jinx: 🪄 Enchanted Spell Checker](https://github.com/minad/jinx?tab=readme-ov-file) using Hunspell as the back-end.

**Requires configuration of Hunspell on the system.**

```emacs-lisp
;; TODO: Do we need jinx to support LocalWords? https://github.com/minad/jinx/wiki#make-jinx-read-from-localwords
(setup (:package jinx)
  (:nixpkgs "enchant")
  (:hook-into 'text-mode-hook)
  (bind-keys
   ("M-$" . jinx-correct)
   ("C-M-$" . jinx-languages)
   )
  )
```

## Dictionary Search - [Word Search](info:emacs#Word Search)<a id="sec-2-7"></a>

Doesn't necessarily require the running of `dictd` (or some other local dict.org server) but that will make offline search possible.

```emacs-lisp
(setup dictionary
  (setopt dictionary-server nil
          dictionary-default-strategy "re") ;; Try local first
  (bind-keys :map ch/search-prefix-map ("d" . dictionary-search))
  )
```

## Thesaurus - [Synosaurus](elisp:(consult-gh "hpdeifel/synosaurus"))<a id="sec-2-8"></a>

```emacs-lisp
(setup (:package synosaurus popup)
  (:nixpkgs "wordnet")
  (bind-keys
   :map ch/search-prefix-map
   ("t" . synosaurus-lookup)
   ("M-t" . synosaurus-choose-and-insert)
   ("C-t" . synosaurus-choose-and-replace)
   )
  (setopt synosaurus-choose-method 'popup
          synosaurus-backend #'synosaurus-backend-wordnet))
```

## Send HTTP Requests from Org-Mode - [verb](https://github.com/federicotdn/verb)<a id="sec-2-9"></a>

```emacs-lisp
(setup (:package verb)
  (:load-after org-mode)
  (:minor-match-file "*.verb.org")
  (bind-key "C-c C-r" verb-command-map org-mode-map)
  (:org-babel-lang verb "verb" "api")
  )
```

## Activate Development Environments in Directories - [envrc](https://github.com/purcell/envrc)<a id="sec-2-10"></a>

Support for `direnv`, which operates buffer-locally, should be installed alongside inheritenv.

```emacs-lisp
(setup (:package envrc
                 inheritenv)
  (:nixpkgs direnv)
  (:with-mode envrc-global-mode
    (:hook-into 'after-init-hook)))
```

## Debugging<a id="sec-2-11"></a>

### Emacs GDB Interface - [gdb](info:emacs#GDB Graphical Interface)<a id="sec-2-11-1"></a>

```emacs-lisp
(setup comint
  (:local-hook kill-buffer-hook #'comint-write-input-ring))

(setup gdb-mi
  (:nixpkgs "gdb")
  (bind-keys :map ch/code-prefix-map ("C-D" . gdb))
  (setopt gdb-many-windows t
          gdb-restore-window-configuration-after-quit t)
  (with-eval-after-load 'golden-ratio
    (setopt golden-ratio-exclude-modes
            (append '(debugger-mode
                      gdb-frames-mode
                      gdb-locals-mode
                      gdb-memory-mode
                      gdb-parent-mode
                      gdb-script-mode
                      gdb-threads-mode
                      gdb-registers-mode
                      gdb-breakpoints-mode
                      gdb-disassembly-mode
                      gdb-inferior-io-mode
                      gdb-rules-buffer-mode)
                    golden-ratio-exclude-modes)
            ))
  )
```

### Debug Adaptor Protocol for Emacs - [dape](https://github.com/svaante/dape)<a id="sec-2-11-2"></a>

```emacs-lisp
(setup (:package dape)
  (:set window-sides-vertical t ;; Left and right side windows occupy full frame height
        dape-key-prefix "\C-x\C-a" ;; Same as gud (we could set to nil to not have a prefix arg)
        ;; dape-buffer-window-arrangement 'right ;; Info buffers to the right
        dape-buffer-window-arrangement 'right ;; Info buffers like gud (gdb-mi)
        dape-info-hide-mode-line nil
        dape-inlay-hints t
        )
  (:bind ch/code-prefix-map "`" #'dape)
  (:once-loaded
                                                                                ; Load breakpoints on startup
    (dape-breakpoint-load)
    ;; Save breakpoints on quit
    (:hook 'kill-emacs-hook #'dape-breakpoint-save)
    ;; Save buffers on startup, useful for interpreted languages
    (:hook 'dape-start-hook (lambda () (save-some-buffers t t)))
    ;; Pulse source line (performance hit)
    (:hook 'dape-display-source-hook #'pulse-momentary-highlight-one-line)
    ;; Kill compile buffer on build success
    (:hook 'dape-compile-hook #'kill-buffer)
    )

  ;; NOTE: Turn on global bindings for setting breakpoints with mouse
  ;; (dape-breakpoint-global-mode +1)
  )
```

## Major Mode Dependent REPL Support - [repl-toggle](https://github.com/emacsmirror/repl-toggle)<a id="sec-2-12"></a>

```emacs-lisp
(setup (:package repl-toggle)
  (:set rtog/fullscreen nil)
  (:bind (global-map "C-c C-z" 'nil) ;; Unbind the default key
         (ch/code-prefix-map "." #'rtog/toggle-repl)
         )
  )
```

## Go to file line org-protocol     :ARCHIVE:<a id="sec-2-13"></a>

## [org-ref](https://github.com/jkitchin/org-ref)     :ARCHIVE:<a id="sec-2-14"></a>

## Org Workflow - Denote     :ARCHIVE:<a id="sec-2-15"></a>

## IRC Client - [ERC](info:erc)<a id="sec-2-16"></a>

```emacs-lisp
(setup erc
  (:require doom-modeline)
  (bind-keys :map ch/apps-prefix-map ("i" . erc))
  )
```

## TODO Matrix Client - [Ement.el](elisp:(consult-gh "alphapapa/ement.el"))<a id="sec-2-17"></a>

```emacs-lisp
(setup (:package ement)
  (bind-keys :map ch/apps-prefix-map ("M" . ement-connect))
  )
```
