- [Setup [mohkale/consult-eglot](https://github.com/mohkale/consult-eglot)](#sec-1)
- [Setup [mohkale/consult-eglot/extensions/consult-eglot-embark](https://github.com/mohkale/consult-eglot/tree/master/extensions/consult-eglot-embark)](#sec-2)


# Setup [mohkale/consult-eglot](https://github.com/mohkale/consult-eglot)<a id="sec-1"></a>

```emacs-lisp
(setup (:package consult-eglot)
  (:require-once "eglot")
  (:bind ch/code-prefix-map "j" #'consult-eglot-symbols)
  )
```

# Setup [mohkale/consult-eglot/extensions/consult-eglot-embark](https://github.com/mohkale/consult-eglot/tree/master/extensions/consult-eglot-embark)<a id="sec-2"></a>

```emacs-lisp
(setup (:package consult-eglot-embark)
  (:once "consult-eglot"))
```
