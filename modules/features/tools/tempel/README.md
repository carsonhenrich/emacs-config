
# Setup [tempel](https://github.com/minad/tempel?tab=readme-ov-file)

```emacs-lisp
(setup (:package tempel tempel-collection)
  ;; Setup completion at point
  (:with-feature corfu
    (:once-loaded
      (:set corfu-auto-trigger (concat "<" corfu-auto-trigger)
            ch/early-capfs (cons (cape-capf-trigger 'tempel-complete ?<) ch/early-capfs)
                        )))

  (:once-loaded
        (:bind
         "M-+" #'tempel-complete
         "M-*" #'tempel-insert
         )
        ))
```

\*
