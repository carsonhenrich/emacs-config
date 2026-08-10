- [Setup [whisper.el](https://github.com/natrys/whisper.el)](#sec-1)
- [Setup [whisper-live](https://github.com/ywatanabe1989/emacs-whisper-live)](#sec-2)


# Setup [whisper.el](https://github.com/natrys/whisper.el)<a id="sec-1"></a>

```emacs-lisp
(setup (:package whisper)
  (:nixpkgs whisper-cpp cmake ffmpeg)
  (:bind ch/settings-prefix-map
         "C->" #'whisper-run
         "M->" #'whisper-file
         )
  (:set whisper-install-directory cache-dir;; (f-dirname (executable-find "whisper-cli"))
        whisper-model "base"
        whisper-language "en"
        whisper-translate nil
        whisper-insert-text-at-point nil
        whisper-quantize nil
        whisper-install-whispercpp t
        whisper-return-cursor-to-start t
        whisper-language "en"
        whisper-show-progress-in-mode-line t
        whisper-use-threads (/ (num-processors) 2) ;; Allow use of half the number of cores I've got
        )
  )
```

# Setup [whisper-live](https://github.com/ywatanabe1989/emacs-whisper-live)<a id="sec-2"></a>

```emacs-lisp
(setup (:package whisper-live)
  (:load-after whisper)
  (:bind ch/settings-prefix-map ">" #'whisper-live-run)
  (:set whisper-live-clean-with-llm nil
        whisper-live-anthropic-key (get-secret "ANTHROPIC_API_KEY")
        whisper-live-anthropic-engine "claude-3-5-haiku-20241022"
        whisper-live-llm-prompt "Clean up the following raw text transcribed from audio. Fix minor errors to produce natural language output. As long as meaning is remained, you can revise as a English native speaker. Respond with only the corrected text and NEVER INCLUDE YOUR COMMENTS. Now, the raw transcription is as follows: \n" ; Optional: will precede the raw transcription to construct full prompt
        ))
```
