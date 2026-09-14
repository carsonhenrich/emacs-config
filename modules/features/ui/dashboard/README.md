- [Setup [Dashboard](https://github.com/emacs-dashboard/dashboard)](#sec-1)


# Setup [Dashboard](https://github.com/emacs-dashboard/dashboard)<a id="sec-1"></a>

```emacs-lisp
(setup (:package dashboard)
  (:require)
  (:once 'server-after-make-frame-hook)
  (:bind ch/apps-prefix-map "d" #'dashboard-open)
  (:hook #'writeroom-mode)
  (:set-local writeroom-width 120)
  (:set dashboard-items '((agenda . 15)(bookmarks . 5)(recents . 5)(projects . 5))
        dashboard-icon-type 'nerd-icons
        dashboard-navigation-cycle 't
        dashboard-center-content 'nil
        dashboard-vertically-center-content 'nil
        dashboard-agenda-tags-format #'identity
        dashboard-week-agenda 'nil
        dashboard-agenda-time-string-format "%Y-%m-%d %H:%M"
        dashboard-agenda-prefix-format  "%-2:i %?-18s"
        dashboard-sort-strategy '(time-up todo-state-up priority-up)
        dashboard-agenda-icon "󱇘"
                initial-buffer-choice (lambda ()
                                                                (dashboard-open)
                                                                (get-buffer-create dashboard-buffer-name))
                )
  )
```
