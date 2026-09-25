
# Setup Lua-Mode

```emacs-lisp
(setup (:package lua-mode
                 eglot-luau
                 )
  (:nixpkgs "lua"
            "luajit"
            "luau"
            "luau-lsp"
            "lua52Packages.lua-lsp"
            "lua52Packages.luacheck")
  (:match-file "*.lua" "*.luau")
  (:mode-repl lua-show-process-buffer)
  (:org-babel-lang lua "lua")
  )
```

## Testing

```lua
print("Hello world!")
```
