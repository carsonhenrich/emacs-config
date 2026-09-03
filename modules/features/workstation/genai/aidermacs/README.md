- [Setup [MatthewZMD/aidermacs: AI Pair Programming in Emacs with Aider](https://github.com/MatthewZMD/aidermacs)](#sec-1)


# Setup [MatthewZMD/aidermacs: AI Pair Programming in Emacs with Aider](https://github.com/MatthewZMD/aidermacs)<a id="sec-1"></a>

```emacs-lisp
;; NOTE: Most configuration of aider done at the device/project level through aider configuration files
(setup (:package aidermacs)
  (:autoload aidermacs-transient-menu)
  (:bind ch/code-prefix-map "RET" #'aidermacs-transient-menu)
  (:once-loaded
    (:bind (aidermacs-vterm-mode-map "C-c RET" #'aidermacs-transient-menu)
               (aidermacs-comint-mode-map "C-c RET" #'aidermacs-transient-menu))
    )
  (:set aidermacs-weak-model "openrouter/openrouter/free"
                aidermacs-default-model "openrouter/openrouter/auto"
                aidermacs-architect-model "openrouter/openrouter/auto"
                aidermacs-editor-model "openrouter/openrouter/auto"
        aidermacs-backend 'vterm
                aidermacs-extra-args '("--no-show-model-warnings" ;; Some OpenRouter Models don't report context windows and things
                                                           "--no-multiline" ;; vterm backend doesn't like multiline
                                                           )
                )
)
```
