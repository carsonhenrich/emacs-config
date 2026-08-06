- [ch/emms-track-desc](#sec-1)
- [Setup [GNU/Emms](https://www.gnu.org/software/emms/)](#sec-2)
- [Setup [EMPV](https://github.com/emacsmirror/empv)](#sec-3)
- [Setup [MPVi](https://github.com/lorniu/mpvi)](#sec-4)


# ch/emms-track-desc<a id="sec-1"></a>

```emacs-lisp
(defun ch/emms-track-desc (track)
  (cond
   ((eq (emms-track-type track)
        'streamlist)
    (format "%-42s(%s)"
            (car (emms-track-get track 'metadata))
            (emms-track-get track 'name)))
   (t
    (emms-track-simple-description track))))

(setopt emms-track-description-function 'ch/emms-track-desc)
```

# Setup [GNU/Emms](https://www.gnu.org/software/emms/)<a id="sec-2"></a>

```emacs-lisp
(setup (:package emms org-emms)
  (:nixpkgs "exiftool")
  (:autoload emms)
  (:bind ch/apps-prefix-map "p" #'emms)
  (:set (append emms-player-list) 'emms-player-mpv
                (append emms-player-base-format-list) "m4b"
                emms-info-functions (list #'emms-info-exiftool)
                emms-mode-line-length-limit 20
                emms-browser-thumbnail-small-size 64
                emms-browser-thumbnail-medium-size 128
                emms-source-playlist-default-format 'm3u
                emms-playlist-mode-center-when-go t
                emms-playlist-default-major-mode 'emms-playlist-mode
                emms-player-mpv-environment '("PULSE_PROP_media.role=music")
                emms-player-mpv-parameters '("--quiet" "--really-quiet" "--no-audio-display" "--force-window=no" "--vo=null")
                emms-volume-change-function 'emms-volume-mpv-change
                emms-volume-mpv-method 'smart
                emms-show-format ": %s"
                emms-mode-line-format ": %s"
                emms-source-file-default-directory (or (getenv "XDG_MUSIC_DIR") "~/Music")
                )
  (:once-loaded
        (emms-mode-line-mode)
        (emms-all)
        (emms-playing-time-mode 1)
        (emms-player-set emms-player-mpv 'regex (apply #'emms-player-simple-regexp emms-player-base-format-list))
        )
  )
```

# TODO Setup [EMPV](https://github.com/emacsmirror/empv)<a id="sec-3"></a>

```emacs-lisp
(setup (:package empv)
  (bind-key "C-x m" empv-map)
  (require 'hydra)
  (bind-key "C-x M" #'empv-hydra/body)
  (setopt empv-inv1idious-instance "" ;; XXX: All instances I know off are using Anubis
          empv-socket-file "/tmp/mpvsocket"
                  empv-mpv-args '("--no-terminal" "--idle" "--input-ipc-server=/tmp/mpvsocket")
          empv-radio-channels
          '(("SomaFM - Groove Salad" . "http://www.somafm.com/groovesalad.pls")
            ("SomaFM - Drone Zone" . "http://www.somafm.com/dronezone.pls")
            ("SomaFM - Sonic Universe" . "https://somafm.com/sonicuniverse.pls")
            ("SomaFM - Metal" . "https://somafm.com/metal.pls")
            ("SomaFM - Vaporwaves" . "https://somafm.com/vaporwaves.pls")
            )
          )
  (:when-loaded
    (with-eval-after-load 'embark (empv-embark-initialize-extra-actions)))
  )
```

# TODO Setup [MPVi](https://github.com/lorniu/mpvi)<a id="sec-4"></a>

```emacs-lisp
(setup (:package mpvi)
  )
```
