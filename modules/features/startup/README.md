- [Setup [GCMH: The GNU Emacs Garbage Collector Magic Hack](https://github.com/akirak/gcmh)](#sec-1)
- [Startup](#sec-2)

Essential Emacs settings for better behavior and performance on startup.

# Setup [GCMH: The GNU Emacs Garbage Collector Magic Hack](https://github.com/akirak/gcmh)     :early:<a id="sec-1"></a>

A package providing garbage collection optimization.

```emacs-lisp
(setup (:package gcmh)
  (:hook-into 'after-init-hook)
  (setopt gcmh-verbose init-file-debug
          gcmh-high-cons-threshold (* 128 1024 1024)))
```

# Startup     :early:<a id="sec-2"></a>

A built-in package configuring several initialization functions.

```emacs-lisp
(setup startup
  ;; Ignore X resources
  (advice-add 'x-apply-session-resources :override 'ignore)

  ;; Startup options
  (setq inhibit-startup-echo-area-message t)
  (setq inhibit-startup-screen t)
  (setq initial-scratch-message nil)
  (setq inhibit-startup-message t)
  (setq use-dialog-box nil)

  ;; Frame configuration
  (setq frame-inhibit-implied-resize t)
  (add-to-list 'default-frame-alist '(undecorated . t))
  (setq ns-use-proxy-icon nil))
```
