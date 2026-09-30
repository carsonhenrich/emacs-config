- [Emacs Everywhere](#sec-1)


# Emacs Everywhere<a id="sec-1"></a>

Edit text outside Emacs in a popup frame.

```emacs-lisp
(setup (:package emacs-everywhere)
  (:only-if
   (daemonp)
   (setopt emacs-everywhere-frame-name-format "emacs-everywhere ∷ %s — %s")
   (:when-loaded
     ;; [[https://github.com/tecosaur/emacs-everywhere/wiki/Custom-app-info-functions-for-less-common-compositors#hyprland][Custom app info functions for less common compositors · tecosaur/emacs-everywhere Wiki]]
     (defun emacs-everywhere--app-info-linux-niri ()
       "Return information on the current active window, on a Linux Niri session."
       (require 'emacs-everywhere)
       (require 'json)
       (let* ((json (json-read-from-string
                     (emacs-everywhere--call "niri" "msg" "-j" "focused-window"))) ;; -j for json
              (window-id (cdr (assq 'id json)))
              (window-title (cdr (assq 'title json)))
              (app-name (cdr (assq 'app_id json)))
              (window-geometry nil)) ;; no geometry in niri
         (make-emacs-everywhere-app
          :id window-id
          :class app-name
          :title window-title
          :geometry window-geometry)))


     (defun emacs-everywhere--app-info-linux-hyprland ()
       "Return information on the current active window, on a Linux Hyprland session."
       (require 'emacs-everywhere)
       (require 'json)
       (let* ((json-string (emacs-everywhere--call "hyprctl" "-j" "activewindow"))
              (json-object (json-read-from-string json-string))
              (window-id (cdr (assoc 'address json-object)))
              (app-name (cdr (assoc 'class json-object)))
              (window-title (cdr (assoc 'title json-object)))
              (window-geometry (list (aref (cdr (assoc 'at json-object)) 0)
                                     (aref (cdr (assoc 'at json-object)) 1)
                                     (aref (cdr (assoc 'size json-object)) 0)
                                     (aref (cdr (assoc 'size json-object)) 1))))
         (make-emacs-everywhere-app
          :id window-id
          :class app-name
          :title window-title
          :geometry window-geometry)
         )
       )

     (add-to-list 'emacs-everywhere-markdown-apps "Equibop")

     (setq emacs-everywhere-system-configs
           (append emacs-everywhere-system-configs
                   '(((wayland . niri)
                      :focus-command ("niri" "msg" "action" "focus-window" "--id" "%w")
                      :info-function emacs-everywhere--app-info-linux-niri
                      )
                     (wayland . Hyprland)
                     :focus-command ("hyprctl" "dispatch" "focuswindow" "address:%w")
                     :info-function emacs-everywhere--app-info-linux-hyprland
                     )
                   )
           )

     )
   )
  )
```
