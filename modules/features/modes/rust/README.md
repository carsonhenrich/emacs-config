
# Setup rust-mode

```emacs-lisp
(setup (:package rust-mode
                 ob-rust)
  (:nixpkgs "rust-analyzer"
            "rustc"
            "rust-script"
            "rustup"
            "cargo")
  (:match-file "*.rs")
  (:org-babel-lang rust "rs" "rust")
  (setopt rust-mode-treesitter-derive t)
  )
```

## Testing

```rust
fn main(){
    print("hello there");
}
```
