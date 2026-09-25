
# Setup Go

```emacs-lisp
(setup (:package go-mode
                 ob-go)
  (:nixpkgs "gopls" "go")
  (:match-file "*.go")
  (:org-babel-lang go "go" "golang")
  )
(setup go-ts-mode (:mode-remap go-mode))
```

## Testing

```go
func main(){
                print("hello there");
};
```
