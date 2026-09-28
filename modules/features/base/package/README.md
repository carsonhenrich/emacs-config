- [Package Management](#sec-1)


# Package Management<a id="sec-1"></a>

Package management is handled by emacs-twist, but it is still useful to have the package archives configured for browsing/searching packages.

```emacs-lisp
(setup package
  (setopt package-archives '(("gnu"    . "https://elpa.gnu.org/packages/")
                             ("nongnu" . "https://elpa.nongnu.org/nongnu/")
                             ("melpa"  . "https://melpa.org/packages/"))))
```
