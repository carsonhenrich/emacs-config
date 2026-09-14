    - [Execute Actions on Various Entities - [Embark](info:embark)](#sec-1)

# Execute Actions on Various Entities - [Embark](info:embark)<a id="sec-1"></a>

Act on targets like files, regions, links, words, and more. Think of it like a keyboard driven right-click menu.

```emacs-lisp
;; From the embark wiki https://github.com/oantolin/embark/wiki/Additional-Configuration#use-which-key-like-a-key-menu-prompt
(defun embark-which-key-indicator ()
  "An embark indicator that displays keymaps using which-key.
The which-key help message will show the type and value of the
current target followed by an ellipsis if there are further
targets."
  (lambda (&optional keymap targets prefix)
    (if (null keymap)
        (which-key--hide-popup-ignore-command)
      (which-key--show-keymap
       (if (eq (plist-get (car targets) :type) 'embark-become)
           "Become"
         (format "Act on %s '%s'%s"
                 (plist-get (car targets) :type)
                 (embark--truncate-target (plist-get (car targets) :target))
                 (if (cdr targets) "…" "")))
       (if prefix
           (pcase (lookup-key keymap prefix 'accept-default)
             ((and (pred keymapp) km) km)
             (_ (key-binding prefix 'accept-default)))
         keymap)
       nil nil t (lambda (binding)
                   (not (string-suffix-p "-argument" (cdr binding))))))))

(defun embark-hide-which-key-indicator (fn &rest args)
  "Hide the which-key indicator immediately when using the completing-read prompter."
  (which-key--hide-popup-ignore-command)
  (let ((embark-indicators
         (remq #'embark-which-key-indicator embark-indicators)))
    (apply fn args)))

(advice-add #'embark-completing-read-prompter
            :around #'embark-hide-which-key-indicator)

(setup (:package embark)
  (:require-incrementally)
  (:set embark-indicators '(embark-which-key-indicator
                                  embark-highlight-indicator
                                  embark-isearch-highlight-indicator)
                        prefix-help-command #'embark-prefix-help-command
                (append display-buffer-alist) '("\\`\\*Embark Collect \\(Live\\|Completions\\)\\*" nil
                                                                                (window-parameters (mode-line-format . none)))

        embark-become-keymaps
                (list
                 (defvar-keymap embark-become-help-map
                   :doc "Keymap for Embark help actions."
                   :parent embark-meta-map)
   (defvar-keymap embark-become-match-map
           :doc "Embark become keymap for search."
           :parent embark-meta-map)
   (defvar-keymap embark-become-file+buffer-map
           :doc "Embark become keymap for files and buffers."
           :parent embark-meta-map)

   (defvar-keymap embark-become-shell-command-map
           :doc "Embark become keymap for shell commands."
           :parent embark-meta-map)
   )
                )

  (:once-loaded
   (:bind
        (global-map
         "C-." #'embark-act
         "C-;" #'embark-dwim
         "<remap> <describe-bindings>" #'embark-bindings
         )
        (embark-become-help-map
         "C-f" #'apropos-function ;; Includes Macros and Commands
         "C-l" #'apropos-library
         "C-o" #'apropos
         "C-v" #'apropos-variable
         "C-x" #'apropos-command
         "C-p" #'list-packages
         "d"   #'apropos-documentation
         "p"   #'describe-package
         "u"   #'apropos-user-option
         "m"   #'man
         "l"   #'find-library
         "M-x" #'execute-extended-command
         )
        (embark-become-match-map
         "M-o"  #'occur
         )
        (embark-become-file+buffer-map
         "f"   #'find-file
         "4 f" #'find-file-other-window
         "M-f" #'consult-fd
         "r"   #'consult-recent-file
         "b"   #'consult-buffer
         "M-b" #'consult-bookmarks
         "4 b" #'switch-to-buffer-other-window
         )
        (embark-become-shell-command-map
         "!" #'shell-command
         "&" #'async-shell-command
         "|" #'shell-command-on-region
         "c" #'comint-run
         ":" #'eval-expression
         "e" #'eshell
         )
        )

   ;; Add Embark to the mouse context menu. Also enable `context-menu-mode'.
   (context-menu-mode 1)
   (:hook 'context-menu-functions #'embark-context-menu 100)
   )
  )

;; Embark-consult integration
(setup (:package embark-consult)
  (:require-once "embark"))

;; TODO: Move
;; (:bind embark-become-shell-command-map "t" #'vterm)
;; (:bind
;;   (embark-become-file+buffer-map "c"   #'calibredb-consult-read)
;;   (embark-become-match-map "c"    #'calibredb-consult-ripgrep-all)
;; )
;; (:bind embark-become-file+buffer-map "v"   #'magit-status)

;; (:once "consult"
;; 		 (:bind
;; 		  (embark-become-help-map
;; 		   "i"   #'consult-info
;; 		   "m"   #'consult-man
;; 		   )
;; 		  (embark-become-match-map
;; 		   "u"    #'consult-focus-lines
;; 		   "M-u"  #'consult-keep-lines
;; 		   "M-i"  #'consult-imenu-multi
;; 		   "M-l"  #'consult-line-multi
;; 		   "g"    #'consult-ripgrep
;; 		   "i"    #'consult-imenu
;; 		   "l"    #'consult-line
;; 		   "o"    #'consult-outline
;; 		   )
;; 		  (embark-become-file+buffer-map)
;; 		  )
;; 		 )
```
