This is kinda just a catch all for not-plaintext files that might wanna be read/rendered in emacs.

# EPUBs

```emacs-lisp
(setup (:package nov djvu)
  (:match-file "*.epub")
  (setopt nov-text-width 80)
  )
```

# PDFs

```emacs-lisp
(defun ch/ppt-to-pdf (input-file &optional output-dir)
  "Convert INPUT-FILE to PDF using LibreOffice. Always prompt for OUTPUT-DIR."
  (interactive
   (list (read-file-name "Input file: " nil nil t)
         (read-directory-name "Output directory: " (file-name-directory input-file)))) ; Always prompt for the input file

  (unless (executable-find "libreoffice")
    (error "LibreOffice not found in PATH. Please install it."))

  (let* ((output-dir (expand-file-name (or output-dir (file-name-directory input-file))))
         (input-file (expand-file-name input-file)) ; Ensure input file is fully expanded
         (cmd (format "libreoffice --headless --invisible --convert-to pdf --outdir %s %s"
                      (shell-quote-argument output-dir)
                      (shell-quote-argument input-file))))
    (async-shell-command cmd "*ppt-to-pdf-output*"
                         (lambda (proc)
                           (unless (= (process-status proc) 'exit)
                             (message "Conversion failed. Check the output buffer *ppt-to-pdf-output*."))))))


(defun ch/dired-ppt-to-pdf ()
  "Convert selected PowerPoint files to PDF in Dired."
  (interactive)
  (dired-map-over-marks (ch/ppt-to-pdf (dired-file-name-at-point)) nil t))

;; Bind the function to a key in Dired mode
(with-eval-after-load 'dired
  (bind-keys :map dired-mode-map ("C-c C-p" . ch/dired-ppt-to-pdf)))

(setup (:package pdf-tools)
  ;; listen epdfinfo is a messy package but I was frustrated with pdf-tools and haven't fixed it yet
  (:nixpkgs "poppler-utils")
  (pdf-tools-install)
  (bind-keys :map pdf-view-mode-map
             ("C-c C-r r" . pdf-view-roll-minor-mode))
  (:with-mode pdf-view-mode
    (:match-file "*.pdf'")
    )
  )
```

# DocView Mode

```emacs-lisp
(setup doc-view
  (:nixpkgs "ghostscript" "texlab" ))
```

# Setup Latex-mode

I know this doesn't totally fit the category but in my brain it does. Also if I'm reading PDFs in emacs on a device I'll probably also do some latex on the device as well.

```emacs-lisp
(setup latex-mode
  (:nixpkgs "texliveFull")
  (:org-babel-lang latex "latex" "tex"))
(setup org-cdlatex
  (:package cdlatex auctex)
  (:nixpkgs auctex)
  (:hook-into 'org-mode-hook)
  (:hook-local 'completion-at-point-functions  #'cape-tex)

  (bind-keys :map org-mode-map ("C-c C-x l" . org-cdlatex-mode))
  )

;; Configure for exporting to LaTeX including the theming of fonts and src blocks
(setup ox-latex
  (:package engrave-faces)
  (setopt org-latex-prefer-user-labels t
          org-latex-src-block-backend 'engraved
          org-latex-compiler "lualatex"
          org-preview-latex-default-process 'dvisvgm
          org-latex-engraved-theme    t
          org-format-latex-options '(:foreground default :background default :scale 0.5 :html-foreground "Black"
                                                 :html-background "Transparent" :html-scale 0.5 :matchers
                                                 ("begin" "$1" "$" "$$" "\\(" "\\["))
          org-preview-latex-process-alist
          '((dvipng :programs ("dvilualatex" "dvipng") :description "dvi > png" :message
                    "you need to install the programs: luatex and dvipng." :image-input-type
                    "dvi" :image-output-type "png" :image-size-adjust (1.0 . 1.0)
                    :latex-compiler
                    ("dvilualatex -interaction nonstopmode -output-directory %o %f")
                    :image-converter ("dvipng -D %D -T tight -o %O %f")
                    :transparent-image-converter
                    ("dvipng -D %D -T tight -bg Transparent -o %O %f"))
            (dvisvgm :programs ("dvilualatex" "dvisvgm") :description "dvi > svg" :message
                     "you need to install the programs: luatex and dvisvgm."
                     :image-input-type "dvi" :image-output-type "svg" :image-size-adjust
                     (1.7 . 1.5) :latex-compiler
                     ("dvilualatex -interaction nonstopmode -output-directory %o %f")
                     :image-converter
                     ("dvisvgm %f --no-fonts --exact-bbox --scale=%S --output=%O"))
            (imagemagick :programs ("lualatex" "convert") :description "pdf > png" :message
                         "you need to install the programs: luatex and imagemagick."
                         :image-input-type "pdf" :image-output-type "png"
                         :image-size-adjust (1.0 . 1.0) :latex-compiler
                         ("lualatex -interaction nonstopmode -output-directory %o %f")
                         :image-converter
                         ("convert -density %D -trim -antialias %f -quality 100 %O")))
          )
  )
```
