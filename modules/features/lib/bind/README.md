- [Setup [repelliuss/bind](https://github.com/repelliuss/bind/)](#sec-1)
- [Remove Default Setup Macros for Keybinding](#sec-2)
- [Configure Setup Macros](#sec-3)

`bind` many commands to keys in many keymaps, multiple times with support for prefix, autoload, repeat-mode and save+restore.

# Setup [repelliuss/bind](https://github.com/repelliuss/bind/)     :early:<a id="sec-1"></a>

```emacs-lisp
(setup (:package bind)
  (:require bind)
  (:once-loaded (repeat-mode)))
```

# Remove Default Setup Macros for Keybinding     :early:<a id="sec-2"></a>

Just to get these out of the way honestly, also don't want any confusion.

```emacs-lisp
;; Remove some macros shipped with `setup'.
(dolist (macro '( :global :bind :unbind :rebind :bind-into :bind-to))
  (assq-delete-all macro setup-macros))
```

# Configure Setup Macros     :early:<a id="sec-3"></a>

Last I checked [bind-setup.el](https://github.com/repelliuss/bind/blob/db52074961704d08b9530b413391204573250aaa/extensions/bind-setup.el), it consisted of only the code below, I wanted to make some small adjustments, so I have.

```emacs-lisp
(setup-define :bind
  (lambda (&rest form)
    `(bind-with-metadata (:main-file ,(symbol-name (setup-get 'feature)))
           ,(let ((map (setup-get 'map)))
              (if (bind--singularp form)
                      (pcase (bind--map-insertable-formp form)
                        ('no `(bind ,@form))
                        ('yes `(bind ,map ,@form))
                        ('yes-merge `(bind (,map ,@(car form))
                                                   ,@(cdr form))))
                (pcase (bind--map-insertable-formp (car form))
                      ('no `(bind ,@form))
                      ('yes `(bind (,map ,@(car form))
                                       ,@(cdr form)))
                      ('yes-merge `(bind ((,map ,@(caar form))
                                                  ,@(cdar form))
                                                 ,@(cdr form))))))))
  :documentation "Bind BINDINGS in current map and/or the maps defined in FORM."
  :debug '(form sexp))

(setup-define :unbind
  (lambda (&rest form)
    `(bind-with-metadata (:main-file ,(symbol-name (setup-get 'feature)))
           ,(let ((map (setup-get 'map)))
              (if (bind--singularp form)
                      (pcase (bind--map-insertable-formp form)
                        ('no `(bind-undo ,@form))
                        ('yes `(bind-undo ,map ,@form))
                        ('yes-merge `(bind-undo (,map ,@(car form))
                                                        ,@(cdr form))))
                (pcase (bind--map-insertable-formp (car form))
                      ('no `(bind-undo ,@form))
                      ('yes `(bind-undo (,map ,@(car form))
                                            ,@(cdr form)))
                      ('yes-merge `(bind-undo ((,map ,@(caar form))
                                                       ,@(cdar form))
                                                      ,@(cdr form))))))))
  :documentation "Unbind BINDINGS in current map and/or the maps defined in FORM."
  :debug '(form sexp))

```
