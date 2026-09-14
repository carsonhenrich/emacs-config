- [Require](#sec-1)
- [Define macro `defsetup`](#sec-2)
- [Core Setup Macros](#sec-3)
  - [Override `:package` and add `:nixpkgs`](#sec-3-1)
  - [`:autoload`](#sec-3-2)
  - [`:set` (Replaces `:option`)](#sec-3-3)
  - [`:set-on-load`](#sec-3-4)
  - [`:set-local` (Replaces `:local-set`)](#sec-3-5)
  - [`:require` (Replaces upstream)](#sec-3-6)
  - [`:face`](#sec-3-7)
  - [`:add-advice`](#sec-3-8)
  - [`:set-font`](#sec-3-9)
  - [`:load-after`](#sec-3-10)
  - [`:quietly`](#sec-3-11)
  - [`:mode-remap`](#sec-3-12)
  - [`:minor-match-file`](#sec-3-13)
  - [Borrowed Macros](#sec-3-14)
    - [[github:Elilif/.elemacs/core/core-setup.el](https://github.com/Elilif/.elemacs/blob/ff4f2e3076de5aa653479f37b77d294940d0a828/core/core-setup.el)](#sec-3-14-1)
  - [Macros to Move](#sec-3-15)
- [Create New Unified Configuration Interface](#sec-4)
- [Test out init time with setopt alone versus setopt/setq](#sec-5)

Setup.el provides a cleaner alternative to use-package with better modularity.

# Require     :early:<a id="sec-1"></a>

Load setup.el first, clearly we cannot use setup.el to load setup.el

```emacs-lisp
(require 'setup)
(require 'cl-lib)
```

# Define macro `defsetup`     :early:<a id="sec-2"></a>

Custom shorthand macro for less verbose configuration management.

```emacs-lisp
(defmacro defsetup (name signature &rest body)
  "Shorthand for `setup-define'.

NAME is the name of the local macro.  SIGNATURE is used as the argument
list for FN.  Any following keywords in BODY are passed as OPTS to
`setup-define'."
  (declare (debug defun))
  (let (opts)
    (while (keywordp (car body))
      (let* ((prop (pop body))
             (val `',(pop body)))
        (setq opts (nconc (list prop val) opts))))
    `(setup-define ,name
       (cl-function (lambda ,signature ,@body))
       ,@opts)))
```

# Core Setup Macros     :early:<a id="sec-3"></a>

These macros will be used throughout the configuration for common patterns.

## Override `:package` and add `:nixpkgs`<a id="sec-3-1"></a>

These two macros really only tell [emacs-twist/twist-nix](https://github.com/emacs-twist/twist.nix) what should be installed on the `exec-path` and `load-path` for the configuration. In other words `package` has nothing to do with what is actually installed.

```emacs-lisp
(defsetup :package (package)
          :documentation "Fake installation of PACKAGE for twist-nix."
          :repeatable t
          :shorthand cadr
                  (ignore package)
                  )

(defsetup :nixpkgs (nixpackage)
          :documentation "Fake installation of PACKAGE via nixpkgs for twist-nix."
          :repeatable t
                  (ignore nixpackage)
                  )
```

## `:autoload`<a id="sec-3-2"></a>

```emacs-lisp
(setup-define :autoload
  (lambda (func)
    (let ((fn (if (memq (car-safe func) '(quote function))
                  (cadr func)
                func)))
      `(unless (fboundp (quote ,fn))
         (autoload (function ,fn) ,(symbol-name (setup-get 'feature)) nil t))))
  :documentation "Autoload COMMAND if not already bound."
  :repeatable t
  :signature '(FUNC ...))
```

## `:set` (Replaces `:option`)<a id="sec-3-3"></a>

Use `setopt` to set variables and customizations

```emacs-lisp
(assq-delete-all :option  setup-macros)
(setup-define :set
   (setup-make-setter
        (lambda (name)
      `(funcall (or (get ',name 'custom-get)
                                        #'symbol-value)
                                ',name))
        (lambda (name val)
      `(setopt ,name ,val)))

  :documentation "Set the option NAME to VAL.
NAME may be a symbol, or a cons-cell.  If NAME is a cons-cell, it
will use the car value to modify the behaviour.  These forms are
supported:

(append VAR)    Assuming VAR designates a list, add VAL as its last
                element, unless it is already member of the list.

(prepend VAR)   Assuming VAR designates a list, add VAL to the
                beginning, unless it is already member of the
                list.

(remove VAR)    Assuming VAR designates a list, remove all instances
                of VAL.

(append* VAR)  Assuming VAR designates a list, add each element
               of VAL to the end of VAR, keeping their order,
               unless it is already a member of the list.

(prepend* VAR) Assuming VAR designates a list, add each element
               of VAL to the start of VAR, keeping their order,
               unless it is already a member of the list.

(remove* VAR)  Assuming VAR designates a list, remove all
               instances of each element of VAL.

Note that if the value of an option is modified partially by
append, prepend, remove, one should ensure that the default value
has been loaded. Also keep in mind that user options customized
with this macro are not added to the \"user\" theme, and will
therefore not be stored in `custom-set-variables' blocks."
  :debug '(sexp form)
  :repeatable t)
```

## TODO `:set-on-load`<a id="sec-3-4"></a>

Use `setopt` to set variables and customizations AFTER feature is loaded

```emacs-lisp
(setup-define :set-on-load
  (setup-make-setter
   (lambda (name)
     `(funcall (or (get ',name 'custom-get)
                   #'symbol-value)
               ',name))
   (lambda (name val)
     `(setopt ,name ,val)))
  :documentation "Like default `:option', but set variables after the feature is loaded."
  :debug '(sexp form)
  :repeatable t
  :after-loaded t)
```

## `:set-local` (Replaces `:local-set`)<a id="sec-3-5"></a>

Uses `setopt-local` to set variables and customizations

```emacs-lisp
(setup-define :set-local
  (setup-make-setter
   (lambda (name)
     (if (consp name) (cadr name) name))
   (lambda (name val)
     `(add-hook ',(setup-get 'hook) (lambda () (setopt-local ,name ,val)))))
  :documentation "Set the value of NAME to VAL in buffers of the current mode.
NAME may be a symbol, or a cons-cell.  If NAME is a cons-cell, it
will use the car value to modify the behaviour. These forms are
supported:

(append VAR)    Assuming VAR designates a list, add VAL as its last
                element, unless it is already member of the list.

(prepend VAR)   Assuming VAR designates a list, add VAL to the
                beginning, unless it is already member of the
                list.

(remove VAR)    Assuming VAR designates a list, remove all instances
                of VAL.

(append* VAR)   Assuming VAR designates a list, add each element
                of VAL to the end of VAR, keeping their order,
                unless it is already a member of the list.

(prepend* VAR)  Assuming VAR designates a list, add each element
                of VAL to the start of VAR, keeping their order,
                unless it is already a member of the list.

(remove* VAR)   Assuming VAR designates a list, remove all
                instances of each element of VAL."
  :debug '(sexp form)
  :repeatable t)
```

## `:require` (Replaces upstream)<a id="sec-3-6"></a>

```emacs-lisp
;; Source: [[https://github.com/noctuid/dotfiles/blob/6c4dd9178a1fb5c1075f8dfd0a7fecbcd3692e8b/emacs/.emacs.d/awaken.org?plain=1#L830-L844][noctuid/dotfiles/emacs/.emacs.d/awaken.org]]
;; infers feature name unlike builtin :require
(setup-define :require
    (lambda (&rest features)
      (if features
          `(progn ,@(mapcar
                     (lambda (feature)
                       `(unless (require ',(or feature (setup-get 'feature))
                                          nil t)
                          ,(setup-quit)))
                     features))
        `(unless (require ',(setup-get 'feature) nil t)
           ,(setup-quit))))
    :documentation "Try to require FEATURE, or stop evaluating body.
The first FEATURE can be used to deduce the feature context."
    :repeatable nil)
```

## `:face`<a id="sec-3-7"></a>

```emacs-lisp
(setup-define :face
  (lambda (face spec) `(custom-set-faces (quote (,face ,spec))))
  :documentation "Customize FACE to SPEC."
  :signature '(face spec ...)
  :debug '(setup)
  :repeatable t
  :after-loaded t)
```

## TODO `:add-advice`<a id="sec-3-8"></a>

```emacs-lisp
(setup-define :add-advice
  (lambda (symbol where function &optional props)
    `(advice-add ',symbol ,where ,function))
  :documentation "Add a piece of advice on a function.
 See `advice-add' for more details."
  :after-loaded t
  :debug '(sexp sexp function-form)
  :ensure '(nil nil func)
  :repeatable t)
```

## `:set-font`<a id="sec-3-9"></a>

```emacs-lisp
(setup-define :set-font
  (lambda (font)
    `(add-hook ',(setup-get 'hook)
               (lambda ()
                 (let ((face-name (intern (format "%s-font-face" ',(setup-get 'mode)))))
                   (unless (facep face-name)
                     (make-face face-name))
                   (set-face-attribute face-name nil :font ,font)
                   (setq buffer-face-mode-face face-name)
                   (buffer-face-mode)))))
  :documentation "Set the font for the current mode.
This will create a unique face for the mode and set the buffer
font to FONT using that face."
  :debug '(form)
  :repeatable t)

```

## `:load-after`<a id="sec-3-10"></a>

```emacs-lisp
(setup-define :load-after
  (lambda (&rest features)
    (cl-loop with body = `(require ',(setup-get 'feature))
             for feature in (nreverse features)
             do (setq body `(with-eval-after-load ',feature ,body))
             finally return body))
  :documentation "Load the current feature after FEATURES have been loaded."
  :debug '(&rest symbolp))
```

## `:quietly`<a id="sec-3-11"></a>

```emacs-lisp
(setup-define :quietly
  (lambda (&rest body)
    `(cl-letf (((symbol-function 'message) #'format))
       ,(macroexp-progn body)))
  :documentation "Evaluate BODY but keep the echo era clean."
  :debug '(setup))
```

## TODO `:mode-remap`<a id="sec-3-12"></a>

```emacs-lisp
(defsetup :mode-remap (mode)
          :documentation "Associate the current mode as a replacement for major mode MODE in `major-mode-remap-alist'"
          :repeatable t
          :indent 1
          `(add-to-list 'major-mode-remap-alist (cons ',mode ',(setup-get 'mode)))
          )
```

## TODO `:minor-match-file`<a id="sec-3-13"></a>

```emacs-lisp
(defsetup :minor-match-file (pat)
                  :documentation "Associate the current mode with files that match PAT."
                  :debug '(form)
                  :repeatable t
                  :indent 1
                  `(:require auto-mode-alist
                                         (add-to-list 'auto-mode-alist (cons ,(wildcard-to-regexp pat) ',(setup-get 'mode))))
                  )
```

## Borrowed Macros<a id="sec-3-14"></a>

The following macros were not written by me, their sources are linked in headers and in output init files they should be properly tagged with licensing information.

**If you are the author of any of this code and take issue to it's inclusion here please reach out to me by [Email](mailto:carson03henrich@gmail.com)**

### [github:Elilif/.elemacs/core/core-setup.el](https://github.com/Elilif/.elemacs/blob/ff4f2e3076de5aa653479f37b77d294940d0a828/core/core-setup.el)<a id="sec-3-14-1"></a>

1.  Reuse Snippet Header

    ```emacs-lisp
    ;; SPDX-SnippetBegin
    ;; SPDX-SnippetCopyrightText: 2022 Eli <eli.q.qian@gmail.com>
    ;; SPDX-License-Identifier: MIT
    ;;
    ;; If you are the author of any of this code and take issue to it's
    ;; inclusion or handling here please reach out to me by email at
    ;; carson03henrich@gmail.com
    ```

2.  Requires

    ```emacs-lisp
    (require 'setup)
    ```

3.  `:init`

    ```emacs-lisp
    (setup-define :init
      (lambda (&rest body) (macroexp-progn body))
      :documentation "Init keywords like use-package and leaf.")
    ```

4.  Reuse Snippet End

    ```emacs-lisp
    ;; SPDX-SnippetEnd
    ```

## TODO Macros to Move<a id="sec-3-15"></a>

```emacs-lisp
(defsetup :mode-repl (repl-fn)
          :documentation "Add an entry to `rtog/mode-repl-alist'."
          (with-eval-after-load 'repl-toggle
            (push (cons ',(setup-get 'mode) ',repl-fn)
                  rtog/mode-repl-alist)
                        (add-hook ',(setup-get 'hook) #'repl-toggle-mode)
                        ))

(defsetup :org-babel-lang (identifier &rest block-strings)
          :documentation "Associate the current mode with LANG src blocks in org-mode"
          :repeatable nil
          :indent 1
          `(with-eval-after-load 'org
             (with-eval-after-load 'ob
               (when ',identifier
                 (org-babel-do-load-languages 'org-babel-load-languages (cons '(,identifier . t) org-babel-load-languages)))
               (mapcar (lambda (string) (add-to-list 'org-src-lang-modes (cons string (intern (replace-regexp-in-string (rx "-mode" eos) "" (symbol-name ',(setup-get 'mode)))))))
                       ',block-strings)
               )))
```

# TODO Create New Unified Configuration Interface<a id="sec-4"></a>

-   **Motivation:** There is too much ad-hoc inconsistency between each of my package configurations
    -   Why is this a problem?
        -   If I want to make some change say I discover that setopt exists instead of setq, I need to make many changes
        -   I cannot easily locate where something is defined
        -   If I was really consistent (where possible) I could define simple templates which would meet the vast majority of my needs
    -   Also I just need this whole configuration to run together more coherently, currently packages make assumptions about other packages all the time, that's a problem
        -   Setup can solve this in some really clever ways but I need to use it to do so
        -   Also this config just makes too many assumptions, it works well when everything is going as planned but things are never going as planned (See Secret-Service Integration)
-   **Initial Thoughts:** How would I go about this? What would I need?
    -   Need to support at least 80% of configuration situations
        -   Hooks (with precedence)
        -   Bindings (supporting the full range of bind things all in one macro)
            -   Repeat/Hydra/Transient
            -   Maps (Bind the same things in multiple maps)
            -   Prefixes (Bind many keys with the same prefix applied to each)
            -   Embark Maps (Allow a map to be made consistent between an embark/normal map)
                -   How do we use categories with this
        -   Settings (Use setopt where appropriate, use setq where not)
            -   This'll force me into ensuring that I am obeying the defined types and things, if the package I'm using does a poor job of defining types that'll force my configuration to be that little bit uglier (aka force me to make a PR myself, or even el-patch/nix patch it)
            -   Should allow some kind of update/override system for settings, let's not deal with this cons/append shit
        -   Advice (really other I should be using el-patch instead, right??)
    -   General ideas on formatting, while I have preferred fewer parenthesis in the past al-la setopt/setq I think for formatting/processing/navigating/flexibility it really is just easier if I surround every 'thing' (binding, map, definition, setting) in it's own set of parenthesis (unless the full macro deals with a list of things ie. :nixpkgs or :package or :require).
    -   Clarify loading times
        -   expand :when-loaded to run when this package is loaded versus when something else is loaded
-   **Stretch Ideas:** If I were to go *almost* too far, what would I do?
    -   Defining new user-options?
        -   As it is now I have defined a good number of options and don't make use of consistent naming, customization groups, or other general good practices because I am not forced too and I would need to write too much boilerplate.
    -   Defining Major UI Elements
        -   Consult(-omni) sources?
        -   At this point consult should be a through-line between all Emacs interfaces
        -   As should Embark (especially empowered by Avy)
            -   Defining additional embark actions and embark targets
        -   Buffer Rules, Listen I'm getting real tired of having to define buffer rules let's make this easier
        -   Help for different types
        -   Pairs for different modes (smartparens)
        -   Temp.el Templates
        -   Marginalia Annotations for Different Types
        -   Corfu Completions in different modes
        -   Eglot and other supported mode-specific/project-specific enhancements
            -   How cool would it be if I could just press a key bind and have a transient menu of things that I can do in the current project
                -   Whether it is through setting dir-locals or we define some predicates run on a given project (likely a combination)
                -   For example: We click our in-project transient menu and it see that we have a Makefile so we get all of the defined actions as options, or it has a flake.lock/flake.nix so we can update the flake inputs and do other nix things (nix3.el anyone????) that kind of thing would be a game changer.

-   **Limits:** Okay but let's be realistic how far is too far

# TODO Test out init time with setopt alone versus setopt/setq<a id="sec-5"></a>

Reasoning: [Setting Variables (GNU Emacs Lisp Reference Manual)](https://www.gnu.org/software/emacs/manual/html_node/elisp/Setting-Variables.html#index-setopt)

> The setopt macro can be used on regular, non-user option variables, but is much less efficient than setq. The main use case for this macro is setting user options in the user’s init file.

So I think a smart choice would be to see if it's even worth checking if variables are customizable (with `custom-variable-p`) or really just how big the performance change is.

Quick thing that I just noticed is we won't be able to check if a variable is customizable prior to it being loaded. Rather it's treated like it's not until the variable gets defined, BUUUUT if you use `setopt` to set it prior to being loaded instead of `setq` you still get the benefits of `setopt` (Type Checking at least). So I'll see how bad the load time is once I've made this change and we'll go from there.
