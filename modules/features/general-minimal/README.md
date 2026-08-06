- [Utils](#sec-1)
- [Hooks](#sec-2)
- [Advice](#sec-3)
- [Setup Macros](#sec-4)
  - [`:hook`, `:hook-into`, `:` (Replaces upstream implementations and `:local-hook`)](#sec-4-1)

I just wanted the hooks and advice facilities from general.el&#x2026;. so I yoinked 'em.

# Utils     :early:<a id="sec-1"></a>

```emacs-lisp
;; Source: https://github.com/noctuid/general.el/blob/a48768f85a655fe77b5f45c2880b420da1b1b9c3/general.el#L589-L606
(defmacro general--ensure-lists (&rest vars)
  "Ensure that all variables in VARS are lists if they are not already.
If any variable is a lambda, it will not be considered to be a list. If a var is
nil, it will be set to (list nil)."
  `(progn
     ,@(mapcar (lambda (var)
                 `(unless (and ,var
                               (listp ,var)
                               ;; lambdas are lists
                               (not (functionp ,var)))
                    (setq ,var (list ,var))))
               vars)))

;; TODO stop using `cl-gensym' for counter functionality
(defvar general--counter 0
  "Counter to use to prevent name clashes for automatically named functions.")

;; Source: https://github.com/noctuid/general.el/blob/a48768f85a655fe77b5f45c2880b420da1b1b9c3/general.el#L2333-L2387
;; using a function instead of a macro in order to keep the original function
;; name as a prefix (can pass in variable for function)
(defun general--define-transient-function (function hook &optional advice
                                                    condition)
  "Define and return a modified FUNCTION that removes itself from HOOK.
The new function will automatically remove itself from HOOK after the first time
it is called. If ADVICE is non-nil, HOOK should specify a function to advise
instead. If CONDITION is a function, only remove the function if calling
CONDITION on the return value returns true. For example, if CONDITION is
#'identity, only remove the function if it returns non-nil."
  (let ((name (intern (format "general--transient-%s%s%s"
                              (if (symbolp function)
                                  (symbol-name function)
                                ;; lambda; name with counter
                                (cl-incf general--counter))
                              (if advice
                                  "-for-advice"
                                "-for-hook")
                              (if (functionp condition)
                                  (if (symbolp function)
                                      (format "-on-%s" condition)
                                    ;; lambda; name with counter
                                    (format "-on-lambda-%s"
                                            (cl-incf general--counter)))
                                "")))))
    (defalias name
      (if advice
          (lambda (&rest args)
            (let ((res (apply function args)))
              (when (or (not (functionp condition)) (funcall condition res))
                (advice-remove hook name)
                (fmakunbound name))
              res))
        (lambda (&rest args)
          (let ((res (apply function args)))
            (when (or (not (functionp condition)) (funcall condition res))
              (remove-hook hook name)
              (fmakunbound name))
            res)))
      (format "Call %s with ARGS and then remove it from `%s'%s."
              (if (symbolp function)
                  (format "`%s'" function)
                ;; TODO put full lambda in docstring or use backquote instead of
                ;; relying on lexical-binding (so full lambda is in definition)
                "given lambda")
              hook
              (if (functionp condition)
                  (format " once calling %s on the return value succeeds."
                          (if (symbolp condition)
                              condition
                            "given lambda"))
                "")))
    name))
```

# Hooks     :early:<a id="sec-2"></a>

```emacs-lisp
;;;###autoload
(defun general-add-hook (hooks functions &optional append local transient)
  "A drop-in replacement for `add-hook'.
Unlike `add-hook', HOOKS and FUNCTIONS can be single items or lists. APPEND and
LOCAL are passed directly to `add-hook'. When TRANSIENT is non-nil, each
function will remove itself from the hook it is in after it is run once. If
TRANSIENT is a function, call it on the return value in order to determine
whether to remove a function from the hook. For example, if TRANSIENT is
#'identity, remove each function only if it returns non-nil. TRANSIENT could
alternatively check something external and ignore the function's return value."
  (general--ensure-lists hooks functions)
  (dolist (hook hooks)
    (dolist (func functions)
      (when transient
        (setq func (general--define-transient-function
                    func hook nil transient)))
      (add-hook hook func append local))))

;;;###autoload
(defun general-remove-hook (hooks functions &optional local)
  "A drop-in replacement for `remove-hook'.
Unlike `remove-hook', HOOKS and FUNCTIONS can be single items or lists. LOCAL is
passed directly to `remove-hook'."
  (general--ensure-lists hooks functions)
  (dolist (hook hooks)
    (dolist (func functions)
      (remove-hook hook func local))))
```

# TODO Advice     :early:<a id="sec-3"></a>

```emacs-lisp
;;;###autoload
(defun general-advice-add (symbols where functions &optional props transient)
  "A drop-in replacement for `advice-add'.
SYMBOLS, WHERE, FUNCTIONS, and PROPS correspond to the arguments for
`advice-add'. Unlike `advice-add', SYMBOLS and FUNCTIONS can be single items or
lists. When TRANSIENT is non-nil, each function will remove itself as advice
after it is run once. If TRANSIENT is a function, call it on the return value in
order to determine whether to remove a function as advice. For example, if
TRANSIENT is #'identity, remove each function only if it returns non-nil.
TRANSIENT could alternatively check something external and ignore the function's
return value."
  (general--ensure-lists symbols functions)
  (dolist (symbol symbols)
    (dolist (func functions)
      (when transient
        (setq func (general--define-transient-function
                    func symbol t transient)))
      (advice-add symbol where func props))))

;; specify full autoload to prevent function indirection (autoload generation
;; will put a /flipped/ defalias into the autoloads file causing an infinite
;; loop)
;;;###autoload (autoload 'general-add-advice "general")
(defalias 'general-add-advice #'general-advice-add)

;;;###autoload
(defun general-advice-remove (symbols functions)
  "A drop-in replacement for `advice-remove'.
Unlike `advice-remove', SYMBOLS and FUNCTIONS can be single items or lists."
  (general--ensure-lists symbols functions)
  (dolist (symbol symbols)
    (dolist (func functions)
      (advice-remove symbol func))))

;;;###autoload (autoload 'general-remove-advice "general")
(defalias 'general-remove-advice #'general-advice-remove)
```

# Setup Macros     :early:<a id="sec-4"></a>

## TODO `:hook`, `:hook-into`, `:` (Replaces upstream implementations and `:local-hook`)<a id="sec-4-1"></a>

```emacs-lisp
;; Original Source: [[https://github.com/noctuid/dotfiles/blob/6c4dd9178a1fb5c1075f8dfd0a7fecbcd3692e8b/emacs/.emacs.d/awaken.org?plain=1#L883-L900][noctuid/dotfiles/emacs/.emacs.d/awaken.org]]
;; Then name changes applied
(setup-define :hook-into
  (lambda (hooks &optional funcs &rest args)
    (let ((funcs (or funcs `#',(setup-get 'func))))
      `(general-add-hook ,hooks ,funcs ,@args)))
  :repeatable nil)

(setup-define :hook
  (lambda (funcsOrHooks &optional funcs &rest args)
    (let ((hooks (if funcs
                     funcsOrHooks
                   `',(setup-get 'hook)))
          (funcs (or funcs funcsOrHooks)))
      `(general-add-hook ,hooks ,funcs ,@args)))
  :repeatable nil)

(setup-define :hook-local
  ;; TODO: Need better docs (args gets passed at the local level etc.)  and should allow specifying the local envs to hook into
  (lambda (hooks funcs &rest args)
        `(add-hook ',(setup-get 'hook) (lambda () (general-add-hook ,hooks ,funcs nil 't)) ,@args)
        )
  :documentation "Add FUNCTION(s) to HOOK(s) only in buffers of the current mode."
  :repeatable 'nil)
```
