
# Setup Python-Mode

```emacs-lisp
(setup python-mode
  (:nixpkgs "pyright"
            "python312Packages.debugpy")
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
