- [Setup [MatthewZMD/aidermacs: AI Pair Programming in Emacs with Aider](https://github.com/MatthewZMD/aidermacs)](#sec-1)


# Setup [MatthewZMD/aidermacs: AI Pair Programming in Emacs with Aider](https://github.com/MatthewZMD/aidermacs)<a id="sec-1"></a>

```emacs-lisp
;; NOTE: Configuration of aider done at the device/project level through aider configuration files
(setup (:package aidermacs)
  (:autoload aidermacs-transient-menu)
  (:bind ch/code-prefix-map "RET" #'aidermacs-transient-menu)
  (:once-loaded
    (:bind aidermacs-comint-mode-map "C-c RET" #'aidermacs-transient-menu)
    )
  (:set aidermacs-backend 'comint
                ;; Some OpenRouter Models don't report context windows and things
                aidermacs-extra-args '("--no-show-model-warnings")
                )
)
```
