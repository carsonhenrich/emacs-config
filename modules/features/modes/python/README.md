
# Setup Python-Mode

```emacs-lisp
(setup python-mode
  (:nixpkgs "python314Packages.debugpy"
                        "python314Packages.python-lsp-server"
                        "python314Packages.ruff"
                        "ty"
                        "pyrefly"
                        )
  (:match-file "*.py")
  (:mode-repl run-python)
  (:org-babel-lang python "py" "python")
  (:with-mode python-ts-mode (:mode-remap python-mode))
  )
```

## Testing

```python
print("hello world")
```
