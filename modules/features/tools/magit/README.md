- [Setup [smerge-mode.el](https://epkg.vercel.app/smerge-mode)](#sec-1)
- [Setup [Magit](info:magit)](#sec-2)
- [Setup [forge](elisp:(consult-gh "magit/forge"))](#sec-3)
- [Setup [magit-delta](elisp:(consult-gh "dandavison/magit-delta"))](#sec-4)
- [Setup [magit-difftastic](https://github.com/rschmukler/magit-difftastic)](#sec-5)


# Setup [smerge-mode.el](https://epkg.vercel.app/smerge-mode)<a id="sec-1"></a>

```emacs-lisp
(setup smerge-mode
  ;; TODO: Can we define a hydra with bind?
  (defhydra smerge-hydra (:hint nil)
    "Smerge: "
    ("n" smerge-next "next" :column "Navigation")
    ("p" smerge-prev "previous")
    ("RET" smerge-keep-current "keep current" :column "Keep")
    ("a" smerge-keep-all "keep all")
    ("b" smerge-keep-base "keep base")
    ("l" smerge-keep-lower "keep lower")
    ("u" smerge-keep-upper "keep upper")
    ("<" smerge-diff-base-upper  "diff base and upper" :column "Diff")
    ("=" smerge-diff-upper-lower "diff upper and lower")
    (">" smerge-diff-base-lower "diff base and lower")
    ("r" smerge-resolve "resolve" :column "Misc")
    ("C" smerge-combine-with-next "combine")
    ("R" smerge-refine "refine")
    ("E" smerge-ediff "ediff" :exit t)
    ("q" nil "quit" :exit t)
    )
  (:once-loaded (:bind "C-c ^" #'smerge-hydra/body))
  )
```

# Setup [Magit](info:magit)<a id="sec-2"></a>

The one true Git porcelain! Truly a joy to use - I wouldn't be the Git wizard I can be (on occasion) without it.

```emacs-lisp
(setup (:package magit transient)
  (:nixpkgs git)
  (:autoload
          magit-status
    magit-dispatch
    magit-file-dispatch)
  (:bind
   (ch/apps-prefix-map "v" #'magit-status)
   (project-prefix-map "v" #'magit-project-status)
   (ch/code-prefix-map
        "v"   #'magit-file-dispatch
        "C-v" #'magit-dispatch
        "M-v" #'magit-status)
   )
  (:set (append project-switch-commands) '(magit-project-status "Magit"))
  )
```

# Setup [forge](elisp:(consult-gh "magit/forge"))<a id="sec-3"></a>

Allows you to pull and push issues and PRs from remotes all within magit.

```emacs-lisp
(setup (:package forge)
  (:load-after magit)
  (:autoload forge-dispatch)
  (bind-keys :map ch/code-prefix-map ("/" . forge-dispatch))
  (setopt forge-topic-list-limit '(30 . -1))
  )
```

# Setup [magit-delta](elisp:(consult-gh "dandavison/magit-delta"))<a id="sec-4"></a>

Allows using [delta](https://dandavison.github.io/delta/) for diffs in magit, allowing syntax highlighting and simplified display.

```emacs-lisp
(setup (:package magit-delta)
  (:nixpkgs "delta")
  (:hook-into 'magit-mode-hook)
  (setopt magit-delta-default-dark-theme "Catppuccin Mocha"
          magit-delta-default-light-theme "Catppuccin Latte"
          magit-delta-delta-args
          '("--max-line-distance" "0.6" "--true-color" "always" "--color-only"))
  )
```

# Setup [magit-difftastic](https://github.com/rschmukler/magit-difftastic)     :ARCHIVE:<a id="sec-5"></a>
