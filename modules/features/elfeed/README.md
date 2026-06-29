- [Setup [skeeto/elfeed](https://github.com/skeeto/elfeed)](#sec-1)
- [Setup [jeetelongname/elfeed-goodies](https://github.com/jeetelongname/elfeed-goodies)](#sec-2)
- [Setup [remyhonig/elfeed-org](https://github.com/remyhonig/elfeed-org)](#sec-3)
- [Setup [karthink/elfeed-tube](https://github.com/karthink/elfeed-tube)](#sec-4)
- [Setup](#sec-5)
- [[elfeed-score](https://github.com/sp1ff/elfeed-score)](#sec-6)


# Setup [skeeto/elfeed](https://github.com/skeeto/elfeed)<a id="sec-1"></a>

An interface for downloading, searching, and accessing media from RSS/Atom feeds in emacs.

```emacs-lisp
(setup (:package elfeed)
  (:autoload elfeed)
  (:with-mode elfeed-search-mode
    (:hook toggle-hide-cursor))
  (:with-mode elfeed-show-mode
    (:local-set writeroom-width 120)
    (:hook toggle-word-wrap))
  (add-hook 'elfeed-show-mode-hook #'writeroom-mode 100) ;; Make sure it comes after the set width
  (bind-keys :map ch/apps-prefix-map ("n" . elfeed))) ;; N for News
```

# Setup [jeetelongname/elfeed-goodies](https://github.com/jeetelongname/elfeed-goodies)<a id="sec-2"></a>

```emacs-lisp
(setup (:package elfeed-goodies)
  (:load-after elfeed)
  (:when-loaded
        (bind-keys
         :map elfeed-show-mode-map
         ("l" . elfeed-goodies/toggle-logs)
         ("'" . elfeed-goodies/show-link-hint)
         :map elfeed-search-mode-map
         ("l" . elfeed-goodies/toggle-logs)
         ("g" . elfeed-update)
         ))
  (elfeed-goodies/setup))
```

# Setup [remyhonig/elfeed-org](https://github.com/remyhonig/elfeed-org)<a id="sec-3"></a>

Use an org files defined in [rmh-elfeed-org-files](help:rmh-elfeed-org-files) to create the list of RSS feeds that elfeed will download.

```emacs-lisp
(defun ime-elfeed-media-tagger (entry)
  "Tag entries with a media enclosure with the media tag"
  (when (elfeed-entry-enclosures entry)
    (elfeed-tag entry 'media)))

(setup (:package elfeed-org)
  (:load-after elfeed org)
  (:with-hook elfeed-new-entry-hook
    (:hook ime-elfeed-media-tagger))
  (:with-hook 'elfeed-search-mode-hook
    (:hook elfeed-update))
  (:when-loaded
        (setopt rmh-elfeed-org-files `(,(expand-file-name "elfeed.org" org-directory))
                        rmh-elfeed-org-tree-id "elfeed"
                        rmh-elfeed-org-ignore-tag org-archive-tag)
        (elfeed-org))
  )
```

# Setup [karthink/elfeed-tube](https://github.com/karthink/elfeed-tube)<a id="sec-4"></a>

Allow the download of YouTube videos and subscription to channels and playlists, all without ever needing to log in.

```emacs-lisp
(setup (:package elfeed-tube)
  (:nixpkgs yt-dlp)
  (:load-after elfeed)
  (setopt elfeed-tube-auto-save-p nil
          elfeed-tube-captions-languages '("en" "english (auto generated)")
          elfeed-tube-auto-fetch-p t)
    (:when-loaded
    (elfeed-tube-setup)
    (bind-keys
     :map elfeed-show-mode-map
     ("f" . elfeed-tube-fill-feeds)
     ("F" . elfeed-tube-fetch)
     ("<remap> <save-buffer>" . elfeed-tube-save)
     :map elfeed-search-mode-map
     ("f" . elfeed-tube-fill-feeds)
     ("F" . elfeed-tube-fetch)
     ("<remap> <save-buffer>" . elfeed-tube-save)
     )))


```

# Setup<a id="sec-5"></a>

```emacs-lisp
(setup (:package elfeed-tube-mpv mpv)
  (bind-keys
   :map elfeed-search-mode-map
   ("P" . elfeed-tube-mpv)
   :map elfeed-show-mode-map
   ("RET" . elfeed-tube-mpv)
   ("<mouse-1>" . elfeed-tube-mpv)
   ("C-c C-f" . elfeed-tube-mpv-follow-mode)
   ("C-c C-w" . elfeed-tube-mpv-where)
   )
  (setopt elfeed-tube-mpv-options
          '("--cache=yes" "--force-window=yes" "--player-operation-mode=pseudo-gui"))
  )
```

# TODO [elfeed-score](https://github.com/sp1ff/elfeed-score)<a id="sec-6"></a>

```emacs-lisp
(setup (:package elfeed-score)
  (:load-after elfeed)
  (bind-keys :map  elfeed-search-mode-map ("=" . #'elfeed-score-map))
  (:when-loaded (elfeed-score-enable)))
```
